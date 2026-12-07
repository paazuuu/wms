import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/home/presentation/dashboard_screen.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/procurement/presentation/case_detail_screen.dart';
import 'package:wms_mobile/features/procurement/presentation/cases_screen.dart';
import 'package:wms_mobile/features/procurement/presentation/step_screen.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

PcCase _case() => PcCase(
      id: 1,
      caseNo: 'PC-000001',
      status: PcStatus.answered,
      supplierName: 'テスト商事',
      warehouseName: '東京倉庫',
      classCode: 'AB12',
      wishDate: DateTime(2026, 11, 13),
      lines: const [
        PcLine(id: 11, lineNo: 1, janCode: '4909999000014', name: '商品A', wished: 100, available: 'partial', availableQty: 80),
        PcLine(id: 12, lineNo: 2, janCode: '4909999000021', name: '商品B', wished: 10, available: 'no', availableQty: 0),
        PcLine(id: 13, lineNo: 3, productCode: 'XY-9', name: '追加品', availableQty: 5, addedAtStep: 'answer'),
      ],
      steps: [
        PcStep(id: 1, kind: PcStepKind.inquiry, at: DateTime(2026, 11, 13, 9), fileName: '希望_20261113.xlsx', lines: 2),
        PcStep(id: 2, kind: PcStepKind.answer, at: DateTime(2026, 11, 16, 15, 30), lines: 3, by: '山田'),
      ],
    );

/// [screen] opened over a page (as the case screen opens it), so it can
/// close itself.
Widget _over(Widget screen) => Builder(
      builder: (context) => Center(
        child: TextButton(
          onPressed: () => Navigator.of(context).push(MaterialPageRoute<bool>(builder: (_) => screen)),
          child: const Text('open'),
        ),
      ),
    );

Future<void> _open(WidgetTester tester) async {
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the dashboard puts the lines 35 days past their wish first', (tester) async {
    final repo = FakeProcurementRepository(
      dash: const PcDashboard(alerts: 1, byStatus: {PcStatus.confirmed: 2}, stockLines: 3, plannedShipments: 1),
      alertList: [
        PcAlert(caseId: 1, caseNo: 'PC-000001', days: 40, label: '商品A', target: 80, shipped: 20, delivered: 75,
            supplierName: 'テスト商事', classCode: 'AB12', wishDate: DateTime(2026, 10, 28)),
      ],
    );
    await pumpPc(tester, const DashboardScreen(), repo);
    expect(find.text('希望日から35日以上出庫していない商品'), findsOneWidget);
    expect(find.text('商品A'), findsOneWidget);
    expect(find.text('40'), findsOneWidget);
    expect(find.textContaining('出庫 20 / 80'), findsOneWidget);
    await tester.tap(find.text('商品A'));
    await tester.pumpAndSettle();
    expect(find.text('at /cases/1'), findsOneWidget);
  });

  testWidgets('the dashboard says when nothing is overdue', (tester) async {
    await pumpPc(tester, const DashboardScreen(), FakeProcurementRepository());
    expect(find.text('該当する商品はありません'), findsOneWidget);
  });

  testWidgets('a case shows the wish against what can be given, and its timeline', (tester) async {
    final repo = FakeProcurementRepository(cases: [_case()]);
    await pumpPc(tester, const CaseDetailScreen(id: 1), repo);
    expect(find.text('PC-000001'), findsOneWidget);
    expect(find.text('差(提供−希望)'), findsOneWidget);
    expect(find.text('-20'), findsWidgets);
    expect(find.text('なし'), findsOneWidget);
    expect(find.text('追加品'), findsOneWidget);
    expect(find.text('2026/11/16 15:30'), findsOneWidget);
    expect(find.text('+3日'), findsOneWidget);
    // The next step stands out.
    expect(find.widgetWithText(FilledButton, 'こちらの返答を記録'), findsOneWidget);
  });

  testWidgets('recording a delivery: fill with the rest, change one, send only the filled', (tester) async {
    const c = PcCase(
      id: 1,
      caseNo: 'PC-000001',
      status: PcStatus.confirmed,
      lines: [
        PcLine(id: 11, lineNo: 1, janCode: '4909999000014', name: '商品A', wished: 100, confirmed: 80, delivered: 30),
        PcLine(id: 12, lineNo: 2, janCode: '4909999000021', name: '商品B', wished: 10, confirmed: 10),
      ],
    );
    final repo = FakeProcurementRepository(cases: [c]);
    await pumpPc(tester, _over(const StepScreen(pcCase: c, kind: PcStepKind.delivery)), repo);
    await _open(tester);
    await tester.tap(find.byKey(const ValueKey('step-fill')));
    await tester.pump();
    expect(find.widgetWithText(TextField, '50'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('pc-qty-1')), '');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('step-save')));
    await tester.pumpAndSettle();
    expect(repo.steps, hasLength(1));
    final (id, kind, lines, at) = repo.steps.single;
    expect(id, 1);
    expect(kind, PcStepKind.delivery);
    expect(lines.single.id, 11);
    expect(lines.single.toStepJson(PcStepKind.delivery)['delivered_qty'], 50);
    expect(at, isNotNull);
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('a reply shows the wish and the offer beside it, and the gap as typed', (tester) async {
    final c = _case();
    final repo = FakeProcurementRepository(cases: [c]);
    await pumpPc(tester, _over(StepScreen(pcCase: c, kind: PcStepKind.reply)), repo);
    await _open(tester);
    expect(find.text('希望'), findsOneWidget);
    expect(find.text('提供可能'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('pc-qty-0')), '70');
    await tester.pump();
    expect(find.text('-30'), findsOneWidget);
  });

  testWidgets('cases picked by 識別コード can all be re-ordered', (tester) async {
    final repo = FakeProcurementRepository(cases: [
      const PcCase(id: 1, caseNo: 'PC-000001', status: PcStatus.delivered, classCode: 'AB12', lineCount: 2, wishedTotal: 10, availableTotal: 8),
    ]);
    await pumpPc(tester, const CasesScreen(), repo);
    expect(find.text('PC-000001'), findsOneWidget);
    expect(find.byKey(const ValueKey('cases-reorder')), findsNothing);
    await tester.enterText(find.byKey(const ValueKey('cases-class')), 'ab12');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(repo.listed.last.classCode, 'AB12');
    await tester.tap(find.byKey(const ValueKey('cases-reorder')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, '再注文'));
    await tester.pumpAndSettle();
    expect(repo.reordered, [1]);
  });
}
