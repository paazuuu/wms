import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/home/presentation/dashboard_screen.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/procurement/presentation/order_prep.dart';
import 'package:wms_mobile/features/procurement/presentation/stock_screen.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

PcOverviewLine _l(int id, int caseId, String caseNo, String code, String jan,
        {int ordered = 0, int delivered = 0, int shipped = 0, int planned = 0, bool extra = false, int? orderId = 1}) =>
    PcOverviewLine(
      id: id,
      caseId: caseId,
      caseNo: caseNo,
      supplierName: '仕入先$caseId',
      orderId: orderId,
      orderNo: orderId == null ? null : 'OD-00000$orderId',
      days: 40,
      productCode: code,
      janCode: jan,
      name: '商品$code',
      ordered: ordered,
      delivered: delivered,
      shipped: shipped,
      planned: planned,
      extra: extra,
    );

void main() {
  test('how a line stands between order and delivery', () {
    expect(pcDeliveryState(ordered: 10, delivered: 0), PcDeliveryState.waiting);
    expect(pcDeliveryState(ordered: 10, delivered: 4), PcDeliveryState.partial);
    expect(pcDeliveryState(ordered: 10, delivered: 10), PcDeliveryState.complete);
    expect(pcDeliveryState(ordered: 10, delivered: 12), PcDeliveryState.over);
    expect(pcDeliveryState(ordered: 0, delivered: 2, extra: true), PcDeliveryState.extra);
  });

  testWidgets('stock: the same product added up across cases, each case under it; the differences at a glance', (tester) async {
    final repo = FakeProcurementRepository()
      ..overviewLines = [
        _l(1, 11, 'PC-11', 'TN-100B', '4909999000014', ordered: 10, delivered: 10, shipped: 2, planned: 3),
        _l(2, 12, 'PC-12', 'TN-100B', '4909999000014', ordered: 6, delivered: 4),
        _l(3, 12, 'PC-12', 'TN-200B', '4909999000021', ordered: 5),
        _l(4, 12, 'PC-12', 'ZZ-9', '4909999000038', delivered: 2, extra: true),
      ];
    await pumpPc(tester, const StockScreen(), repo, size: const Size(1400, 1200));
    // 在庫: TN-100B 8+4 = 12, ZZ-9 2; 未納: TN-100B 2, TN-200B 5.
    expect(find.text('合計: 在庫 14・未納 7・商品 3 種'), findsOneWidget);
    expect(find.text('在庫 12'), findsOneWidget);
    await tester.tap(find.text('TN-100B 商品TN-100B'));
    await tester.pumpAndSettle();
    expect(find.text('OD-000001 · PC-11 · 仕入先11'), findsOneWidget);
    expect(find.text('OD-000001 · PC-12 · 仕入先12'), findsOneWidget);
    // Narrowed by 品番.
    await tester.enterText(find.byKey(const ValueKey('stock-search')), 'tn200');
    await tester.pumpAndSettle();
    expect(find.text('合計: 在庫 0・未納 5・商品 1 種'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('stock-search')), '');
    await tester.tap(find.byKey(const ValueKey('stock-tab-diff')));
    await tester.pumpAndSettle();
    expect(find.text('未納 1・一部 1・過剰 0・発注外 1・完納 1'), findsOneWidget);
    expect(find.byKey(const ValueKey('diff-line-3')), findsOneWidget);
    expect(find.byKey(const ValueKey('diff-line-1')), findsNothing);
    expect(find.text('発注 6 / 納品 4（残 2）'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('diff-show-all')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('diff-line-1')), findsOneWidget);
  });

  testWidgets('one order\'s stock is asked for by the order', (tester) async {
    final repo = FakeProcurementRepository()
      ..overviewLines = [
        _l(1, 11, 'PC-11', 'TN-100B', '4909999000014', ordered: 10, delivered: 10),
        _l(5, 21, 'PC-21', 'TN-300B', '4909999000038', ordered: 3, delivered: 3, orderId: 2),
      ];
    await pumpPc(tester, const StockScreen(orderId: 2), repo);
    expect(repo.overviewAsked, [2]);
    expect(find.text('注文 OD-000002'), findsOneWidget);
    expect(find.text('合計: 在庫 3・未納 0・商品 1 種'), findsOneWidget);
  });

  testWidgets('alerts say what kind, what to do, and keep what a person did', (tester) async {
    final repo = FakeProcurementRepository(alertList: [
      const PcAlert(caseId: 3, caseNo: 'PC-3', days: 41, label: 'TN-100B 商品A', target: 10, shipped: 0, lineId: 30,
          kind: 'not_delivered', remaining: 10, ownerName: '山田', supplierName: 'テスト商事'),
      PcAlert(caseId: 3, caseNo: 'PC-3', days: 41, label: 'TN-200B 商品B', target: 5, shipped: 0, delivered: 4, lineId: 31,
          kind: 'short', remaining: 1,
          lastAction: PcAlertAction(action: 'remind', until: DateTime(2026, 12, 1), by: '佐藤', at: DateTime(2026, 11, 24, 10))),
    ]);
    await pumpPc(tester, const Scaffold(body: DashboardScreen()), repo, size: const Size(1400, 2000));
    expect(find.byKey(const ValueKey('alert-guide-not_delivered')), findsOneWidget);
    expect(find.byKey(const ValueKey('alert-guide-short')), findsOneWidget);
    expect(find.textContaining('仕入先に納期を確認'), findsOneWidget);
    expect(find.textContaining('入れ忘れ'), findsOneWidget);
    expect(find.text('残 10'), findsOneWidget);
    expect(find.textContaining('担当 山田'), findsOneWidget);
    expect(find.textContaining('催促'), findsWidgets);
    // The supplier is reminded: kept, and asked again in a week.
    await tester.tap(find.byKey(const ValueKey('alert-act-3-30')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('alert-act-remind')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('alert-act-note')), '12/20入荷予定と回答');
    await tester.tap(find.byKey(const ValueKey('alert-act-ok')));
    await tester.pumpAndSettle();
    final (items, action, until, note) = repo.alertActs.single;
    expect((items.single.lineId, items.single.kind, action, until, note), (30, 'not_delivered', 'remind', null, '12/20入荷予定と回答'));
  });

  testWidgets('alerts are one line each; the same product twice in a case does not break the list', (tester) async {
    final repo = FakeProcurementRepository(alertList: [
      for (var i = 0; i < 14; i++)
        PcAlert(caseId: 44, caseNo: 'PC-44', days: 40, label: 'TN-100B 商品A', target: 10, shipped: 0, lineId: 100 + i,
            kind: 'not_delivered', remaining: 10),
      const PcAlert(caseId: 44, caseNo: 'PC-44', days: 40, label: 'TN-100B 商品A', target: 10, shipped: 0, kind: 'unshipped', remaining: 2),
      const PcAlert(caseId: 44, caseNo: 'PC-44', days: 40, label: 'TN-100B 商品A', target: 10, shipped: 0, kind: 'unshipped', remaining: 3),
    ]);
    await pumpPc(tester, const Scaffold(body: DashboardScreen()), repo, size: const Size(1400, 2400));
    expect(tester.takeException(), isNull);
    // One line: 36 high, the guide on one line too.
    expect(tester.getSize(find.byKey(const ValueKey('alert-44-100-not_delivered'))).height, 36);
    expect(find.text('40日'), findsNWidgets(12));
    // The first 10 of a kind, then the rest on asking.
    expect(find.byKey(const ValueKey('alert-44-110-not_delivered')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('alert-more-not_delivered')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('alert-44-113-not_delivered')), findsOneWidget);
  });

  testWidgets('an order\'s products: how much is known, and the rest looked up', (tester) async {
    final repo = FakeProcurementRepository()
      ..prep = const [
        (lineNo: 1, productCode: 'TN-100B', maker: null, name: null, hasJan: true, hasWeight: true, looked: true),
        (lineNo: 2, productCode: 'TN-200B', maker: null, name: null, hasJan: false, hasWeight: false, looked: false),
      ];
    await pumpPc(tester, const Scaffold(body: PcPrepCard(orderId: 1, items: [(1, 'TN-100B', null, null), (2, 'TN-200B', null, null)])), repo);
    expect(find.text('JAN 1/2・重さ 1/2'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('prep-run')));
    await tester.pumpAndSettle();
    expect(repo.findRounds.single, ['TN-200B']);
  });
}
