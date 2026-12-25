import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/core/export/xlsx.dart';
import 'package:wms_mobile/features/procurement/domain/carton.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/procurement/presentation/pc_ui.dart';
import 'package:wms_mobile/features/shipping/data/carton_place_xlsx.dart';
import 'package:wms_mobile/features/shipping/domain/carton_place.dart';
import 'package:wms_mobile/features/shipping/domain/house_pl.dart';
import 'package:wms_mobile/features/shipping/domain/pallet_load.dart';
import 'package:wms_mobile/features/shipping/domain/pallet_stack.dart';
import 'package:wms_mobile/features/shipping/presentation/shipment_screen.dart';
import 'package:wms_mobile/l10n/app_localizations_ja.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

const _facts = {
  'TEST-1': PcCarton(pcs: 100, l: 40, w: 30, h: 20, tare: 0.4),
  'TEST-2': PcCarton(pcs: 50, l: 40, w: 30, h: 20, tare: 0.4),
};

PcPackLine _l(int id, String code, int qty, {int pallet = 1}) =>
    PcPackLine(lineId: id, pallet: pallet, qty: qty, caseNo: 'PC-1', label: 'テスト商品 $code', productCode: code, nameEn: 'Pen', unitWeightG: 10);

Map<int, int> _sum(List<PcPackLine> xs) {
  final by = <int, int>{};
  for (final x in xs) {
    by[x.pallet] = (by[x.pallet] ?? 0) + x.qty;
  }
  return by;
}

