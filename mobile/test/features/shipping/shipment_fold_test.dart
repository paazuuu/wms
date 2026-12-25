import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/procurement/presentation/pc_ui.dart';
import 'package:wms_mobile/features/shipping/presentation/shipment_screen.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

final _stock = [
  for (var i = 1; i <= 25; i++)
    PcStockLine(
        caseNo: 'PC-1',
        free: 100,
        orderId: 31,
        orderNo: 'OD-1',
        warehouseId: 1,
        line: PcLine(id: i, lineNo: i, name: 'テスト商品 $i', productCode: 'TEST-$i', delivered: 100, shipped: 0, unitWeightG: 10)),
];

PcShipment _ship(String status) => PcShipment(
      id: 5,
      shipNo: 'SH-000005',
      status: status,
      warehouseId: 1,
      shippedOn: DateTime(2026, 12, 20),
      pallets: const [PcPallet(no: 1), PcPallet(no: 2)],
      lines: [
        for (var i = 1; i <= 12; i++)
          PcPackLine(lineId: i, pallet: i <= 6 ? 1 : 2, qty: 100, label: 'テスト商品 $i', productCode: 'TEST-$i', nameEn: 'Pen', unitWeightG: 10),
      ],
    );

void main() {
  const small = Size(1280, 680);
  double top(WidgetTester t, String k) => t.getTopLeft(find.byKey(ValueKey(k))).dy;

  testWidgets('a new shipment opens on what to pack; packed, it stays with the pallets under it', (tester) async {
    await pumpPc(tester, const ShipmentScreen(), FakeProcurementRepository(stockLines: _stock), size: small);
    expect(find.byKey(const ValueKey('panel-body-stock')), findsOneWidget);
    // Five products and more to choose from at once, the search over them.
    expect(top(tester, 'stock-search'), lessThan(280));
    expect(top(tester, 'stock-add-5'), lessThan(small.height));
    await tester.tap(find.byKey(const ValueKey('stock-add-1')));
    await tester.pumpAndSettle();
    expect(find.text('在庫から積む（残り 24 商品）'), findsOneWidget);
    expect(find.byKey(const ValueKey('panel-body-stock')), findsOneWidget);
    expect(top(tester, 'pallet-1'), lessThan(small.height - 80));
    expect(tester.takeException(), isNull);
  });

  testWidgets('one made before: the pallets first, the rest folded; the weight to pay for in sight', (tester) async {
    await pumpPc(tester, const ShipmentScreen(id: 5), FakeProcurementRepository(stockLines: _stock, shipmentList: [_ship('planned')]), size: small);
    expect(find.byWidgetPredicate((w) => w.key.toString().contains('panel-body-')), findsNothing);
    // Under the one line that says by product or by carton.
    // One small line of it says where the pallets' weight is set (0323).
    expect(top(tester, 'pallet-1'), lessThan(320));
    expect(top(tester, 'pick-5-1'), lessThan(small.height));
    expect(top(tester, 'freight-kg'), lessThan(200));
    // One part at a time.
    await openPanel(tester, 'header');
    await openPanel(tester, 'papers');
    expect(find.byKey(const ValueKey('panel-body-header')), findsNothing);
    expect(top(tester, 'pallet-1'), lessThan(small.height));
  });

  testWidgets('shipped, without the 輸出許可通知書: said on the button itself', (tester) async {
    await pumpPc(tester, const ShipmentScreen(id: 5), FakeProcurementRepository(shipmentList: [_ship('shipped')]), size: small);
    expect(find.text('輸出許可通知書がまだ'), findsOneWidget);
    expect(find.byKey(const ValueKey('panel-stock')), findsNothing);
    expect(find.byKey(const ValueKey('panel-ai')), findsNothing);
    await openPanel(tester, 'papers');
    expect(find.byKey(const ValueKey('shipment-permit-missing')), findsOneWidget);
    expect(find.byKey(const ValueKey('papers-menu')), findsOneWidget);
  });

  testWidgets('the warehouse, on a phone: no INV, nothing runs over the edge', (tester) async {
    await pumpPc(tester, const ShipmentScreen(id: 5), FakeProcurementRepository(stockLines: _stock, shipmentList: [_ship('planned')]),
        size: const Size(390, 800), rights: const PcRights(receive: true, ship: true));
    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('invoice-menu')), findsNothing);
    await openPanel(tester, 'stock');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
