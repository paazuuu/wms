import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/core/ui/open_window.dart';
import 'package:wms_mobile/features/procurement/domain/carton.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/procurement/presentation/pc_ui.dart';
import 'package:wms_mobile/features/shipping/domain/carton_place.dart';
import 'package:wms_mobile/features/shipping/domain/house_pl.dart';
import 'package:wms_mobile/features/shipping/domain/pallet_load.dart';
import 'package:wms_mobile/features/shipping/domain/pallet_stack.dart';
import 'package:wms_mobile/features/shipping/domain/stack3d.dart';
import 'package:wms_mobile/features/shipping/presentation/shipment_screen.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

const _facts = {
  'TEST-1': PcCarton(pcs: 100, l: 40, w: 30, h: 20, tare: 0.4),
  'TEST-3': PcCarton(pcs: 100),
};

PcPackLine _l(int id, String code, int qty, {int pallet = 1}) =>
    PcPackLine(lineId: id, pallet: pallet, qty: qty, caseNo: 'PC-1', label: 'テスト商品 $code', productCode: code, nameEn: 'Pen', unitWeightG: 10);

Map<String, Object?> _plan(List<CartonPlace> places, {Map<String, List<num>> at = const {}}) => stackPlan(
    places: places, pallets: const [PcPallet(no: 1, size: '1100×1100mm'), PcPallet(no: 2)], at: at, set: const PcPalletSettings(),
    name: 'SH-TEST', lang: 'ja', dark: false, edit: true);

class _Tab implements PageLink {
  final sent = <Map<String, Object?>>[];
  late void Function(Map<String, Object?>) say;
  bool closed = false;
  @override
  void send(Map<String, Object?> message) => sent.add(message);
  @override
  void close() => closed = true;
}

