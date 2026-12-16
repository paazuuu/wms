import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/procurement/domain/order.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/procurement/presentation/case_detail_screen.dart';
import 'package:wms_mobile/features/procurement/presentation/order_detail_screen.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

const _lines = [PcLine(id: 1, lineNo: 1, productCode: 'TN-1', name: '商品A', wished: 10, availableQty: 8)];

PcCase _c(PcStatus st, {List<PcStep> steps = const [], List<PcInvoice> invoices = const [], List<PcLine> lines = _lines}) => PcCase(
    id: 5, caseNo: 'PC-000005', supplierName: 'テスト商事', status: st, orderId: 1, orderNo: 'OD-000001',
    lines: lines, steps: steps, invoices: invoices);

PcStep _s(int id, PcStepKind k, {bool skipped = false}) => PcStep(id: id, kind: k, at: DateTime(2026, 12, id), skipped: skipped);

/// What the database does when a step is skipped: the step, marked, and
/// the status after it.
PcCase _afterSkip(PcCase c, PcStepKind k) {
  final next = switch (k) {
    PcStepKind.answer => PcStatus.answered,
    PcStepKind.reply => PcStatus.replied,
    PcStepKind.confirm => PcStatus.confirmed,
    PcStepKind.delivery => PcStatus.delivered,
    _ => c.status,
  };
  return _c(next,
      steps: [...c.steps, if (k != PcStepKind.invoice) _s(c.steps.length + 10, k, skipped: true)],
      invoices: [...c.invoices, if (k == PcStepKind.invoice) PcInvoice(id: 9, paidAt: DateTime(2026, 12, 9), skipped: true)]);
}

void main() {
  test("a supplier's way: done, skipped, under way, and what is left", () {
    final c = _c(PcStatus.confirmed, steps: [
      _s(1, PcStepKind.inquiry),
      _s(2, PcStepKind.answer),
      _s(3, PcStepKind.reply, skipped: true),
      _s(4, PcStepKind.confirm, skipped: true),
    ]);
    final st = pcCaseStages(c);
    expect([for (final s in st) s.stage], [PcStage.order, PcStage.answer, PcStage.reply, PcStage.confirm, PcStage.invoice, PcStage.delivery]);
    expect([for (final s in st) s.state], [
      PcStageState.done, PcStageState.done, PcStageState.done, PcStageState.done, PcStageState.none, PcStageState.none,
    ]);
    expect([for (final s in st) s.skipped], [false, false, true, true, false, false]);
    final paid = pcCaseStages(_afterSkip(c, PcStepKind.invoice));
    expect((paid[4].state, paid[4].skipped), (PcStageState.done, true));
  });

  testWidgets('the large flow shows where the supplier is; a step skipped is guided on to the next', (tester) async {
    final repo = FakeProcurementRepository(cases: [_c(PcStatus.answered, steps: [_s(1, PcStepKind.inquiry), _s(2, PcStepKind.answer)])])
      ..afterSkip = _afterSkip;
    await pumpPc(tester, const CaseDetailScreen(id: 5), repo, size: const Size(1500, 1400));
    final flow = find.byKey(const ValueKey('case-flow'));
    expect(find.descendant(of: find.byKey(const ValueKey('flow-reply')), matching: find.text('今ここ')), findsOneWidget);
    expect(find.descendant(of: flow, matching: find.text('済')), findsNWidgets(2));

    // 最終案: no file — skipped, the counts carried on.
    await tester.tap(find.byKey(const ValueKey('skip-step-reply')));
    await tester.pumpAndSettle();
    expect(find.text('「最終案（数量の調整）」を飛ばしますか？'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('skip-confirm')));
    await tester.pumpAndSettle();
    expect(repo.skipped.single.$2, PcStepKind.reply);
    expect(repo.skipped.single.$3, 'ファイルなし（電話・口頭など）');

    // The window: done, where it stands, what is next.
    final guide = find.byKey(const ValueKey('step-done-dialog'));
    expect(find.descendant(of: guide, matching: find.text('「最終案（数量の調整）」を飛ばしました')), findsOneWidget);
    expect(find.descendant(of: guide, matching: find.text('次は「正式発注」です')), findsOneWidget);
    expect(find.descendant(of: guide, matching: find.text('スキップ')), findsOneWidget);

    // Skip the next one from there too, then stop.
    await tester.tap(find.byKey(const ValueKey('guide-skip')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('skip-confirm')));
    await tester.pumpAndSettle();
    expect([for (final s in repo.skipped) s.$2], [PcStepKind.reply, PcStepKind.confirm]);
    expect(find.text('次は「請求書・支払」です'), findsOneWidget);
    expect(find.byKey(const ValueKey('guide-doc')), findsOneWidget); // 正式発注書 to send
    await tester.tap(find.byKey(const ValueKey('guide-later')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('step-done-dialog')), findsNothing);
  });

  testWidgets('a step recorded from the order opens the window with the next step', (tester) async {
    final c = _c(PcStatus.inquiry, steps: [_s(1, PcStepKind.inquiry)]);
    final repo = FakeProcurementRepository(
      cases: [c],
      orderList: [PcOrder(id: 1, orderNo: 'OD-000001', lines: const [PcOrderLine(id: 1, lineNo: 1, name: '商品A', wished: 10)], cases: [c])],
    );
    await pumpPc(tester, const OrderDetailScreen(id: 1), repo, size: const Size(1600, 1400));
    expect(find.byKey(const ValueKey('order-flow')), findsOneWidget);
    expect(find.descendant(of: find.byKey(const ValueKey('flow-answer')), matching: find.text('今ここ')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('next-step-5')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('step-fill')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('step-save')));
    await tester.pumpAndSettle();
    expect(repo.steps.single.$2, PcStepKind.answer);
    expect(find.text('「仕入先の返信」が終わりました'), findsOneWidget);
    expect(find.byKey(const ValueKey('guide-next')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('guide-later')));
    await tester.pumpAndSettle();
  });
}
