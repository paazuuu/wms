import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/core/export/xlsx.dart';
import 'package:wms_mobile/core/ui/file_drop.dart';
import 'package:wms_mobile/features/procurement/data/doc_name.dart';
import 'package:wms_mobile/features/procurement/domain/order.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/procurement/presentation/delivery_plan.dart';
import 'package:wms_mobile/features/procurement/presentation/invoice_screen.dart';
import 'package:wms_mobile/features/procurement/presentation/lines_editor.dart';
import 'package:wms_mobile/features/procurement/presentation/order_detail_screen.dart';
import 'package:wms_mobile/features/procurement/presentation/reply_proposal.dart';
import 'package:wms_mobile/features/procurement/presentation/step_screen.dart';
import 'package:wms_mobile/l10n/app_localizations_ja.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

final l = AppLocalizationsJa();

class _Picker extends FilePicker {
  final saved = <String>[];
  (String, Uint8List)? next;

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
  }) async {
    final f = next;
    if (f == null) return null;
    return FilePickerResult([PlatformFile(name: f.$1, size: f.$2.length, bytes: f.$2)]);
  }

  @override
  Future<String?> saveFile({
    String? dialogTitle,
    String? fileName,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Uint8List? bytes,
    bool lockParentWindow = false,
  }) async {
    saved.add(fileName ?? '');
    return fileName;
  }
}

PcCase _case() => const PcCase(
      id: 1,
      caseNo: 'PC-000001',
      status: PcStatus.answered,
      supplierName: 'テスト通商',
      classCode: 'AB12',
      lines: [
        PcLine(id: 11, lineNo: 1, productCode: 'ABC-1', janCode: '4909999000014', name: '商品A', wished: 100, available: 'yes', availableQty: 100),
        PcLine(id: 12, lineNo: 2, productCode: 'ABC-2', janCode: '4909999000021', name: '商品B', wished: 50, available: 'partial', availableQty: 30),
        PcLine(id: 13, lineNo: 3, productCode: 'ABC-3', janCode: '4909999000038', name: '商品C', wished: 20, available: 'no', availableQty: 0),
        PcLine(id: 14, lineNo: 4, productCode: 'ABC-4', janCode: '4909999000045', name: '商品D', wished: 10),
        PcLine(
            id: 15, lineNo: 5, productCode: 'ABC-5', janCode: '4909999000052', janFound: '4909999000069', name: '商品E', wished: 5,
            available: 'yes', availableQty: 5),
      ],
    );

