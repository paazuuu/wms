import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/core/api/api_result.dart';
import 'package:wms_mobile/core/export/xlsx.dart';
import 'package:wms_mobile/features/packing_ai/data/packing_ai_repository.dart';
import 'package:wms_mobile/features/packing_ai/domain/packing_ai.dart';
import 'package:wms_mobile/features/procurement/domain/carton.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/shipping/data/carton_place_xlsx.dart';
import 'package:wms_mobile/features/shipping/domain/carton_place.dart';
import 'package:wms_mobile/features/shipping/domain/house_pl.dart';
import 'package:wms_mobile/features/shipping/domain/pallet_load.dart';
import 'package:wms_mobile/features/shipping/domain/pallet_reason.dart';
import 'package:wms_mobile/features/shipping/presentation/packing_agent_view.dart';
import 'package:wms_mobile/features/shipping/presentation/shipment_screen.dart';
import 'package:wms_mobile/l10n/app_localizations_ja.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

PcPackLine _l(int id, String code, int qty, {int pallet = 1, String? cls = 'TA', String maker = 'テスト玩具'}) => PcPackLine(
    lineId: id, pallet: pallet, qty: qty, caseNo: 'PC-1', label: 'テスト商品 $code', productCode: code, nameEn: 'Toy', unitWeightG: 100, classCode: cls, maker: maker);

PcPalletLoad _load({required double kg, required double m3, required int cm}) => PcPalletLoad(cartons: 4, loadKg: kg, baseKg: 2, m3: m3, heightCm: cm);

const _set = PcPalletSettings(maxHeightCm: 140, deckCm: 15, maxKg: 500, palletKg: 2, mixCodes: false);
const _mix = PcPalletSettings(maxHeightCm: 140, deckCm: 15, maxKg: 500, palletKg: 2);

Map<int, List<PalletWhy>> _why(List<PcPackLine> lines, Map<int, PcPalletLoad> loads, {PkProposal? made, PcPalletSettings set = _set}) =>
    palletReasons(lines: lines, loads: loads, kgOf: (e) => e.weightKg ?? 0, set: set, made: made);

Iterable<PalletWhyKind> _kinds(List<PalletWhy>? w) => w!.map((x) => x.kind);

class _Agent implements PackingAiRepository {
  final asked = <(String, List<PkLine>, Map<int, Map<int, int>>, List<(bool, String)>)>[];
  final taught = <String?>[];
  final learnt = <(int, PkPacking)>[];
  ApiResult<PkAnswer> answer = const ApiSuccess(PkAnswer(reply: ''));

  @override
  Future<ApiResult<PkAnswer>> ask(String message,
      {required List<PkLine> lines, required Map<int, Map<int, int>> pallets, Set<int> tallOk = const {}, List<(bool, String)> talk = const [], String? constraints, String? made}) async {
    asked.add((message, lines, pallets, talk));
    return answer;
  }

  @override
  Future<ApiResult<int>> saveLesson({int? id, String? text, String? status}) async {
    taught.add(text);
    return const ApiSuccess(1);
  }

  @override
  Future<ApiResult<PkDecision>> learn(int id, PkPacking taken) async {
    learnt.add((id, taken));
    return const ApiSuccess((diff: null, review: null, rulesVersion: null));
  }

