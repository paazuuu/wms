import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/home/presentation/dashboard_screen.dart';
import 'package:wms_mobile/features/masters/data/masters_repository.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/procurement/domain/receipt.dart';
import 'package:wms_mobile/features/procurement/presentation/irregular.dart';
import 'package:wms_mobile/features/procurement/presentation/receipt_screen.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/folds.dart';
import '../../support/pump.dart';

class _Picker extends FilePicker {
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
      FilePickerResult([PlatformFile(name: 'nohin.xlsx', size: 3, bytes: Uint8List.fromList([1, 2, 3]))]);
}

/// The server's plan for each line of the note, by its 品番.
Map<String, dynamic> _plan(Map<String, dynamic> line) => switch (line['product_code']) {
      'OUT-1' => {
          'key': line['key'], 'state': 'ok', 'over': 0, 'flags': ['was_none'],
          'allocs': [{'line_id': 11, 'case_id': 1, 'order_no': 'OD-000001', 'qty': 100, 'basis': 'fifo', 'sure': false, 'confirmed': 0}],
        },
      'DUP-1' when line['same_ok'] != true => {
          'key': line['key'], 'state': 'same', 'over': 0, 'flags': ['same_slip'], 'same_as': 'RC-000001', 'allocs': const [],
        },
      'DUP-1' => {
          'key': line['key'], 'state': 'ok', 'over': 0, 'flags': ['same_slip'],
          'allocs': [{'line_id': 12, 'case_id': 1, 'order_no': 'OD-000001', 'qty': 5, 'basis': 'only_one', 'sure': true}],
        },
      _ => {
          'key': line['key'], 'state': 'ok', 'over': 0, 'flags': const [],
          'allocs': [{'line_id': 13, 'case_id': 1, 'order_no': 'OD-000001', 'qty': 10, 'basis': 'only_one', 'sure': true}],
        },
    };

PcReceipt _paper() => PcReceipt.fromJson(const {
      'id': 7, 'receipt_no': 'RC-000007', 'supplier_id': 3, 'supplier_name': 'テスト通商', 'received_on': '2026-12-07',
      'lines': [
        {
          'id': 71, 'product_code': 'OUT-1', 'qty': 100, 'flags': ['was_none', 'edited'], 'look': true, 'slip_no': 'S-1', 'raw': {'delivered_qty': 90},
          'allocs': [{'id': 1, 'line_id': 11, 'case_id': 1, 'order_no': 'OD-000001', 'qty': 100, 'basis': 'fifo', 'sure': false, 'detail': 'late_short',
                      'promised': 0, 'before': 0, 'confirmed': 100, 'delivered': 100}],
        },
        {'id': 72, 'product_code': 'DUP-1', 'qty': 5, 'flags': ['same_slip'], 'look': true, 'left_out': true, 'allocs': []},
        {'id': 73, 'product_code': 'NEW-9', 'qty': 7, 'over': 7, 'flags': ['no_order', 'free'], 'look': false,
          'seen_at': '2026-12-08T01:00:00Z', 'seen_name': 'テスト', 'seen_note': '見本', 'allocs': []},
        {'id': 74, 'product_code': 'OK-1', 'qty': 10, 'flags': [], 'allocs': []},
      ],
    });

