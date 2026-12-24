import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/core/export/xlsx.dart';
import 'package:wms_mobile/features/procurement/data/shipment_docs.dart';
import 'package:wms_mobile/features/procurement/domain/carton.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/procurement/presentation/pc_ui.dart';
import 'package:wms_mobile/features/settings/presentation/settings_screen.dart';
import 'package:wms_mobile/features/shipping/domain/pallet_load.dart';
import 'package:wms_mobile/features/shipping/presentation/shipment_screen.dart';
import 'package:wms_mobile/l10n/app_localizations_ja.dart';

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
    expect((_kg(tester, 1), _kg(tester, 2)), ('25.5', ''));
    expect(find.text('荷物 約3箱 23 kg ＋ パレット・ラップ 2.5 kg'), findsOneWidget);
    expect(_freight(tester), '23.0 kg');
    expect(find.text('1個の重さが未登録の商品 1 件は、箱の情報からの見積もりです'), findsOneWidget);

    // The pen moved to pallet 2.
    Future<void> move(int to) async {
      await tester.tap(find.descendant(of: find.byKey(const ValueKey('pallet-1')), matching: find.byType(DropdownButton<int>)).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('パレット $to').last);
      await tester.pumpAndSettle();
    }

    await move(2);
    expect((_kg(tester, 1), _kg(tester, 2)), ('15.8', '12.2'));
    expect(_freight(tester), '23.0 kg');
    expect(find.text('パレット込み 28.0 kg'), findsOneWidget);

    // Put in by hand: kept, the reckoned one said, and gone back to.
    await tester.enterText(find.byKey(const ValueKey('pallet-kg-2')), '20');
    await tester.pumpAndSettle();
    expect(find.text('手で入れた重さ（計算では 12.2 kg）'), findsOneWidget);
    expect(_freight(tester), '30.8 kg');
    await tester.tap(find.byKey(const ValueKey('pallet-reckon-2')));
    await tester.pumpAndSettle();
    expect((_kg(tester, 2), _freight(tester)), ('12.2', '23.0 kg'));

    await tester.tap(find.byKey(const ValueKey('shipment-save')));
    await tester.pumpAndSettle();
    expect(repo.savedShipments.single['pallets'], [
      {'pallet_no': 1, 'size': '1100×1100mm', 'weight_kg': 15.8, 'note': null, 'tare_kg': 2.5, 'kg_set': false},
      {'pallet_no': 2, 'size': '1100×1100mm', 'weight_kg': 12.2, 'note': null, 'tare_kg': 2.5, 'kg_set': false},
    ]);
  });

  test('a pallet as kept: weights of before are left as they were; the packing list charges without the pallet', () {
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
    expect((s.palletsKg, s.freightKg), (33.5, 31.0));
    final cells = [
      for (final row in packingListSheet(AppLocalizationsJa(), s).rows)
        for (final c in row)
          if (c?.value case final XlsxFormula f) f.formula
    ];
    expect(cells, containsAll([matches(r'^F\d+-2\.5$'), matches(r'^MAX\(F\d+,K\d+\)$')]));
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
