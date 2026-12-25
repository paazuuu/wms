import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/core/api/api_result.dart';
import 'package:wms_mobile/core/export/xlsx.dart';
import 'package:wms_mobile/features/packing_ai/data/packing_ai_export.dart';
import 'package:wms_mobile/features/packing_ai/data/packing_ai_repository.dart';
import 'package:wms_mobile/features/packing_ai/domain/packing_ai.dart';
import 'package:wms_mobile/features/packing_ai/presentation/packing_ai_screen.dart';
import 'package:wms_mobile/features/procurement/domain/order.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/l10n/app_localizations_ja.dart';

import '../../support/fake_goods_repository.dart';
import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

class _Picker extends FilePicker {
  final saved = <String, Uint8List>{};
  final toPick = <PlatformFile>[];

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
    saved[fileName ?? ''] = bytes ?? Uint8List(0);
    return fileName;
  }

  @override
  Future<FilePickerResult?> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    bool allowCompression = true,
    int compressionQuality = 30,
    bool allowMultiple = false,
    bool withData = false,
    bool withReadStream = false,
    bool lockParentWindow = false,
    bool readSequential = false,
  }) async =>
      toPick.isEmpty
          ? null
          : FilePickerResult(allowMultiple ? [for (; toPick.isNotEmpty;) toPick.removeAt(0)] : [toPick.removeAt(0)]);
}

PlatformFile _file(String name) => PlatformFile(name: name, size: 3, bytes: Uint8List.fromList([1, 2, 3]));

const _pen = PkLine(lineNo: 1, code: 'TN-100B', jan: '4909999000014', name: 'テストペン 黒', maker: 'テスト文具', qty: 6, weightG: 12.5);
const _note = PkLine(lineNo: 2, code: 'TN-200', jan: '4909999000021', name: 'テストノート', maker: 'テスト文具', qty: 40, weightG: 250);

PkProposal _proposal({String status = 'proposed', PkDiff? diff, PkReview? review, int? newRules}) => PkProposal(
      id: 5,
      title: 'ORD-001',
      status: status,
      orderNo: 'ORD-001',
      inputLines: const [_pen, _note],
      pallets: const [
        PkPallet(no: 1, size: '1100×1100', weightKg: 10.08, lines: [
          PkLine(lineNo: 1, palletNo: 1, code: 'TN-100B', name: 'テストペン 黒', qty: 6, weightG: 12.5, reason: '軽いものは上に'),
          PkLine(lineNo: 2, palletNo: 1, code: 'TN-200', name: 'テストノート', qty: 40, weightG: 250, reason: '同じメーカーをまとめる'),
        ]),
      ],
      warnings: const ['TN-200 の箱サイズが分からない'],
      rationale: '過去の事例#3と同じくメーカーごとにまとめました。',
      rulesVersion: 1,
      exampleIds: const [3],
      diff: diff,
      review: review,
      newRulesVersion: newRules,
      changed: diff != null,
    );

class _FakePacking implements PackingAiRepository {
  PkProposal current = _proposal();
  List<PkExample> exampleList = const [];
  PkRules rulesNow = const PkRules(version: 1, bodyMd: '# パッキングの決まり\n\n- 重いものは下に');
  PkPacking packingRead = (pallets: const <PkPallet>[], lines: const <PkLine>[]);

  final proposed = <(String, List<PkLine>, String?, int?)>[];
  final decided = <(int, bool, PkPacking?, String?)>[];
  final savedExamples = <(String, List<PkLine>, PkPacking, String?, String)>[];
  final savedRules = <(String, String?)>[];

  @override
  Future<ApiResult<List<PkExample>>> examples({String? q}) async => ApiSuccess(exampleList);

  @override
  Future<ApiResult<int>> saveExample({
    required String title,
    String? note,
    PkFile? orderFile,
    PkFile? packingFile,
    required List<PkLine> orderLines,
    required PkPacking packing,
  }) async {
    savedExamples.add((title, orderLines, packing, orderFile?.name, packingFile?.name ?? ''));
    return const ApiSuccess(9);
  }

  @override
  Future<ApiResult<bool>> archiveExample(int id) async => const ApiSuccess(true);

  @override
  Future<ApiResult<PkPacking>> readPacking(String fileName, Uint8List bytes) async => ApiSuccess(packingRead);

