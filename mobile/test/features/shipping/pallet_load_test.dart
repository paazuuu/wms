import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/procurement/domain/carton.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/procurement/presentation/pc_ui.dart';
import 'package:wms_mobile/features/settings/presentation/settings_screen.dart';
import 'package:wms_mobile/features/shipping/domain/pallet_load.dart';
import 'package:wms_mobile/features/shipping/presentation/shipment_screen.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

/// A pen weighed by its carton (12 kg of 500), refills one by one (5 g).
const _pen = PcCarton(pcs: 500, l: 35, w: 25, h: 20, kg: 12, tare: 0.5);
const _refill = PcCarton(pcs: 2000, l: 30, w: 20, h: 15, tare: 0.4);
const _set = PcPalletSettings(palletKg: 2);

PcStockLine _line(int id, String code, int qty, {double? g}) => PcStockLine(
    caseNo: 'PC-1', free: qty, orderId: 31, orderNo: 'OD-1', warehouseId: 1, line: PcLine(id: id, lineNo: id, name: '商品$code', productCode: code, delivered: qty, shipped: 0, unitWeightG: g));

String _kg(WidgetTester tester, int no) =>
    tester.widget<TextFormField>(find.byKey(ValueKey('pallet-kg-$no'))).controller!.text;
String _freight(WidgetTester tester) => tester.widget<Text>(find.byKey(const ValueKey('freight-kg'))).data!;

