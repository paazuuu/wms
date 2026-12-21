import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/status_pill.dart';
import '../../../l10n/app_localizations.dart';
import '../../procurement/presentation/pc_ui.dart';
import '../data/packing_ai_repository.dart';
import '../domain/packing_ai.dart';

// AIでパレットに振り分ける, as it goes and as it went (0305): how far a run
// has got, why one could not be made and what to do, and the run log.

String pkStageLabel(AppLocalizations l, PkStage? s) => switch (s) {
      PkStage.knowledge => l.prnStKnowledge,
      PkStage.cartons => l.prnStCartons,
      PkStage.examples => l.prnStExamples,
      PkStage.draft => l.prnStDraft,
      PkStage.ai => l.prnStAi,
      PkStage.check => l.prnStCheck,
      PkStage.harness => l.prnStHarness,
      PkStage.split => l.prnStSplit,
      PkStage.save => l.prnStSave,
      null => '—',
    };

/// The cause a run is filed under: its own, or 'lost' when it was cut off.
String pkRunCause(PkRun r) => r.status == PkRunStatus.lost ? 'lost' : (r.cause ?? 'other');

String pkCauseLabel(AppLocalizations l, String cause) => switch (cause) {
      'quota' => l.prnCauseQuota,
      'key' => l.prnCauseKey,
      'timeout' => l.prnCauseTimeout,
      'ai_down' => l.prnCauseAiDown,
      'bad_answer' => l.prnCauseBadAnswer,
      'no_pallets' => l.prnCauseNoPallets,
      'save' => l.prnCauseSave,
      'network' => l.prnCauseNetwork,
      'lost' => l.prnCauseLost,
      'cancelled' => l.prnCauseCancelled,
      _ => l.prnCauseOther,
    };

/// What to do about a cause; null when nothing is to be done (stopped).
String? pkCauseFix(AppLocalizations l, String cause) => switch (cause) {
      'quota' => l.prnFixQuota,
      'key' => l.prnFixKey,
      'timeout' => l.prnFixTimeout,
      'ai_down' => l.prnFixAiDown,
      'bad_answer' => l.prnFixBadAnswer,
      'no_pallets' => l.prnFixNoPallets,
      'save' => l.prnFixSave,
      'network' => l.prnFixNetwork,
      'lost' => l.prnFixLost,
      'cancelled' => null,
      _ => l.prnFixOther,
    };

/// The cause of a call that came back with nothing from the function: no
/// answer at all (the connection), or time run out.
String pkClientCause(String message, int? statusCode) {
  final m = message.toLowerCase();
  if (m.contains('timeout') || m.contains('timed out') || statusCode == 504 || statusCode == 546) return 'timeout';
  if (statusCode == null) return 'network';
  return 'other';
}

(String, StatusTone) _status(AppLocalizations l, PkRunStatus s) => switch (s) {
      PkRunStatus.running => (l.prnStatusRunning, StatusTone.warning),
      PkRunStatus.done => (l.prnStatusDone, StatusTone.info),
      PkRunStatus.failed => (l.prnStatusFailed, StatusTone.danger),
      PkRunStatus.cancelled => (l.prnStatusCancelled, StatusTone.warning),
      PkRunStatus.lost => (l.prnStatusLost, StatusTone.danger),
    };

/// A run as it goes: how much of the whole, which step of how many, the
/// seconds so far; each step done, at, or to come; and 中止.
class PkRunProgress extends StatelessWidget {
  const PkRunProgress({super.key, required this.run, required this.secs, this.onCancel, required this.now});

