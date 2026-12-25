import 'dart:async';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/core/api/api_result.dart';
import 'package:wms_mobile/core/ui/local_prefs.dart';
import 'package:wms_mobile/features/packing_ai/data/packing_ai_repository.dart';
import 'package:wms_mobile/features/packing_ai/domain/packing_ai.dart';
import 'package:wms_mobile/features/packing_ai/presentation/pk_runs.dart';
import 'package:wms_mobile/features/procurement/domain/carton.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/shipping/presentation/shipment_screen.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

/// The AI packs line #1 (商品A, 55) on two pallets and #2 (商品B, 10) on
/// the second.
const _proposal = PkProposal(
  id: 5,
  title: '新しい出荷 AB12',
  constraints: '1パレット500kgまで',
  rationale: '重い商品Aを分け、軽い商品Bを2枚目の上に',
  warnings: ['商品B: 重さ不明'],
  exampleIds: [-3, 4],
  rulesVersion: 2,
  pallets: [
    PkPallet(no: 1, size: '1100x1100', weightKg: 300, lines: [PkLine(lineNo: 1, qty: 40)]),
    PkPallet(no: 2, weightKg: 120, lines: [PkLine(lineNo: 1, qty: 15), PkLine(lineNo: 2, qty: 10)]),
  ],
);

class _Packing implements PackingAiRepository {
  final proposed = <(List<PkLine>, String?, int?)>[];
  final engines = <String?>[];
  final decided = <(int, bool, PkPacking?)>[];

  /// 0305: the call held until let go; what it answers; the run as read.
  Completer<ApiResult<int>>? hold;
  ApiResult<int> answer = const ApiSuccess(5);
  PkRun? runNow;
  final jobs = <String>[];
  final stops = <PkStop?>[];
  final cancelled = <String>[];
  final failedFromApp = <(String, String, String)>[];

  @override
  Future<ApiResult<PkRun?>> run(String job) async => ApiSuccess(runNow);

  @override
  Future<ApiResult<bool>> cancelRun(String job) async {
    cancelled.add(job);
    return const ApiSuccess(true);
  }

  @override
  Future<ApiResult<bool>> runFailed(String job, {required String error, required String cause}) async {
    failedFromApp.add((job, error, cause));
    return const ApiSuccess(true);
  }

  @override
  Future<ApiResult<List<PkProposal>>> proposals() async => const ApiSuccess([]);

  @override
  Future<ApiResult<int>> propose(
      {required String title, required List<PkLine> lines, String? constraints, int? orderId, PkFile? orderFile, String? job, PkStop? stop, String? engine}) async {
    proposed.add((lines, constraints, orderId));
    engines.add(engine);
    jobs.add(job ?? '');
    stops.add(stop);
    if (hold != null) return hold!.future;
    return answer;
  }

  @override
  Future<ApiResult<PkProposal>> proposal(int id) async => const ApiSuccess(_proposal);

  @override
  Future<ApiResult<PkDecision>> decide(int id, {required bool adopt, PkPacking? taken, PkFile? takenFile}) async {
    decided.add((id, adopt, taken));
    return ApiSuccess((
      diff: adopt
          ? const PkDiff(changes: [PkChange(kind: 'qty', label: '商品B', proposed: {'2': 10}, taken: {'2': 8})], same: 1, palletsProposed: 2, palletsTaken: 2)
          : null,
      review: null,
      rulesVersion: null,
    ));
  }

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

const _stock = [
  PcStockLine(
    line: PcLine(id: 11, lineNo: 1, productCode: 'ABC-1', janCode: '4909999000014', name: '商品A', delivered: 55, shipped: 0, unitWeightG: 5000),
    caseNo: 'PC-000001',
    free: 55,
    classCode: 'AB12',
    warehouseId: 1,
    orderId: 31,
    orderNo: 'OD-000031',
  ),
  PcStockLine(
    line: PcLine(id: 12, lineNo: 2, productCode: 'ABC-2', janCode: '4909999000021', name: '商品B', delivered: 10, shipped: 0),
    caseNo: 'PC-000001',
    free: 10,
    classCode: 'AB12',
    warehouseId: 1,
    orderId: 31,
    orderNo: 'OD-000031',
  ),
];

class _Picker extends FilePicker {
  final saved = <String>[];