void main() {
  test('the page is told each carton, its size (or a guess of it), and where it was put', () {
    final places = placeCartons(housePl([_l(1, 'TEST-1', 200), _l(2, 'TEST-3', 100)], _facts), const {});
    final k = places.first.key;
    final p = _plan(places, at: {k: [1, 10, 20, 0, 1], places[1].key: [2, 0, 0, 0, 0]});
    final cs = (p['cartons'] as List).cast<Map<String, Object?>>();
    expect(cs, hasLength(3));
    expect([cs[0]['no'], cs[0]['l'], cs[0]['w'], cs[0]['h'], cs[0]['guess']], [1, 40, 30, 20, false]);
    expect(cs[0]['at'], [10, 20, 0, 1]);
    // Kept for another pallet than it is on now: not used.
    expect(cs[1]['at'], isNull);
    // Its size not registered: of the volume reckoned.
    expect(cs[2]['guess'], true);
    expect((cs[2]['l'] as double) * (cs[2]['w'] as double) * (cs[2]['h'] as double) / 1e6, closeTo(places[2].box.m3, places[2].box.m3 * 0.02));
    expect(p['pallets'], [
      {'no': 1, 'l': 110, 'w': 110, 'size': '1100×1100mm', 'tallOk': false},
      {'no': 2, 'l': 110, 'w': 110, 'size': null, 'tallOk': false},
    ]);
  });

  test('cartons only reckoned are one each, and go together', () {
    final places = placeCartons(housePl([_l(1, 'TEST-9', 1000)], const {}), const {});
    expect(places.single.box.no, isNull);
    final n = places.single.box.count;
    expect(n, greaterThan(1));
    final ids = [for (final c in (_plan(places)['cartons'] as List).cast<Map>()) '${c['id']}'];
    expect(ids.toSet(), hasLength(n));
    expect(stackBack({'at': {for (final i in ids) i: [2, 0, 0, 0, 0]}}, places)!.to, {places.single: 2});
    expect(stackBack({'at': {for (final (x, i) in ids.indexed) i: [x == 0 ? 2 : 1, 0, 0, 0, 0]}}, places), isNull);
  });

  test('what comes back is taken only for these cartons, and only as numbers', () {
    final places = placeCartons(housePl([_l(1, 'TEST-1', 200)], _facts), const {});
    final [a, b] = [for (final c in places) c.key];
    final got = stackBack({'at': {a: [1.0, 0.0, 0.0, 0.0, 0.0], b: [3.0, 5.5, 0.0, 0.0, 1.0]}}, places)!;
    expect(got.to, {places[1]: 3});
    expect(got.at[b], [3, 5.5, 0, 0, 1]);
    for (final bad in [
      <String, Object?>{},
      {a: [1, 0, 0, 0, 0]},
      {a: [1, 0, 0, 0, 0], 'other': [1, 0, 0, 0, 0]},
      {a: [1, 0, 0, 0, 0], b: [0, 0, 0, 0, 0]},
      {a: [1, 0, 0, 0, 0], b: [1.5, 0, 0, 0, 0]},
      {a: [1, 0, 0, 0, 0], b: ['1', 0, 0, 0, 0]},
      {a: [1, 0, 0, 0, 0], b: [1, double.nan, 0, 0, 0]},
    ]) {
      expect(stackBack({'at': bad}, places), isNull, reason: '$bad');
    }
  });

  test('the height is of the cartons stacked: as they were left, or anew', () {
    const set = PcPalletSettings();
    // Six to a layer; one on another when put so.
    final places = placeCartons(housePl([_l(1, 'TEST-1', 300)], _facts), const {});
    PcPalletLoad on(String? size, [Map<String, List<num>> at = const {}]) => palletLoadOf(places, 1, size, set, const PcPalletLoad(baseKg: 2.5), at: at);
    expect(on(null).heightCm, set.deckCm + 20);
    expect(on(null, {for (final (n, c) in places.indexed) c.key: [1, 0, 0, n * 20, 0]}).heightCm, set.deckCm + 60);
    // Put on another pallet: not used here.
    expect(on(null, {for (final (n, c) in places.indexed) c.key: [2, 0, 0, n * 20, 0]}).heightCm, set.deckCm + 20);
    // A pallet they do not go on, and one whose size is still being written.
    expect(on('900×350mm').over, isEmpty);
    final big = placeCartons(housePl([_l(1, 'BIG', 100)], const {'BIG': PcCarton(pcs: 100, l: 130, w: 60, h: 20)}), const {});
    expect(palletLoadOf(big, 1, '1100×1100mm', set, const PcPalletLoad(baseKg: 2.5)).over, [1]);
    expect(palletLoadOf(big, 1, '1300×800mm', set, const PcPalletLoad(baseKg: 2.5)).over, isEmpty);
    expect(pcPalletDims('1200×1', set), (110, 110));
    expect(pcBoxNos([5, null, 3]), '3, 5, ?');
  });

  testWidgets('another pallet size: said at once whether the cartons go on it; over the limit only once allowed', (tester) async {
    const facts = {'TALL': PcCarton(pcs: 100, l: 100, w: 70, h: 40, tare: 0.4)};
    final repo = FakeProcurementRepository(shipmentList: [
      PcShipment(id: 7, shipNo: 'SH-000007', status: 'planned', pallets: const [PcPallet(no: 1, size: '1100×1100mm')], lines: [_l(1, 'TALL', 400)]),
    ])
      ..cartons = facts;
    await pumpPc(tester, const ShipmentScreen(id: 7), repo);
    await tester.pumpAndSettle();
    String height() => tester.widget<Text>(find.byKey(const ValueKey('pallet-height-1'))).data!;
    expect(height(), contains('175cm（上限140cmを超えています）'));
    await tester.ensureVisible(find.byKey(const ValueKey('pallet-tall-1')));
    await tester.tap(find.byKey(const ValueKey('pallet-tall-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('tall-ok')));
    await tester.pumpAndSettle();
    expect(height(), contains('許可ずみ'));

    // Too small for them: said, and the height is to be allowed anew.
    await tester.enterText(find.byKey(const ValueKey('pallet-size-1')), '900×600mm');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('pallet-over-1')), findsOneWidget);
    expect(height(), isNot(contains('許可ずみ')));
    await tester.tap(find.byKey(const ValueKey('pallet-size-menu-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('pallet-size-1-0')).last);
    await tester.pumpAndSettle();
    expect(find.text('1100×1100mm: 高さ 約175cmになり、上限140cmを超えます'), findsOneWidget);
    expect(find.byKey(const ValueKey('pallet-over-1')), findsNothing);
  });

  testWidgets('3Dで動かす: the cartons go to the tab, what was moved comes back, and is saved', (tester) async {
    final repo = FakeProcurementRepository(shipmentList: [
      PcShipment(id: 7, shipNo: 'SH-000007', status: 'planned', pallets: const [PcPallet(no: 1)], lines: [_l(1, 'TEST-1', 300)]),
    ])
      ..cartons = _facts;
    final tab = _Tab();
    await pumpPc(tester, const ShipmentScreen(id: 7), repo, overrides: [
      pageOpenerProvider.overrideWithValue((path, on) {
        expect(path, 'stack3d/index.html');
        tab.say = on;
        return tab;
      }),
    ]);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('carton-3d')));
    await tester.tap(find.byKey(const ValueKey('carton-3d')));
    await tester.pump();
    tab.say({'type': 'stack3d-ready'});
    final plan = tab.sent.single;
    expect([plan['type'], plan['name'], plan['edit']], ['stack3d-plan', 'SH-000007', true]);
    final ids = [for (final c in (plan['cartons'] as List).cast<Map>()) '${c['id']}'];
    expect(ids, hasLength(3));

    // Of other cartons: not taken.
    tab.say({'type': 'stack3d-put', 'at': {ids[0]: [2, 0, 0, 0, 0]}});
    expect(tab.sent[1], {'type': 'stack3d-taken', 'ok': false});
    // And told what there is.
    expect([tab.sent[2]['type'], tab.sent[2]['unsaved'], tab.sent.length], ['stack3d-plan', false, 3]);
    // The second onto a new pallet, begun there and undone: gone again.
    put(int second) => {'type': 'stack3d-put', 'at': {for (final (n, i) in ids.indexed) i: [n == 1 ? second : 1, 5.0, 0, 0, 1]}};
    tab.say(put(2));
    expect(tab.sent.last, {'type': 'stack3d-taken', 'ok': true});
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('pallet-2')), findsOneWidget);
    tab.say(put(1));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('pallet-2')), findsNothing);
    tab.say(put(2));
    await tester.pumpAndSettle();
    // What came from there is not sent back to it.
    expect(tab.sent.where((m) => m['type'] == 'stack3d-plan'), hasLength(2));
    expect(find.byKey(const ValueKey('pallet-2')), findsOneWidget);
    // The field of the pieces says what is left there, not what was.
    String qty(int p) => tester
        .widget<EditableText>(find.descendant(of: find.byKey(ValueKey('pack-qty-1-$p')), matching: find.byType(EditableText)))
        .controller
        .text;
    expect((qty(1), qty(2)), ('200', '100'));

    // Saved from there.
    tab.say({'type': 'stack3d-save'});
    await tester.pumpAndSettle();
    expect(tab.sent.last, {'type': 'stack3d-saved', 'ok': true});
    final p = repo.savedShipments.single;
    expect({for (final e in p['lines'] as List) e['pallet_no']: e['qty']}, {1: 200, 2: 100});
    expect((p['carton_stack'] as Map)[ids[1]], [2, 5.0, 0, 0, 1]);
    expect(p['carton_pallets'], {ids[0]: 1, ids[1]: 2, ids[2]: 1});

    await tester.pumpWidget(const SizedBox());
    expect(tab.closed, true);
  });

  testWidgets('changed in the shipment: told to the tab; a size and an allowed height come back from it', (tester) async {
    final repo = FakeProcurementRepository(shipmentList: [
      PcShipment(id: 7, shipNo: 'SH-000007', status: 'planned', pallets: const [PcPallet(no: 1, size: '1100×1100mm')], lines: [_l(1, 'TEST-1', 200)]),
    ])
      ..cartons = _facts;
    final tab = _Tab();
    await pumpPc(tester, const ShipmentScreen(id: 7), repo, overrides: [pageOpenerProvider.overrideWithValue((_, on) => tab..say = on)]);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('carton-3d')));
    await tester.tap(find.byKey(const ValueKey('carton-3d')));
    await tester.pump();
    // Nothing is said to a tab that has not asked yet.
    await tester.enterText(find.byKey(const ValueKey('pallet-size-1')), '1200×1000mm');
    await tester.pumpAndSettle();
    expect(tab.sent, isEmpty);
    tab.say({'type': 'stack3d-ready'});
    expect(((tab.sent.single['pallets'] as List).single as Map)['l'], 120);
    expect(tab.sent.single['unsaved'], true);

    await tester.enterText(find.byKey(const ValueKey('pallet-size-1')), '1200×800mm');
    await tester.pumpAndSettle();
    expect(tab.sent, hasLength(2));
    expect(((tab.sent.last['pallets'] as List).single as Map)['w'], 80);

    final ids = [for (final c in (tab.sent.last['cartons'] as List).cast<Map>()) '${c['id']}'];
    tab.say({
      'type': 'stack3d-put',
      'pallets': [{'no': 1.0, 'size': '1100×1100mm', 'tallOk': true}],
      'at': {for (final (n, i) in ids.indexed) i: [1, 0, 0, n * 20, 0]},
    });
    await tester.pumpAndSettle();
    expect(tab.sent, hasLength(3));
    await tester.tap(find.byKey(const ValueKey('shipment-save')));
    await tester.pumpAndSettle();
    final p = (repo.savedShipments.single['pallets'] as List).single as Map;
    expect([p['size'], p['tall_ok']], ['1100×1100mm', true]);
    expect(tab.sent.last, {'type': 'stack3d-saved', 'ok': true});
  });

  testWidgets('shipped: the tab is only to look at, and nothing comes back', (tester) async {
    final repo = FakeProcurementRepository(shipmentList: [
      PcShipment(id: 7, shipNo: 'SH-000007', status: 'shipped', pallets: const [PcPallet(no: 1)], lines: [_l(1, 'TEST-1', 100)]),
    ])
      ..cartons = _facts;
    final tab = _Tab();
    await pumpPc(tester, const ShipmentScreen(id: 7), repo,
        rights: const PcRights(ship: true), overrides: [pageOpenerProvider.overrideWithValue((_, on) => (tab..say = on))]);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('carton-3d')));
    await tester.tap(find.byKey(const ValueKey('carton-3d')));
    tab.say({'type': 'stack3d-ready'});
    expect(tab.sent.single['edit'], false);
    final id = '${((tab.sent.single['cartons'] as List).single as Map)['id']}';
    tab.say({'type': 'stack3d-put', 'at': {id: [2, 0, 0, 0, 0]}});
    expect(tab.sent.last, {'type': 'stack3d-taken', 'ok': false});
    await tester.pumpAndSettle();
  });
}