  final PkRun? run;
  final int secs;
  final DateTime now;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final small = t.textTheme.bodySmall;
    final r = run;
    final at = r?.stage;
    final pct = r == null ? 0.0 : r.progress(now);
    final note = r?.steps.where((x) => x.stage == at).lastOrNull?.note;
    return Column(key: const ValueKey('pai-progress'), crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(key: const ValueKey('pai-progress-bar'), value: at == null ? null : pct, minHeight: 8),
          ),
        ),
        const SizedBox(width: 12),
        if (onCancel != null)
          OutlinedButton.icon(
            key: const ValueKey('pai-cancel'),
            onPressed: onCancel,
            style: OutlinedButton.styleFrom(foregroundColor: t.colorScheme.error, side: BorderSide(color: t.colorScheme.error)),
            icon: const Icon(Icons.stop_circle_outlined, size: 18),
            label: Text(l.prnCancel),
          ),
      ]),
      const SizedBox(height: 8),
      Text(
        at == null
            ? l.prnStarting('$secs')
            : l.prnProgress('${(pct * 100).floor()}', '${at.index + 1}', '${PkStage.values.length}', pkStageLabel(l, at), '$secs'),
        key: const ValueKey('pai-progress-text'),
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      if ((note ?? '').isNotEmpty) Text(note!, style: small),
      const SizedBox(height: 6),
      Wrap(spacing: 14, runSpacing: 4, children: [
        for (final s in PkStage.values)
          Row(key: ValueKey('pai-step-${s.name}'), mainAxisSize: MainAxisSize.min, children: [
            Icon(
              at != null && s.index < at.index
                  ? Icons.check_circle
                  : s == at
                      ? Icons.hourglass_top
                      : Icons.radio_button_unchecked,
              size: 14,
              color: at != null && s.index < at.index
                  ? t.colorScheme.primary
                  : s == at
                      ? Colors.amber.shade800
                      : t.colorScheme.outline,
            ),
            const SizedBox(width: 4),
            Text('${s.index + 1}. ${pkStageLabel(l, s)}',
                style: small?.copyWith(
                    fontWeight: s == at ? FontWeight.w700 : null,
                    color: at != null && s.index > at.index ? t.colorScheme.outline : null)),
          ]),
      ]),
    ]);
  }
}

/// The last run, when it could not be made or was stopped: at which step,
/// why, what to do, and the way to the run log.
class PkRunEndNote extends StatelessWidget {
  const PkRunEndNote({super.key, required this.run, this.onLog});

  final PkRun run;
  final VoidCallback? onLog;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final cancelled = run.status == PkRunStatus.cancelled;
    final cause = pkRunCause(run);
    final fix = cancelled ? null : pkCauseFix(l, cause);
    final stage = pkStageLabel(l, run.errorStage ?? run.stage);
    final color = cancelled ? Colors.amber.shade800 : t.colorScheme.error;
    return Container(
      key: const ValueKey('pai-last'),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(border: Border.all(color: color.withValues(alpha: 0.6)), borderRadius: BorderRadius.circular(8)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(cancelled ? l.prnLastCancelled(stage) : l.prnLastFailed(stage, pkCauseLabel(l, cause)),
            key: const ValueKey('pai-last-text'), style: TextStyle(color: color, fontWeight: FontWeight.w700)),
        if (fix != null) Text(l.prnFix(fix), key: const ValueKey('pai-last-fix'), style: t.textTheme.bodySmall),
        if (!cancelled && (run.error ?? '').isNotEmpty)
          Text(run.error!, maxLines: 2, overflow: TextOverflow.ellipsis, style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.outline)),
        if (onLog != null)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              key: const ValueKey('pai-log'),
              onPressed: onLog,
              icon: const Icon(Icons.receipt_long_outlined, size: 18),
              label: Text(l.prnSeeLog),
            ),
          ),
      ]),
    );
  }
}

final pkRunsProvider = FutureProvider.autoDispose.family<List<PkRun>, bool>((ref, failedOnly) async {
  final r = await ref.watch(packingAiRepositoryProvider).runs(failedOnly: failedOnly);
  return r.when(success: (d) => d, failure: (m) => throw m);
});

/// The run log: each run, newest first — how it ended, at which step and
/// why — and, over them, the causes most often met with what to do.
class PkRunsTab extends ConsumerStatefulWidget {
  const PkRunsTab({super.key});

  @override
  ConsumerState<PkRunsTab> createState() => _PkRunsTabState();
}

