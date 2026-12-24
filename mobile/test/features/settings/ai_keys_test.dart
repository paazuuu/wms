import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/core/api/api_result.dart';
import 'package:wms_mobile/features/procurement/presentation/pc_ui.dart';
import 'package:wms_mobile/features/settings/data/ai_keys_repository.dart';
import 'package:wms_mobile/features/settings/domain/ai_keys.dart';
import 'package:wms_mobile/features/settings/presentation/settings_screen.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

class FakeAiKeysRepository implements AiKeysRepository {
  FakeAiKeysRepository(this.keys);

  List<AiKey> keys;
  final calls = <String>[];
  Map<String, Object?>? added;
  AiPing pingAnswer = const AiPing(ok: true, model: 'gemini-test-lite', latencyMs: 420);

  AiKeys get _now => AiKeys(
        claudeKeys: claude,
        keys: keys,
        usingServerKey: !keys.any((k) => k.reading),
        lookupUsesReading: !keys.any((k) => k.lookup),
      );

  AiKey _with(AiKey k, {bool? reading, bool? lookup, bool? spare}) => AiKey(
        id: k.id, label: k.label, hint: k.hint, tier: k.tier, model: k.model, note: k.note,
        reading: reading ?? k.reading, lookup: lookup ?? k.lookup,
        lastUsedAt: k.lastUsedAt, lastOk: k.lastOk, lastErrorKind: k.lastErrorKind,
        calls24h: k.calls24h, failed24h: k.failed24h, spare: spare ?? k.spare, tripped: k.tripped,
      );

  @override
  Future<ApiResult<AiKeys>> list() async => ApiSuccess(_now);

  /// 0307: the Claude keys.
  List<ClaudeKey> claude = [];

  @override
  Future<ApiResult<int>> addClaude({required String label, required String key, String? model, String? note}) async {
    calls.add('add claude $label ${key.substring(key.length - 4)} $model');
    claude = [ClaudeKey(id: 200 + claude.length, label: label, hint: '…${key.substring(key.length - 4)}', model: model), ...claude];
    return ApiSuccess(claude.first.id);
  }

  @override
  Future<ApiResult<bool>> retireClaude(int id) async {
    calls.add('stop claude $id');
    claude = [for (final k in claude) if (k.id != id) k];
    return const ApiSuccess(true);
  }

  @override
  Future<ApiResult<int>> add(
      {required String label, required String key, String purpose = 'general', String tier = 'unknown', String? model, bool use = false, String? note}) async {
    added = {'label': label, 'key': key, 'purpose': purpose, 'tier': tier, 'model': model, 'use': use, 'note': note};
    final id = 100 + keys.length;
    keys = [...keys, AiKey(id: id, label: label, hint: '…${key.substring(key.length - 4)}', tier: tier)];
    if (use) await this.use(purpose, id);
    return ApiSuccess(id);
  }

  @override
  Future<ApiResult<bool>> use(String purpose, int? id) async {
    calls.add('use $purpose $id');
    keys = [
      for (final k in keys)
        purpose == 'general' ? _with(k, reading: k.id == id) : _with(k, lookup: k.id == id),
    ];
    return const ApiSuccess(true);
  }

  @override
  Future<ApiResult<bool>> update(int id, {String? label, String? tier, String? model, String? note, String? newKey}) async {
    calls.add('update $id $label $tier ${newKey == null ? 'same key' : 'new key'}');
    return const ApiSuccess(true);
  }

  @override
  Future<ApiResult<bool>> retire(int id) async {
    calls.add('retire $id');
    keys = keys.where((k) => k.id != id).toList();
    return const ApiSuccess(true);
  }

  @override
  Future<ApiResult<bool>> spare(int? id) async {
    calls.add('spare $id');
    keys = [for (final k in keys) _with(k, spare: k.id == id)];
    return const ApiSuccess(true);
  }

  @override
  Future<ApiResult<AiPing>> ping(int id) async {
    calls.add('ping $id');
    return ApiSuccess(pingAnswer);
  }
}

const _systemAdmin = PcRights(edit: true, receive: true, ship: true, admin: true, systemAdmin: true);
const _settingsOnly = PcRights(edit: true, receive: true, ship: true, admin: true);

