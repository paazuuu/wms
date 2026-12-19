import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/masters/data/masters_repository.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/procurement/domain/receipt.dart';
import 'package:wms_mobile/features/procurement/presentation/bill_screen.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

class _Picker extends FilePicker {
  final toPick = <PlatformFile>[];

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
      toPick.isEmpty ? null : FilePickerResult([toPick.removeAt(0)]);
}

String _iso(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

void main() {
  final picker = _Picker();
  setUpAll(() => FilePicker.platform = picker);

  group('checks', () {
    test('the amount against the lines: as it is, with 10% or 8% tax, or not', () {
      expect(pcTaxFit(2200, 2200), PcTaxFit.exact);
      expect(pcTaxFit(2420, 2200), PcTaxFit.tax10);
      expect(pcTaxFit(2376, 2200), PcTaxFit.tax8);
      expect(pcTaxFit(2500, 2200), PcTaxFit.off);
      expect(pcTaxFit(null, 2200), isNull);
      expect(pcTaxFit(2200, null), isNull);
    });

    test('a line against its order: before the goods, more than ordered, another price', () {
      // Planned: billed before + this bill.
      var c = pcBillAllocCheck(const PcAlloc(lineId: 1, caseId: 1, qty: 6, confirmed: 10, delivered: 4, billed: 0, linePrice: 100), 120);
      expect((c.billed, c.beforeGoods, c.overOrdered, c.priceDiffers), (6, true, false, true));
      c = pcBillAllocCheck(const PcAlloc(lineId: 1, caseId: 1, qty: 6, confirmed: 10, delivered: 10, billed: 6, linePrice: 100), 100);
      expect((c.billed, c.beforeGoods, c.overOrdered, c.priceDiffers), (12, true, true, false));
      // Kept: the line's billed already counts it.
      c = pcBillAllocCheck(const PcAlloc(id: 5, lineId: 1, caseId: 1, qty: 6, confirmed: 10, delivered: 10, billed: 6, linePrice: 100), 100);
      expect((c.billed, c.beforeGoods, c.overOrdered, c.priceDiffers), (6, false, false, false));
    });
  });

  testWidgets('a bill for two orders: read, each line put on its order and set against it, kept', (tester) async {
    final repo = FakeProcurementRepository(
      readResult: PcRead.fromJson(const {
        'lines': [
          {'product_code': 'ABC-1', 'confirmed_qty': 10, 'unit_price': 120},
          {'product_code': 'ABC-2', 'confirmed_qty': 5, 'unit_price': 200},
        ],
        'header': {'invoice_no': 'INV-9', 'amount': 2420, 'doc_date': '2026-11-20'},
      }),
    )..receiptPlans = {
        0: PcReceiptPlan(key: 0, allocs: [
          PcAlloc(
              lineId: 11, caseId: 1, orderNo: 'OD-000001', orderedOn: DateTime(2026, 10, 1), qty: 10, basis: PcAllocBasis.fifo,
              sure: false, confirmed: 10, delivered: 4, billed: 0, linePrice: 100),
        ]),
        1: PcReceiptPlan(key: 1, allocs: [
          PcAlloc(
              lineId: 12, caseId: 2, orderNo: 'OD-000002', orderedOn: DateTime(2026, 10, 10), qty: 5, basis: PcAllocBasis.onlyOne,
              confirmed: 3, delivered: 5, billed: 0, linePrice: 200),
        ]),
      };
    await pumpPc(tester, const BillNewScreen(), repo,
        size: const Size(1400, 1400), overrides: [suppliersProvider.overrideWith((ref) async => const [Named(3, 'テスト通商')])]);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('bl-supplier')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('テスト通商').last);
    await tester.pumpAndSettle();

    picker.toPick.add(PlatformFile(name: 'seikyu.pdf', size: 3, bytes: Uint8List.fromList([1, 2, 3])));
    await tester.tap(find.byKey(const ValueKey('bl-file')));
    await tester.pumpAndSettle();
    expect(repo.plannedKinds.last, 'invoice');
    expect(repo.plannedReceipts.last.$1, 3);
    // The bill's number, amount and day filled in.
    expect(find.widgetWithText(TextField, 'INV-9'), findsOneWidget);
    expect(find.widgetWithText(TextField, '2420'), findsOneWidget);
    expect(find.text('請求日 2026/11/20'), findsOneWidget);
    // 10×120 + 5×200 = 2,200; with 10% tax 2,420.
    expect(find.text('請求額＝明細の合計＋消費税10%'), findsOneWidget);
    // Billed before the goods came (amber), another price (red), more than ordered (red).
    expect(find.text('まだ届いていない分の請求（届いた 4・請求 10）'), findsOneWidget);
    expect(find.text('注文の単価 100 と違います'), findsOneWidget);
    expect(find.text('正式発注より多い請求（正式 3・請求 5）'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('bl-save')));
    await tester.pumpAndSettle();
    final saved = repo.savedBills.single;
    expect((saved['supplier_id'], saved['doc_no'], saved['doc_date'], saved['amount'], saved['file_name']),
        (3, 'INV-9', '2026-11-20', 2420.0, 'seikyu.pdf'));
    final lines = saved['lines'] as List;
    expect(((lines[0] as Map)['unit_price'], (lines[0] as Map)['qty']), (120.0, 10));
    expect((lines[0] as Map)['allocs'], [
      {'line_id': 11, 'qty': 10, 'basis': 'fifo', 'sure': false},
    ]);
    expect(find.text('at /bills/9'), findsOneWidget);
  });

  testWidgets('a bill kept: its shares, its one payment, a guess kept or moved to another order', (tester) async {
    final repo = FakeProcurementRepository()
      ..receiptDetail = PcReceipt(
        id: 9,
        receiptNo: 'RC-000009',
        kind: 'invoice',
        supplierId: 3,
        supplierName: 'テスト通商',
        docDate: DateTime(2026, 11, 20),
        docNo: 'INV-9',
        amount: 2420,
        shares: const [
          PcBillShare(caseId: 1, orderId: 1, orderNo: 'OD-000001', amount: 2200),
          PcBillShare(caseId: 2, orderId: 2, orderNo: 'OD-000002', amount: 220),
        ],
        lines: [
          PcReceiptLine(id: 21, productCode: 'ABC-1', qty: 22, unitPrice: 100, allocs: [
            PcAlloc(
                id: 31, lineId: 11, caseId: 1, orderNo: 'OD-000001', orderedOn: DateTime(2026, 10, 1), qty: 22,
                basis: PcAllocBasis.fifo, sure: false, confirmed: 22, delivered: 22, billed: 22, linePrice: 100),
          ]),
        ],
      )
      ..receiptPlans = {
        0: PcReceiptPlan(key: 0, allocs: [
          const PcAlloc(lineId: 11, caseId: 1, orderNo: 'OD-000001', qty: 5, owed: 5),
          PcAlloc(lineId: 15, caseId: 5, orderNo: 'OD-000005', orderedOn: DateTime(2026, 10, 20), qty: 8, owed: 8, confirmed: 8, delivered: 8, billed: 0),
        ]),
      };
    await pumpPc(tester, const BillScreen(id: 9), repo, size: const Size(1400, 1400));
    await tester.pumpAndSettle();
    expect(find.text('請求額＝明細の合計＋消費税10%'), findsOneWidget);
    expect(find.byKey(const ValueKey('bl-unpaid')), findsOneWidget);
    expect(find.byKey(const ValueKey('bl-share-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('bl-share-2')), findsOneWidget);
    expect(find.text('正式 22・届いた 22・請求済み 22'), findsOneWidget);
    expect(find.byKey(const ValueKey('bl-check-31-before')), findsNothing);

    // The one payment: the bill's amount offered.
    await tester.tap(find.byKey(const ValueKey('bl-pay')));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextField, '2420'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('bl-pay-ok')));
    await tester.pumpAndSettle();
    expect(repo.billUpdates.last, {'id': 9, 'paid_on': _iso(DateTime.now()), 'paid_amount': 2420.0});

    await tester.tap(find.byKey(const ValueKey('bl-sure-31')));
    await tester.pumpAndSettle();
    expect(repo.billMoves.last, {'alloc_id': 31});

    // Moved: only other orders of the product still to be billed.
    await tester.tap(find.byKey(const ValueKey('bl-move-31')));
    await tester.pumpAndSettle();
    expect(repo.plannedKinds.last, 'invoice');
    expect(find.byKey(const ValueKey('bl-pick-11')), findsNothing);
    expect(find.byKey(const ValueKey('bl-pick-15')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('bl-pick-15')));
    await tester.enterText(find.byKey(const ValueKey('bl-pick-qty')), '2');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('bl-pick-ok')));
    await tester.pumpAndSettle();
    expect(repo.billMoves.last, {'alloc_id': 31, 'to_line_id': 15, 'qty': 2});
  });

  testWidgets('the bills: unpaid in red, paid in blue; what came and is not billed', (tester) async {
    final repo = FakeProcurementRepository()
      ..billRows = [
        PcReceipt(id: 9, receiptNo: 'RC-000009', kind: 'invoice', supplierName: 'テスト通商', amount: 2420, docDate: DateTime(2026, 11, 20)),
        PcReceipt(
            id: 8, receiptNo: 'RC-000008', kind: 'invoice', supplierName: 'テスト通商', amount: 1100, paidOn: DateTime(2026, 11, 1),
            paidAmount: 1100),
      ];
    await pumpPc(tester, const BillsScreen(), repo, size: const Size(1400, 1000));
    await tester.pumpAndSettle();
    expect(find.text('未払い'), findsOneWidget);
    expect(find.text('支払済み 2026/11/01'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('bl-row-9')));
    await tester.pumpAndSettle();
    expect(find.text('at /bills/9'), findsOneWidget);

    final repo2 = FakeProcurementRepository()
      ..unbilledLines = [
        PcUnbilled(lineId: 11, caseId: 1, orderNo: 'OD-000001', orderedOn: DateTime(2026, 10, 1), productCode: 'ABC-1', delivered: 10, billed: 8),
      ];
    await pumpPc(tester, const Scaffold(body: PcUnbilledPanel(supplierId: 3)), repo2, size: const Size(1200, 800));
    await tester.pumpAndSettle();
    expect(find.text('届いていてまだ請求されていない商品（1 件）'), findsOneWidget);
    await tester.tap(find.text('届いていてまだ請求されていない商品（1 件）'));
    await tester.pumpAndSettle();
    expect(find.text('OD-000001（2026/10/01 注文）  ABC-1  届いた 10・請求済み 8'), findsOneWidget);
  });
}
