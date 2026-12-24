import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/procurement/presentation/lines_editor.dart';
import 'package:wms_mobile/features/procurement/presentation/step_screen.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

/// On a laptop's small window the table is what one sees: the rest folds
/// into one row of buttons above it, one open at a time.
void main() {
  final c = PcCase(id: 1, caseNo: 'PC-000001', status: PcStatus.confirmed, lines: [
    for (var i = 1; i <= 30; i++)
      PcLine(id: i, lineNo: i, janCode: '49099990${10000 + i}', productCode: 'TEST-$i', name: 'テスト商品 $i', wished: 10, reply: 10, confirmed: 10),
  ]);
  const small = Size(1280, 680);

  testWidgets('the table starts near the top; a part opens over some of it, and closes the one before', (tester) async {
    await pumpPc(tester, StepScreen(pcCase: c, kind: PcStepKind.delivery), FakeProcurementRepository(), size: small);
    double top(String k) => tester.getTopLeft(find.byKey(ValueKey(k))).dy;
    expect(top('pc-qty-0'), lessThan(260));
    // Eight rows and more in sight, and the counts without going sideways.
    expect(top('pc-qty-7'), lessThan(small.height));
    expect(tester.getBottomRight(find.byKey(const ValueKey('pc-qty-0'))).dx, lessThan(small.width));

    await openPanel(tester, 'plan');
    expect(find.byKey(const ValueKey('panel-body-plan')), findsOneWidget);
    expect(top('pc-qty-0'), lessThan(small.height));
    await openPanel(tester, 'when');
    expect(find.byKey(const ValueKey('panel-body-plan')), findsNothing);
    expect(find.byKey(const ValueKey('panel-body-when')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('panel-when')));
    await tester.pump();
    expect(find.byKey(const ValueKey('panel-body-when')), findsNothing);
    expect(top('pc-qty-0'), lessThan(260));
  });

  testWidgets('a column with nothing in any row is left out', (tester) async {
    await pumpPc(tester, StepScreen(pcCase: c, kind: PcStepKind.delivery), FakeProcurementRepository(), size: small);
    expect(find.text('メーカー'), findsNothing);
    expect(find.text('JAN（品番から）'), findsNothing);
    expect(find.text('今回納品'), findsOneWidget);
  });

  testWidgets('a delivery never shows the JAN and 品番 found; a new order does', (tester) async {
    for (final (kind, n) in [(PcStepKind.delivery, findsNothing), (PcStepKind.inquiry, findsOneWidget)]) {
      final row = PcEditRow(const PcLine(id: 1, lineNo: 1, janCode: '4909999000014', productCode: 'TEST-1', confirmed: 5))
        ..found = const PcFoundJan(jan: '4909999000014', source: 'web')
        ..foundCode = const PcFoundCode(code: 'TEST-1', source: 'web');
      await pumpPc(tester, Scaffold(body: PcLinesEditor(rows: [row], kind: kind, lazy: true, onChanged: () {})), FakeProcurementRepository(), size: small);
      expect(find.text('JAN（品番から）'), n);
      expect(find.text('品番（JANから）'), n);
    }
  });

  testWidgets('a phone: nothing overflows, the page scrolls to the table', (tester) async {
    await pumpPc(tester, StepScreen(pcCase: c, kind: PcStepKind.delivery), FakeProcurementRepository(), size: const Size(390, 700));
    await openPanel(tester, 'plan');
    expect(tester.takeException(), isNull);
  });
}