  @override
  Future<ApiResult<List<PkProposal>>> proposals() async => ApiSuccess(proposed.isEmpty && current.status == 'proposed' ? const [] : [current]);

  @override
  Future<ApiResult<PkProposal>> proposal(int id) async => ApiSuccess(current);

  /// The run log (0305).
  List<PkRun> runList = const [];
  final runsAsked = <bool>[];

  @override
  Future<ApiResult<PkRun?>> run(String job) async => const ApiSuccess(null);

  @override
  Future<ApiResult<List<PkRun>>> runs({bool failedOnly = false}) async {
    runsAsked.add(failedOnly);
    return ApiSuccess([for (final r in runList) if (!failedOnly || r.failed) r]);
  }

  @override
  Future<ApiResult<bool>> cancelRun(String job) async => const ApiSuccess(true);

  @override
  Future<ApiResult<bool>> runFailed(String job, {required String error, required String cause}) async => const ApiSuccess(true);

  @override
  Future<ApiResult<int>> propose(
      {required String title, required List<PkLine> lines, String? constraints, int? orderId, PkFile? orderFile, String? job, PkStop? stop, String? engine}) async {
    proposed.add((title, lines, constraints, orderId));
    return const ApiSuccess(5);
  }

  @override
  Future<ApiResult<PkDecision>> decide(int id, {required bool adopt, PkPacking? taken, PkFile? takenFile}) async {
    decided.add((id, adopt, taken, takenFile?.name));
    if (!adopt) {
      current = _proposal(status: 'rejected');
      return const ApiSuccess((diff: null, review: null, rulesVersion: null));
    }
    if (taken == null) {
      current = _proposal(status: 'adopted');
      return const ApiSuccess((diff: null, review: null, rulesVersion: null));
    }
    const diff = PkDiff(changes: [
      PkChange(kind: 'moved', label: 'TN-200', proposed: {'1': 40}, taken: {'2': 40}),
    ], same: 1, palletsProposed: 1, palletsTaken: 2);
    const review = PkReview(summary: '重いノートを別のパレットに分けた', lessons: ['1パレット10kgを超えたら重いものを分ける']);
    current = _proposal(status: 'adopted', diff: diff, review: review, newRules: 2);
    return const ApiSuccess((diff: diff, review: review, rulesVersion: 2));
  }

  /// 覚えたこと (0322).
  List<PkLesson> lessonList = const [];
  PkAgentStats statsNow = const PkAgentStats();
  final savedLessons = <(int?, String?, String?)>[];

  @override
  Future<ApiResult<List<PkLesson>>> lessons() async => ApiSuccess(lessonList);

  @override
  Future<ApiResult<int>> saveLesson({int? id, String? text, String? status}) async {
    savedLessons.add((id, text, status));
    return ApiSuccess(id ?? 99);
  }

  @override
  Future<ApiResult<PkAgentStats>> agentStats() async => ApiSuccess(statsNow);

  @override
  Future<ApiResult<PkDecision>> learn(int id, PkPacking taken) async => const ApiSuccess((diff: null, review: null, rulesVersion: null));

  @override
  Future<ApiResult<PkAnswer>> ask(String message,
          {required List<PkLine> lines, required Map<int, Map<int, int>> pallets, Set<int> tallOk = const {}, List<(bool, String)> talk = const [], String? constraints, String? made}) async =>
      const ApiSuccess(PkAnswer(reply: ''));

  @override
  Future<ApiResult<PkRules>> rules() async => ApiSuccess(rulesNow);

  @override
  Future<ApiResult<List<PkRules>>> rulesHistory() async => ApiSuccess([rulesNow]);

  @override
  Future<ApiResult<int>> saveRules(String bodyMd, {String? note}) async {
    savedRules.add((bodyMd, note));
    rulesNow = PkRules(version: rulesNow.version + 1, bodyMd: bodyMd, note: note);
    return ApiSuccess(rulesNow.version);
  }

  @override
  Future<ApiResult<Uint8List>> fileBytes(String path) async => ApiSuccess(Uint8List.fromList([1]));
}