class _PkRunsTabState extends ConsumerState<PkRunsTab> {
  bool _failedOnly = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final runs = ref.watch(pkRunsProvider(_failedOnly));
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text(l.prnLogHelp, style: t.textTheme.bodySmall),
      const SizedBox(height: 8),
      Row(children: [
        FilterChip(
          key: const ValueKey('prn-only-failed'),
          label: Text(l.prnOnlyFailed),
          selected: _failedOnly,
          onSelected: (v) => setState(() => _failedOnly = v),
        ),
        const Spacer(),
        IconButton(
          key: const ValueKey('prn-reload'),
          tooltip: l.retry,
          onPressed: () => ref.invalidate(pkRunsProvider(_failedOnly)),
          icon: const Icon(Icons.refresh),
        ),
      ]),
      const SizedBox(height: 8),
      runs.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Text('$e', style: TextStyle(color: t.colorScheme.error)),
        data: (list) => list.isEmpty
            ? Text(l.prnNone)
            : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                _Improve(runs: list),
                const SizedBox(height: 8),
                for (final r in list) _RunTile(run: r),
              ]),
      ),
    ]);
  }
}

/// Over the runs: how they ended, and the causes of those that could not
/// be made, most often first, each with what to do.
class _Improve extends StatelessWidget {
  const _Improve({required this.runs});

  final List<PkRun> runs;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    int n(bool Function(PkRun) f) => runs.where(f).length;
    final causes = <String, int>{};
    for (final r in runs.where((r) => r.failed)) {
      causes.update(pkRunCause(r), (v) => v + 1, ifAbsent: () => 1);
    }
    final ranked = causes.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return Card(
      key: const ValueKey('prn-improve'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(
            l.prnSummary('${runs.length}', '${n((r) => r.status == PkRunStatus.done)}', '${n((r) => r.failed)}',
                '${n((r) => r.status == PkRunStatus.cancelled)}'),
            key: const ValueKey('prn-summary'),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          if (ranked.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(l.prnImprove, style: t.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700)),
            for (final e in ranked)
              Text(l.prnImproveRow(pkCauseLabel(l, e.key), '${e.value}', pkCauseFix(l, e.key) ?? ''),
                  key: ValueKey('prn-improve-${e.key}'), style: t.textTheme.bodySmall),
          ],
        ]),
      ),
    );
  }
}

class _RunTile extends StatelessWidget {
  const _RunTile({required this.run});

  final PkRun run;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final r = run;
    final (label, tone) = _status(l, r.status);
    final cause = pkRunCause(r);
    final fix = r.failed ? pkCauseFix(l, cause) : null;
    final secs = ((r.ms ?? 0) / 1000).round();
    final subtitle = switch (r.status) {
      PkRunStatus.done => l.prnRunDone('${r.pallets ?? '—'}', '$secs'),
      PkRunStatus.running => pkStageLabel(l, r.stage),
      _ => l.prnRunAt(pkStageLabel(l, r.errorStage ?? r.stage), pkCauseLabel(l, cause)),
    };
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ExpansionTile(
        key: ValueKey('prn-run-${r.job}'),
        title: Text(
          [fmtAt(r.startedAt), if ((r.title ?? '').isNotEmpty) r.title!, if (r.products != null) l.prnRunProducts('${r.products}')].join(' · '),
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(subtitle,
            key: ValueKey('prn-run-sub-${r.job}'), style: TextStyle(color: r.failed ? t.colorScheme.error : null)),
        trailing: StatusPill(tone: tone, label: label, dense: true),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (fix != null) Text(l.prnFix(fix), style: const TextStyle(fontWeight: FontWeight.w600)),
          if ((r.constraints ?? '').isNotEmpty) Text('${l.paiConditions}: ${r.constraints}', style: t.textTheme.bodySmall),
          if (r.userEmail != null) Text(r.userEmail!, style: t.textTheme.bodySmall),
          const SizedBox(height: 4),
          for (final s in r.steps)
            Text('${s.at == null ? '' : '${fmtAt(s.at)}:${s.at!.second.toString().padLeft(2, '0')}  '}'
                '${s.stage.index + 1}. ${pkStageLabel(l, s.stage)}${(s.note ?? '').isEmpty ? '' : '（${s.note}）'}',
                style: t.textTheme.bodySmall),
          if ((r.error ?? '').isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(l.prnError, style: t.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700)),
            SelectableText(r.error!, key: ValueKey('prn-run-error-${r.job}'), style: t.textTheme.bodySmall),
            TextButton.icon(
              onPressed: () => Clipboard.setData(ClipboardData(text: '${r.job}\n${r.error}')),
              icon: const Icon(Icons.copy, size: 16),
              label: Text(l.prnError),
            ),
          ],
        ],
      ),
    );
  }
}
