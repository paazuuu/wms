import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/core/ui/local_prefs.dart';
import 'package:wms_mobile/features/home/presentation/dashboard_screen.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

PcUndeliveredLine _line(int id, int caseId, String code, int confirmed, int delivered, {required int dueIn}) {
  final now = DateTime.now();
  return PcUndeliveredLine(
      line: PcLine(id: id, productCode: code, confirmed: confirmed, delivered: delivered),
      caseId: caseId, caseNo: 'PC-$caseId', supplierName: 'テスト商事$caseId', orderId: caseId, orderNo: 'OD-$caseId',
      due: DateTime(now.year, now.month, now.day + dueIn));
}

void main() {
  setUp(() => writeLocalPref('fold.home-owed', '1'));

  testWidgets('未納の案件 on the dashboard: the count, one line a case, the late in red; a tap opens its products', (tester) async {
    final repo = FakeProcurementRepository()
      ..undeliveredLines = [
        _line(1, 11, 'TEST-A', 900, 0, dueIn: -3),
        for (var i = 2; i <= 5; i++) _line(i, 12, 'TEST-B$i', 1000, 400, dueIn: 12),
      ];
    await pumpPc(tester, const Scaffold(body: DashboardScreen()), repo, size: const Size(1280, 680));
    await tester.pumpAndSettle();
    Finder tile(String t) => find.descendant(of: find.byKey(const ValueKey('tile-owed')), matching: find.text(t));
    expect(tile('未納の案件'), findsOneWidget);
    expect(tile('2'), findsOneWidget);
    expect(tile('5 品目'), findsOneWidget);
    expect(find.text('目安日を過ぎた 1 件'), findsOneWidget);
    Finder row(int id, String t) =>
        find.descendant(of: find.byKey(ValueKey('owed-$id')), matching: find.textContaining(t, findRichText: true));
    expect(row(11, 'テスト商事11 · OD-11'), findsOneWidget);
    expect(row(11, '3 日超過'), findsOneWidget);
    expect(row(12, '4 品目・残り 2,400'), findsOneWidget);
    expect(row(12, 'TEST-B2 600'), findsOneWidget);
    expect(row(12, 'ほか 1 品目'), findsOneWidget);
    // In sight without scrolling, on a laptop's small window.
    expect(tester.getBottomLeft(find.byKey(const ValueKey('owed-12'))).dy, lessThan(680));
    await tester.tap(find.byKey(const ValueKey('owed-12')));
    await tester.pumpAndSettle();
    expect(find.textContaining('at /orders/undelivered?q=OD-12'), findsOneWidget);
  });

  testWidgets('more than five cases: five, and the rest a tap away; on a phone nothing overflows', (tester) async {
    final repo = FakeProcurementRepository()..undeliveredLines = [for (var i = 1; i <= 7; i++) _line(i, i, 'TEST-$i', 5, 0, dueIn: i)];
    await pumpPc(tester, const Scaffold(body: DashboardScreen()), repo, size: const Size(390, 3000));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('owed-5')), findsOneWidget);
    expect(find.byKey(const ValueKey('owed-6')), findsNothing);
    expect(find.text('ほか 2 件を見る'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('nothing left to come: said so', (tester) async {
    await pumpPc(tester, const Scaffold(body: DashboardScreen()), FakeProcurementRepository(), size: const Size(1280, 680));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('owed-none')), findsOneWidget);
  });
}
