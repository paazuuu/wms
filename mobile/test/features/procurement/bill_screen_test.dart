import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/masters/data/masters_repository.dart';
import 'package:wms_mobile/features/procurement/domain/double_pay.dart';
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
    // 納品と請求の照合: 6 of the 10 billed not come yet (6 × 120 = 720), one
    // line more than ordered, one at another price.
    expect(find.text('未納の品の請求：1 品 6 個・¥720（税抜）'), findsOneWidget);
    expect(find.byKey(const ValueKey('bvd-over')), findsOneWidget);
    expect(find.byKey(const ValueKey('bvd-price')), findsOneWidget);
    expect(find.byKey(const ValueKey('bvd-clear')), findsNothing);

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
    // Checked for paying twice as it came in; nothing found, so straight on (0303).
    expect(repo.checksAsked, contains(9));
    expect(find.byKey(const ValueKey('bl-check-dialog')), findsNothing);
    expect(find.text('at /bills/9'), findsOneWidget);
  });

  testWidgets('a unit price is kept as written, every decimal; one read rounded is set back and said on the line', (tester) async {
    final repo = FakeProcurementRepository(
      readResult: PcRead.fromJson(const {
        'lines': [
          {
            'product_code': 'ABC-1', 'confirmed_qty': 200, 'unit_price': 58.8, 'amount': 11760, 'price_read': 59,
            'content': ['単価は 金額÷数量 の 58.8（読み取りは 59: 丸められていたので直しました）'],
          },
          {'product_code': 'ABC-2', 'confirmed_qty': 3, 'unit_price': 12.345},
        ],
        'header': {'invoice_no': 'INV-10', 'amount': 12972.74, 'doc_date': '2026-11-20'},
      }),
    )..receiptPlans = {
        0: PcReceiptPlan(key: 0, allocs: [
          PcAlloc(lineId: 11, caseId: 1, orderNo: 'OD-000001', orderedOn: DateTime(2026, 10, 1), qty: 200, basis: PcAllocBasis.onlyOne,
              confirmed: 200, delivered: 200, billed: 0, linePrice: 58.8),
        ]),
        1: PcReceiptPlan(key: 1, allocs: [
          PcAlloc(lineId: 12, caseId: 1, orderNo: 'OD-000001', orderedOn: DateTime(2026, 10, 1), qty: 3, basis: PcAllocBasis.onlyOne,
              confirmed: 3, delivered: 3, billed: 0, linePrice: 12.34),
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
    expect(find.widgetWithText(TextField, '58.8'), findsOneWidget);
    expect(find.widgetWithText(TextField, '12.345'), findsOneWidget);
    expect(find.byKey(const ValueKey('bl-content-0-0')), findsOneWidget);
    expect(find.textContaining('読み取りは 59'), findsOneWidget);
    // Against the bill's 12.345, the order's price shown as it is: 12.34.
    expect(find.text('注文の単価 12.34 と違います'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('bl-save')));
    await tester.pumpAndSettle();
    final lines = repo.savedBills.single['lines'] as List;
    expect([(lines[0] as Map)['unit_price'], (lines[1] as Map)['unit_price']], [58.8, 12.345]);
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
    // Everything billed came: nothing not delivered is billed.
    expect(find.byKey(const ValueKey('bvd-clear')), findsOneWidget);
    expect(find.textContaining('納品済みの分 ¥2,200'), findsOneWidget);
    expect(find.byKey(const ValueKey('bvd-undelivered')), findsNothing);

    // The one payment: the bill's amount offered.
    await tester.tap(find.byKey(const ValueKey('bl-pay')));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextField, '2420'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('bl-pay-ok')));
    await tester.pumpAndSettle();
    // Kept as a transfer with the bill it paid (0314).
    expect(repo.billUpdates, isEmpty);
    expect((repo.savedTransfers.last['amount'], repo.savedTransfers.last['paid_on']), (2420.0, _iso(DateTime.now())));
    expect(repo.savedTransfers.last['items'], [{'bill_id': 9, 'amount': 2420.0}]);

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

  testWidgets('a bill that is also the delivery note: counted in cases where the order was, carriage left out, a free item, the goods recorded too',
      (tester) async {
    final repo = FakeProcurementRepository(
      readResult: PcRead.fromJson(const {
        'lines': [
          {'jan_code': '4909999000014', 'name': 'テスト車 1', 'confirmed_qty': 216, 'unit_price': 324, 'pack_qty': 36},
          {'product_code': 'TN-FREE', 'confirmed_qty': 15, 'unit_price': 0},
        ],
        'header': {'amount': 91982, 'freight': 15000, 'doc_date': '2026-11-20'},
      }),
    )..planBy = (line, kind) {
        if (line['product_code'] == 'TN-FREE') {
          return PcReceiptPlan(key: line['key'] as int, over: 15, state: PcReceiptState.unknown);
        }
        // The order was made in cases: 6 owed.
        final q = line['qty'] as int;
        return PcReceiptPlan(key: line['key'] as int, over: q > 6 ? q - 6 : 0, allocs: [
          PcAlloc(
              lineId: 11, caseId: 1, orderNo: 'OD-000001', orderedOn: DateTime(2026, 11, 17), qty: q > 6 ? 6 : q,
              basis: PcAllocBasis.onlyOne, confirmed: 6, delivered: kind == 'invoice' ? 6 : 0, billed: 0, linePrice: 11664),
        ]);
      };
    await pumpPc(tester, const BillNewScreen(), repo,
        size: const Size(1500, 1600), overrides: [suppliersProvider.overrideWith((ref) async => const [Named(3, 'テスト玩具')])]);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('bl-supplier')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('テスト玩具').last);
    await tester.pumpAndSettle();
    picker.toPick.add(PlatformFile(name: '20261120_テスト玩具_請求書及び納品明細.xlsx', size: 3, bytes: Uint8List.fromList([1, 2, 3])));
    await tester.tap(find.byKey(const ValueKey('bl-file')));
    await tester.pumpAndSettle();

    // 216 pieces did not fit the order of 6 cases: counted in cases.
    expect(find.byKey(const ValueKey('bl-cases-auto-0')), findsOneWidget);
    expect(find.text('個数では注文と合わないため、ケースで数えました（6 ケース）'), findsOneWidget);
    expect(find.byKey(const ValueKey('bl-check-0-0-over')), findsNothing);
    // 6 × 11,664 = 69,984; with 10% tax 76,982 + carriage 15,000 = 91,982.
    expect(find.widgetWithText(TextField, '15000'), findsOneWidget);
    expect(find.text('請求額＝明細の合計＋消費税10%'), findsOneWidget);
    expect(find.text('無償の品（注文にない）'), findsOneWidget);
    final also = tester.widget<CheckboxListTile>(find.byKey(const ValueKey('bl-also-receipt')));
    expect(also.value, true);

    await tester.tap(find.byKey(const ValueKey('bl-save')));
    await tester.pumpAndSettle();
    final saved = repo.savedBills.single;
    expect((saved['amount'], saved['freight']), (91982.0, 15000.0));
    final line = (saved['lines'] as List).first as Map;
    expect((line['qty'], line['unit_price'], line['note']), (6, 11664.0, '入数 36・ケースで数えた（216 個）'));
    // The goods recorded from the same paper, put on the orders owed them.
    expect(repo.plannedKinds.last, 'delivery');
    final rec = repo.savedReceipts.single;
    expect((rec['kind'], ((rec['lines'] as List).first as Map)['qty']), ('delivery', 6));
    expect(find.text('at /bills/9'), findsOneWidget);
  });

  testWidgets('one transfer for two bills: each recorded with its own amount; the rest of a bill added to what was paid', (tester) async {
    PcReceipt bill(int id, double amount, {DateTime? paidOn, double? paid}) => PcReceipt(
        id: id, receiptNo: 'RC-00000$id', kind: 'invoice', supplierId: 3, supplierName: 'テスト通商', amount: amount, paidOn: paidOn,
        paidAmount: paid);
    final repo = FakeProcurementRepository(readResult: PcRead.fromJson(const {'header': {'amount': 8557453, 'doc_date': '2026-11-25'}}))
      ..receiptDetail = bill(9, 5140380)
      // The second bill was paid in part: only its rest (3,417,073) is due.
      ..billRows = [bill(9, 5140380), bill(8, 4417073, paidOn: DateTime(2026, 11, 1), paid: 1000000), bill(7, 1000)];
    await pumpPc(tester, const BillScreen(id: 9), repo, size: const Size(1400, 1400));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('bl-pay')));
    await tester.pumpAndSettle();
    picker.toPick.add(PlatformFile(name: 'furikomi.pdf', size: 3, bytes: Uint8List.fromList([1, 2, 3])));
    await tester.tap(find.byKey(const ValueKey('bl-pay-file')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('bl-pay-note')), findsOneWidget);
    expect(tester.widget<CheckboxListTile>(find.byKey(const ValueKey('bl-pay-with-8'))).value, true);
    expect(tester.widget<CheckboxListTile>(find.byKey(const ValueKey('bl-pay-with-7'))).value, false);
    expect(find.widgetWithText(TextField, '5140380'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('bl-pay-ok')));
    await tester.pumpAndSettle();
    final sent = repo.savedTransfers.single;
    expect((sent['amount'], sent['paid_on'], sent['file_name']), (8557453.0, '2026-11-25', 'furikomi.pdf'));
    expect(sent['items'], [{'bill_id': 9, 'amount': 5140380.0}, {'bill_id': 8, 'amount': 3417073.0}]);

    // A bill paid in part: the rest added to it.
    final repo2 = FakeProcurementRepository(readResult: PcRead.fromJson(const {'header': {'amount': 1161954}}))
      ..receiptDetail = bill(5, 2161954, paidOn: DateTime(2026, 11, 1), paid: 1000000);
    await pumpPc(tester, const BillScreen(id: 5), repo2, size: const Size(1400, 1400));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('bl-pay')));
    await tester.pumpAndSettle();
    picker.toPick.add(PlatformFile(name: 'zankin.pdf', size: 3, bytes: Uint8List.fromList([1, 2, 3])));
    await tester.tap(find.byKey(const ValueKey('bl-pay-file')));
    await tester.pumpAndSettle();
    expect(find.text('前回の支払い 1,000,000 に今回の 1,161,954 を足しました（残金）'), findsOneWidget);
    expect(find.widgetWithText(TextField, '2161954'), findsOneWidget);
    // Kept as what was sent this time, not the whole.
    await tester.tap(find.byKey(const ValueKey('bl-pay-ok')));
    await tester.pumpAndSettle();
    expect(repo2.savedTransfers.single['amount'], 1161954.0);
    expect(repo2.savedTransfers.single['items'], [{'bill_id': 5, 'amount': 1161954.0}]);
  });

  // 0298: 二重払い.
  group('a bill paid twice', () {
    PcDoublePay twice(String state, {double refunded = 0}) => PcDoublePay.fromJson({
          'state': state,
          'supplier_id': 44,
          'supplier_name': 'テスト商事',
          'amount': 2200,
          'to_pay': 1100,
          'refunded': refunded,
          'first': const {'id': 1, 'doc_date': '2026-11-02', 'amount': 2200, 'paid_on': '2026-11-02', 'paid_amount': 2200},
          'second': {'id': 2, 'doc_date': '2026-11-06', 'amount': 3300, 'carry_over': 2200, if (state != 'warn') 'paid_on': '2026-11-06', if (state != 'warn') 'paid_amount': 3300},
          'after': [
            if (state != 'warn') {'id': 3, 'doc_date': '2026-11-07', 'amount': -2200, 'role': 'over'},
            if (state == 'refunded') {'id': 4, 'doc_date': '2026-11-09', 'amount': 0, 'received': -2200, 'role': 'refund'},
          ],
        });

    testWidgets('the bills: paid twice said on top in red, with its 資料; its bills tagged', (tester) async {
      final repo = FakeProcurementRepository()
        ..billRows = [
          PcReceipt(id: 2, receiptNo: 'RC-000002', kind: 'invoice', supplierName: 'テスト商事', amount: 3300, docDate: DateTime(2026, 11, 6),
              paidOn: DateTime(2026, 11, 6), paidAmount: 3300),
          PcReceipt(id: 3, receiptNo: 'RC-000003', kind: 'invoice', supplierName: 'テスト商事', amount: -2200, docDate: DateTime(2026, 11, 7)),
          PcReceipt(id: 5, receiptNo: 'RC-000005', kind: 'invoice', supplierName: 'テスト通商', amount: 1100, docDate: DateTime(2026, 11, 8)),
        ]
        ..doublePayList = [twice('twice')];
      await pumpPc(tester, const BillsScreen(), repo, size: const Size(1400, 1000));
      await tester.pumpAndSettle();
      expect(find.text('テスト商事  二重払い 2,200（2026/11/02 の請求を 2 回払いました）'), findsOneWidget);
      expect(find.byKey(const ValueKey('bl-dbl-make-2')), findsOneWidget);
      expect(find.byKey(const ValueKey('bl-twice-2')), findsOneWidget);
      expect(find.byKey(const ValueKey('bl-twice-3')), findsOneWidget);
      expect(find.byKey(const ValueKey('bl-twice-5')), findsNothing);
      // The bill of what was paid too much is not unpaid; the other is.
      expect(find.text('未払い'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('bl-dbl-open-2-1')));
      await tester.pumpAndSettle();
      expect(find.text('at /bills/1'), findsOneWidget);
    });

    testWidgets('before paying: the 繰越 already paid said in amber; the payment offered without it', (tester) async {
      final repo = FakeProcurementRepository()
        ..receiptDetail = PcReceipt.fromJson(const {
          'id': 2, 'receipt_no': 'RC-000002', 'kind': 'invoice', 'supplier_id': 44, 'supplier_name': 'テスト商事', 'doc_date': '2026-11-06',
          'amount': 3300, 'carry_over': 2200, 'carry_paid': 2200,
        })
        ..doublePayList = [twice('warn')];
      await pumpPc(tester, const BillScreen(id: 2), repo, size: const Size(1400, 1400));
      await tester.pumpAndSettle();
      expect(find.text('テスト商事  繰越 2,200 は 2026/11/02 の請求書で支払済みです。今回払うのは 1,100 です'), findsOneWidget);
      // The 資料 can be made before paying (0303).
      expect(find.byKey(const ValueKey('bl-dbl-make-2')), findsOneWidget);
      expect(find.byKey(const ValueKey('bl-check-ok')), findsNothing);
      expect(find.byKey(const ValueKey('bl-unpaid')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('bl-pay')));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(TextField, '1100'), findsOneWidget);
      expect(find.text('繰越 2,200 は支払済みなので、1,100 にしました'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('bl-pay-ok')));
      await tester.pumpAndSettle();
      expect(repo.savedTransfers.last['items'], [{'bill_id': 2, 'amount': 1100.0}]);
      // Paid: checked again at once, and what is still found shown.
      expect(repo.checksAsked, contains(2));
      expect(find.byKey(const ValueKey('bl-check-dialog')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('bl-check-close')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('bl-check-dialog')), findsNothing);
    });

    testWidgets("the supplier's bill of what was paid too much: nothing to pay; given back, said in blue", (tester) async {
      final repo = FakeProcurementRepository()
        ..receiptDetail = PcReceipt.fromJson(const {
          'id': 3, 'receipt_no': 'RC-000003', 'kind': 'invoice', 'supplier_id': 44, 'supplier_name': 'テスト商事', 'doc_date': '2026-11-07',
          'amount': -2200, 'carry_over': -2200,
        })
        ..doublePayList = [twice('refunded', refunded: 2200)];
      await pumpPc(tester, const BillScreen(id: 3), repo, size: const Size(1400, 1400));
      await tester.pumpAndSettle();
      expect(find.text('払いすぎ 2,200（仕入先から返してもらう額）'), findsOneWidget);
      expect(find.byKey(const ValueKey('bl-pay')), findsNothing);
      expect(find.byKey(const ValueKey('bl-unpaid')), findsNothing);
      expect(find.text('テスト商事  二重払い 2,200 は 2026/11/09 に返金を受けました'), findsOneWidget);
      expect(find.byKey(const ValueKey('bl-dbl-make-2')), findsOneWidget);
      // This bill is not offered to open from itself.
      expect(find.byKey(const ValueKey('bl-dbl-open-2-3')), findsNothing);
      expect(find.byKey(const ValueKey('bl-dbl-open-2-4')), findsOneWidget);
    });

    // 0303: the other checks.
    PcDoublePay found(String kind, {String state = 'twice', int firstId = 7, int secondId = 9}) => PcDoublePay.fromJson({
          'kind': kind,
          'state': state,
          'supplier_id': 44,
          'supplier_name': 'テスト商事',
          'amount': kind == 'over_paid' ? 500 : 3300,
          'to_pay': kind == 'over_paid' ? 2800 : 0,
          'refunded': 0,
          'first': {'id': firstId, 'doc_no': 'INV-1', 'doc_date': '2026-11-02', 'amount': 3300, 'paid_on': '2026-11-03', 'paid_amount': 3300},
          'second': {'id': secondId, 'doc_no': 'INV-1', 'doc_date': '2026-11-02', 'amount': 3300, if (state != 'warn') 'paid_on': '2026-11-10', if (state != 'warn') 'paid_amount': 3300},
          'after': const [],
        });

    testWidgets('a bill come in twice: said at once in a dialog as it is kept, with its 資料; then on to the bill', (tester) async {
      final repo = FakeProcurementRepository(readResult: PcRead.fromJson(const {'header': {'amount': 3300, 'invoice_no': 'INV-1'}}))
        ..doublePayList = [found('same_bill', state: 'warn')];
      await pumpPc(tester, const BillNewScreen(), repo,
          size: const Size(1400, 1400), overrides: [suppliersProvider.overrideWith((ref) async => const [Named(44, 'テスト商事')])]);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('bl-supplier')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('テスト商事').last);
      await tester.pumpAndSettle();
      picker.toPick.add(PlatformFile(name: 'seikyu.pdf', size: 3, bytes: Uint8List.fromList([1, 2, 3])));
      await tester.tap(find.byKey(const ValueKey('bl-file')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('bl-save')));
      await tester.pumpAndSettle();
      expect(repo.checksAsked, contains(9));
      expect(find.byKey(const ValueKey('bl-check-dialog')), findsOneWidget);
      expect(find.text('二重払いの疑いがあります'), findsOneWidget);
      expect(find.text('テスト商事  同じ請求書（2026/11/02・3,300）が 2 件登録されています。払うのは 1 回だけにしてください'), findsOneWidget);
      expect(find.byKey(const ValueKey('bl-dbl-make-same_bill-9')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('bl-check-close')));
      await tester.pumpAndSettle();
      expect(find.text('at /bills/9'), findsOneWidget);
    });

    testWidgets('each check said in its words; one set aside as right, with why, and gone', (tester) async {
      final repo = FakeProcurementRepository()
        ..doublePayList = [
          found('same_bill'),
          found('over_paid', firstId: 11, secondId: 11),
          found('supplier_says', firstId: 12, secondId: 12),
        ];
      await pumpPc(tester, const BillsScreen(), repo, size: const Size(1400, 1400));
      await tester.pumpAndSettle();
      expect(find.text('テスト商事  同じ請求書（2026/11/02）を 2 回払った疑い 3,300'), findsOneWidget);
      expect(find.text('テスト商事  2026/11/02 の請求書を 500 多く払った疑い（払う額は 2,800）'), findsOneWidget);
      expect(find.text('テスト商事  2026/11/02 の仕入先の書類が 3,300 の払いすぎを示しています'), findsOneWidget);
      for (final tag in ['same_bill-9', 'over_paid-11', 'supplier_says-12']) {
        expect(find.byKey(ValueKey('bl-dbl-make-$tag')), findsOneWidget);
        expect(find.byKey(ValueKey('bl-dbl-ok-$tag')), findsOneWidget);
      }
      await tester.tap(find.byKey(const ValueKey('bl-dbl-ok-over_paid-11')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('bl-dbl-ok-note')), '値引き分を差し引いて払った');
      await tester.tap(find.byKey(const ValueKey('bl-dbl-ok-yes')));
      await tester.pumpAndSettle();
      expect(repo.setAside.single.kind, PcPayCheckKind.overPaid);
      expect(find.text('「問題なし」にしました'), findsOneWidget);
      expect(find.byKey(const ValueKey('bl-dbl-over_paid-11')), findsNothing);
      expect(find.byKey(const ValueKey('bl-dbl-same_bill-9')), findsOneWidget);
    });

    testWidgets('a bill with nothing found: 問題なし said on it', (tester) async {
      final repo = FakeProcurementRepository()
        ..receiptDetail = PcReceipt.fromJson(const {
          'id': 5, 'receipt_no': 'RC-000005', 'kind': 'invoice', 'supplier_id': 44, 'supplier_name': 'テスト商事', 'doc_date': '2026-11-06',
          'amount': 3300,
        })
        ..doublePayList = [found('same_bill')];
      await pumpPc(tester, const BillScreen(id: 5), repo, size: const Size(1400, 1400));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('bl-check-ok')), findsOneWidget);
      expect(find.text('二重払いの検査: 問題なし'), findsOneWidget);
    });

    testWidgets('a bill read: 前月御請求額, 御入金額 and where each thing is, kept; a paper with no lines kept too', (tester) async {
      final repo = FakeProcurementRepository(
        readResult: PcRead.fromJson(const {
          'lines': [],
          'header': {
            'amount': -2200, 'carry_over': -2200, 'prev_amount': 3300, 'received': 5500, 'doc_date': '2026-11-07',
            'marks': [
              {'field': 'amount', 'page': 1, 'box': [818, 232, 932, 296], 'value': -2200},
            ],
          },
        }),
      );
      await pumpPc(tester, const BillNewScreen(), repo,
          size: const Size(1400, 1400), overrides: [suppliersProvider.overrideWith((ref) async => const [Named(44, 'テスト商事')])]);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('bl-supplier')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('テスト商事').last);
      await tester.pumpAndSettle();
      picker.toPick.add(PlatformFile(name: '20261107_-2,200_テスト商事_返金_請求書.pdf', size: 3, bytes: Uint8List.fromList([1, 2, 3])));
      await tester.tap(find.byKey(const ValueKey('bl-file')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('bl-replan')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('bl-save')));
      await tester.pumpAndSettle();
      final saved = repo.savedBills.last;
      expect([saved['amount'], saved['carry_over'], saved['prev_amount'], saved['received']], [-2200.0, -2200.0, 3300.0, 5500.0]);
      expect(saved['marks'], [
        {'field': 'amount', 'page': 1, 'box': [818.0, 232.0, 932.0, 296.0], 'value': -2200.0},
      ]);
      expect(saved['lines'], isEmpty);
    });
  });
}
