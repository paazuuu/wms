import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/core/ui/file_drop.dart';
import 'package:wms_mobile/features/procurement/data/doc_name.dart';
import 'package:wms_mobile/features/procurement/domain/bill_match.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/procurement/presentation/bill_match_table.dart';
import 'package:wms_mobile/features/procurement/presentation/invoice_screen.dart';
import 'package:wms_mobile/features/procurement/presentation/next_work.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

PcCase _case({List<int?> came = const [144, 72, 36], List<double?> prices = const [340, 340, 945], List<PcInvoice> invoices = const []}) => PcCase(
      id: 67,
      caseNo: 'PC-000067',
      supplierName: 'テスト玩具',
      status: came.any((x) => x != null) ? PcStatus.delivered : PcStatus.confirmed,
      invoices: invoices,
      lines: [
        PcLine(id: 1, lineNo: 1, productCode: 'TST-CAR-001', name: 'テストミニカー 001', confirmed: 144, delivered: came[0], unitPrice: prices[0]),
        PcLine(id: 2, lineNo: 2, productCode: 'TST-CAR-002', name: 'テストミニカー 002', confirmed: 72, delivered: came[1], unitPrice: prices[1]),
        PcLine(id: 3, lineNo: 3, productCode: 'TST-CAR-003', name: 'テストミニカー 003', confirmed: 60, delivered: came[2], unitPrice: prices[2]),
      ],
    );

const _all = [
  PcBilled(lineId: 1, qty: 144, price: 340, orderPrice: 340),
  PcBilled(lineId: 2, qty: 72, price: 340, orderPrice: 340),
  PcBilled(lineId: 3, qty: 60, price: 945, orderPrice: 945),
];

List<String> _flags(List<PcBillRow> rows) => [for (final r in rows) r.flags.map((f) => f.name).join('+')];