void main() {
  test('the numbers stay whichever pallet the goods are on, in whatever order', () {
    final a = housePl([_l(1, 'TEST-1', 200), _l(2, 'TEST-2', 50)], _facts);
    final b = housePl([_l(2, 'TEST-2', 50), _l(1, 'TEST-1', 100, pallet: 3), _l(1, 'TEST-1', 100)], _facts);
    String said(HousePl p) => [for (final x in p.boxes) (x.no, x.items.single.line.productCode, x.items.single.qty)].toString();
    expect(said(a), said(b));
  });

  test('a carton put on a pallet takes its pieces there; the like ones stay by their numbers', () {
    // Two orders of one product: a carton holds both.
    var lines = [_l(1, 'TEST-1', 150), _l(2, 'TEST-1', 250), _l(3, 'TEST-2', 60)];
    var places = placeCartons(housePl(lines, _facts), const {});
    expect([for (final c in places) (c.box.no, c.pallet)], [(1, 1), (2, 1), (3, 1), (4, 1), (5, 1), (6, 1)]);
    // Number 2 only, and the mixed-in rest.
    final to = {places[1]: 2, places[5]: 2};
    final kept = {...cartonPalletsOf(places), for (final e in to.entries) e.key.key: e.value};
    lines = moveCartons(lines, to);
    expect(_sum(lines), {1: 350, 2: 110});
    expect(lines.fold(0, (a, x) => a + (x.lineId == 1 ? x.qty : 0)), 150);
    places = placeCartons(housePl(lines, _facts), kept);
    expect([for (final c in places) (c.box.no, c.pallet)], [(1, 1), (2, 2), (3, 1), (4, 1), (5, 1), (6, 2)]);
    // Another product packed since: the numbers move on, the places do not.
    lines = [_l(0, 'TEST-2', 50), ...lines];
    places = placeCartons(housePl(lines, _facts), kept);
    expect(places.where((c) => c.box.items.first.line.productCode == 'TEST-1').map((c) => c.pallet), [1, 2, 1, 1]);
    // Moved by product since: what was kept no longer holds, and is not used.
    places = placeCartons(housePl([_l(1, 'TEST-1', 400, pallet: 3)], _facts), kept);
    expect({for (final c in places) c.pallet}, {3});
  });

  test('a carton whose pieces are on two pallets is told, and put on the one with most', () {
    var lines = [_l(1, 'TEST-1', 130), _l(1, 'TEST-1', 70, pallet: 2)];
    var places = placeCartons(housePl(lines, _facts), const {});
    expect([for (final c in places) (c.pallet, c.split)], [(1, false), (2, true)]);
    expect(places[1].pallets, [1, 2]);
    lines = moveCartons(lines, {places[1]: places[1].pallet});
    expect(_sum(lines), {1: 100, 2: 100});
    places = placeCartons(housePl(lines, _facts), const {});
    expect(places.any((c) => c.split), isFalse);
  });

  test('what a pallet holds is by the cartons of the PL: what is left of several products is one carton', () {
    const set = PcPalletSettings(palletKg: 2);
    final facts = {for (var i = 1; i <= 6; i++) 'T-$i': const PcCarton(pcs: 100, l: 40, w: 30, h: 20, kg: 5.4, tare: 0.4)};
    // Six products, 10 pieces of each, and one full carton (weighed 5.4 kg).
    final lines = [for (var i = 1; i <= 6; i++) _l(i, 'T-$i', i == 1 ? 110 : 10, pallet: i == 6 ? 2 : 1)];
    final pl = housePl(lines, facts);
    final places = placeCartons(pl, const {});
    PcPalletLoad on(int no) => palletLoadOf(
        places, no, '1100×1100mm', set, pcPalletLoad(lines.where((e) => e.pallet == no), '1100×1100mm', facts, set));
    // By the lines it would be seven cartons.
    expect(pcPalletLoad(lines, null, facts, set).cartons, 7);
    expect((on(1).cartons, on(2).cartons), (2, 0));
    expect(on(1).loadKg + on(2).loadKg, closeTo(pl.kg, 0.11));
    expect(on(1).m3 + on(2).m3, closeTo(pl.m3, 0.0001));
  });

  test('the weights of a packing the AI made before are reckoned while it is planned; those put in by hand stay', () {
    PcPallet of(String status, Object? proposal, Object? set) => PcShipment.fromJson({
          'id': 1, 'ship_no': 'SH-1', 'status': status, 'packing_proposal_id': proposal,
          'pallets': [{'pallet_no': 1, 'weight_kg': 296, 'kg_set': set}],
        }).pallets.single;
    expect(of('planned', 3, null).typed, isFalse);
    expect([of('planned', null, null), of('planned', 3, true), of('shipped', 3, null)].map((p) => p.typed), everyElement(isTrue));
  });

  test('the numbers, written and read', () {
    expect(cartonNos([3, 1, 2, 7]), '1-3, 7');
    expect(cartonNosFrom('1〜3、７'), {1, 2, 3, 7});
    expect(cartonNosFrom('1 - 3 5'), {1, 2, 3, 5});
    expect(cartonNosFrom('3-1'), isNull);
    expect(cartonNosFrom('abc'), isNull);
    expect(cartonNosFrom(' '), isNull);
  });

  test('the sheet for our own use: pallet by pallet', () {
    final lines = [_l(1, 'TEST-1', 200), _l(2, 'TEST-2', 50, pallet: 2), _l(4, 'TEST-9', 7, pallet: 2)];
    final s = PcShipment(id: 5, shipNo: 'SH-000005', status: 'planned', lines: lines, pallets: const [PcPallet(no: 1, size: '1100×1100mm'), PcPallet(no: 2)]);
    final rows = readXlsxSheets(buildCartonPalletXlsx(AppLocalizationsJa(), s, placeCartons(housePl(lines, _facts), const {}))).single.rows;
    expect(rows[2].first, 'パレット 1   箱 1-2（2箱）   1100×1100mm');
    expect(rows[3].take(6), ['1-2', '2', 'TEST-1', 'テスト商品 TEST-1', '100', '200']);
    expect(rows[5].take(3), ['3', '1', 'TEST-2']);
    expect(rows[6].take(6), ['?', '1', 'TEST-9', 'テスト商品 TEST-9', '', '7']);
  });

  PcShipment ship(String status) => PcShipment(
        id: 5,
        shipNo: 'SH-000005',
        status: status,
        warehouseId: 1,
        pallets: const [PcPallet(no: 1), PcPallet(no: 2)],
        lines: [_l(1, 'TEST-1', 330), _l(1, 'TEST-1', 70, pallet: 2), _l(2, 'TEST-2', 50)],
      );

  testWidgets('by carton: some of the like ones chosen, put on another pallet, kept with the shipment', (tester) async {
    final repo = FakeProcurementRepository(shipmentList: [ship('planned')])..cartons = _facts;
    await pumpPc(tester, const ShipmentScreen(id: 5), repo, size: const Size(1280, 900));
    await tester.pumpAndSettle();
    await tester.tap(find.text('箱で見る（5箱）'));
    await tester.pumpAndSettle();
    // One carton is over both pallets: put on the one with most of it.
    expect(find.text('1箱が2つ以上のパレットに分かれています（箱 4）'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('carton-align')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('carton-split')), findsNothing);
    expect(find.text('箱 1-3（3箱）'), findsOneWidget);
    // Number 2 by its chip, number 5 typed.
    await tester.tap(find.byKey(const ValueKey('carton-row-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('carton-2')));
    await tester.enterText(find.byKey(const ValueKey('carton-nos')), '99');
    await tester.tap(find.byKey(const ValueKey('carton-nos-pick')));
    await tester.pumpAndSettle();
    expect(find.text('その箱番号はありません'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('carton-nos')), '5');
    await tester.tap(find.byKey(const ValueKey('carton-nos-pick')));
    await tester.pumpAndSettle();
    expect(find.text('2 箱を選択中'), findsOneWidget);
    await tapMenu(tester, 'move-to', 'move-to-2');
    await tester.pumpAndSettle();
    expect(find.text('箱 1, 3（2箱）'), findsOneWidget);
    expect(find.text('箱 2, 4（2箱）'), findsOneWidget);
    expect(find.byKey(const ValueKey('move-bar')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('shipment-save')));
    await tester.pump(const Duration(milliseconds: 300));
    final p = repo.savedShipments.single;
    expect((p['carton_pallets'] as Map).values, [1, 2, 1, 2, 2]);
    expect([for (final x in p['pallets'] as List) x['size']], ['1100×1100mm', '1100×1100mm']);
    expect({for (final x in p['lines'] as List) '${x['line_id']}@${x['pallet_no']}': x['qty']}, {'1@1': 200, '1@2': 200, '2@2': 50});
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('shipped: the cartons seen, nothing to move', (tester) async {
    final repo = FakeProcurementRepository(shipmentList: [ship('shipped')])..cartons = _facts;
    await pumpPc(tester, const ShipmentScreen(id: 5), repo, size: const Size(390, 800), rights: const PcRights(receive: true, ship: true));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('carton-view')));
    await tester.tap(find.text('箱で見る（5箱）'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('carton-row-1')), findsOneWidget);
    expect(find.byType(Checkbox), findsNothing);
    expect(find.byKey(const ValueKey('carton-nos')), findsNothing);
    expect(find.byKey(const ValueKey('carton-align')), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
