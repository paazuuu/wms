import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/masters/data/masters_repository.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/procurement/domain/receipt.dart';
import 'package:wms_mobile/features/procurement/presentation/case_detail_screen.dart';
import 'package:wms_mobile/features/procurement/presentation/receipt_screen.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/folds.dart';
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

void main() {
  final picker = _Picker();
  setUpAll(() => FilePicker.platform = picker);
  setUp(openAllFolds);

  testWidgets('a delivery note for two orders: each line put on its order — sure, a guess, or on none', (tester) async {
    final repo = FakeProcurementRepository(
      readResult: PcRead.fromJson(const {
        'lines': [
          {'product_code': 'ABC-1', 'delivered_qty': 6},
          {'product_code': 'ABC-2', 'delivered_qty': 5, 'order_date': '2026-10-01'},
          {'product_code': 'ZZZ-9', 'delivered_qty': 2},
        ],
      }),
    )..receiptPlans = {
        0: PcReceiptPlan(key: 0, allocs: [
          PcAlloc(lineId: 11, caseId: 1, orderNo: 'OD-000001', orderedOn: DateTime(2026, 10, 10), qty: 6, basis: PcAllocBasis.exactQty, sure: false),
        ]),
        1: PcReceiptPlan(key: 1, allocs: [
          PcAlloc(lineId: 12, caseId: 2, orderNo: 'OD-000002', orderedOn: DateTime(2026, 10, 1), qty: 5, basis: PcAllocBasis.orderDate),
        ]),
      };
    await pumpPc(tester, const ReceiptNewScreen(), repo,
        size: const Size(1400, 1400), overrides: [suppliersProvider.overrideWith((ref) async => const [Named(3, 'テスト通商')])]);
    await tester.pumpAndSettle();

    // The supplier first: whose orders the lines are matched against.
    await tester.tap(find.byKey(const ValueKey('rv-file')));
    await tester.pumpAndSettle();
    expect(find.text('先に仕入先を選んでください'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('rv-supplier')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('テスト通商').last);
    await tester.pumpAndSettle();

    picker.toPick.add(PlatformFile(name: 'nohin.xlsx', size: 3, bytes: Uint8List.fromList([1, 2, 3])));
    await tester.tap(find.byKey(const ValueKey('rv-file')));
    await tester.pumpAndSettle();
    final asked = repo.plannedReceipts.last;
    expect(asked.$1, 3);
    expect([for (final x in asked.$2) (x['product_code'], x['qty'], x['order_date'])], [
      ('ABC-1', 6, null),
      ('ABC-2', 5, '2026-10-01'), // the 注文日 the paper gave
      ('ZZZ-9', 2, null),
    ]);
    // A guess in amber, a sure one, and one on no order (red).
    expect(find.textContaining('OD-000001（2026/10/10 注文） ×6 · 目星（数量が未納と一致）'), findsOneWidget);
    expect(find.textContaining('OD-000002（2026/10/01 注文） ×5 · 確定（注文日）'), findsOneWidget);
    expect(find.text('注文外 2（どの注文にもない）'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('rv-save')));
    await tester.pumpAndSettle();
    final saved = repo.savedReceipts.single;
    expect((saved['supplier_id'], saved['supplier_name'], saved['file_name']), (3, 'テスト通商', 'nohin.xlsx'));
    final lines = saved['lines'] as List;
    expect(lines.length, 3);
    expect((lines[0] as Map)['allocs'], [
      {'line_id': 11, 'qty': 6, 'basis': 'exact_qty', 'sure': false},
    ]);
    expect((lines[2] as Map)['allocs'], isEmpty);
    expect(find.text('at /receipts/7'), findsOneWidget);
  });

  testWidgets('返品 (0328): a count below nothing is taken off the order it came for, and saved so', (tester) async {
    final repo = FakeProcurementRepository(
      readResult: PcRead.fromJson(const {
        'lines': [
          {'product_code': 'ABC-1', 'delivered_qty': -200},
          {'product_code': 'ABC-2', 'delivered_qty': -5},
          {'product_code': 'ABC-3', 'delivered_qty': 0},
        ],
      }),
    )..receiptPlans = {
        0: PcReceiptPlan.fromJson(const {
          'key': 0, 'back': true, 'over': 0, 'state': 'ok',
          'allocs': [
            {'line_id': 11, 'case_id': 1, 'order_no': 'OD-000001', 'ordered_on': '2026-10-01', 'qty': 200, 'basis': 'fifo', 'sure': false, 'back': true},
          ],
        }),
        1: const PcReceiptPlan(key: 1, over: 5, state: PcReceiptState.unknown),
      };
    await pumpPc(tester, const ReceiptNewScreen(), repo,
        size: const Size(1400, 1400), overrides: [suppliersProvider.overrideWith((ref) async => const [Named(3, 'テスト通商')])]);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('rv-supplier')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('テスト通商').last);
    await tester.pumpAndSettle();
    picker.toPick.add(PlatformFile(name: 'nohin.xlsx', size: 3, bytes: Uint8List.fromList([1, 2, 3])));
    await tester.tap(find.byKey(const ValueKey('rv-file')));
    await tester.pumpAndSettle();
    expect([for (final x in repo.plannedReceipts.last.$2) x['qty']], [-200, -5, 0]);
    expect(find.byKey(const ValueKey('rtn-help')), findsOneWidget);
    expect(find.text('返品 200'), findsOneWidget);
    expect(find.textContaining('×-200 · 目星（新しい納品から）'), findsOneWidget);
    expect(find.text('返品 5（引く注文が見つかりません）'), findsOneWidget);

    // Typed by hand as well.
    await tester.enterText(find.byKey(const ValueKey('rv-qty-0')), '-150');
    await tester.tap(find.byKey(const ValueKey('rv-replan')));
    await tester.pumpAndSettle();
    expect(repo.plannedReceipts.last.$2.first['qty'], -150);
    await tester.tap(find.byKey(const ValueKey('rv-save')));
    await tester.pumpAndSettle();
    final lines = repo.savedReceipts.single['lines'] as List;
    expect([for (final x in lines) (x as Map)['qty']], [-150, -5]); // nothing for the row of none
    expect(((lines.first as Map)['allocs'] as List).single['qty'], 200);
  });

  testWidgets('a kept return: shown so, and moved only to an order the goods came for', (tester) async {
    final repo = FakeProcurementRepository()
      ..receiptDetail = PcReceipt.fromJson(const {
        'id': 7, 'receipt_no': 'RC-000007', 'supplier_id': 3, 'supplier_name': 'テスト通商',
        'lines': [
          {
            'id': 21, 'product_code': 'ABC-1', 'qty': 200, 'back': true, 'over': 0,
            'allocs': [
              {'id': 31, 'line_id': 11, 'case_id': 1, 'order_no': 'OD-000001', 'qty': 200, 'basis': 'fifo', 'sure': false, 'confirmed': 500, 'delivered': 300},
            ],
          },
        ],
      })
      ..planBy = (x, kind) => const PcReceiptPlan(key: 0, allocs: [
            PcAlloc(lineId: 11, caseId: 1, orderNo: 'OD-000001', owed: 300, qty: 300, back: true),
            PcAlloc(lineId: 12, caseId: 2, orderNo: 'OD-000002', owed: 250, qty: 250, back: true),
          ]);
    await pumpPc(tester, const ReceiptScreen(id: 7), repo, size: const Size(1400, 1000));
    await tester.pumpAndSettle();
    expect(find.text('返品 200'), findsOneWidget);
    expect(find.textContaining('×-200'), findsOneWidget);
    await tapMenu(tester, 'rv-more-31', 'rv-move-31');
    await tester.pumpAndSettle();
    expect((repo.plannedReceipts.last.$2.single['qty'] as int) < 0, isTrue);
    expect(find.byKey(const ValueKey('rv-pick-11')), findsNothing);
    expect(find.text('引ける数 250'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('rv-pick-12')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('rv-pick-ok')));
    await tester.pumpAndSettle();
    expect(repo.receiptMoves.last, {'alloc_id': 31, 'to_line_id': 12, 'qty': 200});
  });

  test('a bill that takes back what was returned: worth less, and nothing billed that has not come', () {
    PcAlloc a(int qty, {bool back = false}) =>
        PcAlloc(lineId: 1, caseId: 1, qty: qty, back: back, confirmed: 500, delivered: 300, billed: 0, linePrice: 10);
    final c = pcBillVsDelivery([
      (allocs: [a(500)], price: 10.0, over: 0),
      (allocs: [a(200, back: true)], price: 10.0, over: 0),
    ]);
    expect((c.clear, c.deliveredValue), (true, 3000));
    // Without the return on it, 200 are billed that are not here.
    expect(pcBillVsDelivery([(allocs: [a(500)], price: 10.0, over: 0)]).undeliveredQty, 200);
    final bill = PcReceipt.fromJson(const {
      'id': 1, 'receipt_no': 'RC-1', 'kind': 'invoice',
      'lines': [{'qty': 500, 'unit_price': 10}, {'qty': 200, 'unit_price': 10, 'back': true}],
    });
    expect(bill.linesValue, 3000);
  });

  testWidgets('a paper kept: the orders side by side; a guess kept or moved, what was over put on an order', (tester) async {
    final repo = FakeProcurementRepository()
      ..receiptDetail = PcReceipt(id: 7, receiptNo: 'RC-000007', supplierName: 'テスト通商', receivedOn: DateTime(2026, 11, 5), lines: [
        PcReceiptLine(id: 21, productCode: 'ABC-1', qty: 6, allocs: [
          PcAlloc(
              id: 31, lineId: 11, caseId: 1, orderNo: 'OD-000001', orderedOn: DateTime(2026, 10, 10), qty: 6,
              basis: PcAllocBasis.fifo, sure: false, wished: 10, available: 8, reply: 6, confirmed: 6, delivered: 6),
        ]),
        const PcReceiptLine(id: 22, productCode: 'ABC-1', qty: 2, over: 2, allocs: []),
      ])
      ..undeliveredLines = [
        PcUndeliveredLine(
            line: const PcLine(id: 15, productCode: 'ABC-1', confirmed: 10, delivered: 0),
            caseId: 5, caseNo: 'PC-000005', supplierName: 'テスト通商', orderNo: 'OD-000003', classCode: 'HL',
            madeOn: DateTime(2026, 10, 20)),
        const PcUndeliveredLine(
            line: PcLine(id: 16, productCode: 'XYZ-1', confirmed: 3), caseId: 6, caseNo: 'PC-000006', supplierName: 'テスト通商'),
      ];
    await pumpPc(tester, const ReceiptScreen(id: 7), repo, size: const Size(1400, 1200));
    await tester.pumpAndSettle();
    expect(find.text('要望 10・返信 8・最終案 6・届いた分 6・残り 0'), findsOneWidget);
    expect(find.text('注文外 2（どの注文にもない）'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('rv-sure-31')));
    await tester.pumpAndSettle();
    expect(repo.receiptMoves.last, {'alloc_id': 31});

    // Moved: only the orders waiting for the same product are offered.
    await tapMenu(tester, 'rv-more-31', 'rv-move-31');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('rv-pick-15')), findsOneWidget);
    expect(find.byKey(const ValueKey('rv-pick-16')), findsNothing);
    expect(find.text('HL · 残り 10'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('rv-pick-15')));
    await tester.enterText(find.byKey(const ValueKey('rv-pick-qty')), '2');
    await tester.tap(find.byKey(const ValueKey('rv-pick-ok')));
    await tester.pumpAndSettle();
    expect(repo.receiptMoves.last, {'alloc_id': 31, 'to_line_id': 15, 'qty': 2});

    await tester.ensureVisible(find.byKey(const ValueKey('rv-assign-22')));
    await tester.tap(find.byKey(const ValueKey('rv-assign-22')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('rv-pick-15')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('rv-pick-ok')));
    await tester.pumpAndSettle();
    expect(repo.receiptMoves.last, {'receipt_line_id': 22, 'to_line_id': 15, 'qty': 2});
  });

  testWidgets('the papers listed, with their guesses and what was over', (tester) async {
    final repo = FakeProcurementRepository()
      ..receiptRows = [
        PcReceipt(id: 7, receiptNo: 'RC-000007', supplierName: 'テスト通商', receivedOn: DateTime(2026, 11, 5), lineCount: 3, qty: 13, unsure: 6, over: 2, cases: 2),
      ];
    await pumpPc(tester, const ReceiptsScreen(), repo);
    await tester.pumpAndSettle();
    expect(find.text('3 行・13 個（目星 6・過剰/注文外 2）'), findsOneWidget);
    expect(find.text('注文 2 件'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('rv-new')));
    await tester.pumpAndSettle();
    expect(find.text('at /receipts/new'), findsOneWidget);
  });

  testWidgets('on the case, what came only as a guess shows in amber', (tester) async {
    const c = PcCase(id: 5, caseNo: 'PC-000005', status: PcStatus.delivered, supplierName: 'テスト通商', lines: [
      PcLine(id: 41, lineNo: 1, productCode: 'ABC-1', confirmed: 10, delivered: 6, unsure: 4),
    ]);
    await pumpPc(tester, CaseDetailScreen(id: c.id), FakeProcurementRepository(cases: [c]), size: const Size(1800, 1400));
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(find.byKey(const ValueKey('line-unsure-41'))).data, '6（目星 4）');
  });

  test('a line\'s 注番 from what the reader wrote; why it went where, in words', () {
    expect(const PcLine(note: '注番 10E').orderCode, '10E');
    expect(const PcLine(note: 'BL        11a').orderCode, '11A');
    expect(const PcLine(note: 'サービス').orderCode, isNull);
  });

  testWidgets('a delivery note with 注番 and a 注文日 a day off: sent with the paper, why each went where shown, the order\'s 注番 set by hand',
      (tester) async {
    final repo = FakeProcurementRepository(
      readResult: PcRead.fromJson(const {
        'lines': [
          {'product_code': 'ABC-1', 'delivered_qty': 4, 'note': '注番 11F'},
          {'product_code': 'ABC-2', 'delivered_qty': 3, 'order_date': '2026-11-13'},
        ],
      }),
    )..receiptPlans = {
        0: PcReceiptPlan(key: 0, allocs: [
          PcAlloc(lineId: 11, caseId: 1, orderNo: 'OD-000001', orderedOn: DateTime(2026, 11, 12), qty: 4, basis: PcAllocBasis.classCode, detail: 'order_code'),
        ]),
        1: PcReceiptPlan(key: 1, notes: const ['order_date_near:1'], allocs: [
          PcAlloc(lineId: 12, caseId: 1, orderNo: 'OD-000001', orderedOn: DateTime(2026, 11, 12), qty: 3, basis: PcAllocBasis.orderDate, detail: 'near_date'),
        ]),
      };
    await pumpPc(tester, const ReceiptNewScreen(), repo,
        size: const Size(1400, 1400), overrides: [suppliersProvider.overrideWith((ref) async => const [Named(3, 'テスト通商')])]);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('rv-supplier')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('テスト通商').last);
    await tester.pumpAndSettle();
    picker.toPick.add(PlatformFile(name: 'nohin.pdf', size: 3, bytes: Uint8List.fromList([1, 2, 3])));
    await tester.tap(find.byKey(const ValueKey('rv-file')));
    await tester.pumpAndSettle();
    expect([for (final x in repo.plannedReceipts.last.$2) x['order_code']], ['11F', null]);
    expect(find.byKey(const ValueKey('rv-ocode-0')), findsOneWidget);
    expect(find.textContaining('×4 · 確定（注番）'), findsOneWidget);
    expect(find.textContaining('×3 · 確定（注文日が近い）'), findsOneWidget);
    expect(find.text('注文日が 1 日ずれた注文に当てました'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('rv-save')));
    await tester.pumpAndSettle();
    final lines = repo.savedReceipts.single['lines'] as List;
    expect(((lines[0] as Map)['order_code'], ((lines[0] as Map)['allocs'] as List).single['detail']), ('11F', 'order_code'));

  });

  testWidgets('the order\'s 注番 shown on the case and set by hand', (tester) async {
    const c = PcCase(id: 5, caseNo: 'PC-000005', status: PcStatus.confirmed, supplierName: 'テスト通商', orderCode: '11F', lines: [
      PcLine(id: 41, lineNo: 1, productCode: 'ABC-1', confirmed: 10),
    ]);
    final repo2 = FakeProcurementRepository(cases: [c]);
    await pumpPc(tester, CaseDetailScreen(id: c.id), repo2, size: const Size(1800, 1400));
    await tester.pumpAndSettle();
    expect(find.text('11F'), findsWidgets);
    await tester.tap(find.byType(PopupMenuButton<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('案件を編集'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('edit-order-code')), '11g');
    await tester.tap(find.text('保存').last);
    await tester.pumpAndSettle();
    expect(repo2.orderCodesSet, [(5, '11G')]);
  });
}