void main() {
  setUpAll(() => FilePicker.platform = _Picker());
  setUp(openAllFolds);

  testWidgets('a note with goods that were out and a slip that came before: said, filtered, counted only when told', (tester) async {
    final repo = FakeProcurementRepository(
      readResult: PcRead.fromJson(const {
        'lines': [
          {'product_code': 'OUT-1', 'delivered_qty': 100, 'unit_price': 58.8, 'extra': {'伝票NO': 'S-1', '金額': '5880'}},
          {'product_code': 'DUP-1', 'delivered_qty': 5, 'extra': {'伝票NO': 'S-0'}},
          {'product_code': 'OK-1', 'delivered_qty': 10},
        ],
      }),
    )..planBy = (line, _) => PcReceiptPlan.fromJson(_plan(line));
    await pumpPc(tester, const ReceiptNewScreen(), repo,
        size: const Size(1400, 1400), overrides: [suppliersProvider.overrideWith((ref) async => const [Named(3, 'テスト通商')])]);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('rv-supplier')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('テスト通商').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('rv-file')));
    await tester.pumpAndSettle();

    // The plan is asked with the paper's own columns and the row as read.
    final asked = repo.plannedReceipts.last.$2.first;
    expect((asked['extra'] as Map)['伝票NO'], 'S-1');
    expect((asked['raw'] as Map)['delivered_qty'], 100);
    expect(asked['unit_price'], 58.8);

    expect(find.text('欠品だったが入荷'), findsOneWidget);
    expect(find.byKey(const ValueKey('rv-same-1')), findsOneWidget);
    expect(find.textContaining('RC-000001 に登録済み'), findsOneWidget);
    // Only the rows to look at.
    await tester.tap(find.byKey(const ValueKey('ir-show')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('要確認（2）').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('rv-line-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('rv-line-2')), findsNothing);

    // A person says it is another delivery: planned again, and counted.
    await tester.tap(find.byKey(const ValueKey('rv-same-ok-1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('rv-same-1')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('rv-qty-0')));
    await tester.enterText(find.byKey(const ValueKey('rv-qty-0')), '90');
    await tester.tap(find.byKey(const ValueKey('rv-save')));
    await tester.pumpAndSettle();
    final lines = repo.savedReceipts.single['lines'] as List;
    // Every row is saved, shown or not; the changed one with what was read.
    expect(lines, hasLength(3));
    expect((lines[0]['qty'], (lines[0]['raw'] as Map)['delivered_qty']), (90, 100));
    expect((lines[1]['allocs'] as List).single['line_id'], 12);
  });

  testWidgets('a kept paper: why each row parts from the plan, looked at with a note, and put on an order', (tester) async {
    final repo = FakeProcurementRepository()
      ..receiptDetail = _paper()
      ..targets = PcReceiptTargets.fromJson(const {
        'lines': [
          {'line_id': 21, 'case_id': 2, 'order_no': 'OD-000002', 'ordered_on': '2026-11-01', 'confirmed': 0, 'delivered': 0, 'closed': true},
        ],
        'cases': [{'case_id': 5, 'order_no': 'OD-000005', 'ordered_on': '2026-11-20', 'closed': false}],
      });
    await pumpPc(tester, const ReceiptScreen(id: 7), repo, size: const Size(1400, 1600));
    await tester.pumpAndSettle();
    expect(find.text('伝票 S-1'), findsOneWidget);
    expect(find.text('90 → 100'), findsOneWidget);
    expect(find.textContaining('目星（欠品だったが入荷）'), findsOneWidget);
    // 欠品 at the time, though the order was set right since.
    expect(find.text('入荷時の予定 0'), findsOneWidget);
    expect(find.byKey(const ValueKey('rv-left-72')), findsOneWidget);
    expect(find.textContaining('確認済み 2026/12/08 テスト：見本'), findsOneWidget);
    expect(find.byKey(const ValueKey('rv-seen-73')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('rv-seen-71')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('ir-seen-note')), '電話で確認');
    await tester.tap(find.byKey(const ValueKey('ir-seen-ok')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('rv-seen-all')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('ir-seen-ok')));
    await tester.pumpAndSettle();
    expect(repo.receiptSeens, [
      {'receipt_line_id': 71, 'note': '電話で確認'},
      {'receipt_id': 7, 'note': ''},
    ]);

    // Goods no order asked for: a line that was out and closed, or a new line.
    await tester.tap(find.byKey(const ValueKey('rv-assign-73')));
    await tester.pumpAndSettle();
    expect(find.text('予定 0・届いた分 0 · 欠品 · 完了'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('rv-pick-add')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('rv-pick-case-5')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('rv-pick-ok')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('rv-assign-72')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('rv-pick-21')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('rv-pick-ok')));
    await tester.pumpAndSettle();
    expect(repo.receiptMoves, [
      {'receipt_line_id': 73, 'to_case_id': 5, 'qty': 7},
      {'receipt_line_id': 72, 'to_line_id': 21, 'qty': 5},
    ]);
  });

  test('goods that came though answered 0 can be billed; more than came and was ordered cannot', () {
    PcAlloc at(int qty) => PcAlloc(lineId: 1, caseId: 1, qty: qty, confirmed: 0, delivered: 100, billed: 0);
    expect(pcBillAllocCheck(at(100), null).overOrdered, isFalse);
    expect(pcBillAllocCheck(at(120), null).overOrdered, isTrue);
  });

  testWidgets('the list: papers to look at only, and the counts checked', (tester) async {
    final repo = FakeProcurementRepository()
      ..receiptRows = [
        PcReceipt.fromJson(const {'id': 1, 'receipt_no': 'RC-000001', 'lines': 3, 'qty': 30, 'look': 2}),
        PcReceipt.fromJson(const {'id': 2, 'receipt_no': 'RC-000002', 'lines': 1, 'qty': 5}),
      ]
      ..integrityNow = PcIntegrity.fromJson(const {
        'checked': 40,
        'bad': [{'what': 'delivered', 'case_no': 'PC-000001', 'label': 'ABC-1', 'have': 10, 'want': 8}],
      });
    await pumpPc(tester, const ReceiptsScreen(), repo);
    await tester.pumpAndSettle();
    expect(find.text('要確認 2行'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('rv-only-look')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('rv-row-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('rv-row-2')), findsNothing);
    await tapMenu(tester, 'rv-list-more', 'rv-check');
    await tester.pumpAndSettle();
    expect(find.text('1 件合いません'), findsOneWidget);
    expect(find.text('納品数：今の数 10／記録から 8'), findsOneWidget);
  });

  testWidgets('the dashboard says it only when there is something', (tester) async {
    final repo = FakeProcurementRepository();
    await pumpPc(tester, const DashboardScreen(), repo);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('tile-irregular')), findsNothing);
    expect(find.byKey(const ValueKey('tile-integrity')), findsNothing);
    await tester.pumpWidget(const SizedBox());
    repo.irregularNow = const PcIrregular(rows: 4, papers: 2, bad: 1);
    await pumpPc(tester, const DashboardScreen(), repo);
    await tester.pumpAndSettle();
    expect(find.text('納品書 2枚'), findsOneWidget);
    expect(find.byKey(const ValueKey('tile-integrity')), findsOneWidget);
  });

  testWidgets('what came of a line that was out, or more than the plan', (tester) async {
    late BuildContext at;
    await pumpPc(
        tester,
        Scaffold(body: Builder(builder: (c) {
          at = c;
          return const Column(children: [PcCameText(promised: 0, delivered: 1000), PcCameText(promised: 60, delivered: 100), PcCameText(promised: 60, delivered: 60)]);
        })),
        FakeProcurementRepository());
    await tester.pumpAndSettle();
    expect(find.text('欠品→入荷'), findsOneWidget);
    expect(find.text('予定より +40'), findsOneWidget);
    expect(find.byType(PcTag), findsNWidgets(2));
    expect(at.mounted, isTrue);
  });
}