  @override
  Future<String?> saveFile({
    String? dialogTitle,
    String? fileName,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Uint8List? bytes,
    bool lockParentWindow = false,
  }) async {
    saved.add(fileName ?? '');
    return fileName;
  }
}

void main() {
  final picker = _Picker();
  setUpAll(() => FilePicker.platform = picker);

  testWidgets('from step ⑦ the AI waits for its button (a PL may be made by hand); asked, saved, it is taken and learnt from', (tester) async {
    final repo = FakeProcurementRepository(stockLines: _stock);
    final packing = _Packing();
    await pumpPc(tester, const ShipmentScreen(classCode: 'AB12', ai: true), repo,
        size: const Size(1400, 2600), overrides: [packingAiRepositoryProvider.overrideWithValue(packing)]);
    await tester.pumpAndSettle();
    // Nothing starts by itself.
    expect(packing.proposed, isEmpty);
    await tester.tap(find.byKey(const ValueKey('pai-propose-top')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('pai-go')));
    await tester.pumpAndSettle();
    // Asked about what is not yet on a pallet, all of it from one order.
    final (lines, conditions, orderId) = packing.proposed.single;
    expect([for (final x in lines) (x.lineNo, x.code, x.qty, x.weightG)], [(1, 'ABC-1', 55.0, 5000.0), (2, 'ABC-2', 10.0, null)]);
    expect(conditions, isNull);
    expect(orderId, 31);
    // Its packing on the screen, and why.
    expect(find.byKey(const ValueKey('pai-note')), findsOneWidget);
    expect(find.text('重い商品Aを分け、軽い商品Bを2枚目の上に'), findsOneWidget);
    expect(find.text('・商品B: 重さ不明'), findsOneWidget);
    expect(find.textContaining('参考にした事例 2 件'), findsOneWidget);
    // Each pallet on one line, and on each stock row its pallets.
    expect(find.byKey(const ValueKey('pai-panel')), findsOneWidget);
    expect(find.byKey(const ValueKey('pai-pallet-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('pai-pallet-2')), findsOneWidget);
    expect(find.textContaining('2 品目・25 個'), findsOneWidget);
    await openPanel(tester, 'stock');
    expect(find.text('在庫（全部積みました）'), findsOneWidget);
    expect(find.text('残 0'), findsWidgets);
    expect(find.text('P1・P2'), findsOneWidget);
    expect(find.text('P2'), findsOneWidget);
    // Back to the packing list, whole.
    await openPanel(tester, 'ai');
    await tester.tap(find.byKey(const ValueKey('pai-show-list')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('panel-body-ai')), findsNothing);
    expect(find.byKey(const ValueKey('pallet-2')), findsOneWidget);
    await openPanel(tester, 'ai');

    // Checked before it is saved, in Excel or ONLYOFFICE: the Descriptions
    // missing are asked for first; the shipment is not saved by it.
    await tapMenu(tester, 'pai-look', 'pai-excel');
    await tester.pumpAndSettle();
    expect(picker.saved.single, endsWith('_PL確認用.xlsx'));
    expect(repo.namesEn.keys, unorderedEquals([11, 12]));
    await tapMenu(tester, 'pai-look', 'pai-office');
    await tester.pumpAndSettle();
    expect(repo.workDocs.single.$2, 'packing_list');
    expect(repo.officeAsked, hasLength(1));
    expect(repo.savedShipments, isEmpty);
    expect(packing.decided, isEmpty);

    // Saved: the proposal is taken as the person left it, and the
    // shipment remembers it.
    final p = repo;
    await tester.tap(find.byKey(const ValueKey('shipment-save')));
    await tester.pumpAndSettle();
    expect(p.savedShipments.single['lines'], [
      {'line_id': 11, 'pallet_no': 1, 'qty': 40},
      {'line_id': 11, 'pallet_no': 2, 'qty': 15},
      {'line_id': 12, 'pallet_no': 2, 'qty': 10},
    ]);
    final (id, adopt, taken) = packing.decided.single;
    expect((id, adopt), (5, true));
    expect([for (final x in taken!.lines) (x.lineNo, x.palletNo, x.qty)], [(1, 1, 40.0), (1, 2, 15.0), (2, 2, 10.0)]);
    expect(taken.pallets.map((x) => x.no), [1, 2]);
    expect(repo.packingLinks, [(7, 5)]);
  });

  testWidgets('asked by hand with conditions; discarded, the pallets are as before', (tester) async {
    final repo = FakeProcurementRepository(stockLines: _stock);
    final packing = _Packing();
    await pumpPc(tester, const ShipmentScreen(classCode: 'AB12'), repo,
        size: const Size(1400, 2600), overrides: [packingAiRepositoryProvider.overrideWithValue(packing)]);
    await tester.pumpAndSettle();
    expect(packing.proposed, isEmpty);
    // 商品B by hand first: only 商品A is left for the AI.
    await tester.tap(find.byKey(const ValueKey('stock-add-12')));
    await tester.pump();
    await tapMenu(tester, 'shipment-more', 'pai-propose');
    await tester.pumpAndSettle();
    expect(find.textContaining('1 品目・55 点'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('pai-conditions')), '高さ150cmまで');
    await tester.tap(find.byKey(const ValueKey('pai-go')));
    await tester.pumpAndSettle();
    final (lines, conditions, _) = packing.proposed.single;
    expect(lines.map((x) => x.code), ['ABC-1']);
    expect(conditions, '高さ150cmまで');
    // The AI's pallets come after the one in use.
    expect(find.byKey(const ValueKey('pallet-2')), findsOneWidget);
    expect(find.byKey(const ValueKey('pallet-3')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('pai-undo')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('pai-note')), findsNothing);
    expect(find.byKey(const ValueKey('pallet-2')), findsNothing);
    expect(packing.decided.single.$2, isFalse);
    await openPanel(tester, 'stock');
    expect(find.text('残 0'), findsOneWidget);
  });

  testWidgets('the panel at the top asks the AI, says how long it takes, and what there is to sort', (tester) async {
    final repo = FakeProcurementRepository(stockLines: _stock);
    final packing = _Packing();
    await pumpPc(tester, const ShipmentScreen(classCode: 'AB12'), repo,
        size: const Size(1400, 2600), overrides: [packingAiRepositoryProvider.overrideWithValue(packing)]);
    await tester.pumpAndSettle();
    await openPanel(tester, 'ai');
    expect(find.textContaining('まだパレットに積んでいない 2 品目・合計 65 個'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('pai-propose-top')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('pai-go')));
    await tester.pumpAndSettle();
    expect(packing.proposed, hasLength(1));
    expect(find.byKey(const ValueKey('pai-pallet-1')), findsOneWidget);
  });

  testWidgets('0307: how the pallets are made is chosen (計算のみ), kept for the next time; the 識別コード goes with each line', (tester) async {
    final repo = FakeProcurementRepository(stockLines: _stock);
    final packing = _Packing();
    await pumpPc(tester, const ShipmentScreen(classCode: 'AB12'), repo,
        size: const Size(1400, 2600), overrides: [packingAiRepositoryProvider.overrideWithValue(packing)]);
    await tester.pumpAndSettle();
    await openPanel(tester, 'ai');
    await tester.tap(find.byKey(const ValueKey('pai-propose-top')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Geminiで手直し'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('pai-engine-draft')));
    await tester.pumpAndSettle();
    expect(find.textContaining('AIを使わず'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('pai-go')));
    await tester.pumpAndSettle();
    expect(packing.engines, ['draft']);
    expect(packing.proposed.single.$1.map((x) => x.classCode), ['AB12', 'AB12']);
    expect(packing.proposed.single.$1.first.toJson()['class_code'], 'AB12');
    // Asked again: the same choice is offered.
    await tester.tap(find.byKey(const ValueKey('pai-again')));
    await tester.pumpAndSettle();
    expect(find.textContaining('AIを使わず'), findsOneWidget);
  });

  test('0307: who made the pallets and each AI tried, read from the proposal', () {
    final p = PkProposal.fromJson(const {
      'id': 2,
      'title': 't',
      'proposal': {
        'pallets': [],
        'source': 'claude',
        'engine': 'auto',
        'draft_pallets': 7,
        'tried': [
          {'ai': 'gemini', 'ok': false, 'ms': 80000, 'error': 'timeout'},
          {'ai': 'claude', 'ok': true, 'ms': 41000, 'moves': 6, 'skipped': 1},
        ],
      },
    });
    expect((p.source, p.engine, p.draftPallets), ('claude', 'auto', 7));
    expect(p.tried.map((x) => (x.ai, x.ok, x.moves)), [('gemini', false, null), ('claude', true, 6)]);
    expect(p.tried.first.error, 'timeout');
  });

  test('an empty carton from its size: about half a kilo for 48×27×23 cm', () {
    final t = pcTareEstimate(48, 27, 23, 0.65);
    expect(t, inInclusiveRange(0.4, 0.6));
    final p = PkProposal.fromJson(const {
      'id': 1,
      'title': 't',
      'proposal': {
        'pallets': [
          {'no': 1, 'est_weight_kg': 320, 'est_height_cm': 128, 'est_cartons': 24, 'est_volume_m3': 1.1, 'lines': []},
        ],
        'plan': {'max_height_cm': 140, 'total_m3': 2.3, 'total_kg': 640, 'min_pallets': 2, 'known': {'carton': 1, 'weight': 1, 'typical': 0}},
      },
    });
    expect((p.pallets.single.heightCm, p.pallets.single.cartons, p.plan!.minPallets, p.plan!.unknown), (128, 24, 2, 1));
  });

  testWidgets('the cartons are shown and put in: 入数, size, the empty carton, packing — and one carton\'s weight', (tester) async {
    final repo = FakeProcurementRepository(stockLines: _stock)
      ..cartons = {'ABC-1': const PcCarton(pcs: 5, l: 48, w: 27, h: 23, dimsFrom: PcCartonFrom.pl)};
    await pumpPc(tester, const ShipmentScreen(classCode: 'AB12'), repo,
        size: const Size(1500, 2600), overrides: [packingAiRepositoryProvider.overrideWithValue(_Packing())]);
    await tester.pumpAndSettle();
    await openPanel(tester, 'ai');
    await tapMenu(tester, 'pai-more', 'pai-cartons');
    await tester.pumpAndSettle();
    // ABC-2 has no carton: shown first, only what is missing.
    expect(find.text('箱の分かっている商品 1 / 2'), findsOneWidget);
    expect(find.byKey(const ValueKey('cb-row-ABC-2')), findsOneWidget);
    expect(find.byKey(const ValueKey('cb-row-ABC-1')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('cb-only-missing')));
    await tester.pumpAndSettle();
    // ABC-1: 5 × 5 kg + the empty carton (estimated, 0.5) = 25.5 kg.
    expect(find.textContaining('推定0.5'), findsOneWidget);
    expect(find.text('25.5 kg'), findsOneWidget);
    // The empty carton put in, and packing for it.
    await tester.enterText(find.byKey(const ValueKey('cb-tare-0')), '0.6');
    await tester.tap(find.byKey(const ValueKey('cb-packing-std-0')));
    await tester.pump();
    expect(find.text('25.7 kg'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('cb-pcs-1')), '20');
    await tester.enterText(find.byKey(const ValueKey('cb-l-1')), '30');
    await tester.enterText(find.byKey(const ValueKey('cb-w-1')), '20');
    await tester.enterText(find.byKey(const ValueKey('cb-h-1')), '15');
    await tester.tap(find.byKey(const ValueKey('cb-save')));
    await tester.pumpAndSettle();
    expect(repo.cartonsLearnt, [
      {'code': 'ABC-1', 'pcs': 5, 'l': 48.0, 'w': 27.0, 'h': 23.0, 'tare': 0.6, 'packing': 0.1},
      {'code': 'ABC-2', 'pcs': 20, 'l': 30.0, 'w': 20.0, 'h': 15.0, 'packing': 0},
    ]);
  });

  testWidgets('the pallet and packing settings are put in and saved', (tester) async {
    final repo = FakeProcurementRepository(stockLines: _stock);
    await pumpPc(tester, const ShipmentScreen(classCode: 'AB12'), repo,
        size: const Size(1500, 2600), overrides: [packingAiRepositoryProvider.overrideWithValue(_Packing())]);
    await tester.pumpAndSettle();
    await openPanel(tester, 'ai');
    await tapMenu(tester, 'pai-more', 'pai-settings');
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('cb-height')), '120');
    // Different codes (0326): together if they fit on one, unless set so.
    expect(find.textContaining('2枚の荷物が全部1枚に収まるときは'), findsOneWidget);
    await tester.ensureVisible(find.text('必ず分ける'));
    await tester.tap(find.text('必ず分ける'));
    await tester.pump();
    expect(find.textContaining('1箱だけでも'), findsOneWidget);
    // 1100×1100 mm unless another is made the usual one.
    expect(find.widgetWithText(TextField, '1100'), findsNWidgets(2));
    await tester.enterText(find.byKey(const ValueKey('cb-size-kg-0')), '15');
    await tester.tap(find.byKey(const ValueKey('cb-size-add')));
    await tester.pump();
    await tester.enterText(find.byKey(const ValueKey('cb-size-l-1')), '120');
    await tester.enterText(find.byKey(const ValueKey('cb-size-w-1')), '1000');
    await tester.enterText(find.byKey(const ValueKey('cb-size-name-1')), '輸出用');
    // 120 mm is no pallet: said, and nothing is saved.
    await tester.tap(find.byKey(const ValueKey('cb-settings-save')));
    await tester.pumpAndSettle();
    expect(find.text('縦と横は 300〜3000 mm で入れてください'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('cb-size-l-1')), '1200');
    await tester.tap(find.byKey(const ValueKey('cb-settings-save')));
    await tester.pumpAndSettle();
    expect((repo.pallet.maxHeightCm, repo.pallet.palletKg, repo.pallet.wrapKg), (120.0, 15.0, 0.5));
    expect(repo.pallet.mixCodes, false);
    expect(repo.pallet.standard.label, '1100×1100mm');
    expect([for (final s in repo.pallet.choices) s.toJson()], [
      {'l_cm': 110.0, 'w_cm': 110.0, 'kg': 15.0},
      {'l_cm': 120.0, 'w_cm': 100.0, 'name': '輸出用'},
    ]);
    // In the pallet's size at once, to choose; a new pallet has the usual.
    expect(find.widgetWithText(TextFormField, '1100×1100mm'), findsOneWidget);
    await tapMenu(tester, 'pallet-size-menu-1', 'pallet-size-1-1');
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextFormField, '1200×1000mm'), findsOneWidget);
  });

  testWidgets('the AI looks for the missing cartons on the web, and the list comes back with them', (tester) async {
    // Looked up by itself a day ago (0292): not asked again on opening.
    writeLocalPref('carton.asked.${pcCodeKey('ABC-2')}', DateTime.now().subtract(const Duration(days: 1)).toIso8601String());
    final repo = FakeProcurementRepository(stockLines: _stock)
      ..cartons = {'ABC-1': const PcCarton(pcs: 5, l: 48, w: 27, h: 23, dimsFrom: PcCartonFrom.pl)}
      ..cartonsFound = {'ABC-2': const PcCarton(pcs: 20, l: 30, w: 20, h: 15, dimsFrom: PcCartonFrom.web)};
    await pumpPc(tester, const ShipmentScreen(classCode: 'AB12'), repo,
        size: const Size(1500, 2600), overrides: [packingAiRepositoryProvider.overrideWithValue(_Packing())]);
    await tester.pumpAndSettle();
    await openPanel(tester, 'ai');
    await tapMenu(tester, 'pai-more', 'pai-cartons');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('cb-ai')));
    await tester.pumpAndSettle();
    expect(repo.cartonsAsked, ['ABC-2']);
    // Back with it: all known, from the catalog / web.
    expect(find.text('箱の分かっている商品 2 / 2'), findsOneWidget);
    expect(find.byKey(const ValueKey('cb-ai')), findsNothing);
    expect(find.text('カタログ・Web'), findsOneWidget);
  });

