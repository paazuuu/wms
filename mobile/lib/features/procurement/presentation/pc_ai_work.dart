import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/ui/ai_work_log.dart';
import '../../../core/ui/reading_swarm.dart';
import '../../../l10n/app_localizations.dart';

/// AI work under way that a person waits for (looking rows up, asking the
/// stronger AI again): a window with the moving pointers, the time it has
/// taken, how far it has come, and — like a terminal — what the AI is doing
/// now. [say] adds a line; [finish] stops the motion (the log stays to
/// read when [keepOpen]), [close] takes the window away.
class PcAiWork {
  PcAiWork._(this.title, {this.hint});

  final ValueNotifier<String> title;
  final String? hint;
  final log = ValueNotifier<List<WorkLogLine>>(const []);
  final progress = ValueNotifier<(int, int)>((0, 0));
  final finished = ValueNotifier<bool>(false);
  final started = DateTime.now();

  /// The person pressed 「ここで止める」.
  bool stopped = false;
  bool _open = true;
  late final NavigatorState _nav;

  /// Opens the window over [context]. [canStop]: a button to stop where it
  /// is (what was found so far kept).
  static PcAiWork open(BuildContext context, {required String title, String? hint, bool canStop = true}) {
    final w = PcAiWork._(ValueNotifier(title), hint: hint);
    // The window is the root navigator's top route from now on (even before
    // it is first built), so that is what [close] takes away.
    w._nav = Navigator.of(context, rootNavigator: true);
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _PcAiWorkDialog(work: w, canStop: canStop),
    ).whenComplete(() => w._open = false);
    return w;
  }

  /// A line in the log: under way ([WorkLogState.running]) until the next
  /// one, or done, failed, a note. A line with the same [key] is replaced.
  void say(String text, {WorkLogState state = WorkLogState.running, String? key}) {
    if (!_open) return;
    log.value = addWorkLogLine(log.value, WorkLogLine(DateTime.now(), text, state: state, key: key));
  }

  /// The work done: the motion stopped, the last line marked done.
  void finish([String? text]) {
    if (text != null) say(text, state: WorkLogState.done);
    log.value = [for (final x in log.value) x.state == WorkLogState.running ? x.copyWith(state: WorkLogState.done) : x];
    finished.value = true;
  }

  /// The window taken away, when it is still there. (Its notifiers are
  /// left to the garbage collector: the window may still be closing.)
  void close() {
    if (_open && _nav.mounted) _nav.pop();
    _open = false;
  }

  /// Closed from its own button.
  void _closeHere(BuildContext context) {
    _open = false;
    Navigator.of(context).pop();
  }

  /// Waits until the person closes the window (after [finish]).
  Future<void> closed() async {
    while (_open) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
  }
}

class _PcAiWorkDialog extends StatefulWidget {
  const _PcAiWorkDialog({required this.work, required this.canStop});

  final PcAiWork work;
  final bool canStop;

  @override
  State<_PcAiWorkDialog> createState() => _PcAiWorkDialogState();
}

class _PcAiWorkDialogState extends State<_PcAiWorkDialog> {
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (widget.work.finished.value) {
        _tick?.cancel();
      } else {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final w = widget.work;
    final wide = MediaQuery.sizeOf(context).width >= 1000;
    return ValueListenableBuilder<bool>(
      valueListenable: w.finished,
      builder: (_, done, __) {
        final s = DateTime.now().difference(w.started).inSeconds;
        return AlertDialog(
          title: ValueListenableBuilder<String>(valueListenable: w.title, builder: (_, v, __) => Text(v)),
          content: SizedBox(
            width: wide ? 760 : 420,
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              if (w.hint != null) Text(w.hint!, style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
              const SizedBox(height: 8),
              // The pointers move while the AI works; still once it is done.
              if (!done)
                ClipRRect(
                  borderRadius: const BorderRadius.all(Radius.circular(10)),
                  child: ReadingSwarm(key: const ValueKey('ai-work-swarm'), height: wide ? 220 : 140, cursors: wide ? 18 : 12),
                ),
              const SizedBox(height: 8),
              ValueListenableBuilder<(int, int)>(
                valueListenable: w.progress,
                builder: (_, v, __) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  LinearProgressIndicator(value: done ? 1 : (v.$2 == 0 ? null : v.$1 / v.$2)),
                  const SizedBox(height: 4),
                  Text([
                    l.pcReadingElapsed('${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}'),
                    if (v.$2 > 0) l.pcFindingJansCount(v.$1, v.$2),
                  ].join('　'), style: t.textTheme.bodySmall),
                ]),
              ),
              const SizedBox(height: 8),
              ValueListenableBuilder<List<WorkLogLine>>(
                valueListenable: w.log,
                builder: (_, lines, __) =>
                    AiWorkLog(lines: lines, started: w.started, title: l.rdLogTitle, height: wide ? 220 : 160),
              ),
            ]),
          ),
          actions: [
            if (done)
              FilledButton(key: const ValueKey('ai-work-close'), onPressed: () => w._closeHere(context), child: Text(l.rcClose))
            else if (widget.canStop)
              TextButton(
                key: const ValueKey('find-jans-stop'),
                onPressed: () {
                  w.stopped = true;
                  w._closeHere(context);
                },
                child: Text(l.pcStopHere),
              ),
          ],
        );
      },
    );
  }
}
