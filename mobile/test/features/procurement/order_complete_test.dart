import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/procurement/domain/order.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/procurement/presentation/order_complete.dart';
import 'package:wms_mobile/features/procurement/presentation/order_detail_screen.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

// 取引を最後まで (0266): what did not come cancelled, then the order completed.
PcOrder _order({required int confirmed, required int delivered, required int shipped, String shipment = 'planned'}) => PcOrder(
      id: 1,
      orderNo: 'OD-000001',
      cases: [
        PcCase(id: 11, caseNo: 'PC-000011', status: PcStatus.confirmed, supplierName: '仕入先A', lines: [
          PcLine(id: 101, lineNo: 1, productCode: 'ZZ-1', name: '商品A', confirmed: confirmed, delivered: delivered, shipped: shipped),
          const PcLine(id: 102, lineNo: 2, productCode: 'ZZ-2', name: '商品B', confirmed: 5, delivered: 5, shipped: 5),
        ]),
      ],
      shipments: [PcShipment(id: 7, shipNo: 'SH-000007', status: shipment)],
    );

void main() {
  test('the lines still waited for, and when the order can be completed', () {
    final waiting = _order(confirmed: 10, delivered: 6, shipped: 6);
    expect(pcUndelivered(waiting).single.$2.map((x) => x.id), [101]);
    expect(pcOrderCompletable(waiting), isFalse);
    // The 4 that did not come cancelled (確定 10 → 6): all shipped once the shipment goes.
    expect(pcUndelivered(_order(confirmed: 6, delivered: 6, shipped: 6)), isEmpty);
    expect(pcOrderCompletable(_order(confirmed: 6, delivered: 6, shipped: 6)), isFalse);
    expect(pcOrderCompletable(_order(confirmed: 6, delivered: 6, shipped: 6, shipment: 'shipped')), isTrue);
  });

  testWidgets('what did not come is cancelled from the order (its rest at first, with why)', (tester) async {
    final repo = FakeProcurementRepository(orderList: [_order(confirmed: 10, delivered: 6, shipped: 6)]);
    await pumpPc(tester, const OrderDetailScreen(id: 1), repo, size: const Size(1600, 1400));
    expect(find.byKey(const ValueKey('order-undelivered')), findsOneWidget);
    expect(find.textContaining('確定 10・納品 6・残り 4'), findsOneWidget);
    expect(find.byKey(const ValueKey('order-completable')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('order-cancel-rest-11')));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(find.byKey(const ValueKey('cancel-qty-101'))).controller!.text, '4');
    await tester.enterText(find.byKey(const ValueKey('cancel-note')), '期限内に納品できず');
    await tester.tap(find.byKey(const ValueKey('cancel-go')));
    await tester.pumpAndSettle();
    final (caseId, lines, note) = repo.cancelled.single;
    expect([caseId, ...lines, note], [11, (101, 4), '期限内に納品できず']);
  });

  testWidgets('all shipped or cancelled: the order is completed with one press', (tester) async {
    final repo = FakeProcurementRepository(orderList: [_order(confirmed: 6, delivered: 6, shipped: 6, shipment: 'shipped')]);
    await pumpPc(tester, const OrderDetailScreen(id: 1), repo, size: const Size(1600, 1400));
    expect(find.byKey(const ValueKey('order-undelivered')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('order-complete')));
    await tester.pumpAndSettle();
    expect(find.text('この取引を完了にしました'), findsOneWidget);
  });
}