  testWidgets('on opening, the cartons not known are looked up: the web, else the AI\'s estimate (0292)', (tester) async {
    for (final c in ['ABC-1', 'ABC-2']) {
      writeLocalPref('carton.asked.${pcCodeKey(c)}', null);
    }
    final repo = FakeProcurementRepository(stockLines: _stock)
      ..cartons = {'ABC-1': const PcCarton(pcs: 5, l: 48, w: 27, h: 23, dimsFrom: PcCartonFrom.pl)}
      ..cartonsEstimated = {
        'ABC-2': const PcCarton(pcs: 200, l: 40, w: 30, h: 25, dimsFrom: PcCartonFrom.estimate, note: 'AIの見積もり: 同じような商品の外箱'),
      };
    await pumpPc(tester, const ShipmentScreen(classCode: 'AB12'), repo,
        size: const Size(1500, 2600), overrides: [packingAiRepositoryProvider.overrideWithValue(_Packing())]);
    await tester.pumpAndSettle();
    // Only the one nothing is known of.
    expect(repo.cartonsAsked, ['ABC-2']);
    await openPanel(tester, 'ai');
    expect(find.text('外箱: Webで 0 件・AIの見積もり 1 件を入れました（「外箱」で確かめて直せます）'), findsOneWidget);
    // Shown as the AI's estimate, its reason on hover.
    await openPanel(tester, 'ai');
    await tapMenu(tester, 'pai-more', 'pai-cartons');
    await tester.pumpAndSettle();
    expect(find.text('箱の分かっている商品 2 / 2'), findsOneWidget);
    expect(find.text('AIの見積もり'), findsOneWidget);
    expect(find.byWidgetPredicate((w) => w is Tooltip && w.message == 'AIの見積もり: 同じような商品の外箱'), findsOneWidget);
    await tester.tap(find.text(MaterialLocalizations.of(tester.element(find.byType(AlertDialog))).cancelButtonLabel));
    await tester.pumpAndSettle();

    // Opened again within the week: not asked again.
    repo.cartons = {'ABC-1': repo.cartons['ABC-1']!};
    repo.cartonsAsked.clear();
    await pumpPc(tester, const ShipmentScreen(classCode: 'AB12'), repo,
        size: const Size(1500, 2600), overrides: [packingAiRepositoryProvider.overrideWithValue(_Packing())]);
    await tester.pumpAndSettle();
    expect(repo.cartonsAsked, isEmpty);
    expect(find.byKey(const ValueKey('pai-carton-auto')), findsNothing);
  });