void main() {
  final picker = _Picker();
  setUpAll(() => FilePicker.platform = picker);
  setUp(() {
    picker.saved.clear();
    picker.toPick.clear();
  });

  test('a proposal as the server keeps it: pallets, what was taken, the differences and the review', () {
    final p = PkProposal.fromJson(const {
      'id': 5,
      'title': 'ORD-001',
      'status': 'adopted',
      'input_lines': [
        {'line_no': 1, 'product_code': 'TN-100B', 'qty': 6},
      ],
      'proposal': {
        'pallets': [
          {
            'no': 1,
            'est_weight_kg': 0.08,
            'lines': [
              {'line_no': 1, 'pallet_no': 1, 'product_code': 'TN-100B', 'qty': 6, 'reason': '軽い'},
            ],
          },
        ],
        'warnings': ['サイズ不明'],
      },
      'final': {
        'pallets': [
          {'no': 2, 'weight_kg': 1.5},
        ],
        'lines': [
          {'line_no': 1, 'pallet_no': 2, 'product_code': 'TN-100B', 'qty': 6},
        ],
      },
      'diff': {
        'changes': [
          {'kind': 'moved', 'label': 'TN-100B', 'proposed': {'1': 6}, 'final': {'2': 6}},
        ],
        'same': 0,
        'pallets_proposed': 1,
        'pallets_final': 1,
      },
      'review': {'summary': '別のパレットへ', 'lessons': ['軽いものは2番へ']},
      'new_rules_version': 3,
      'rules_version': 2,
      'example_ids': [1, 4],
    });
    expect(p.pallets.single.weightKg, 0.08);
    expect(p.pallets.single.lines.single.reason, '軽い');
    expect(p.warnings, ['サイズ不明']);
    expect((p.takenPallets.single.no, p.takenLines.single.palletNo), (2, 2));
    expect(p.diff!.changes.single.taken, {'2': 6.0});
    expect(p.review!.lessons, ['軽いものは2番へ']);
    expect((p.newRulesVersion, p.rulesVersion, p.changed), (3, 2, true));
    expect(p.exampleIds, [1, 4]);
    expect(p.palletCount, 1);
  });

  test('the proposal file: one row a product, its pallet, a subtotal for each pallet, and how to send changes back', () {
    final rows = readXlsx(buildProposalXlsx(AppLocalizationsJa(), _proposal()));
    final head = rows.indexWhere((r) => r.isNotEmpty && r.first == 'パレット');
    expect(head, greaterThan(0));
    expect(rows.take(head).expand((r) => r).join(' '), contains('直したファイルで採用'));
    expect(rows[head + 1].sublist(0, 3), ['1', 'テストペン 黒', 'TN-100B']);
    expect(rows[head + 1].last, '軽いものは上に');
    expect(rows[head + 3][1], contains('1'));
    expect(rows[head + 3][5], '46');
    expect(rows[head + 3].last, '約10.08kg');
  });

  testWidgets('a proposal is asked for an order: its stock (else what was ordered) and the conditions go to the AI', (tester) async {
    final pk = _FakePacking();
    final repo = FakeProcurementRepository(
      orderRows: const [PcOrderRow(id: 1, orderNo: 'ORD-001', title: 'テスト注文')],
      orderList: const [
        PcOrder(id: 1, orderNo: 'ORD-001', lines: [
          PcOrderLine(id: 11, lineNo: 1, productCode: 'TN-100B', janCode: '4909999000014', name: 'テストペン 黒', wished: 10, delivered: 10, shipped: 4),
          PcOrderLine(id: 12, lineNo: 2, productCode: 'TN-200', janFound: '4909999000021', name: 'テストノート', wished: 40, confirmed: 30),
        ]),
      ],
    );
    await pumpPc(tester, const PackingAiScreen(), repo, overrides: [packingAiRepositoryProvider.overrideWithValue(pk)]);
    expect(find.text('まだ提案はありません。'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('pka-new')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('pka-order')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ORD-001  テスト注文').last);
    await tester.pumpAndSettle();
    expect(find.text('2行・合計36個を読み取りました'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('pka-constraints')), '1パレット500kgまで');
    await tester.tap(find.byKey(const ValueKey('pka-propose')));
    await tester.pumpAndSettle();

    final (title, lines, constraints, orderId) = pk.proposed.single;
    expect((title, constraints, orderId), ('ORD-001', '1パレット500kgまで', 1));
    expect([for (final x in lines) (x.code, x.jan, x.qty)], [('TN-100B', '4909999000014', 6.0), ('TN-200', '4909999000021', 30.0)]);

    // The proposal opened: its pallet, why, what to check.
    expect(find.text('過去の事例#3と同じくメーカーごとにまとめました。'), findsOneWidget);
    expect(find.text('軽いものは上に'), findsOneWidget);
    expect(find.text('・TN-200 の箱サイズが分からない'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('pka-save-xlsx')));
    await tester.pumpAndSettle();
    expect(picker.saved.keys.single, 'ORD-001_AI提案パッキングリスト.xlsx');
  });

  testWidgets('taken as a person changed it: the file read, the differences and what the AI learned shown', (tester) async {
    final pk = _FakePacking()
      ..packingRead = (
        pallets: const [PkPallet(no: 1), PkPallet(no: 2)],
        lines: const [PkLine(lineNo: 1, palletNo: 1, code: 'TN-100B', qty: 6), PkLine(lineNo: 2, palletNo: 2, code: 'TN-200', qty: 40)],
      );
    await pumpPc(tester, const PkProposalScreen(id: 5), FakeProcurementRepository(),
        overrides: [packingAiRepositoryProvider.overrideWithValue(pk)]);
    expect(find.text('提案中'), findsOneWidget);
    picker.toPick.add(_file('直したパッキング.xlsx'));
    await tapMenu(tester, 'pka-more', 'pka-adopt-changed');
    await tester.pumpAndSettle();

    final (id, adopt, taken, name) = pk.decided.single;
    expect((id, adopt, taken!.lines.length, name), (5, true, 2, '直したパッキング.xlsx'));
    expect(find.text('採用（修正あり）'), findsOneWidget);
    expect(find.byKey(const ValueKey('pka-diff')), findsOneWidget);
    expect(find.text('パレット数 提案1→採用2・同じ1品・違い1品'), findsOneWidget);
    expect(find.text('別のパレットへ'), findsOneWidget);
    expect(find.text('P2×40'), findsOneWidget);
    expect(find.text('・1パレット10kgを超えたら重いものを分ける'), findsOneWidget);
    expect(find.text('ルールを v2 に更新しました'), findsWidgets);
    expect(find.byKey(const ValueKey('pka-adopt')), findsNothing);
  });

  testWidgets('taken as it is, or not taken', (tester) async {
    final pk = _FakePacking();
    await pumpPc(tester, const PkProposalScreen(id: 5), FakeProcurementRepository(),
        overrides: [packingAiRepositoryProvider.overrideWithValue(pk)]);
    await tapMenu(tester, 'pka-more', 'pka-reject');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('pka-confirm')));
    await tester.pumpAndSettle();
    expect((pk.decided.single.$2, pk.decided.single.$3), (false, null));
    expect(find.text('不採用'), findsOneWidget);
  });

  testWidgets('an example is kept from an order file and its packing list', (tester) async {
    final pk = _FakePacking()
      ..packingRead = (pallets: const [PkPallet(no: 1)], lines: const [PkLine(lineNo: 1, palletNo: 1, code: 'TN-100B', qty: 6)]);
    final repo = FakeProcurementRepository(readResult: const PcRead(lines: [
      PcLine(productCode: 'TN-100B', name: 'テストペン 黒', wished: 6),
      PcLine(productCode: 'TN-200', wished: 40),
    ]));
    await pumpPc(tester, const PackingAiScreen(), repo, overrides: [packingAiRepositoryProvider.overrideWithValue(pk)]);
    await tester.tap(find.byKey(const ValueKey('pka-tab-examples')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('pka-add-example')));
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(find.byKey(const ValueKey('pka-example-save'))).onPressed, isNull);
    picker.toPick.addAll([_file('発注_2025.xlsx'), _file('パッキング_2025.xlsx')]);
    await tester.tap(find.byKey(const ValueKey('pka-example-order')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('pka-example-packing')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('pka-example-save')));
    await tester.pumpAndSettle();
    final (title, orderLines, packing, orderName, packingName) = pk.savedExamples.single;
    expect((title, orderName, packingName), ('パッキング_2025.xlsx', '発注_2025.xlsx', 'パッキング_2025.xlsx'));
    expect([for (final x in orderLines) (x.code, x.qty)], [('TN-100B', 6.0), ('TN-200', 40.0)]);
    expect(packing.lines.single.palletNo, 1);
    expect(find.text('事例を登録しました（発注2行・パッキング1行・1パレット）'), findsOneWidget);
  });

  testWidgets('finished PLs learnt from together: cartons, Descriptions, each an example once; what cannot be read said', (tester) async {
    final pk = _FakePacking()..exampleList = const [PkExample(id: 1, title: '前のPL', packingFileName: '前_PL.xlsx')];
    final repo = FakeProcurementRepository();
    final goods = FakeGoodsRepository();
    PlatformFile pl(String name) {
      final b = buildXlsx(sheetName: 'PL', headers: const ['箱番号', '品名', '品番', '数量', 'サイズ', '重量（kg）'], rows: const [
        ['1', 'Ballpoint Pen', 'TN-100B', 100, '40*30*20', 5.4],
        ['2', 'Notebook', 'TN-200', 10, '40*30*20', 2.1],
        [null, 'Ballpoint Pen', 'TN-100B', 20, null, null],
      ]);
      return PlatformFile(name: name, size: b.length, bytes: b);
    }

    await pumpPc(tester, const PackingAiScreen(), repo, goods: goods, overrides: [packingAiRepositoryProvider.overrideWithValue(pk)]);
    await tester.tap(find.byKey(const ValueKey('pka-tab-examples')));
    await tester.pumpAndSettle();
    picker.toPick.addAll([pl('テスト_PL.xlsx'), pl('前_PL.xlsx'), _file('読めない.xlsx')]);
    await tester.tap(find.byKey(const ValueKey('pka-learn-pls')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('learn-pls-done')), findsOneWidget);
    expect(find.text('2 枚の PL を学習しました'), findsOneWidget);
    expect(find.textContaining('読めない.xlsx'), findsOneWidget);
    expect(repo.cartonsLearnt.single, {'code': 'TN-100B', 'pcs': 100, 'l': 40.0, 'w': 30.0, 'h': 20.0, 'kg': 5.4});
    expect([for (final n in goods.learnt) (n.code, n.nameEn)], [('TN-100B', 'Ballpoint Pen'), ('TN-200', 'Notebook')]);
    final (title, _, packing, _, name) = pk.savedExamples.single;
    expect((title, name, packing.pallets.length), ('テスト_PL', 'テスト_PL.xlsx', 0));
    expect([for (final x in packing.lines) (x.code, x.note)], [('TN-100B', '箱1'), ('TN-200', '箱2'), ('TN-100B', '箱2')]);
  });

  testWidgets('the rules (MD) are read, edited by hand into a new version and saved as a file', (tester) async {
    final pk = _FakePacking();
    await pumpPc(tester, const PackingAiScreen(), FakeProcurementRepository(), overrides: [packingAiRepositoryProvider.overrideWithValue(pk)]);
    await tester.tap(find.byKey(const ValueKey('pka-tab-rules')));
    await tester.pumpAndSettle();
    expect(find.text('v1'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('pka-rules-md')));
    await tester.pumpAndSettle();
    expect(utf8.decode(picker.saved['packing_rules_v1.md']!), contains('重いものは下に'));

    await tester.tap(find.byKey(const ValueKey('pka-rules-edit')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('pka-rules-text')), '# パッキングの決まり\n\n- 重いものは下に\n- 割れ物は上に');
    await tester.tap(find.byKey(const ValueKey('pka-rules-save')));
    await tester.pumpAndSettle();
    expect(pk.savedRules.single, ('# パッキングの決まり\n\n- 重いものは下に\n- 割れ物は上に', '手で編集'));
    expect(find.text('v2'), findsOneWidget);
  });

  testWidgets('the run log (0305): how each run ended, at which step and why; the causes most met with what to do', (tester) async {
    PkRun run(String job, String status, {String? stage, String? cause, String? error, int? pallets}) => PkRun.fromJson({
          'job': job, 'status': status, 'title': '出庫 $job', 'products': 150, 'stage': stage, 'error_stage': stage, 'cause': cause,
          'error': error, 'pallets': pallets, 'ms': 72000, 'started_at': '2026-12-20T08:00:00Z',
          'stages': [
            const {'stage': 'knowledge', 'at': '2026-12-20T08:00:01Z'},
            if (stage != null) {'stage': stage, 'at': '2026-12-20T08:00:05Z', 'note': '150 品目'},
          ],
        });
    final pk = _FakePacking()
      ..runList = [
        run('pk-run00001', 'done', stage: 'save', pallets: 3),
        run('pk-run00002', 'failed', stage: 'ai', cause: 'timeout', error: 'The signal has been aborted'),
        run('pk-run00003', 'failed', stage: 'ai', cause: 'timeout', error: 'Connection timeout'),
        run('pk-run00004', 'lost', stage: 'harness'),
        run('pk-run00005', 'cancelled', stage: 'ai', cause: 'cancelled'),
      ];
    await pumpPc(tester, const PackingAiScreen(tab: 'runs'), FakeProcurementRepository(),
        size: const Size(1400, 1800), overrides: [packingAiRepositoryProvider.overrideWithValue(pk)]);
    await tester.pumpAndSettle();
    expect(find.text('直近 5 回: 完了 1・作れなかった 3・中止 1'), findsOneWidget);
    expect(find.byKey(const ValueKey('prn-improve-timeout')), findsOneWidget);
    expect(find.textContaining('時間内に終わりませんでした × 2 回 → 品目が多いと時間がかかります'), findsOneWidget);
    expect(find.textContaining('途中で止まりました（サーバーの時間制限の可能性） × 1 回'), findsOneWidget);
    expect(find.text('3 枚・72 秒'), findsOneWidget);
    expect(find.text('AIが振り分ける の段階で: 時間内に終わりませんでした'), findsNWidgets(2));
    expect(find.text('決まりを直して試す の段階で: 途中で止まりました（サーバーの時間制限の可能性）'), findsOneWidget);
    // Opened: what to do, each step, the error as it was.
    await tester.tap(find.byKey(const ValueKey('prn-run-pk-run00002')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('prn-run-error-pk-run00002')), findsOneWidget);
    expect(find.textContaining('5. AIが振り分ける（150 品目）'), findsOneWidget);
    // Only those that could not be made.
    await tester.tap(find.byKey(const ValueKey('prn-only-failed')));
    await tester.pumpAndSettle();
    expect(pk.runsAsked.last, isTrue);
    expect(find.byKey(const ValueKey('prn-run-pk-run00001')), findsNothing);
    expect(find.text('直近 3 回: 完了 0・作れなかった 3・中止 0'), findsOneWidget);
  });

  test('0322: how the agent does: the last five taken against the five before', () {
    final s = PkAgentStats.fromJson(const {
      'taken': [
        {'id': 9, 'kept': 1},
        {'id': 8, 'kept': 0.9},
        {'id': 7, 'kept': null},
        {'id': 6, 'kept': 0.8},
      ],
      'active': 2,
      'candidates': 1,
      'examples': 12,
    });
    expect(s.now, closeTo(0.9, 1e-9));
    expect(s.before, isNull);
    expect((s.active, s.candidates, s.examples), (2, 1, 12));
    expect(const PkAgentStats(kept: [1, 1, 1, 1, 1, .5, .7]).before, closeTo(0.6, 1e-9));
  });

  testWidgets('0322: what the agent has learnt: a candidate taken up, one put aside, one taught', (tester) async {
    final pk = _FakePacking()
      ..statsNow = const PkAgentStats(kept: [0.95, 0.85], active: 1, candidates: 1, examples: 4)
      ..lessonList = const [
        PkLesson(id: 1, text: '重いノートは単独のパレットにする', status: 'active', seen: 2),
        PkLesson(id: 2, text: 'テスト文具は1枚にまとめる', seen: 1),
      ];
    await pumpPc(tester, const PackingAiScreen(), FakeProcurementRepository(), overrides: [packingAiRepositoryProvider.overrideWithValue(pk)]);
    expect(find.textContaining('AIの案の 90% がそのまま使われました'), findsOneWidget);
    await tester.tap(find.text('覚えたこと・決まり'));
    await tester.pumpAndSettle();
    expect(find.text('重いノートは単独のパレットにする'), findsOneWidget);
    expect(find.text('候補'), findsOneWidget);
    await tapMenu(tester, 'agent-lesson-more-2', 'agent-lesson-use-2');
    await tester.pumpAndSettle();
    await tapMenu(tester, 'agent-lesson-more-1', 'agent-lesson-off-1');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('agent-lesson-add')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('agent-lesson-text')), '軽い箱は上の段にする');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('agent-lesson-save')));
    await tester.pumpAndSettle();
    expect(pk.savedLessons, [(2, null, 'active'), (1, null, 'off'), (null, '軽い箱は上の段にする', null)]);
  });
}
