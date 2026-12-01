import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/core/ui/ai_work_log.dart';
import 'package:wms_mobile/features/stock_import/data/ai_job_steps_repository.dart';
import 'package:wms_mobile/features/stock_import/presentation/ai_step_text.dart';
import 'package:wms_mobile/l10n/app_localizations_ja.dart';

void main() {
  final l10n = AppLocalizationsJa();
  AiJobStep step(String s, [Map<String, dynamic> d = const {}]) => AiJobStep(id: 1, at: DateTime(2026), step: s, detail: d);

  test('the server\'s steps in words, the one under way marked running', () {
    expect(aiStepLine(l10n, step('extract_done', {'lines': 49, 'secs': 16}))!.text, 'AI（1回目）：49行を読み取りました（16秒）');
    final retry = aiStepLine(l10n, step('extract_retry', {'lines': 1}))!;
    expect(retry.text, contains('全行を読み直しています'));
    expect(retry.state, WorkLogState.running);
    expect(aiStepLine(l10n, step('extract_retry', {'lines': 1, 'expected': 49}))!.text, contains('約49行'));
    expect(aiStepLine(l10n, step('compare_done', {'disagree': 1, 'added': 48, 'dropped': 0}))!.text,
        '1回目と2回目を比べました：食い違い1行・追加48行・欠落0行');
    expect(aiStepLine(l10n, step('failed', {'message': 'x'}))!.state, WorkLogState.failed);
    // A step this app does not know (a newer server): left out.
    expect(aiStepLine(l10n, step('something_new')), isNull);
  });

  test('a line with a key replaces its own; the one running before is marked done', () {
    final t = DateTime(2026);
    var lines = addWorkLogLine(const [], WorkLogLine(t, 'a', state: WorkLogState.running));
    lines = addWorkLogLine(lines, WorkLogLine(t, 'web 1/3', state: WorkLogState.running, key: 'web'));
    expect(lines.first.state, WorkLogState.done);
    lines = addWorkLogLine(lines, WorkLogLine(t, 'web 3/3', key: 'web'));
    expect(lines.map((l) => l.text), ['a', 'web 3/3']);
  });
}