  // 0305: how far it has got, 中止, and why it could not be made.
  testWidgets('while the AI works: how far of the whole, each step; 中止 stops it and nothing is taken', (tester) async {
    final repo = FakeProcurementRepository(stockLines: _stock);
    final packing = _Packing()..hold = Completer();
    await pumpPc(tester, const ShipmentScreen(classCode: 'AB12'), repo,
        size: const Size(1400, 2600), overrides: [packingAiRepositoryProvider.overrideWithValue(packing)]);
    await tester.pumpAndSettle();
    await openPanel(tester, 'ai');
    await tester.tap(find.byKey(const ValueKey('pai-propose-top')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('pai-go')));
    await tester.pump();
    final job = packing.jobs.single;
    expect(job, startsWith('pk-'));
    expect(find.text('始めています…（0 秒）'), findsOneWidget);
    // Read as it goes: at the AI's step.
    packing.runNow = PkRun.fromJson({
      'job': job, 'status': 'running', 'stage': 'ai', 'products': 2,
      'stages': [
        {'stage': 'knowledge', 'at': DateTime.now().toUtc().toIso8601String()},
        {'stage': 'ai', 'at': DateTime.now().toUtc().toIso8601String(), 'note': '2 品目・見積もり 2 枚'},
      ],
    });
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pump();
    expect(find.textContaining(RegExp(r'^全体の 1\d%（5/9 AIが振り分ける）')), findsOneWidget);
    expect(find.text('2 品目・見積もり 2 枚'), findsOneWidget);
    expect(find.byKey(const ValueKey('pai-step-save')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('pai-cancel')));
    await tester.pump();
    expect(packing.stops.single!.stopped, isTrue);
    expect(find.text('AIの振り分けを中止しました'), findsOneWidget);
    packing.runNow = PkRun.fromJson({'job': job, 'status': 'cancelled', 'stage': 'ai', 'error_stage': 'ai', 'cause': 'cancelled'});
    await tester.pump();
    await tester.pump();
    expect(packing.cancelled, [job]);
    expect(find.text('前回は中止しました（AIが振り分ける の段階）'), findsOneWidget);
    // What came after is not taken.
    packing.hold!.complete(const ApiSuccess(5));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(find.byKey(const ValueKey('pai-note')), findsNothing);
    expect(find.byKey(const ValueKey('pai-progress')), findsNothing);
  });

