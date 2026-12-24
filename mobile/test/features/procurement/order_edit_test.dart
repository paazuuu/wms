import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/procurement/domain/order.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/procurement/presentation/order_detail_screen.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';
import '../../support/folds.dart';

PcCase _case(int id, PcStatus st) => PcCase(
      id: id,
      caseNo: 'PC-00000$id',
      supplierName: '仕入先$id',
      status: st,
      orderId: 1,
      orderNo: 'OD-000001',
    );

// Three products: two to change or take off, one that goods already came for.
PcOrder _order({DateTime? removedAt, String? reason, List<PcCase>? cases, int delivered = 3}) => PcOrder(
      id: 1,
      orderNo: 'OD-000001',
      removedAt: removedAt,
      removedReason: reason,
      closedAt: removedAt,
      cases: cases ?? [_case(11, PcStatus.answered)],
      lines: [
        const PcOrderLine(id: 5, lineNo: 1, janCode: '4909999000014', productCode: 'TN-100B', wished: 6),
        const PcOrderLine(id: 6, lineNo: 2, janCode: '4909999000021', productCode: 'ZZ-404', wished: 2),
        PcOrderLine(id: 7, lineNo: 3, janCode: '4909999000038', productCode: 'KK-7', wished: 4, delivered: delivered),
      ],
    );