List<AiKey> _keys() => [
      AiKey(id: 5, label: 'テスト本番キー', hint: '…ab12', tier: 'paid', reading: true,
          lastUsedAt: DateTime(2026, 12, 19, 23, 3), lastOk: false, lastErrorKind: 'quota', calls24h: 8, failed24h: 4),
      const AiKey(id: 6, label: 'テスト予備キー', hint: '…cd34', tier: 'free'),
    ];

Future<FakeAiKeysRepository> _pump(WidgetTester tester, PcRights rights) async {
  final keys = FakeAiKeysRepository(_keys());
  await pumpPc(tester, const Scaffold(body: SettingsScreen()), FakeProcurementRepository(),
      rights: rights, size: const Size(1400, 1600), overrides: [aiKeysRepositoryProvider.overrideWithValue(keys)]);
  await tester.pumpAndSettle();
  return keys;
}

void main() {
  testWidgets('the AI keys are for the system administrator alone, not whoever may change settings', (tester) async {
    await _pump(tester, _settingsOnly);
    expect(find.byKey(const ValueKey('set-due-days')), findsOneWidget);
    expect(find.byKey(const ValueKey('aik-section')), findsNothing);
  });

  testWidgets('the system administrator sees which key reads, how it last went, and switches', (tester) async {
    final repo = await _pump(tester, _systemAdmin);
    expect(find.text('読み取りに使うキー: テスト本番キー'), findsOneWidget);
    expect(find.text('サイズ・重量の調べものに使うキー: 読み取りと同じキー'), findsOneWidget);
    expect(find.byKey(const ValueKey('aik-in-reading-5')), findsOneWidget);
    expect(find.text('最後の呼び出し 2026/12/19 23:03: 上限・回数切れ'), findsOneWidget);
    expect(find.text('24時間: 8 回（失敗 4 回）'), findsOneWidget);
    // The key in reading has no "use for reading" button; the other has.
    await tester.tap(find.byKey(const ValueKey('aik-use-5')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('aik-spare-5')), findsOneWidget);
    expect(find.byKey(const ValueKey('aik-read-5')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('aik-use-5')));
    await tester.pumpAndSettle();
    await tapMenu(tester, 'aik-use-6', 'aik-read-6');
    await tester.pumpAndSettle();
    expect(repo.calls, ['use general 6']);
    expect(find.text('読み取りに使うキー: テスト予備キー'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('aik-reading-server')));
    await tester.pumpAndSettle();
    expect(repo.calls.last, 'use general null');
    expect(find.text('読み取りに使うキー: サーバーのキー（GEMINI_API_KEY）'), findsOneWidget);
  });

  testWidgets('a key is registered once and only its last four characters are shown', (tester) async {
    final repo = await _pump(tester, _systemAdmin);
    await tester.tap(find.byKey(const ValueKey('aik-add')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('aik-f-label')), 'テスト新キー');
    await tester.enterText(find.byKey(const ValueKey('aik-f-key')), 'too short');
    await tester.tap(find.byKey(const ValueKey('aik-f-save')));
    await tester.pumpAndSettle();
    expect(find.text('API キーの形ではありません（20文字以上・空白なし）'), findsOneWidget);
    const key = 'TESTKEY0000000000000000000wxyz';
    await tester.enterText(find.byKey(const ValueKey('aik-f-key')), key);
    expect(tester.widget<TextField>(find.byKey(const ValueKey('aik-f-key'))).obscureText, isTrue);
    await tester.tap(find.byKey(const ValueKey('aik-f-use')));
    await tester.tap(find.byKey(const ValueKey('aik-f-save')));
    await tester.pumpAndSettle();
    expect(repo.added, {'label': 'テスト新キー', 'key': key, 'purpose': 'general', 'tier': 'unknown', 'model': null, 'use': true, 'note': null});
    expect(find.text('読み取りに使うキー: テスト新キー'), findsOneWidget);
    expect(find.text('…wxyz'), findsOneWidget);
    expect(find.textContaining(key), findsNothing);
  });

  testWidgets('a key is tried, edited without retyping it, and removed after asking', (tester) async {
    final repo = await _pump(tester, _systemAdmin);
    await tester.tap(find.byKey(const ValueKey('aik-ping-6')));
    await tester.pumpAndSettle();
    expect(find.text('接続できました（gemini-test-lite・420 ミリ秒）'), findsOneWidget);
    repo.pingAnswer = const AiPing(ok: false, errorKind: 'auth');
    await tester.tap(find.byKey(const ValueKey('aik-ping-5')));
    await tester.pumpAndSettle();
    expect(find.text('接続できません: キーが無効（認証エラー）'), findsOneWidget);

    await tapMenu(tester, 'aik-more-6', 'aik-edit-6');
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('aik-f-label')), 'テスト予備キー2');
    await tester.tap(find.byKey(const ValueKey('aik-f-save')));
    await tester.pumpAndSettle();
    expect(repo.calls.last, 'update 6 テスト予備キー2 free same key');

    await tapMenu(tester, 'aik-more-6', 'aik-retire-6');
    await tester.pumpAndSettle();
    expect(find.textContaining('元に戻せません'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('aik-retire-ok')));
    await tester.pumpAndSettle();
    expect(repo.calls.last, 'retire 6');
    expect(find.byKey(const ValueKey('aik-key-6')), findsNothing);
  });

  testWidgets('the spare key takes over while the chosen one is refused or limited, and is chosen here', (tester) async {
    final keys = FakeAiKeysRepository([
      const AiKey(id: 7, label: 'テスト新キー', hint: '…ef56', reading: true, tripped: true, lastOk: false, lastErrorKind: 'auth'),
      const AiKey(id: 5, label: 'テスト元キー', hint: '…ab12', spare: true),
    ]);
    await pumpPc(tester, const Scaffold(body: SettingsScreen()), FakeProcurementRepository(),
        rights: _systemAdmin, size: const Size(1400, 1600), overrides: [aiKeysRepositoryProvider.overrideWithValue(keys)]);
    await tester.pumpAndSettle();
    expect(find.text('予備のキー：テスト元キー …ab12'), findsOneWidget);
    expect(find.byKey(const ValueKey('aik-is-spare-5')), findsOneWidget);
    expect(find.byKey(const ValueKey('aik-tripped-7')), findsOneWidget);
    expect(find.text('テスト新キー がエラー・上限のため、いまは予備の テスト元キー を使っています'), findsOneWidget);
    // The spare has no "make spare" button; the other key has.
    await tester.tap(find.byKey(const ValueKey('aik-use-5')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('aik-spare-5')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('aik-unspare-5')));
    await tester.pumpAndSettle();
    expect(keys.calls, ['spare null']);
    expect(find.text('予備のキー：なし'), findsOneWidget);
    expect(find.textContaining('いまは予備の'), findsNothing);
    await tapMenu(tester, 'aik-use-5', 'aik-spare-5');
    await tester.pumpAndSettle();
    expect(keys.calls.last, 'spare 5');
    expect(find.byKey(const ValueKey('aik-is-spare-5')), findsOneWidget);
  });

  testWidgets('a Claude key (0307) is registered apart from Gemini, the newest in use, and stopped after asking', (tester) async {
    final repo = await _pump(tester, _systemAdmin);
    expect(find.byKey(const ValueKey('ack-none')), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('ack-add')));
    await tester.tap(find.byKey(const ValueKey('ack-add')));
    await tester.pumpAndSettle();
    // No tier and no use to choose for Claude.
    expect(find.byKey(const ValueKey('aik-f-tier')), findsNothing);
    expect(find.byKey(const ValueKey('aik-f-purpose')), findsNothing);
    const key = 'TESTCLAUDE00000000000000000qrst';
    await tester.enterText(find.byKey(const ValueKey('aik-f-label')), 'テストClaude');
    await tester.enterText(find.byKey(const ValueKey('aik-f-key')), key);
    await tester.tap(find.byKey(const ValueKey('aik-f-save')));
    await tester.pumpAndSettle();
    expect(repo.calls, ['add claude テストClaude qrst null']);
    expect(repo.added, isNull);
    expect(find.text('テストClaude …qrst ・使用中'), findsOneWidget);
    expect(find.textContaining(key), findsNothing);
    expect(find.byKey(const ValueKey('ack-day')), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('ack-stop-200')));
    await tester.tap(find.byKey(const ValueKey('ack-stop-200')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('ack-stop-ok')));
    await tester.pumpAndSettle();
    expect(repo.calls.last, 'stop claude 200');
    expect(find.byKey(const ValueKey('ack-none')), findsOneWidget);
  });
}