void main() {
  test('a bill set against the order and what came: not come, too many, another price, not ordered, fewer', () {
    // 60 ordered, 36 came, 60 billed.
    final r = pcBillRows(_case(), _all);
    expect(_flags(r), ['match', 'match', 'notCome']);
    expect((r[2].by, r[2].isRed), (24, true));
    // Nothing came yet: only to be compared later.
    expect(_flags(pcBillRows(_case(came: [null, null, null]), _all)), ['early', 'early', 'early']);
    expect(
        _flags(pcBillRows(_case(), const [
          PcBilled(lineId: 1, qty: 150, price: 340.5, orderPrice: 340),
          PcBilled(lineId: 2, qty: 70, price: 340),
          PcBilled(qty: 5, price: 100, code: 'X-1'),
          PcBilled(qty: 5, price: 0, code: 'X-2'),
        ])),
        ['over+price', 'less', 'less', 'stray', 'free']);
  });

  test('another bill of the case counts with this one; the kept bill is compared again when goods come', () {
    const first = PcInvoice(id: 5, reading: PcBillReading(lines: [PcBilled(lineId: 1, qty: 144, price: 340)]));
    final twice = pcBillRows(_case(invoices: [first]), _all, invoiceId: 6);
    expect((twice[0].flags.first, twice[0].by, twice[0].others), (PcBillFlag.over, 144, 144));
    // The same bill opened again is not counted twice.
    expect(_flags(pcBillRows(_case(invoices: [first]), _all, invoiceId: 5)).first, 'match');

    const all = PcInvoice(id: 5, reading: PcBillReading(lines: _all));
    expect(pcCaseBillIssues(_case(came: [null, null, null], invoices: [all])), 0);
    expect(pcCaseBillIssues(_case(invoices: [all])), 1);
    expect(pcCaseBillIssues(_case(came: [144, 72, 60], invoices: [all])), 0);
  });

  test('what a bill said, kept and given back; a unit price as it is', () {
    const r = PcBillReading(lines: [PcBilled(lineId: 1, qty: 3, price: 340.12345, orderPrice: 340), PcBilled(qty: 1, code: 'X-1')], freight: 800);
    expect(PcInvoice.fromJson({'id': 1, 'reading': r.toJson()}).reading, r);
    expect(PcInvoice.fromJson(const {'id': 1}).reading, isNull);
  });

  test("a number in a file's name (TEST-002) is no amount and no one's name", () {
    final n = parseDocName('TEST-002_20261210請求書（未納も請求）_テスト玩具.xlsx');
    expect((n.amount, n.partner, n.date, n.kinds.single), (null, 'テスト玩具', DateTime(2026, 12, 10), PcNameKind.bill));
    final m = parseDocName('OD-000060-012_20261210_143,154_テスト玩具_請求書.pdf');
    expect((m.amount, m.partner), (143154.0, 'テスト玩具'));
  });

  Future<FakeProcurementRepository> read(WidgetTester tester, PcCase c, PcRead got, {Size size = const Size(1400, 1700)}) async {
    final repo = FakeProcurementRepository(cases: [c])..readResult = got;
    await pumpPc(
        tester,
        Builder(
            builder: (context) => TextButton(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute<bool>(builder: (_) => InvoiceScreen(pcCase: c))),
                child: const Text('open'))),
        repo,
        size: size);
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('請求書のファイルを選ぶと、ここで正式発注・納品と比べます。'), findsOneWidget);
    FileDropTarget.drop(tester.getCenter(find.byKey(const ValueKey('invoice-drop'))),
        [(name: 'TEST-002_20261210請求書_テスト玩具.xlsx', bytes: Uint8List.fromList([1]))]);
    await tester.pumpAndSettle();
    return repo;
  }

  testWidgets('請求書の照合: read, compared, a wrong reading put right by hand, kept with the bill', (tester) async {
    final repo = await read(
        tester,
        _case(),
        const PcRead(invoiceNo: 'TEST-R-201', amount: 143154, lines: [
          PcLine(productCode: 'TST-CAR-001', name: 'テストミニカー 001', confirmed: 100, unitPrice: 340),
          PcLine(productCode: 'TST-CAR-001', name: 'テストミニカー 001', confirmed: 44, unitPrice: 340),
          PcLine(productCode: 'TST-CAR-OO2', name: 'テストミニカー 002', confirmed: 72, unitPrice: 340),
          PcLine(productCode: 'TST-CAR-003', name: 'テストミニカー 003', confirmed: 60, unitPrice: 945),
        ]));
    String text(String k) => tester.widget<TextField>(find.byKey(ValueKey(k))).controller!.text;
    await openPanel(tester, 'bill');
    // The amount is the bill's, not the file name's; two rows of one product add up.
    expect((text('invoice-amount'), text('billed-1'), text('billed-2'), text('billed-3')), ('143154', '144', '', '60'));
    expect(find.text('請求書の照合 · 合計 130,140'), findsOneWidget);
    await openPanel(tester, 'result');
    expect(find.text('請求額＝明細の合計＋消費税10%'), findsOneWidget);
    await openPanel(tester, 'bill');
    Finder inRow(String k, String t) => find.descendant(of: find.byKey(ValueKey('bm-$k')), matching: find.textContaining(t));
    expect(inRow('1', '一致'), findsOneWidget);
    expect(inRow('3', '届いていない 24 個も請求'), findsOneWidget);
    expect(inRow('stray-TST-CAR-OO2', '注文にない商品'), findsOneWidget);
    expect(find.textContaining('確かめるところが 2 件あります'), findsOneWidget);

    // The 品番 misread: counted as the product it is.
    await tester.tap(find.descendant(of: find.byKey(const ValueKey('bm-fix-TST-CAR-OO2')), matching: find.byIcon(Icons.more_vert)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('「TST-CAR-002」として数える'));
    await tester.pumpAndSettle();
    expect((text('billed-2'), text('price-2')), ('72', '340'));
    expect(inRow('2', '一致'), findsOneWidget);
    expect(find.textContaining('確かめるところが 1 件あります'), findsOneWidget);
    // The count put right: all agrees, and the amount no longer does.
    await tester.enterText(find.byKey(const ValueKey('billed-3')), '36');
    await tester.pumpAndSettle();
    expect(inRow('3', '一致'), findsOneWidget);
    expect(find.textContaining('請求金額と明細の合計が合いません'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('invoice-amount')), '107460');
    await tester.pumpAndSettle();
    expect(find.text('請求書は正式発注・納品と合っています。'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('invoice-save')));
    await tester.pumpAndSettle();
    final kept = PcBillReading.fromJson(repo.invoices.single['reading'])!;
    expect([for (final x in kept.lines) (x.lineId, x.qty, x.price)], [(1, 144, 340.0), (2, 72, 340.0), (3, 36, 945.0)]);
  });

  testWidgets('a bill before the goods is only to be compared later; on a phone nothing overflows', (tester) async {
    await read(
        tester,
        _case(came: [null, null, null], prices: [null, null, null]),
        const PcRead(amount: 143154, lines: [
          PcLine(productCode: 'TST-CAR-001', confirmed: 144, unitPrice: 340),
          PcLine(productCode: 'TST-CAR-002', confirmed: 72, unitPrice: 340),
          PcLine(productCode: 'TST-CAR-003', confirmed: 60, unitPrice: 945),
        ]),
        size: const Size(390, 2600));
    expect(find.textContaining('まだ納品の記録がありません'), findsOneWidget);
    expect(find.textContaining('確かめるところが'), findsNothing);
    expect(find.textContaining('納品前の請求'), findsNWidgets(3));
  });

  testWidgets('a notice of the step before goes when a step is opened; a bill off from the delivery is said on the case', (tester) async {
    final c = _case(invoices: const [PcInvoice(id: 5, reading: PcBillReading(lines: _all))]);
    await pumpPc(
        tester,
        Scaffold(
          body: Builder(
              builder: (context) => Column(children: [
                    PcBillIssueLine(c),
                    TextButton(
                        onPressed: () => ScaffoldMessenger.of(context)
                            .showSnackBar(SnackBar(content: const Text('保存しました'), action: SnackBarAction(label: '編集', onPressed: () {}))),
                        child: const Text('say')),
                    TextButton(onPressed: () => pcOpenStep(context, c, PcStepKind.invoice), child: const Text('open')),
                  ])),
        ),
        FakeProcurementRepository(cases: [c]));
    expect(find.textContaining('請求書と納品が合わないところが 1 件あります'), findsOneWidget);
    await tester.tap(find.text('say'));
    await tester.pumpAndSettle();
    expect(find.text('保存しました'), findsOneWidget);
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('保存しました'), findsNothing);
    // The bill kept is shown as it was, against what came since.
    expect(find.textContaining('届いていない 24 個も請求'), findsOneWidget);
  });
}
