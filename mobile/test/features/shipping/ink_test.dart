import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/procurement/domain/carton.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/shipping/presentation/shipment_screen.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

PcStockLine _line(int id, String code) => PcStockLine(
    caseNo: 'PC-1',
    free: 100,
    orderId: 31,
    orderNo: 'OD-1',
    warehouseId: 1,
    line: PcLine(id: id, lineNo: id, name: '商品$code', productCode: code, delivered: 100, shipped: 0));

void main() {
  test('the Description says the ink of a pen, not of a refill', () {
    expect(const PcPenInk(applies: true, need: true, ink: 'oil').over('Ballpoint Pen'), 'Ballpoint Pen (Oil-based)');
    expect(const PcPenInk(applies: true, need: true, ink: 'other').over('Marker'), 'Marker');
    expect(const PcPenInk(applies: true, ink: 'oil').over('Ballpoint Refill'), 'Ballpoint Refill');
    expect(const PcPenInk().over('Eraser'), 'Eraser');
  });

  // 水性・油性 (0320): asked of the pens packed, those not known first; kept.
  testWidgets('the pens whose ink is not known are chosen from the PL menu', (tester) async {
    final repo = FakeProcurementRepository(stockLines: [_line(11, 'GEL-1'), _line(12, 'PEN-1'), _line(13, 'ERA-1')])
      ..inkOf = const {
        'GEL-1': PcPenInk(applies: true, need: true, ink: 'water', how: 'name'),
        'PEN-1': PcPenInk(applies: true, need: true),
        'ERA-1': PcPenInk(),
      };
    await pumpPc(tester, const ShipmentScreen(), repo, size: const Size(1500, 2600));
    await tester.pumpAndSettle();
    for (final id in [11, 12, 13]) {
      await tester.ensureVisible(find.byKey(ValueKey('stock-add-$id')));
      await tester.tap(find.byKey(ValueKey('stock-add-$id')));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.byKey(const ValueKey('packing-menu')));
    await tester.pumpAndSettle();
    expect(find.text('水性・油性を確認（未確認 1）'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('packing-inks')));
    await tester.pumpAndSettle();
    // SHOT
    expect(find.byKey(const ValueKey('ink-ERA-1')), findsNothing);
    expect(tester.getTopLeft(find.byKey(const ValueKey('ink-PEN-1'))).dy, lessThan(tester.getTopLeft(find.byKey(const ValueKey('ink-GEL-1'))).dy));
    await tester.tap(find.byKey(const ValueKey('ink-PEN-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('油性').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('ink-save')));
    await tester.pumpAndSettle();
    expect(repo.inksSet, [
      {'PEN-1': 'oil'}
    ]);
    await tester.tap(find.byKey(const ValueKey('packing-menu')));
    await tester.pumpAndSettle();
    expect(find.text('水性・油性を確認'), findsOneWidget);
  });
}