  @override
  Future<ApiResult<PkProposal>> proposal(int id) async => ApiSuccess(PkProposal(id: id, title: 'テスト', rationale: 'メーカーごとにまとめた'));

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

const _facts = {
  'TEST-1': PcCarton(pcs: 100, l: 40, w: 30, h: 20, tare: 0.4),
  'TEST-2': PcCarton(pcs: 50, l: 40, w: 30, h: 20, tare: 0.4),
};

PcShipment _ship(List<PcPackLine> lines) => PcShipment(
      id: 7,
      shipNo: 'SH-000007',
      status: 'planned',
      warehouseId: 1,
      packingProposalId: 5,
      pallets: [for (final n in {for (final e in lines) e.pallet}.toList()..sort()) PcPallet(no: n, size: '1100x1100')],
      lines: lines,
    );

void main() {
  test('codes kept apart, and said so where the size alone would have let them share a pallet', () {
    final w = _why([_l(1, 'A', 10), _l(2, 'B', 10, pallet: 2, cls: 'TB')], {1: _load(kg: 60, m3: .4, cm: 60), 2: _load(kg: 60, m3: .4, cm: 60)});
    expect(_kinds(w[1]), containsAll([PalletWhyKind.oneClass, PalletWhyKind.room, PalletWhyKind.apart]));
    expect(_kinds(w[1]), isNot(contains(PalletWhyKind.joins)));
    expect(w[1]!.firstWhere((x) => x.kind == PalletWhyKind.apart).args, ['2']);
  });

  test('codes that may share a pallet (0326): two that go on one are said to, and together is no fault', () {
    final loads = {1: _load(kg: 60, m3: .4, cm: 60), 2: _load(kg: 60, m3: .4, cm: 60)};
    final apart = _why([_l(1, 'A', 10), _l(2, 'B', 10, pallet: 2, cls: 'TB')], loads, set: _mix);
    expect(_kinds(apart[2]), contains(PalletWhyKind.joins));
    expect([..._kinds(apart[1]), ..._kinds(apart[2])], isNot(contains(PalletWhyKind.apart)));
    expect(palletWhyText(AppLocalizationsJa(), apart[1]!.first), '識別コード TA の商品だけです');
    final one = _why([_l(1, 'A', 10), _l(2, 'B', 10, cls: 'TB')], {1: loads[1]!}, set: _mix)[1]!.first;
    expect((one.kind, one.args.single, one.look), (PalletWhyKind.shares, 'TA・TB', false));
    expect(_why([_l(1, 'A', 10), _l(2, 'B', 10, cls: 'TB')], {1: loads[1]!})[1]!.first.look, true);
    // Kept as set; nothing kept: together.
    expect(PcPalletSettings.fromJson(_set.toJson()).mixCodes, false);
    expect((PcPalletSettings.fromJson(null).mixCodes, _mix.toJson()['mix_codes']), (true, 'fit'));
  });

  test('two of one code that would fit on one: said on the later, with what it would come to', () {
    final w = _why([_l(1, 'A', 10), _l(2, 'B', 10, pallet: 2)], {1: _load(kg: 60, m3: .4, cm: 60), 2: _load(kg: 40, m3: .3, cm: 50)});
    expect(_kinds(w[1]), isNot(contains(PalletWhyKind.joins)));
    // 60 + 50 less one deck; one pallet's own weight.
    expect(w[2]!.firstWhere((x) => x.kind == PalletWhyKind.joins).args, ['1', '95', '102']);
    // One code in all: nothing to say about it.
    expect(_kinds(w[1]), isNot(contains(PalletWhyKind.oneClass)));
  });

  test('full, heavy for its size, shared with another, and codes mixed', () {
    final w = _why([
      _l(1, 'A', 300),
      _l(1, 'A', 100, pallet: 2),
      _l(2, 'B', 10, pallet: 2, cls: 'TB', maker: 'テスト商事'),
      _l(3, 'C', 10, pallet: 3),
    ], {1: _load(kg: 400, m3: 1.2, cm: 138), 2: _load(kg: 60, m3: 1, cm: 100), 3: _load(kg: 30, m3: 1, cm: 100)});
    expect(_kinds(w[1]), containsAll([PalletWhyKind.full, PalletWhyKind.heavy, PalletWhyKind.shared]));
    expect(w[1]!.firstWhere((x) => x.kind == PalletWhyKind.shared).args, ['1', 'P2', 'A']);
    expect(w[2]!.first.look, isTrue);
    expect(w[2]!.first.args, ['TA・TB']);
    expect(w[2]!.firstWhere((x) => x.kind == PalletWhyKind.makers).args, ['テスト玩具 91%・テスト商事 9%', '2']);
    expect(_kinds(w[3]), contains(PalletWhyKind.light));
    expect(palletWhyText(AppLocalizationsJa(), w[2]!.firstWhere((x) => x.kind == PalletWhyKind.makers)), 'メーカー 2 社。重さの割合: テスト玩具 91%・テスト商事 9%');
    // Every reason has its words.
    for (final x in w.values.expand((x) => x)) {
      expect(palletWhyText(AppLocalizationsJa(), x), isNotEmpty);
    }
  });

  test('what the agent moved and why, and what was put there after it; its pallets known by their goods, not their numbers', () {
    const made = PkProposal(id: 1, title: 't', pallets: [
      PkPallet(no: 1, lines: [PkLine(code: 'A', qty: 10, reason: '同じメーカーをまとめる')]),
      PkPallet(no: 2, lines: [PkLine(code: 'B', qty: 10), PkLine(code: 'C', qty: 2)]),
    ]);
    // On pallets 4 and 5 here; C moved to A's since.
    final w = _why([_l(1, 'A', 10, pallet: 4), _l(3, 'C', 2, pallet: 4), _l(2, 'B', 10, pallet: 5)],
        {4: _load(kg: 60, m3: .4, cm: 60), 5: _load(kg: 60, m3: .4, cm: 60)},
        made: made);
    expect(w[4]!.firstWhere((x) => x.kind == PalletWhyKind.agent).args, ['A', '同じメーカーをまとめる']);
    expect(w[4]!.firstWhere((x) => x.kind == PalletWhyKind.after).args, ['1', 'C']);
    expect(_kinds(w[5]), isNot(contains(PalletWhyKind.after)));
  });

  test('lines moved: whole, in part, together with what is there; none when it cannot be', () {
    final x = [_l(1, 'A', 10), _l(1, 'A', 5, pallet: 2), _l(2, 'B', 4)];
    final y = moveLines(x, const [(lineId: 1, from: 1, to: 2, qty: 10), (lineId: 2, from: 1, to: 3, qty: 1)])!;
    expect({for (final e in y) (e.lineId, e.pallet, e.qty)}, {(1, 2, 15), (2, 1, 3), (2, 3, 1)});
    expect(moveLines(x, const [(lineId: 1, from: 1, to: 2, qty: 11)]), isNull);
    expect(moveLines(x, const [(lineId: 9, from: 1, to: 2, qty: 1)]), isNull);
  });

  test('our own pallet sheet says why, under the pallet', () {
    final lines = [_l(1, 'TEST-1', 100)];
    final rows = readXlsx(buildCartonPalletXlsx(AppLocalizationsJa(), _ship(lines), placeCartons(housePl(lines, _facts), const {}), why: {
      1: ['テストの理由'],
    }));
    expect(rows.expand((r) => r), contains('理由: テストの理由'));
  });

  testWidgets('asked to move: shown first, moved only when taken; the emptied pallet goes; what it was told is kept', (tester) async {
    final repo = FakeProcurementRepository(shipmentList: [
      _ship([_l(1, 'TEST-1', 100), _l(2, 'TEST-2', 50, pallet: 2)])
    ])
      ..cartons = _facts;
    final agent = _Agent()
      ..answer = const ApiSuccess(PkAnswer(
        reply: 'P2をP1にまとめられます。',
        moves: [PkMove(lineNo: 2, from: 2, to: 1, qty: 50, reason: '1枚に収まる')],
        lesson: '軽いパレットはまとめる',
      ));
    await pumpPc(tester, const ShipmentScreen(id: 7), repo,
        size: const Size(1400, 3000), overrides: [packingAiRepositoryProvider.overrideWithValue(agent)]);
    await tester.pumpAndSettle();

    // Why, on the pallet itself.
    await tester.tap(find.byKey(const ValueKey('pallet-why-2')));
    await tester.pumpAndSettle();
    expect(find.descendant(of: find.byKey(const ValueKey('pallet-why-list-2')), matching: find.textContaining('P1 とまとめると1枚に収まる')), findsOneWidget);

    await openPanel(tester, 'ai');
    expect(find.textContaining('メーカーごとにまとめた'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('agent-input')), 'P1とP2をまとめて');
    await tester.tap(find.byKey(const ValueKey('agent-send')));
    await tester.pumpAndSettle();
    final (message, lines, pallets, talk) = agent.asked.single;
    expect(message, 'P1とP2をまとめて');
    expect([for (final x in lines) (x.lineNo, x.code, x.qty)], [(1, 'TEST-1', 100.0), (2, 'TEST-2', 50.0)]);
    expect(pallets, {
      1: {1: 100},
      2: {2: 50},
    });
    expect(talk, isEmpty);
    expect(find.text('P2をP1にまとめられます。'), findsOneWidget);
    expect(find.byKey(const ValueKey('agent-offer')), findsOneWidget);
    expect(find.byKey(const ValueKey('pallet-2')), findsOneWidget, reason: 'nothing is moved yet');

    await tester.tap(find.byKey(const ValueKey('agent-take')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('pallet-2')), findsNothing);
    expect(repo.savedShipments, isEmpty);
    await tester.tap(find.byKey(const ValueKey('agent-learn')));
    await tester.pumpAndSettle();
    expect(agent.taught, ['軽いパレットはまとめる']);
    await tester.tap(find.byKey(const ValueKey('shipment-save')));
    await tester.pumpAndSettle();
    expect(repo.savedShipments.single['lines'], [
      {'line_id': 1, 'pallet_no': 1, 'qty': 100},
      {'line_id': 2, 'pallet_no': 1, 'qty': 50},
    ]);
  });

  testWidgets('the pallets changed since it was asked: the offer is not taken', (tester) async {
    final repo = FakeProcurementRepository(shipmentList: [
      _ship([_l(1, 'TEST-1', 100), _l(2, 'TEST-2', 50, pallet: 2)])
    ])
      ..cartons = _facts;
    final agent = _Agent()..answer = const ApiSuccess(PkAnswer(reply: 'まとめます。', moves: [PkMove(lineNo: 2, from: 2, to: 1, qty: 50)]));
    await pumpPc(tester, const ShipmentScreen(id: 7), repo,
        size: const Size(1400, 3000), overrides: [packingAiRepositoryProvider.overrideWithValue(agent)]);
    await tester.pumpAndSettle();
    await openPanel(tester, 'ai');
    await tester.tap(find.byKey(const ValueKey('agent-quick-1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('agent-take')), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('pack-qty-1-1')), '90');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('agent-take')), findsNothing);
    expect(find.byKey(const ValueKey('agent-stale')), findsOneWidget);
  });

  testWidgets('shipped: what was moved since the proposal was taken is learnt from, once', (tester) async {
    final repo = FakeProcurementRepository(shipmentList: [
      _ship([_l(1, 'TEST-1', 100), _l(2, 'TEST-2', 50, pallet: 2)])
    ])
      ..cartons = _facts;
    final agent = _Agent();
    await pumpPc(tester, const ShipmentScreen(id: 7), repo,
        size: const Size(1400, 3000), overrides: [packingAiRepositoryProvider.overrideWithValue(agent)]);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('shipment-ship')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('ship-confirm')));
    await tester.pumpAndSettle();
    final (id, taken) = agent.learnt.single;
    expect(id, 5);
    expect([for (final x in taken.lines) (x.code, x.palletNo, x.qty)], [('TEST-1', 1, 100.0), ('TEST-2', 2, 50.0)]);
  });
}
