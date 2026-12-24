// 仕入先ごとの箱 (0319): the same 品番 in another carton from another supplier.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/procurement/domain/carton.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/shipping/domain/house_pl.dart';
import 'package:wms_mobile/features/shipping/domain/own_pl.dart';
import 'package:wms_mobile/features/shipping/domain/pallet_load.dart';
import 'package:wms_mobile/features/shipping/presentation/carton_dialogs.dart';
import 'package:wms_mobile/features/shipping/presentation/shipment_screen.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

final _carton = PcCarton.fromJson(const {
  'pcs': 100, 'l': 40, 'w': 30, 'h': 20, 'kg': 5, 'kg_from': 'pl', 'dims_from': 'pl', 'tare': 0.4,
  'by': [
    {'supplier_id': 1, 'supplier': 'テスト通商', 'pcs': 100, 'l': 41, 'w': 30, 'h': 20, 'kg': 5.1, 'cartons': 7,
     'others': [{'pcs': 50, 'l': 30, 'w': 20, 'h': 20, 'cartons': 1}]},
    {'supplier_id': 2, 'supplier': 'テスト玩具', 'pcs': 240, 'l': 50, 'w': 40, 'h': 30, 'kg': 11, 'cartons': 2},
  ],
});

PcStockLine _stock(int id, int supplier, String name, int free) => PcStockLine(
      caseNo: 'PC-00000$id', free: free, supplierId: supplier, supplierName: name, warehouseId: 1, orderId: 60 + id, orderNo: 'OD-00000$id',
      line: PcLine(id: id, lineNo: 1, name: 'テストペン', productCode: 'TST-1', janCode: '4909999002001', delivered: free, shipped: 0),
    );

PcPackLine _line(int id, int supplier, String name, int qty) =>
    PcPackLine(lineId: id, pallet: 1, qty: qty, label: 'テストペン', productCode: 'TST-1', supplierId: supplier, supplierName: name);

void main() {
  test('a carton is as its supplier sends it', () {
    final two = _carton.forSupplier(2, 'テスト玩具');
    expect((two.pcs, two.l, two.kg, two.tare), (240, 50, 11, 0.4));
    expect(_carton.forSupplier(9, 'ほか').pcs, 100);
    expect(pcCartonsDiffer(_carton.by), isTrue);
    // Measured a little differently, or laid another way: the same carton.
    const a = PcSupplierCarton(pcs: 100, l: 36.5, w: 32, h: 31), b = PcSupplierCarton(pcs: 100, l: 31, w: 31, h: 37);
    expect(a.alike(b), isTrue);
    expect(a.alike(const PcSupplierCarton(pcs: 50, l: 36.5, w: 32, h: 31)), isFalse);
  });

  test('the packing list and the weights go by the supplier of each line', () {
    final lines = [_line(1, 1, 'テスト通商', 200), _line(2, 2, 'テスト玩具', 240)];
    final pl = housePl(lines, {'TST-1': _carton});
    expect([for (final b in pl.boxes) (b.items.single.qty, b.size!.$1)], [(100, 41), (100, 41), (240, 50)]);
    // Of one supplier only: two orders are one lot.
    expect(housePl([_line(1, 1, 'テスト通商', 60), _line(3, 1, 'テスト通商', 40)], {'TST-1': _carton}).cartons, 1);
    final load = pcPalletLoad(lines, '1100×1100mm', {'TST-1': _carton}, const PcPalletSettings(palletKg: 2));
    expect(load.cartons, 3);
    expect(load.loadKg, closeTo(5.1 * 2 + 11, 0.1));
  });

  test('a PL read in is kept by whose goods they were', () {
    final pl = pcReadOwnPl([
      ['箱番号', '品番', '数量', 'サイズ', '重量（kg）'],
      ['1', 'TST-1', '100', '40*30*20', '5'],
      ['2', 'TST-1', '100', '40*30*20', '5'],
      ['3', 'TST-1', '240', '50*40*30', '11'],
    ])!;
    final plan = pcOwnPlPlan(pl, const [(code: 'TST-1', jan: null)], const [[(id: 1, left: 200), (id: 2, left: 240)]]);
    final seen = pcOwnPlSeen(plan, (id) => {'supplier_id': id * 10});
    expect([for (final x in seen) (x['supplier_id'], x['pcs'], x['cartons'])], [(10, 100, 2), (20, 240, 1)]);
    expect([for (final x in pcOwnPlCartons(pl)) (x['supplier_id'], x['pcs'], x['cartons'])], [(null, 100, 2), (null, 240, 1)]);
  });

  testWidgets('箱の情報: a row for each supplier, the other carton in amber, kept for that supplier', (tester) async {
    final repo = FakeProcurementRepository()..cartons = {'TST-1': _carton};
    await pumpPc(
        tester,
        Scaffold(
          body: Builder(
            builder: (c) => TextButton(
              onPressed: () => pcCartonDialog(c, repo, const [
                (code: 'TST-1', name: 'テストペン', weightG: null, maker: null, supplierId: 1, supplier: 'テスト通商'),
                (code: 'TST-1', name: 'テストペン', weightG: null, maker: null, supplierId: 2, supplier: 'テスト玩具'),
              ]),
              child: const Text('open'),
            ),
          ),
        ),
        repo,
        size: const Size(1400, 900));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    String text(String k) => tester.widget<Text>(find.descendant(of: find.byKey(ValueKey(k)), matching: find.byType(Text))).textSpan!.toPlainText();
    expect(text('cb-by-0'), 'テスト通商　仕入先で箱が違う: テスト玩具 240個・50×40×30');
    expect(text('cb-by-1'), 'テスト玩具　仕入先で箱が違う: テスト通商 100個・41×30×20');
    expect(find.text('テスト玩具の過去のPL（2箱）'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('cb-pcs-1')), '200');
    await tester.tap(find.byKey(const ValueKey('cb-save')));
    await tester.pumpAndSettle();
    expect([for (final x in repo.cartonsLearnt) (x['code'], x['supplier_id'], x['pcs'], x['l'])], [('TST-1', 2, 200, 50.0)]);
  });

  testWidgets('on the pallet: said only where the suppliers differ', (tester) async {
    final repo = FakeProcurementRepository(stockLines: [_stock(1, 1, 'テスト通商', 200), _stock(2, 2, 'テスト玩具', 240)])
      ..cartons = {'TST-1': _carton};
    await pumpPc(tester, const ShipmentScreen(), repo, size: const Size(1300, 2200));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('stock-add-1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('pack-by-1-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('pack-by-2-1')), findsOneWidget);
    // 200 of the one (2 cartons) and 240 of the other (1), not 5 cartons.
    expect(find.textContaining('約3箱'), findsOneWidget);
  });
}
