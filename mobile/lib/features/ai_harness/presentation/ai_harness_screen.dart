import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/status_pill.dart';
import '../../../l10n/app_localizations.dart';
import '../../packing_ai/presentation/ai_common.dart';
import '../../procurement/presentation/pc_ui.dart';
import '../data/ai_harness_repository.dart';
import '../domain/ai_harness.dart';
import 'ai_harness_bar.dart' show hxDimLabel;

/// AIの改善（harness², 0252）: the rules the AI follows for reading order
/// files and for packing (each in versions, editable by hand), and the runs
/// kept — when a result failed a check, the edits of the rules tried on the
/// same work (INV, DOM), the one chosen, and whether a person took it.
class AiHarnessScreen extends ConsumerWidget {
  const AiHarnessScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    AiRulesTab rules(String kind, String help, String prefix, String stem) => AiRulesTab(
          keyPrefix: prefix,
          help: help,
          current: aiHarnessCurrentProvider(kind),
          history: aiHarnessHistoryProvider(kind),
          save: (ref, body, note) => ref.read(aiHarnessRepositoryProvider).save(kind, body, note: note),
          refresh: (ref) {
            ref.invalidate(aiHarnessCurrentProvider(kind));
            ref.invalidate(aiHarnessHistoryProvider(kind));
          },
          fileStem: stem,
        );
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l.hxNav, style: t.textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text(l.hxHelp, style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant)),
            ]),
          ),
          TabBar(isScrollable: true, tabAlignment: TabAlignment.start, tabs: [
            Tab(key: const ValueKey('hx-tab-read'), text: l.hxTabRead),
            Tab(key: const ValueKey('hx-tab-packing'), text: l.hxTabPacking),
            Tab(key: const ValueKey('hx-tab-runs'), text: l.hxTabRuns),
          ]),
          const Divider(height: 1),
          Expanded(
            child: TabBarView(children: [
              rules('order_read', l.hxReadRulesHelp, 'hx-read', 'order_read_rules'),
              rules('packing', l.hxPackingRulesHelp, 'hx-packing', 'packing_rules'),
              const _Runs(),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _Runs extends ConsumerStatefulWidget {
  const _Runs();

  @override
  ConsumerState<_Runs> createState() => _RunsState();
}

class _RunsState extends ConsumerState<_Runs> {
  String? _kind;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final runs = ref.watch(aiHarnessRunsProvider(_kind));
    return ListView(padding: const EdgeInsets.all(16), children: [
      Wrap(spacing: 8, children: [
        for (final (k, label) in [(null, l.hxAll), ('order_read', l.hxKindRead), ('packing', l.hxKindPacking)])
          ChoiceChip(
            key: ValueKey('hx-kind-${k ?? 'all'}'),
            label: Text(label),
            selected: _kind == k,
            onSelected: (_) => setState(() => _kind = k),
          ),
      ]),
      const SizedBox(height: 12),
      runs.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Text('$e', style: TextStyle(color: t.colorScheme.error)),
        data: (list) => list.isEmpty
            ? Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text(l.hxRunsEmpty, key: const ValueKey('hx-runs-empty'), style: t.textTheme.bodyMedium),
              )
            : Column(children: [for (final r in list) _RunCard(run: r)]),
      ),
    ]);
  }
}

class _RunCard extends StatelessWidget {
  const _RunCard({required this.run});

  final AiHarnessRun run;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final (status, tone) = run.adopted
        ? (run.newVersion != null ? l.hxRunAdopted(run.newVersion!) : l.hxRunAdoptedSame, StatusTone.success)
        : (l.hxRunPending, StatusTone.neutral);
    return Card(
      key: ValueKey('hx-run-${run.id}'),
      margin: const EdgeInsets.only(bottom: 8),
      child: ExpansionTile(
        title: Text(run.subject ?? '#${run.id}', maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
          Text(run.kind == 'packing' ? l.hxKindPacking : l.hxKindRead, style: t.textTheme.bodySmall),
          Text(fmtAt(run.at), style: t.textTheme.bodySmall),
          if (run.harnessVersion != null) Text('v${run.harnessVersion}', style: t.textTheme.bodySmall),
          Text(hxDimLabel(l, run.chosen), style: t.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600)),
          if (run.baseScore != null && run.bestScore != null)
            Text(l.hxRunScore(run.baseScore!, run.bestScore!), style: t.textTheme.bodySmall),
          StatusPill(label: status, tone: tone),
          if (run.corrections != null) Text(l.hxCorrections(run.corrections!), style: t.textTheme.bodySmall),
        ]),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final c in run.candidates)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Icon(c.label == run.chosen ? Icons.check_circle : Icons.circle_outlined,
                      size: 16, color: c.label == run.chosen ? t.colorScheme.primary : t.colorScheme.outline),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      '${hxDimLabel(l, c.label)}: '
                      '${c.score != null ? l.hxRunScore(run.baseScore ?? c.score!, c.score!) : c.keepBase ? l.hxKeepBase : l.hxNotTried}',
                      style: t.textTheme.bodyMedium?.copyWith(fontWeight: c.label == run.chosen ? FontWeight.w700 : null),
                    ),
                  ),
                ]),
                if (c.rationale != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 22, top: 2),
                    child: Text(c.rationale!, style: t.textTheme.bodySmall),
                  ),
                for (final p in c.problems)
                  Padding(
                    padding: const EdgeInsets.only(left: 22),
                    child: Text('・${p.message}',
                        style: t.textTheme.bodySmall
                            ?.copyWith(color: p.severity == 'error' ? t.colorScheme.error : t.colorScheme.onSurfaceVariant)),
                  ),
              ]),
            ),
        ],
      ),
    );
  }
}
