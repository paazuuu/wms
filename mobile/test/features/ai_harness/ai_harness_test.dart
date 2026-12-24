import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/ai_harness/data/ai_harness_repository.dart';
import 'package:wms_mobile/features/ai_harness/domain/ai_harness.dart';
import 'package:wms_mobile/features/ai_harness/presentation/ai_harness_bar.dart';
import 'package:wms_mobile/features/ai_harness/presentation/ai_harness_screen.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/procurement/presentation/order_new_screen.dart';

import '../../support/fake_ai_harness_repository.dart';
import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

class _Picker extends FilePicker {
  final toPick = <PlatformFile>[];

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
      toPick.isEmpty ? null : FilePickerResult([toPick.removeAt(0)]);
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

void main() {
  final picker = _Picker();
  setUpAll(() => FilePicker.platform = picker);

  test('what the reading says of harness² is read from its answer', () {
    final r = PcRead.fromJson({
      'lines': [],
      'harness': {
        'version': 3, 'run_id': 9, 'chosen': 'dom', 'tried': 2, 'base_score': 21, 'score': 1,
        'problems': [{'severity': 'warn', 'message': 'JAN のチェック桁が合わない行が 1 行あります'}],
      },
    });
    final h = r.harness!;
    expect((h.version, h.runId, h.chosen, h.tried, h.baseScore, h.score), (3, 9, 'dom', 2, 21, 1));
    expect(h.improved, isTrue);
    expect(h.problems.single.message, contains('チェック桁'));
    expect(PcRead.fromJson(const {'lines': []}).harness, isNull);
  });

  testWidgets('a reading with no problems says so, with the rules\' version', (tester) async {
    await pumpPc(tester, const Scaffold(body: AiHarnessBar(info: AiHarnessInfo(version: 4))), FakeProcurementRepository());
    expect(find.text('AIのチェック: 問題なし（決まり v4）'), findsOneWidget);
  });

  testWidgets('the rules were edited and the file read again: shown, and taken when the order is saved', (tester) async {
    final hx = FakeAiHarnessRepository();
    final repo = FakeProcurementRepository(
      readResult: const PcRead(
        lines: [
          PcLine(productCode: 'TN-100B', janCode: '4909999000014', wished: 6),
          PcLine(productCode: 'TN-200B', janCode: '4909999000021', wished: 3),
        ],
        harness: AiHarnessInfo(version: 1, runId: 9, chosen: 'inv', tried: 2, baseScore: 20, score: 1,
            problems: [(severity: 'warn', message: 'JAN のチェック桁が合わない行が 1 行あります')]),
      ),
    );
    await pumpPc(tester, const OrderNewScreen(), repo,
        size: const Size(1500, 1600), overrides: [aiHarnessRepositoryProvider.overrideWithValue(hx)]);
    picker.toPick.add(PlatformFile(name: '20261127注文_テスト.xlsx', size: 3, bytes: Uint8List.fromList([1, 2, 3])));
    await tester.tap(find.byKey(const ValueKey('start-read')));
    await _settle(tester);
    await openPanel(tester, 'ai');
    expect(find.byKey(const ValueKey('ai-harness-bar')), findsOneWidget);
    expect(find.textContaining('手順（INV）を採用・問題点 20 → 1'), findsOneWidget);
    expect(find.text('・JAN のチェック桁が合わない行が 1 行あります'), findsOneWidget);
    // A person corrects one count the reading got wrong, picks the supplier, and saves.
    await tester.enterText(find.byKey(const ValueKey('pc-qty-1')), '4');
    await tester.pump();
    await openPanel(tester, 'head');
    await tester.tap(find.byKey(const ValueKey('order-supplier-add')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('テスト商事').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('order-save')));
    // Rows not shown right: saved as they are, marked 未処理 (0276).
    await tester.pump(const Duration(milliseconds: 300));
    if (find.byKey(const ValueKey('unchecked-save')).evaluate().isNotEmpty) {
      await tester.tap(find.byKey(const ValueKey('unchecked-save')));
    }
    await _settle(tester);
    expect(repo.createdOrders, hasLength(1));
    expect(hx.adopted.single, (9, 77, 1));
  });

  testWidgets('the screen: the reading rules, the packing rules, and the runs with what each tried', (tester) async {
    final hx = FakeAiHarnessRepository(runList: [
      AiHarnessRun(
        id: 9,
        kind: 'order_read',
        subject: '20261127注文_テスト.xlsx',
        harnessVersion: 1,
        chosen: 'inv',
        baseScore: 20,
        bestScore: 1,
        adopted: true,
        newVersion: 2,
        corrections: 1,
        at: DateTime(2026, 12, 9, 10),
        candidates: const [
          AiCandidate(label: 'base', score: 20, problems: [(severity: 'error', message: '表にある JAN 2 件が読み取り結果にありません')]),
          AiCandidate(label: 'inv', score: 1, rationale: '途中で読むのをやめていたので、最後の行まで読む手順を足した'),
          AiCandidate(label: 'dom', keepBase: true),
        ],
      ),
      const AiHarnessRun(id: 10, kind: 'packing', subject: '12月便', chosen: 'base', baseScore: 10, bestScore: 10),
    ]);
    await pumpPc(tester, const AiHarnessScreen(), FakeProcurementRepository(),
        overrides: [aiHarnessRepositoryProvider.overrideWithValue(hx)]);
    expect(find.text('AIの改善（harness²）'), findsOneWidget);
    expect(find.byKey(const ValueKey('hx-read-rules-version')), findsOneWidget);
    expect(find.textContaining('見出しの行を確かめる'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('hx-tab-runs')));
    await tester.pumpAndSettle();
    expect(find.text('20261127注文_テスト.xlsx'), findsOneWidget);
    expect(find.text('採用 → 決まり v2'), findsOneWidget);
    expect(find.text('まだ採用されていません'), findsOneWidget);
    await tester.tap(find.text('20261127注文_テスト.xlsx'));
    await tester.pumpAndSettle();
    expect(find.text('途中で読むのをやめていたので、最後の行まで読む手順を足した'), findsOneWidget);
    expect(find.text('実務の知識（DOM）: 直す必要なし'), findsOneWidget);
    expect(find.text('・表にある JAN 2 件が読み取り結果にありません'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('hx-kind-packing')));
    await tester.pumpAndSettle();
    expect(find.text('20261127注文_テスト.xlsx'), findsNothing);
    expect(find.text('12月便'), findsOneWidget);
  });
}