void main() {
  final picker = _Picker();
  setUpAll(() => FilePicker.platform = picker);

  test('a step mark put before a file name is not taken for its partner', () {
    final n = parseDocName('⑥_20261023納品明細＿テスト通商.xlsx');
    expect(n.partner, 'テスト通商');
    expect(n.date, DateTime(2026, 10, 23));
  });

  test('how a line moved from what was wished: not ordered, fewer, more, added', () {
    const wished = PcLine(wished: 10, available: 'yes', availableQty: 10);
    expect(pcLineTrend(wished, PcStepKind.reply), PcTrend.same);
    expect(pcLineTrend(const PcLine(wished: 10, available: 'no', availableQty: 0), PcStepKind.reply), PcTrend.notOrdered);
    expect(pcLineTrend(const PcLine(wished: 10, availableQty: 6), PcStepKind.reply), PcTrend.down);
    expect(pcLineTrend(const PcLine(wished: 10, reply: 10, confirmed: 0), PcStepKind.delivery), PcTrend.notOrdered);
    expect(pcLineTrend(const PcLine(wished: 10, reply: 12, confirmed: 12), PcStepKind.delivery), PcTrend.up);
    expect(pcLineTrend(const PcLine(availableQty: 5), PcStepKind.confirm), PcTrend.up);
    expect(pcLineTrend(wished, PcStepKind.answer), PcTrend.same);
  });

  test('the take-all proposal: all it can give, a part short, none and no answer apart, what did not agree', () {
    final lines = pcReplyLines(l, _case());
    expect([for (final x in lines) (x.qty, x.kind)], [
      (100, PcReplyKind.all),
      (30, PcReplyKind.short),
      (0, PcReplyKind.no),
      (0, PcReplyKind.none),
      (5, PcReplyKind.all),
    ]);
    expect(lines[1].notes, ['20 足りない']);
    expect(lines[4].notes.single, startsWith('JAN の食い違い'));
    final rows = readXlsx(pcReplyProposalXlsx(l, _case(), lines));
    final text = rows.map((r) => r.join('|')).join('\n');
    // Can give first, then the part, the total; none and no answer below.
    expect(text.indexOf('■ 提供可能（全数）'), lessThan(text.indexOf('■ 一部のみ')));
    expect(text.indexOf('■ 一部のみ'), lessThan(text.indexOf('■ 提供不可')));
    expect(text.indexOf('■ 提供不可'), lessThan(text.indexOf('■ 未回答')));
    expect(text, contains('提供可能 2 品目・一部のみ 1 品目・提供不可 1 品目・未回答 1 品目'));
  });

  testWidgets('the final step: take all it can give fills the counts, marks the rows and offers the proposal', (tester) async {
    final repo = FakeProcurementRepository();
    await pumpPc(tester, StepScreen(pcCase: _case(), kind: PcStepKind.reply), repo, size: const Size(1800, 1200));
    // Marks from the answer: B fewer, C not ordered.
    expect(find.byKey(const ValueKey('trend-legend')), findsOneWidget);
    expect(find.byKey(const ValueKey('row-down-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('row-not-ordered-2')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('step-accept-all')));
    await tester.pumpAndSettle();
    String qty(int i) => tester.widget<TextField>(find.byKey(ValueKey('pc-qty-$i'))).controller!.text;
    expect([qty(0), qty(1), qty(2), qty(3), qty(4)], ['100', '30', '0', '0', '5']);
    await openPanel(tester, 'proposal');
    expect(find.byKey(const ValueKey('reply-proposal')), findsOneWidget);
    expect(find.text('読み取り・照合の食い違い 1 件'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('reply-proposal-xlsx')));
    await tester.pumpAndSettle();
    final (owner, kind, name) = repo.docs.single;
    expect((owner.caseId, kind, repo.docSlots.single), (1, 'comparison', 3));
    expect(name, endsWith('_PC-000001_最終案の提案.xlsx'));
  });

  testWidgets('the final step shows 未回答 and 0 (not ordered) on the rows, with counts above that go to them', (tester) async {
    final repo = FakeProcurementRepository();
    await pumpPc(tester, StepScreen(pcCase: _case(), kind: PcStepKind.reply), repo, size: const Size(1800, 1200));
    // D was not answered: a yellow 未回答 tag where 提供可能 is, a mark by its No.
    expect(find.byKey(const ValueKey('row-unanswered-tag-3')), findsOneWidget);
    expect(find.byKey(const ValueKey('row-unanswered-3')), findsOneWidget);
    expect(find.byKey(const ValueKey('mark-unanswered')), findsOneWidget);
    expect(find.text('未回答（仕入先の返事なし）1 行'), findsOneWidget);
    // C (提供不可) is not ordered: struck through, said in words.
    expect(find.byKey(const ValueKey('row-zero-tag-2')), findsOneWidget);
    expect(find.text('注文しない（数量0・提供不可）1 行'), findsOneWidget);
    // A 0 typed for A: not ordered too, at once.
    await tester.enterText(find.byKey(const ValueKey('pc-qty-0')), '0');
    await tester.pump();
    expect(find.byKey(const ValueKey('row-not-ordered-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('row-zero-tag-0')), findsOneWidget);
    expect(find.text('注文しない（数量0・提供不可）2 行'), findsOneWidget);
    // The chips go to the rows (no error, the row in view).
    await tester.tap(find.byKey(const ValueKey('mark-unanswered')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('mark-notOrdered')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('row-unanswered-tag-3')).hitTestable(), findsOneWidget);
  });

  testWidgets('the supplier\'s answer against what was wished: more, fewer, 欠品・0, 回答なし marked on the rows (0306)', (tester) async {
    final repo = FakeProcurementRepository();
    await pumpPc(tester, StepScreen(pcCase: _case(), kind: PcStepKind.answer), repo, size: const Size(1900, 1200));
    for (var i = 0; i < 5; i++) {
      await tester.enterText(find.byKey(ValueKey('pc-qty-$i')), '');
    }
    await tester.pump();
    await tester.enterText(find.byKey(const ValueKey('pc-qty-0')), '120');
    await tester.enterText(find.byKey(const ValueKey('pc-qty-1')), '30');
    await tester.enterText(find.byKey(const ValueKey('pc-qty-2')), '0');
    await tester.enterText(find.byKey(const ValueKey('pc-qty-4')), '5');
    await tester.pump();
    expect(find.byKey(const ValueKey('vs-up-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('vs-down-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('vs-zero-2')), findsOneWidget);
    expect(find.byKey(const ValueKey('vs-unanswered-3')), findsOneWidget);
    expect(find.byKey(const ValueKey('vs-same-4')), findsNothing);
    expect(find.text('増えた 1'), findsOneWidget);
    expect(find.text('減った 1'), findsOneWidget);
    expect(find.text('欠品・0 1'), findsOneWidget);
    expect(find.text('回答なし 1'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('mark-vs-zero')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  test('against the step before: each step\'s count against what the step before said', () {
    const x = PcLine(wished: 100, available: 'partial', availableQty: 60, reply: 50, confirmed: 40, delivered: 10);
    expect(pcBeforeCount(x, PcStepKind.answer), 100);
    expect(pcBeforeCount(x, PcStepKind.reply), 60);
    expect(pcBeforeCount(x, PcStepKind.confirm), 50);
    expect(pcBeforeCount(x, PcStepKind.invoice), 40);
    expect(pcBeforeCount(x, PcStepKind.delivery), 30);
    expect(pcVsBefore(PcStepKind.answer, before: 100, available: 'no'), PcVsBefore.zero);
    expect(pcVsBefore(PcStepKind.reply, before: 60, count: 70), PcVsBefore.up);
    expect(pcVsBefore(PcStepKind.delivery, before: 30, count: 20), PcVsBefore.down);
    expect(pcVsBefore(PcStepKind.delivery, before: 30), PcVsBefore.none);
    expect(pcVsBefore(PcStepKind.confirm, before: 50), PcVsBefore.unanswered);
    expect(pcVsBefore(PcStepKind.confirm, before: 50, count: 50), PcVsBefore.same);
    expect(pcVsBefore(PcStepKind.reply, before: 60, count: 70, answered: false), PcVsBefore.none);
  });

  testWidgets('a bill chosen is read by the AI at once and filled in (marked); the slip too; pay later records the bill only',
      (tester) async {
    const c = PcCase(id: 1, caseNo: 'PC-000001', status: PcStatus.confirmed, supplierName: 'テスト通商', lines: [
      PcLine(id: 11, lineNo: 1, productCode: 'ABC-1', name: '商品A', confirmed: 10),
    ]);
    final repo = FakeProcurementRepository(cases: [c])
      ..readResult = PcRead(invoiceNo: 'INV-9', amount: 33000, docDate: DateTime(2026, 11, 20), lines: const [
        PcLine(productCode: 'ABC-1', unitPrice: 3000),
      ]);
    await pumpPc(
        tester,
        Builder(
            builder: (context) => TextButton(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute<bool>(builder: (_) => const InvoiceScreen(pcCase: c))),
                child: const Text('open'))),
        repo);
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    picker.next = ('請求書.pdf', Uint8List.fromList([1, 2, 3]));
    await openPanel(tester, 'bill');
    await tester.tap(find.byKey(const ValueKey('invoice-file')));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(find.byKey(const ValueKey('invoice-no'))).controller!.text, 'INV-9');
    expect(tester.widget<TextField>(find.byKey(const ValueKey('invoice-amount'))).controller!.text, '33000');
    expect(tester.widget<TextField>(find.byKey(const ValueKey('price-11'))).controller!.text, '3000');
    expect(find.text('AIが読み取り（違えば直す）'), findsWidgets);
    // Changed by hand: no longer marked as the AI's.
    await tester.enterText(find.byKey(const ValueKey('invoice-no')), 'INV-10');
    await tester.pump();
    // The slip: the amount and day paid.
    repo.readResult = PcRead(amount: 33000, docDate: DateTime(2026, 11, 25));
    picker.next = ('振込受付書.pdf', Uint8List.fromList([4, 5]));
    await openPanel(tester, 'pay');
    await tester.tap(find.byKey(const ValueKey('payment-file')));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(find.byKey(const ValueKey('paid-amount'))).controller!.text, '33000');
    // Not paid yet after all: the bill only.
    await tester.ensureVisible(find.byKey(const ValueKey('pay-later')));
    await tester.tap(find.byKey(const ValueKey('pay-later')));
    await tester.pumpAndSettle();
    final p = repo.invoices.single;
    expect([p['invoice_no'], p['amount'], p['paid_at'], p['paid_amount']], ['INV-10', 33000, null, null]);
    picker.next = null;
  });

  testWidgets('a file dragged from a folder: the places show themselves; dropped on the bill, it is read as the bill', (tester) async {
    const c = PcCase(id: 1, caseNo: 'PC-000001', status: PcStatus.confirmed, lines: [PcLine(id: 11, lineNo: 1, name: '商品A', confirmed: 1)]);
    final repo = FakeProcurementRepository(cases: [c])..readResult = const PcRead(invoiceNo: 'INV-5', amount: 1100);
    await pumpPc(tester, const InvoiceScreen(pcCase: c), repo, size: const Size(1400, 1400));
    final bill = tester.getCenter(find.byKey(const ValueKey('invoice-drop')));
    FileDropTarget.dragging.value = bill;
    await tester.pump();
    expect(find.text('請求書をここにドロップ'), findsOneWidget);
    expect(find.text('振込控えをここにドロップ'), findsNothing);
    FileDropTarget.dragging.value = null;
    // A kind of file not taken is not given.
    expect(FileDropTarget.drop(bill, [(name: 'memo.docx', bytes: Uint8List(1))]), isFalse);
    expect(FileDropTarget.drop(bill, [(name: '請求書.pdf', bytes: Uint8List.fromList([1]))]), isTrue);
    await tester.pumpAndSettle();
    await openPanel(tester, 'bill');
    expect(tester.widget<TextField>(find.byKey(const ValueKey('invoice-no'))).controller!.text, 'INV-5');
    expect(find.text('請求書.pdf'), findsOneWidget);
  });

  test('what should come now: the final order less what came; all, a part, none, more', () {
    const lines = [
      PcLine(id: 1, lineNo: 1, confirmed: 10, delivered: 4),
      PcLine(id: 2, lineNo: 2, confirmed: 5),
      PcLine(id: 3, lineNo: 3, confirmed: 8),
      PcLine(id: 4, lineNo: 4, confirmed: 3, delivered: 3),
      PcLine(id: 5, lineNo: 5, confirmed: 2),
    ];
    final plan = pcDeliveryPlan(lines, {1: 6, 2: 2, 5: 3});
    expect([for (final p in plan) (p.line.id, p.left, p.state)], [
      (1, 6, PcPlanState.full),
      (2, 5, PcPlanState.part),
      (3, 8, PcPlanState.none),
      (5, 2, PcPlanState.more),
    ]);
  });

  testWidgets('the delivery step: the expected list, then the note against it — what did not come has no day of arrival',
      (tester) async {
    final now = DateTime.now();
    final c = PcCase(
        id: 1,
        caseNo: 'PC-000001',
        status: PcStatus.confirmed,
        wishDate: DateTime(now.year, now.month, now.day - 5),
        lines: const [
          PcLine(id: 11, lineNo: 1, productCode: 'ABC-1', name: '商品A', wished: 10, confirmed: 10),
          PcLine(id: 12, lineNo: 2, productCode: 'ABC-2', name: '商品B', wished: 5, confirmed: 5),
        ]);
    final repo = FakeProcurementRepository();
    await pumpPc(tester, StepScreen(pcCase: c, kind: PcStepKind.delivery), repo, size: const Size(1800, 1400));
    await openPanel(tester, 'plan');
    expect(find.text('まだ届いていない 2 品目・15 点（正式発注 − これまでの納品）'), findsOneWidget);
    expect(find.byKey(const ValueKey('delivery-plan-counts')), findsNothing);
    await tester.enterText(find.byKey(const ValueKey('pc-qty-0')), '10');
    await tester.enterText(find.byKey(const ValueKey('pc-qty-1')), '2');
    await tester.pump();
    expect(find.text('全数 1'), findsOneWidget);
    expect(find.text('一部 1'), findsOneWidget);
    expect(find.textContaining('次の入荷日は未定です'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('delivery-plan-xlsx')));
    await tester.pumpAndSettle();
    expect((repo.docs.single.$2, repo.docSlots.single), ('comparison', 4));
    expect(repo.docs.single.$3, endsWith('_PC-000001_納品照合リスト.xlsx'));
  });

  testWidgets('the order is on tabs; its parts fold with their heading, and stay so', (tester) async {
    final repo = FakeProcurementRepository(orderList: [
      PcOrder(id: 1, orderNo: 'OD-000001', cases: [_case()], lines: const [
        PcOrderLine(id: 101, lineNo: 1, productCode: 'ABC-1', janCode: '4909999000014', wished: 100),
      ]),
    ]);
    await pumpPc(tester, const OrderDetailScreen(id: 1), repo, size: const Size(1600, 2400));
    await tester.pumpAndSettle();
    // What to do now first; the products on their own tab.
    expect(find.byKey(const ValueKey('order-next-work')), findsOneWidget);
    expect(find.byKey(const ValueKey('order-edit-lines-btn')), findsNothing);
    await orderTab(tester, 'products');
    expect(find.byKey(const ValueKey('order-next-work')), findsNothing);
    expect(find.byKey(const ValueKey('order-edit-lines-btn')), findsOneWidget);
    await orderTab(tester, 'todo');
    // 次にやること folds, and is kept folded when the screen comes back.
    await tester.tap(find.byKey(const ValueKey('fold-order-next-work')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('next-work-hand')), findsNothing);
    await pumpPc(tester, const OrderDetailScreen(id: 1), repo, size: const Size(1600, 2400));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('next-work-hand')), findsNothing);
  });
}