void main() {
  test('a line weighs its pieces and cartons; else by its carton, part full; else by a typical one', () {
    final pen = pcLineLoad(400, carton: _pen, set: _set);
    expect((pen.cartons, pen.kg.toStringAsFixed(2), pen.from), (1, '9.70', PcLoadFrom.carton));
    final refill = pcLineLoad(2500, weightG: 5, carton: _refill, set: _set);
    expect((refill.cartons, refill.kg.toStringAsFixed(2), refill.from), (2, '13.30', PcLoadFrom.piece));
    final none = pcLineLoad(450, set: _set);
    expect((none.cartons, none.kg, none.from), (3, 15.0, PcLoadFrom.typical));
    // A carton sent as it is has no pallet to count.
    expect(pcPalletBaseKg('1100×1100mm', _set), 2.5);
    expect(pcPalletBaseKg('56*38*33.5', _set), 0);
  });

  testWidgets('a product moved to another pallet takes its weight along; freight is the total without the pallets', (tester) async {
    final repo = FakeProcurementRepository(stockLines: [_line(11, 'PEN', 400), _line(12, 'REF', 2500, g: 5)])
      ..pallet = _set
      ..cartons = {'PEN': _pen, 'REF': _refill};
    await pumpPc(tester, const ShipmentScreen(), repo, size: const Size(1500, 2600));
    await tester.pumpAndSettle();
    for (final id in [11, 12]) {
      final add = find.byKey(ValueKey('stock-add-$id'));
      await tester.ensureVisible(add);
      await tester.tap(add);
      await tester.pumpAndSettle();
    }
    await tester.tap(find.byKey(const ValueKey('pallet-add')));
    await tester.pumpAndSettle();
    expect((_kg(tester, 1), _kg(tester, 2)), ('25.1', ''));
    expect(find.text('荷物 約2箱 22.6 kg ＋ パレット・ラップ 2.5 kg'), findsOneWidget);
    // Two cartons, what is left of the two in one: as the PL has them.
    expect(_freight(tester), '22.6 kg');
    await openPanel(tester, 'weight');
    expect(find.text('1個の重さが未登録の商品 1 件は、箱の情報からの見積もりです'), findsOneWidget);

    // The pen moved to pallet 2.
    Future<void> move(int to) async {
      await tester.tap(find.descendant(of: find.byKey(const ValueKey('pallet-1')), matching: find.byType(DropdownButton<int>)).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('パレット $to').last);
      await tester.pumpAndSettle();
    }

    await move(2);
    expect((_kg(tester, 1), _kg(tester, 2)), ('15.5', '12.1'));
    expect(_freight(tester), '22.6 kg');
    expect(find.text('パレット込み 27.6 kg'), findsOneWidget);
    // The total with the pallets, when chosen (0323), and back.
    expect(find.textContaining('パレット1枚 2 kg ＋ ラップ 0.5 kg'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('freight-with-pallets')));
    await tester.pumpAndSettle();
    expect(_freight(tester), '27.6 kg');
    expect(find.text('総重量（パレット込み）'), findsOneWidget);
    expect(find.text('パレットを除くと 22.6 kg'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('freight-with-pallets')));
    await tester.pumpAndSettle();
    expect(_freight(tester), '22.6 kg');

    // Put in by hand: kept, the reckoned one said, and gone back to.
    await tester.enterText(find.byKey(const ValueKey('pallet-kg-2')), '20');
    await tester.pumpAndSettle();
    expect(find.text('手で入れた重さ（計算では 12.1 kg）'), findsOneWidget);
    expect(_freight(tester), '30.5 kg');
    await tester.tap(find.byKey(const ValueKey('pallet-reckon-2')));
    await tester.pumpAndSettle();
    expect((_kg(tester, 2), _freight(tester)), ('12.1', '22.6 kg'));

    await tester.tap(find.byKey(const ValueKey('shipment-save')));
    await tester.pumpAndSettle();
    expect(repo.savedShipments.single['pallets'], [
      {'pallet_no': 1, 'size': '1100×1100mm', 'weight_kg': 15.5, 'note': null, 'tare_kg': 2.5, 'kg_set': false},
      {'pallet_no': 2, 'size': '1100×1100mm', 'weight_kg': 12.1, 'note': null, 'tare_kg': 2.5, 'kg_set': false},
    ]);
  });

  testWidgets('several products chosen are moved to another pallet at once; a line already there becomes one row', (tester) async {
    final repo = FakeProcurementRepository(stockLines: [_line(11, 'PEN', 400), _line(12, 'REF', 2500, g: 5), _line(13, 'ZED', 100, g: 5)])
      ..pallet = _set
      ..cartons = {'PEN': _pen, 'REF': _refill};
    await pumpPc(tester, const ShipmentScreen(), repo, size: const Size(1500, 2600));
    await tester.pumpAndSettle();
    Future<void> tap(String key) async {
      final f = find.byKey(ValueKey(key));
      await tester.ensureVisible(f);
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    for (final id in [11, 12, 13]) {
      await tap('stock-add-$id');
    }
    expect(find.byKey(const ValueKey('move-bar')), findsNothing);
    final before = _freight(tester);
    await tap('pick-11-1');
    await tap('pick-12-1');
    expect(find.text('2 商品を選択中'), findsOneWidget);
    await tap('move-to');
    await tap('move-to-new');
    expect(find.byKey(const ValueKey('move-bar')), findsNothing);
    expect(find.descendant(of: find.byKey(const ValueKey('pallet-2')), matching: find.byType(DropdownButton<int>)), findsNWidgets(2));
    // The weight to pay for is the same whichever pallet they are on.
    expect(_freight(tester), before);
    // All of pallet 2 back onto 1.
    await tap('pick-all-2');
    await tap('move-to');
    await tap('move-to-1');
    await tap('shipment-save');
    expect([for (final x in repo.savedShipments.single['lines'] as List) (x as Map)['pallet_no']], everyElement(1));
    expect((repo.savedShipments.single['lines'] as List).length, 3);
  });

  test('a pallet as kept: weights of before are left as they were; freight is without the pallet', () {
    expect(PcPallet.fromJson(const {'pallet_no': 1, 'weight_kg': 9}).typed, isTrue);
    expect(PcPallet.fromJson(const {'pallet_no': 1}).typed, isFalse);
    expect(PcPallet.fromJson(const {'pallet_no': 1, 'weight_kg': 9, 'kg_set': false}).typed, isFalse);
    const s = PcShipment(
      id: 9,
      shipNo: 'SH-000009',
      status: 'planned',
      pallets: [PcPallet(no: 1, size: '1100×1100mm', weightKg: 25.5, tareKg: 2.5), PcPallet(no: 2, size: '30*20*10', weightKg: 8)],
      lines: [
        PcPackLine(lineId: 1, pallet: 1, qty: 400, label: 'ペン', nameEn: 'Pen'),
        PcPackLine(lineId: 2, pallet: 2, qty: 10, label: '替芯', nameEn: 'Refill'),
      ],
    );
    expect((s.palletsKg, s.freightKg, s.totalKg), (33.5, 31.0, 31.0));
    final w = PcShipment.fromJson(const {
      'id': 9,
      'weight_with_pallets': true,
      'pallets': [
        {'pallet_no': 1, 'weight_kg': 25.5, 'tare_kg': 2.5},
      ],
    });
    expect((w.withPallets, w.totalKg), (true, 25.5));
  });

  testWidgets('システム設定: the usual pallet, and the kinds of carton kept, added and no longer used', (tester) async {
    final repo = FakeProcurementRepository()
      ..cartonKinds = [
        PcCartonType.fromJson(const {'id': 3, 'name': '100サイズ', 'length_cm': 40, 'width_cm': 30, 'height_cm': 30, 'empty_weight_g': 400, 'max_load_kg': 20}),
        PcCartonType.fromJson(const {'id': 4, 'name': '120サイズ', 'length_cm': 50, 'width_cm': 40, 'height_cm': 30, 'empty_weight_g': 0}),
      ];
    await pumpPc(tester, const Scaffold(body: SettingsScreen()), repo, rights: const PcRights(admin: true), size: const Size(1300, 1400));
    await tester.pumpAndSettle();
    expect(find.text('いつも使うパレット: 1100×1100mm'), findsOneWidget);
    expect(find.text('登録した段ボール: 2 種類'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('set-cartons')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('ct-kg-0')), '0.45');
    await tester.tap(find.byKey(const ValueKey('ct-remove-1')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('ct-add')));
    await tester.pump();
    await tester.enterText(find.byKey(const ValueKey('ct-name-1')), '定番');
    await tester.tap(find.byKey(const ValueKey('ct-save')));
    await tester.pumpAndSettle();
    expect(find.text('名前と縦・横・高さを入れてください'), findsOneWidget);
    for (final (k, v) in [('l', '48'), ('w', '27'), ('h', '23')]) {
      await tester.enterText(find.byKey(ValueKey('ct-$k-1')), v);
    }
    await tester.tap(find.byKey(const ValueKey('ct-save')));
    await tester.pumpAndSettle();
    final sent = [for (final (x, active) in repo.cartonKindsSaved) x.toJson(active: active)];
    expect([for (final j in sent) (j['id'], j['name'], j['empty_weight_g'], j['status'], j['max_load_kg'])], [
      (3, '100サイズ', 450, 'active', 20),
      (null, '定番', 0, 'active', null),
      (4, '120サイズ', 0, 'inactive', null),
    ]);
  });
}
