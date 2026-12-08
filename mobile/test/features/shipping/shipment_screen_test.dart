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

  testWidgets('a 品番 scanned in the search goes onto the pallet; English names filled', (tester) async {
    final repo = FakeProcurementRepository(stockLines: const [
      PcStockLine(
        line: PcLine(id: 11, lineNo: 1, janCode: '4909999000014', productCode: 'TN-1', name: '商品A', maker: 'M', delivered: 10),
        caseNo: 'PC-000001',
        free: 10,
        warehouseId: 1,
      ),
      PcStockLine(
        line: PcLine(id: 12, lineNo: 2, productCode: 'TN-2', name: '商品B', delivered: 5, nameEn: 'Notebook'),
        caseNo: 'PC-000001',
        free: 5,
        warehouseId: 1,
      ),
    ]);
    await pumpPc(tester, const ShipmentScreen(), repo);
    await tester.enterText(find.byKey(const ValueKey('stock-search')), 'tn1');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('残 0'), findsOneWidget);
    expect(find.textContaining('商品A を 10 パレット 1 に積みました'), findsOneWidget);
    // A code that names nothing loads nothing.
    await tester.enterText(find.byKey(const ValueKey('stock-search')), '4909999000099');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.enterText(find.byKey(const ValueKey('stock-search')), '');
    await tester.pump();
    expect(find.text('残 5'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('shipment-english')));
    await tester.pumpAndSettle();
    expect(repo.askedEnglish, ['M 商品A']);
    expect(repo.namesEn, {11: 'EN M 商品A'});
  });

  testWidgets('the weights: carried from the stock, totalled, and the unknown looked up', (tester) async {
    final repo = FakeProcurementRepository(stockLines: const [
      PcStockLine(
        line: PcLine(id: 11, lineNo: 1, productCode: 'TN-1', name: '商品A', delivered: 10, unitWeightG: 250, weightSource: 'catalog'),
        caseNo: 'PC-000001',
        free: 10,
        warehouseId: 1,
      ),
      PcStockLine(
        line: PcLine(id: 12, lineNo: 2, productCode: 'TN-2', name: '商品B', delivered: 4),
        caseNo: 'PC-000001',
        free: 4,
        warehouseId: 1,
      ),
    ])
      ..found = {'TN-2': const PcFoundJan(jan: '4909999000021', weightG: 500, sources: {'weight': 'web'})};
    await pumpPc(tester, const ShipmentScreen(), repo, size: const Size(1500, 1600));
    await tester.enterText(find.byKey(const ValueKey('stock-qty-11')), '10');
    await tester.tap(find.byKey(const ValueKey('stock-add-11')));
    await tester.enterText(find.byKey(const ValueKey('stock-qty-12')), '4');
    await tester.tap(find.byKey(const ValueKey('stock-add-12')));
    await tester.pump();
    final w = find.byKey(const ValueKey('ship-weights'));
    expect(find.descendant(of: w, matching: find.text('商品重量 合計: 2.50 kg')), findsOneWidget);
    expect(find.descendant(of: w, matching: find.text('重量不明 1行')), findsOneWidget);
    expect(find.textContaining('250g × 10 = 2.50 kg'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('ship-find-weights')));
    await tester.pumpAndSettle();
    expect(repo.findRounds.single, ['TN-2']);
    expect(find.descendant(of: w, matching: find.text('商品重量 合計: 4.50 kg')), findsOneWidget);
    expect(find.byKey(const ValueKey('ship-find-weights')), findsNothing);
    expect(find.text('重量が分かりました: 1 / 1行'), findsOneWidget);
  });
}
