import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/home/presentation/dashboard_screen.dart';
import 'package:wms_mobile/features/masters/data/masters_repository.dart';
import 'package:wms_mobile/features/procurement/data/file_rows.dart';
import 'package:wms_mobile/features/procurement/data/need_request.dart';
import 'package:wms_mobile/features/procurement/domain/needs.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/procurement/domain/receipt.dart';
import 'package:wms_mobile/features/procurement/presentation/needs_screen.dart';
import 'package:wms_mobile/features/procurement/presentation/receipt_screen.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/folds.dart';
import '../../support/pump.dart';

class _Picker extends FilePicker {
  String name = '20261215納品明細_テスト通商.xlsx';

  @override
  Future<FilePickerResult?> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    bool allowCompression = true,
    int compressionQuality = 30,
    bool allowMultiple = false,
    bool withData = false,
    bool withReadStream = false,
    bool lockParentWindow = false,
    bool readSequential = false,
  }) async =>
      FilePickerResult([PlatformFile(name: name, size: 3, bytes: Uint8List.fromList([1, 2, 3]))]);
}

final _suppliers = suppliersProvider.overrideWith((ref) async => const [Named(3, 'テスト通商')]);

List<PcNeed> _needs() => [
      for (final j in const [
        {'need': 'slip:43', 'kind': 'slip', 'state': 'open', 'case_id': 43, 'order_id': 9, 'order_no': 'OD-000009', 'ordered_on': '2026-11-01',
          'supplier_id': 3, 'supplier_name': 'テスト通商', 'lines': 2, 'qty': 1300, 'total': 2500, 'since': '2026-12-15'},
        {'need': 'bill:43', 'kind': 'bill', 'state': 'late', 'case_id': 43, 'order_id': 9, 'order_no': 'OD-000009', 'ordered_on': '2026-11-01',
          'supplier_id': 3, 'supplier_name': 'テスト通商', 'lines': 1, 'qty': 200, 'total': 200, 'since': '2026-11-10', 'until': '2026-12-20', 'asked': 2,
          'act_at': '2026-12-13T01:00:00Z'},
        {'need': 'pay_proof:8', 'kind': 'pay_proof', 'state': 'open', 'receipt_id': 8, 'supplier_id': 3, 'supplier_name': 'テスト通商', 'paper_no': 'INV-8',
          'amount': 12000, 'since': '2026-12-05'},
        {'need': 'permit:2', 'kind': 'permit', 'state': 'asked', 'shipment_id': 2, 'paper_no': 'SH-000002', 'since': '2026-12-01', 'until': '2026-12-30'},
        {'need': 'slip:7', 'kind': 'slip', 'state': 'accepted', 'case_id': 7, 'case_no': 'PC-000007', 'supplier_id': 3, 'supplier_name': 'テスト通商',
          'qty': 5, 'total': 5, 'note': '過去の案件', 'by': 'テスト', 'act_at': '2026-12-10T01:00:00Z'},
      ])
        PcNeed.fromJson(j),
    ];

const _lines = [
  PcNeedLine(need: 'slip:43', productCode: 'AB-1', janCode: '4900000000017', came: 1000, has: 200, qty: 800),
  PcNeedLine(need: 'slip:43', productCode: 'AB-2', came: 1500, has: 1000, qty: 500),
  PcNeedLine(need: 'bill:43', productCode: 'AB-3', came: 200, qty: 200),
];