  testWidgets("could not be made: at which step, why, what to do; the way to the run log", (tester) async {
    final repo = FakeProcurementRepository(stockLines: _stock);
    final packing = _Packing()..answer = const ApiFailure(message: 'Gemini error 429: RESOURCE_EXHAUSTED', statusCode: 502);
    await pumpPc(tester, const ShipmentScreen(classCode: 'AB12'), repo,
        size: const Size(1400, 2600), overrides: [packingAiRepositoryProvider.overrideWithValue(packing)]);
    await tester.pumpAndSettle();
    await openPanel(tester, 'ai');
    packing.runNow = PkRun.fromJson(const {
      'job': 'pk-x1234567', 'status': 'failed', 'stage': 'ai', 'error_stage': 'ai', 'cause': 'quota',
      'error': 'Gemini error 429: RESOURCE_EXHAUSTED',
    });
    await tester.tap(find.byKey(const ValueKey('pai-propose-top')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('pai-go')));
    await tester.pumpAndSettle();
    // Said from the app too; the function's own end (quota) kept.
    expect(packing.failedFromApp.single.$3, 'other');
    expect(find.text('前回は作れませんでした（AIが振り分ける の段階）: AIの利用上限に達しました'), findsOneWidget);
    expect(find.textContaining('予備のキー'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('pai-log')));
    await tester.pumpAndSettle();
    expect(find.text('at /packing-ai?tab=runs'), findsOneWidget);
  });

