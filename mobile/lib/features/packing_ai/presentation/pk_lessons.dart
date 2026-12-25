import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/menu_button.dart';
import '../../../core/ui/status_pill.dart';
import '../../../l10n/app_localizations.dart';
import '../../procurement/presentation/pc_ui.dart';
import '../data/packing_ai_repository.dart';
import '../domain/packing_ai.dart';

String _pct(double v) => '${(v * 100).round()}';

/// How the packing agent does (0322): how much of its proposals was used as
/// it was, and what it has to go by.
class PkAgentStatsLine extends ConsumerWidget {
  const PkAgentStatsLine({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final s = ref.watch(pkAgentStatsProvider).valueOrNull;
    if (s == null) return const SizedBox.shrink();
    final now = s.now, before = s.before;
    return Column(key: const ValueKey('agent-stats'), crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(
        now == null
            ? l.agStatsNone
            : [l.agStats('${s.kept.take(5).length}', _pct(now)), if (before != null) l.agStatsBefore(_pct(before))].join(' '),
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      Text(l.agStatsHas('${s.active}', '${s.candidates}', '${s.examples}'), style: t.textTheme.bodySmall),
    ]);
  }
}

/// 覚えたこと (0322): what the agent has learnt, one sentence each; a person
/// takes one up, puts it aside, rewords it, or teaches a new one.
class PkLessons extends ConsumerWidget {
  const PkLessons({super.key});

  Future<void> _save(BuildContext context, WidgetRef ref, {int? id, String? text, String? status}) async {
    final done = await pcRun(context, ref.read(packingAiRepositoryProvider).saveLesson(id: id, text: text, status: status));
    if (done == null) return;
    ref.invalidate(pkLessonsProvider);
    ref.invalidate(pkAgentStatsProvider);
  }

  Future<void> _write(BuildContext context, WidgetRef ref, [PkLesson? x]) async {
    final text = await showDialog<String>(context: context, builder: (_) => _LessonDialog(text: x?.text ?? '', add: x == null));
    if (text == null || !context.mounted) return;
    await _save(context, ref, id: x?.id, text: text);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final rights = ref.watch(pcRightsProvider);
    final can = rights.edit || rights.ship;
    return PcSection(
      key: const ValueKey('agent-lessons'),
      title: l.agLessons,
      trailing: can
          ? FilledButton.icon(
              key: const ValueKey('agent-lesson-add'),
              onPressed: () => _write(context, ref),
              icon: const Icon(Icons.school_outlined, size: 18),
              label: Text(l.agAdd))
          : null,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(l.agLessonsHelp, style: t.textTheme.bodySmall),
        const SizedBox(height: 8),
        ref.watch(pkLessonsProvider).when(
              loading: () => const LinearProgressIndicator(),
              error: (e, _) => Text('$e', style: TextStyle(color: t.colorScheme.error)),
              data: (xs) => xs.isEmpty
                  ? Text(l.agNoLessons)
                  : Column(children: [
                      for (final x in xs)
                        ListTile(
                          key: ValueKey('agent-lesson-${x.id}'),
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: Text(x.text, style: TextStyle(color: x.status == 'off' ? t.disabledColor : null)),
                          subtitle: Text([
                            x.origin == 'person' ? l.agFromPerson : l.agFromChange,
                            if (x.seen > 0) l.agSeen('${x.seen}'),
                            if (x.against > 0) l.agAgainst('${x.against}'),
                            if (x.at != null) fmtDay(x.at),
                            if (x.origin == 'person' && x.by != null) x.by!,
                          ].join(' · ')),
                          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                            StatusPill(
                                dense: true,
                                tone: switch (x.status) { 'active' => StatusTone.info, 'off' => StatusTone.neutral, _ => StatusTone.warning },
                                label: switch (x.status) { 'active' => l.agActive, 'off' => l.agOff, _ => l.agCandidate }),
                            if (can)
                              MenuButton(key: ValueKey('agent-lesson-more-${x.id}'), tooltip: l.mnMore, actions: [
                                if (x.status != 'active')
                                  MenuAction(l.agUse, () => _save(context, ref, id: x.id, status: 'active'),
                                      icon: Icons.check, key: ValueKey('agent-lesson-use-${x.id}')),
                                if (x.status != 'off')
                                  MenuAction(l.agStop, () => _save(context, ref, id: x.id, status: 'off'),
                                      icon: Icons.block, key: ValueKey('agent-lesson-off-${x.id}')),
                                MenuAction(l.agEdit, () => _write(context, ref, x), icon: Icons.edit_outlined, key: ValueKey('agent-lesson-edit-${x.id}')),
                              ]),
                          ]),
                        ),
                    ]),
            ),
      ]),
    );
  }
}

class _LessonDialog extends StatefulWidget {
  const _LessonDialog({required this.text, required this.add});

  final String text;
  final bool add;

  @override
  State<_LessonDialog> createState() => _LessonDialogState();
}

class _LessonDialogState extends State<_LessonDialog> {
  late final _c = TextEditingController(text: widget.text);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.add ? l.agAdd : l.agEdit),
      content: SizedBox(
        width: 480,
        child: TextField(
          key: const ValueKey('agent-lesson-text'),
          controller: _c,
          autofocus: true,
          maxLength: 300,
          minLines: 2,
          maxLines: 4,
          decoration: InputDecoration(hintText: l.agAddHint, border: const OutlineInputBorder()),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.pcCancel)),
        ListenableBuilder(
          listenable: _c,
          builder: (context, _) => FilledButton(
            key: const ValueKey('agent-lesson-save'),
            onPressed: _c.text.trim().length < 4 ? null : () => Navigator.of(context).pop(_c.text.trim()),
            child: Text(l.pcSave),
          ),
        ),
      ],
    );
  }
}