void main() {
  late _Picker picker;
  setUp(() {
    FilePicker.platform = picker = _Picker();
    openAllFolds();
  });

  test('the request says which paper, for which order, and the products when few', () {
    final needs = _needs().take(2).toList();
    final text = buildNeedRequest('テスト通商', needs, _lines, DateTime(2026, 12, 30));
    expect(text, contains('テスト通商 御中'));
    expect(text, contains('2026/12/30 までに'));
    expect(text, contains('■ 納品明細（納品書）'));
    expect(text, contains('2026/11/1 のご注文（当社番号 OD-000009）　2品目・数量 1,300'));
    expect(text, contains('AB-1　800'));
    expect(text, isNot(contains('Excel')));
    final many = [for (var i = 0; i < 11; i++) PcNeedLine(need: 'slip:43', productCode: 'M-$i', came: 1, qty: 1)];
    final long = buildNeedRequest(null, needs.take(1).toList(), many, DateTime(2026, 12, 30));
    expect(long, contains('添付の Excel'));
    expect(long, isNot(contains('M-3')));
    final rows = readBook('a.xlsx', buildNeedXlsx('テスト通商', needs, _lines))!.sheets.single.rows;
    expect(rows.any((r) => r.contains('AB-2') && r.contains('500')), isTrue);
  });

  testWidgets('by supplier, the late first; asked for with the words; agreed without', (tester) async {
    final repo = FakeProcurementRepository()
      ..needRows = _needs()
      ..needLineRows = _lines;
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (c) async {
      if (c.method == 'Clipboard.setData') copied = (c.arguments as Map)['text'] as String;
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    await pumpPc(tester, const NeedsScreen(), repo, size: const Size(1400, 1600), overrides: [_suppliers]);
    await tester.pumpAndSettle();
    expect(find.text('納品 2,500 のうち 1,300 は明細がない · 2026/12/15 から'), findsOneWidget);
    expect(find.text('期日 2026/12/20 を過ぎた'), findsOneWidget);
    expect(tester.getTopLeft(find.byKey(const ValueKey('nd-row-bill:43'))).dy,
        lessThan(tester.getTopLeft(find.byKey(const ValueKey('nd-row-slip:43'))).dy));
    expect(find.text('輸出の書類（通関・運送会社）  1 件'), findsOneWidget);
    expect(find.byKey(const ValueKey('nd-row-slip:7')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('nd-ask-3')));
    await tester.pumpAndSettle();
    // Our own transfer slip is not the supplier's to send.
    expect(find.byKey(const ValueKey('nd-ask-row-pay_proof:8')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('nd-ask-row-bill:43')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('nd-copy')));
    await tester.pumpAndSettle();
    expect(copied, contains('AB-1　800'));
    expect(copied, isNot(contains('請求書')));
    expect(repo.needActs.single.$1, ['slip:43']);
    expect(repo.needActs.single.$2, 'ask');
    expect(repo.needActs.single.$3, isNotNull);

    await tapMenu(tester, 'nd-gmore-3', 'nd-accept-all-3');
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('nd-accept-note')), '過去の案件');
    await tester.tap(find.byKey(const ValueKey('nd-accept-ok')));
    await tester.pumpAndSettle();
    expect(repo.needActs.last.$1, ['bill:43', 'pay_proof:8', 'slip:43']);
    expect((repo.needActs.last.$2, repo.needActs.last.$4), ('accept', '過去の案件'));

    await tester.tap(find.byKey(const ValueKey('nd-done')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('nd-row-slip:7')), findsOneWidget);
    expect(find.text('2026/12/10 テスト 過去の案件'), findsOneWidget);
  });

  testWidgets('a paper put in goes where it belongs', (tester) async {
    final repo = FakeProcurementRepository(readResult: PcRead.fromJson(const {
      'lines': [{'product_code': 'AB-1', 'delivered_qty': 800}],
    }))
      ..needRows = _needs();
    await pumpPc(tester, const NeedsScreen(), repo, size: const Size(1400, 1600), overrides: [_suppliers]);
    await tester.pumpAndSettle();
    picker.name = '振込控え.pdf';
    await tester.tap(find.byKey(const ValueKey('nd-put-pay_proof:8')));
    await tester.pumpAndSettle();
    expect(repo.billUpdates.single, {'id': 8, 'payment_file_name': '振込控え.pdf'});
    await tester.tap(find.byKey(const ValueKey('nd-put-permit:2')));
    await tester.pumpAndSettle();
    expect(repo.docs.single.$2, 'other:export_permit');
    picker.name = '20261215納品明細_テスト通商.xlsx';
    await tester.tap(find.byKey(const ValueKey('nd-put-slip:43')));
    await tester.pumpAndSettle();
    expect(find.byType(ReceiptNewScreen), findsOneWidget);
    expect(repo.plannedReceipts.last.$1, 3);
  });

  testWidgets('a note for goods already counted proves them; a person can say otherwise', (tester) async {
    final repo = FakeProcurementRepository(readResult: PcRead.fromJson(const {
      'lines': [{'product_code': 'AB-1', 'delivered_qty': 810}],
    }))
      ..needRows = _needs();
    repo.planBy = (line, kind) => PcReceiptPlan.fromJson({
          'key': line['key'], 'state': 'ok', 'over': 0, 'flags': const [],
          'allocs': repo.plannedCounts.last.$2 == 'new'
              ? [{'line_id': 11, 'case_id': 43, 'order_no': 'OD-000009', 'qty': 810, 'basis': 'only_one', 'sure': true}]
              : [
                  {'line_id': 11, 'case_id': 43, 'order_no': 'OD-000009', 'qty': 800, 'basis': 'only_one', 'sure': true, 'detail': 'proof', 'proof': true},
                  {'line_id': 12, 'case_id': 44, 'order_no': 'OD-000010', 'qty': 10, 'basis': 'only_one', 'sure': true},
                ],
        });
    await pumpPc(tester, const ReceiptNewScreen(start: null), repo, size: const Size(1400, 1400), overrides: [_suppliers]);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('rv-supplier')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('テスト通商').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('rv-file')));
    await tester.pumpAndSettle();
    expect(repo.plannedCounts.last, (DateTime(2026, 12, 15), 'auto'));
    expect(find.text('入力済みの分 800 ／ 新しい納品 10'), findsOneWidget);
    expect(find.textContaining('入力済みの分の明細。数は増えない'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('rv-count')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('すべて新しい納品として数える').last);
    await tester.pumpAndSettle();
    expect(find.text('入力済みの分 0 ／ 新しい納品 810'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('rv-count')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('自動（伝票の日付で判断）').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('rv-save')));
    await tester.pumpAndSettle();
    final sent = repo.savedReceipts.single;
    expect(sent['doc_date'], '2026-12-15');
    expect(((sent['lines'] as List).single['allocs'] as List).first, containsPair('proof', true));
  });

  testWidgets('on a kept note, a part is set right: counted before, or new', (tester) async {
    final repo = FakeProcurementRepository()
      ..receiptDetail = PcReceipt.fromJson(const {
          'id': 7, 'receipt_no': 'RC-000007', 'supplier_id': 3, 'supplier_name': 'テスト通商',
          'lines': [
            {'id': 71, 'product_code': 'AB-1', 'qty': 30, 'allocs': [
              {'id': 1, 'line_id': 11, 'case_id': 1, 'qty': 20, 'basis': 'only_one', 'sure': true, 'proof': true},
              {'id': 2, 'line_id': 12, 'case_id': 1, 'qty': 10, 'basis': 'only_one', 'sure': true},
            ]},
          ],
        });
    await pumpPc(tester, const ReceiptScreen(id: 7), repo, overrides: [_suppliers]);
    await tester.pumpAndSettle();
    await tapMenu(tester, 'rv-more-1', 'rv-proof-1');
    await tester.pumpAndSettle();
    await tapMenu(tester, 'rv-more-2', 'rv-proof-2');
    await tester.pumpAndSettle();
    expect(repo.receiptProofs, [(1, false), (2, true)]);
  });

  testWidgets('the dashboard says whom to ask, and nothing when none is missing', (tester) async {
    final repo = FakeProcurementRepository()..needRows = _needs();
    await pumpPc(tester, const Scaffold(body: DashboardScreen()), repo, size: const Size(1400, 2400), overrides: [_suppliers]);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('不足の書類　4 件'), findsOneWidget);
    expect(find.text('請求書 1・振込控え 1・納品明細 1'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('needs-all')));
    await tester.pumpAndSettle();
    expect(find.text('at /needs'), findsOneWidget);
    await pumpPc(tester, const Scaffold(body: DashboardScreen()), FakeProcurementRepository(), overrides: [_suppliers]);
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byKey(const ValueKey('needs-section')), findsNothing);
  });
}
