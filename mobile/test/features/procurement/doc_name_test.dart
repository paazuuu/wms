import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/procurement/data/doc_name.dart';
import 'package:wms_mobile/features/procurement/data/pc_export.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/procurement/presentation/name_checks.dart';
import 'package:wms_mobile/l10n/app_localizations_ja.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

// The names are made up, written as the papers here are named.
void main() {
  final l = AppLocalizationsJa();

  test('what a name says: the day, the amount, who, 仕入/売上, the kind and its version', () {
    var n = parseDocName('20261009注文回答修正3_テスト通商.xlsx');
    expect((n.date, n.partner, n.version), (DateTime(2026, 10, 9), 'テスト通商', 3));
    expect(n.kinds, {PcNameKind.answerFix});
    n = parseDocName('20260908注文-alpha.xlsx');
    expect(n.partner, 'alpha');
    expect(n.kinds, {PcNameKind.order});
    n = parseDocName('20260918と20260924注文回答₋テスト通商xlsx.xlsx');
    expect(n.dates, [DateTime(2026, 9, 18), DateTime(2026, 9, 24)]);
    expect((n.partner, n.kinds.single), ('テスト通商', PcNameKind.answer));
    n = parseDocName('20261016注文回答（合計）_テスト通商.xlsx');
    expect((n.total, n.partner), (true, 'テスト通商'));
    n = parseDocName('20261110、20261111、20261117、納品明細_テスト玩具.xlsx');
    expect((n.dates.length, n.partner, n.kinds.single), (3, 'テスト玩具', PcNameKind.delivery));
    n = parseDocName('20261028納品明細2＿テスト通商.xlsx');
    expect((n.version, n.partner), (2, 'テスト通商'));
    n = parseDocName('20261106_1,287,194_テスト通商株式会社_仕入_振込受付書.pdf');
    expect((n.amount, n.partner, n.division, n.kinds.single), (1287194.0, 'テスト通商株式会社', '仕入', PcNameKind.transfer));
    n = parseDocName('20261107_-2,297,295_アルファ株式会社_20261106の返金_請求書pdf.pdf');
    expect((n.amount, n.refundOf, n.refund, n.partner), (-2297295.0, DateTime(2026, 11, 6), true, 'アルファ株式会社'));
    n = parseDocName('20261120_1,161,954_テスト玩具株式会社_仕入の残金_振込受付書.pdf');
    expect((n.rest, n.amount), (true, 1161954.0));
    n = parseDocName('20260316₋12,998,063₋天津テスト贸易有限公司₋売上₋IV+PL.xlsx');
    expect((n.amount, n.division), (12998063.0, '売上'));
    expect(n.kinds, {PcNameKind.pl, PcNameKind.inv});
    n = parseDocName('20260318₋12,998,063₋輸出許可通知書.pdf');
    expect((n.amount, n.partner, n.kinds.single), (12998063.0, null, PcNameKind.exportPermit));
    n = parseDocName('見積書.eml');
    expect((n.partner, n.kinds.single), (null, PcNameKind.quote));
  });

  test('who: one name holding the other is the same party; Latin against kana cannot be told', () {
    expect(sameParty('テスト通商', 'テスト通商株式会社'), isTrue);
    expect(sameParty('テスト通商', 'テスト玩具'), isFalse);
    expect(sameParty('alpha', 'アルファ株式会社'), isNull);
    expect(sameParty(null, 'テスト通商'), isNull);
  });

  test('papers of one deal: by the amount near in days; else by who and a day', () {
    final inv = parseDocName('20260729₋7,179,100₋天津テスト贸易有限公司₋売上高₋PL+INV.xlsx');
    expect(sameDeal(inv, parseDocName('20260729₋7,179,100₋天津テスト贸易有限公司₋売上高₋請求書.xlsx')), isTrue);
    expect(sameDeal(inv, parseDocName('20260730₋7,179,100₋輸出許可通知書.pdf')), isTrue);
    // 560 apart: not the same.
    expect(sameDeal(inv, parseDocName('20260730₋7,179,660₋輸出許可通知書.pdf')), isFalse);
    expect(sameDeal(parseDocName('20261009注文_テスト通商.xlsx'), parseDocName('20261009注文回答修正2_テスト通商株式会社.xlsx')), isTrue);
    expect(sameDeal(parseDocName('20261009注文_テスト通商.xlsx'), parseDocName('20261016注文回答_テスト通商.xlsx')), isFalse);
  });

  test('transfers matched to bills: one for one days apart, one for two, the rest of a bill, a refund twice', () {
    final names = [
      '20261105_889,174_テスト通商株式会社_仕入_請求書.pdf',
      '20261106_889,174_テスト通商株式会社_仕入_振込受付書.pdf',
      '20261119_5,140,380_テスト通商株式会社_仕入_請求書.pdf',
      '20261125_3,417,073_テスト通商株式会社_仕入_請求書.pdf',
      '20261125_8,557,453_テスト通商株式会社_仕入_振込受付書.pdf',
      '20261120_2,161,954_テスト玩具株式会社_仕入_請求書及び納品明細.xlsx',
      '20261120_1,161,954_テスト玩具株式会社_仕入の残金_振込受付書.pdf',
      '20261201_792,000_アルファ株式会社_仕入_請求書.pdf',
      '20261107_-2,297,295_アルファ株式会社_20261106の返金_請求書pdf.pdf',
      '20261109_-2,297,295_アルファ株式会社_20261106の返金_請求書.pdf',
      '20261211_393,280_天津テスト贸易有限公司_売上高_請求書.xlsx',
    ].map(parseDocName).toList();
    final p = matchPayments(names);
    String pair(PcPayMatch m) => '${m.transfer.amount!.toInt()}=${m.bills.map((b) => b.amount!.toInt()).join('+')}${m.rest ? ' rest' : ''}';
    expect(p.matches.map(pair), ['889174=889174', '8557453=5140380+3417073', '1161954=2161954 rest']);
    // Not yet paid; a 売上 bill is ours to a customer, not counted.
    expect(p.unpaidBills.map((b) => b.amount), [792000.0]);
    expect(p.refunds.map((r) => r.$2), [false, true]);
  });

  test('a file chosen for a step, by its name: another kind, another supplier, an older version, the order\'s day', () {
    final c = PcCase(id: 1, caseNo: 'PC-1', status: PcStatus.replied, supplierName: 'テスト通商株式会社', steps: [
      PcStep(id: 1, kind: PcStepKind.inquiry, at: DateTime(2026, 10, 9), fileName: '20261009注文_テスト通商.xlsx'),
      PcStep(id: 2, kind: PcStepKind.reply, at: DateTime(2026, 10, 9), fileName: '20261009注文回答修正2_テスト通商.xlsx'),
    ]);
    List<String> notes(String file, PcStepKind k) => pcStepNameNotes(l, parseDocName(file), k, c).map((n) => '${n.$1.name} ${n.$2}').toList();
    expect(notes('20261009注文回答修正3_テスト通商.xlsx', PcStepKind.reply), ['blue 注文（2026/10/09）と同じ日付・同じ相手です（同じ案件）']);
    expect(notes('20261009注文回答修正1_テスト通商.xlsx', PcStepKind.reply), [
      'yellow すでに記録した「20261009注文回答修正2_テスト通商.xlsx」と同じか古い版です',
      'blue 注文（2026/10/09）と同じ日付・同じ相手です（同じ案件）',
    ]);
    expect(notes('20261016注文回答_テスト玩具.xlsx', PcStepKind.answer), [
      'yellow ファイル名の相手「テスト玩具」が、この仕入先「テスト通商株式会社」と違います',
      'yellow 注文（2026/10/09）と日付が違います。別の注文のファイルかもしれません',
    ]);
    expect(notes('20261019納品明細_テスト通商.xlsx', PcStepKind.answer).first, startsWith('yellow ファイル名は「納品明細」です'));
  });

  test('a bill and its transfer by their names: one deal, the amounts as entered, each in its place', () {
    List<String> notes(String? bill, String? pay, double? billed, double? paid) => pcBillNameNotes(l,
            bill: bill == null ? null : parseDocName(bill),
            transfer: pay == null ? null : parseDocName(pay),
            billed: billed,
            paid: paid,
            supplier: 'テスト通商')
        .map((n) => '${n.$1.name} ${n.$2}')
        .toList();
    expect(notes('20261105_889,174_テスト通商株式会社_仕入_請求書.pdf', '20261106_889,174_テスト通商株式会社_仕入_振込受付書.pdf', 889174, 889174),
        ['blue 請求書と振込受付書は同じ取引です（金額・相手が一致）']);
    expect(notes('20261106_889,174_テスト通商株式会社_仕入_振込受付書.pdf', null, 889000, null), [
      'red 請求書の欄に振込受付書が選ばれています',
      'red ファイル名の金額 889,174 と請求額 889,000 が違います',
    ]);
  });

  test('the export permit by its name against the INV total', () {
    final s = PcShipment(
      id: 1,
      shipNo: 'SH-1',
      status: 'shipped',
      shippedOn: DateTime(2026, 7, 29),
      lines: const [PcPackLine(lineId: 1, pallet: 1, qty: 100, unitPrice: 71791)],
      docs: [
        PcDoc(id: 1, kind: 'other:export_permit', version: 1, fileName: '20260730₋7,179,660₋輸出許可通知書.pdf', path: '', at: DateTime(2026, 7, 30)),
      ],
    );
    expect(shipmentPermitChecks(l, s).map((c) => '${c.$1} ${c.$2}'),
        ['true 輸出許可通知書の金額 7,179,660 が INV の合計 7,179,100 と違います']);
  });

  test('a delivery note\'s rows by the order each names (注文日, as Excel\'s day number too)', () {
    expect(cellDate('46311'), DateTime(2026, 10, 16));
    expect(cellDate('2026/10/23'), DateTime(2026, 10, 23));
    expect(cellDate('20261002'), DateTime(2026, 10, 2));
    expect(cellDate('BL 10E'), isNull);
    expect(orderDayOf({'行備考': 'BL 10E', '注文日チュウモンビ': '46311'}), DateTime(2026, 10, 16));
    final days = pcOrderDays([
      {'注文日': '2026/10/16', '注番': '10E'},
      {'注文日': '2026/10/16', '注番': '10E'},
      {'注文日チュウモンビ': '46323', '注番': '11B'},
      {'行備考': '納品済み'},
    ]);
    expect(days, [(DateTime(2026, 10, 16), '10E', 2), (DateTime(2026, 10, 28), '11B', 1), (null, null, 1)]);
    // 「BL        10E」: the 識別コード and the supplier's number for the order.
    final x = const PcLine(note: 'BL        10E').withNoteCodes();
    expect((x.classCode, x.extra['注番'], x.orderCode), ('BL', '10E', '10E'));
    expect(const PcLine(note: '納品済み').withNoteCodes().classCode, isNull);
    // The order's number from its answer's 件名.
    expect(pcCaseOrderCode(const PcCase(id: 1, caseNo: 'PC-1', status: PcStatus.answered, lines: [
      PcLine(extra: {'件名': '【10E】１０月１６日注文書'}),
    ])), '10E');
  });

  testWidgets('shown under the file chosen: what the name says, and the order days of a delivery note', (tester) async {
    final n = parseDocName('20261009注文回答修正3_テスト通商.xlsx');
    await pumpPc(
        tester,
        Scaffold(
          body: Column(children: [
            PcNameNotes(n, const [(PcNameLevel.yellow, '確かめてください')]),
            PcOrderDaysCard(extras: const [
              {'注文日': '46311'},
              {'注文日': '46323'},
              {'注文日': '46311', '注番': '10E'},
            ], orderDay: DateTime(2026, 10, 16), orderCode: '10E'),
          ]),
        ),
        FakeProcurementRepository());
    expect(find.text('ファイル名から: 2026/10/09・テスト通商・注文回答の修正・版 3'), findsOneWidget);
    expect(find.text('確かめてください'), findsOneWidget);
    expect(find.text('2026/10/16: 1 行（この注文）'), findsOneWidget);
    expect(find.text('2026/10/16 （注番 10E）: 1 行（この注文）'), findsOneWidget);
    expect(find.text('2026/10/28: 1 行（別の注文の分）'), findsOneWidget);
  });

  test('a file of an order is downloaded under its number in the order', () {
    expect(pcNumbered('OD-000037-012', '納品明細.xlsx'), 'OD-000037-012_納品明細.xlsx');
    expect(pcNumbered('OD-000037-012', 'OD-000037-012_納品明細.xlsx'), 'OD-000037-012_納品明細.xlsx');
    expect(pcNumbered(null, '納品明細.xlsx'), '納品明細.xlsx');
    expect(pcNumbered('OD-000037-003', '02_仕入/請求書.pdf'), '02_仕入/OD-000037-003_請求書.pdf');
  });
}