  test('a run: how far it has got, its steps, how it ended', () {
    final t0 = DateTime(2026, 12, 20, 17);
    final r = PkRun.fromJson({
      'job': 'pk-abcdefgh', 'status': 'running', 'stage': 'ai', 'products': 150,
      'stages': [
        {'stage': 'knowledge', 'at': t0.toUtc().toIso8601String()},
        {'stage': 'ai', 'at': t0.toUtc().toIso8601String()},
      ],
    });
    expect(r.progress(t0), closeTo(0.16, 0.001));
    final later = r.progress(t0.add(const Duration(seconds: 80)));
    expect(later, inInclusiveRange(0.4, 0.72));
    expect(r.progress(t0.add(const Duration(hours: 1))), lessThan(0.7201));
    expect(PkRun.fromJson(const {'job': 'j', 'status': 'done'}).progress(t0), 1);
    expect(PkRun.fromJson(const {'job': 'j', 'status': 'lost'}).failed, isTrue);
    expect([pkClientCause('Connection timeout', null), pkClientCause('XMLHttpRequest error', null), pkClientCause('x', 502)],
        ['timeout', 'network', 'other']);
    expect(RegExp(r'^pk-[a-z0-9]{8,}$').hasMatch(pkNewJob()), isTrue);
  });
}