void main() {
  setUp(openAllFolds);
  testWidgets('after the order is saved its products are changed, added and taken off; goods-came rows stay', (tester) async {
    final repo = FakeProcurementRepository(orderList: [_order()]);
    await pumpPc(tester, const OrderDetailScreen(id: 1), repo, size: const Size(1900, 1600));
    await tester.pumpAndSettle();
    await orderTab(tester, 'products');
    await tester.tap(find.byKey(const ValueKey('order-edit-lines-btn')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('order-edit-lines')), findsOneWidget);
    // Two rows can be taken off; the one goods came for cannot.
    expect(find.byTooltip('行を外す'), findsNWidgets(2));

    await tester.enterText(find.byKey(const ValueKey('pc-qty-0')), '10');
    await tester.tap(find.byTooltip('行を外す').at(1));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('oe-add-row')));
    await tester.pumpAndSettle();
    // The new row comes at the top, in sight.
    await tester.enterText(find.byKey(const ValueKey('pc-qty-0')), '2');
    await tester.enterText(find.byKey(const ValueKey('pc-code-0')), 'AB-3');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('oe-save')));
    await tester.pumpAndSettle();

    final (orderId, lines, removed) = repo.editedOrderLines.single;
    expect(orderId, 1);
    expect(removed, [6]);
    // Only what changed is sent: the count of line 5, and the new row.
    expect(lines.length, 2);
    final changed = lines.firstWhere((e) => e['order_line_id'] == 5);
    expect((changed['product_code'], changed['wished_qty']), ('TN-100B', 10));
    final added = lines.firstWhere((e) => e['order_line_id'] == null);
    expect((added['product_code'], added['wished_qty']), ('AB-3', 2));
    expect(find.text('直した 1 件・足した 1 件・外した 1 件'), findsOneWidget);
  });

  testWidgets('a long order opens quickly: only the rows in sight are built, and typing changes only that row', (tester) async {
    final repo = FakeProcurementRepository(orderList: [
      PcOrder(id: 1, orderNo: 'OD-000001', cases: [_case(11, PcStatus.inquiry)], lines: [
        for (var i = 1; i <= 120; i++) PcOrderLine(id: 100 + i, lineNo: i, productCode: 'P-$i', janCode: '49099990000${i % 10}', wished: i),
      ]),
    ]);
    await pumpPc(tester, const OrderDetailScreen(id: 1), repo, size: const Size(1900, 1200));
    await tester.pumpAndSettle();
    await orderTab(tester, 'products');
    // The order shows its first 30 products; the rest on asking.
    await tester.scrollUntilVisible(find.text('残り 90 行を表示'), 500, scrollable: find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first);
    expect(find.text('P-30'), findsWidgets);
    expect(find.text('P-31'), findsNothing);
    await tester.scrollUntilVisible(find.byKey(const ValueKey('order-edit-lines-btn')), -500, scrollable: find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first);
    await tester.ensureVisible(find.byKey(const ValueKey('order-edit-lines-btn')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('order-edit-lines-btn')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('pc-rows')), findsOneWidget);
    expect(find.byKey(const ValueKey('pc-qty-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('pc-qty-119')), findsNothing); // not built until scrolled to
    expect(find.byType(TextField).evaluate().length, lessThan(300));
    await tester.enterText(find.byKey(const ValueKey('pc-qty-1')), '99');
    await tester.tap(find.byKey(const ValueKey('oe-save')));
    await tester.pumpAndSettle();
    final (_, lines, removed) = repo.editedOrderLines.single;
    expect((lines.single['order_line_id'], lines.single['wished_qty']), (102, 99));
    expect(removed, isEmpty);
  });

  testWidgets('saving with nothing changed sends nothing', (tester) async {
    final repo = FakeProcurementRepository(orderList: [_order()]);
    await pumpPc(tester, const OrderDetailScreen(id: 1), repo, size: const Size(1900, 1600));
    await tester.pumpAndSettle();
    await orderTab(tester, 'products');
    await tester.tap(find.byKey(const ValueKey('order-edit-lines-btn')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('oe-save')));
    await tester.pumpAndSettle();
    expect(repo.editedOrderLines, isEmpty);
    expect(find.text('変更はありません'), findsOneWidget);
  });

  testWidgets('an order no longer needed is removed with a reason; it can be put back', (tester) async {
    final repo = FakeProcurementRepository(orderList: [_order(delivered: 0)]);
    await pumpPc(tester, const OrderDetailScreen(id: 1), repo, size: const Size(1900, 1600));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('order-actions')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('order-action-remove')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('order-remove-dialog')), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('order-remove-reason')), '客先がキャンセル');
    await tester.tap(find.byKey(const ValueKey('order-remove-do')));
    await tester.pumpAndSettle();
    expect(repo.removedOrders, [(1, '客先がキャンセル')]);

    // Opened again: said removed, and put back from there.
    final again = FakeProcurementRepository(orderList: [_order(removedAt: DateTime(2026, 12, 10), reason: '客先がキャンセル', delivered: 0)]);
    await pumpPc(tester, const OrderDetailScreen(id: 1), again, size: const Size(1900, 1600));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('order-removed')), findsOneWidget);
    expect(find.text('理由: 客先がキャンセル'), findsOneWidget);
    await orderTab(tester, 'products');
    expect(find.byKey(const ValueKey('order-edit-lines-btn')), findsNothing);
    // The banner is on every tab.
    await tester.tap(find.byKey(const ValueKey('order-restore')));
    await tester.pumpAndSettle();
    expect(again.restoredOrders, [1]);
  });

  testWidgets('an order that goods came for offers no 削除', (tester) async {
    final repo = FakeProcurementRepository(orderList: [_order()]);
    await pumpPc(tester, const OrderDetailScreen(id: 1), repo, size: const Size(1900, 1600));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('order-actions')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('order-action-lines')), findsOneWidget);
    expect(find.byKey(const ValueKey('order-action-remove')), findsNothing);
  });

  testWidgets('each supplier can record any step again, not only the next one', (tester) async {
    final repo = FakeProcurementRepository(orderList: [
      _order(cases: [_case(11, PcStatus.confirmed), _case(12, PcStatus.delivered)]),
    ]);
    await pumpPc(tester, const OrderDetailScreen(id: 1), repo, size: const Size(1900, 1600));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('next-again-hint')), findsOneWidget);
    // Delivered and not paid: still listed, with its other steps.
    expect(find.byKey(const ValueKey('next-more-12')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('next-more-11')));
    await tester.pumpAndSettle();
    for (final k in ['answer', 'reply', 'confirm', 'delivery', 'note']) {
      expect(find.byKey(ValueKey('next-more-11-$k')), findsOneWidget, reason: k);
    }
  });
}
