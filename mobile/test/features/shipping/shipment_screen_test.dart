import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/shipping/presentation/shipment_screen.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

void main() {
  testWidgets('stock put on two pallets, saved and shipped', (tester) async {
    final repo = FakeProcurementRepository(stockLines: const [
      PcStockLine(
        line: PcLine(id: 11, lineNo: 1, janCode: '4909999000014', name: '商品A', delivered: 75, shipped: 20),
        caseNo: 'PC-000001',
        free: 55,
        classCode: 'AB12',
        warehouseId: 1,
      ),
    ]);
    await pumpPc(tester, const ShipmentScreen(), repo);
    expect(find.text('商品A'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('stock-qty-11')), '30');
    await tester.tap(find.byKey(const ValueKey('stock-add-11')));
    await tester.pump();
    expect(find.text('残 25'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('pallet-add')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('stock-add-11')));
    await tester.pump();
    expect(find.text('残 0'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('shipment-dest')), '大阪センター');
    await tester.tap(find.byKey(const ValueKey('shipment-ship')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('ship-confirm')));
    await tester.pumpAndSettle();
    final p = repo.savedShipments.single;
    expect(p['warehouse_id'], 1);
    expect(p['destination'], '大阪センター');
    expect(p['lines'], [
      {'line_id': 11, 'pallet_no': 1, 'qty': 30},
      {'line_id': 11, 'pallet_no': 2, 'qty': 25},
    ]);
    expect((p['pallets'] as List).length, 2);
    expect(repo.shipped.single.$1, 7);
  });
}
