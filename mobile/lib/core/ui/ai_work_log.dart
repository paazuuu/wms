import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';

enum WorkLogState { running, done, failed, info }

/// One line of [AiWorkLog]: when, what, and how it went.
class WorkLogLine {
  const WorkLogLine(this.at, this.text, {this.state = WorkLogState.done, this.key});

  final DateTime at;
  final String text;
  final WorkLogState state;

  /// Lines with the same key are one line, updated (a count going up).
  final String? key;

  WorkLogLine copyWith({String? text, WorkLogState? state}) =>
      WorkLogLine(at, text ?? this.text, state: state ?? this.state, key: key);
}

/// Adds [line] to [lines]: in place of the line with its key, else at the
/// end; a line still running before it is marked done.
List<WorkLogLine> addWorkLogLine(List<WorkLogLine> lines, WorkLogLine line) {
  if (line.key != null) {
    final i = lines.indexWhere((l) => l.key == line.key);
    if (i >= 0) return [...lines]..[i] = line;
  }
  return [
    for (final l in lines) l.state == WorkLogState.running ? l.copyWith(state: WorkLogState.done) : l,
    line,
  ];
}

/// What the AI is doing, as a terminal shows a command at work: a dark box
/// of monospaced lines, each with its time since the start, the newest at
/// the bottom (followed as it grows), the one under way with a spinner.
class AiWorkLog extends StatefulWidget {
  const AiWorkLog({super.key, required this.lines, required this.started, this.title, this.height = 168});

  final List<WorkLogLine> lines;
  final DateTime started;
  final String? title;
  final double height;

  @override
  State<AiWorkLog> createState() => _AiWorkLogState();
}

class _AiWorkLogState extends State<AiWorkLog> {
  final _scroll = ScrollController();
  Timer? _spin;
  int _frame = 0;

  static const _frames = ['⠋', '⠙', '⠹', '⠸', '⠼', '⠴', '⠦', '⠧', '⠇', '⠏'];

  bool get _still => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _spin?.cancel();
    if (!_still) {
      _spin = Timer.periodic(const Duration(milliseconds: 90), (_) {
        if (mounted && widget.lines.any((l) => l.state == WorkLogState.running)) setState(() => _frame++);
      });
    }
  }

  @override
  void didUpdateWidget(AiWorkLog old) {
    super.didUpdateWidget(old);
    if (widget.lines.length != old.lines.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) {
          _scroll.animateTo(_scroll.position.maxScrollExtent,
              duration: const Duration(milliseconds: 220), curve: Curves.easeOut);
        }
      });
    }
  }

  @override
  void dispose() {
    _spin?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  String _clock(DateTime at) {
    final s = at.difference(widget.started).inSeconds.clamp(0, 99 * 60);
    return '${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    const bg = Color(0xFF0E1116), dim = Color(0xFF6E7681), ink = Color(0xFFD1D7E0);
    const ok = Color(0xFF3FB950), run = Color(0xFF58A6FF), bad = Color(0xFFF85149);
    final base = (Theme.of(context).textTheme.bodySmall ?? const TextStyle())
        .copyWith(fontFamily: AppFonts.mono, fontSize: 12, height: 1.45, color: ink);
    return Container(
      key: const ValueKey('ai-work-log'),
      height: widget.height,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF30363D)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        // A terminal's title bar: three dots and the title.
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 6, 10, 4),
          child: Row(children: [
            for (final c in const [Color(0xFFFF5F57), Color(0xFFFEBC2E), Color(0xFF28C840)])
              Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.only(right: 5),
                decoration: BoxDecoration(color: c, shape: BoxShape.circle),
              ),
            const SizedBox(width: 6),
            if (widget.title != null) Text(widget.title!, style: base.copyWith(color: dim, fontSize: 11)),
          ]),
        ),
        const Divider(height: 1, color: Color(0xFF21262D)),
        Expanded(
          child: ListView.builder(
            controller: _scroll,
            padding: const EdgeInsets.fromLTRB(10, 6, 10, 8),
            itemCount: widget.lines.length + 1,
            itemBuilder: (context, i) {
              if (i == widget.lines.length) {
                // The prompt, waiting.
                return Text.rich(TextSpan(children: [
                  const TextSpan(text: '\$ ', style: TextStyle(color: ok)),
                  TextSpan(text: _frame ~/ 5 % 2 == 0 || _still ? '▍' : ' ', style: const TextStyle(color: ink)),
                ]), style: base);
              }
              final l = widget.lines[i];
              final (mark, color) = switch (l.state) {
                WorkLogState.running => (_still ? '…' : _frames[_frame % _frames.length], run),
                WorkLogState.done => ('✓', ok),
                WorkLogState.failed => ('✗', bad),
                WorkLogState.info => ('›', dim),
              };
              return Text.rich(
                key: ValueKey('ai-work-log-$i'),
                TextSpan(children: [
                  TextSpan(text: '[${_clock(l.at)}] ', style: const TextStyle(color: dim)),
                  TextSpan(text: '$mark ', style: TextStyle(color: color)),
                  TextSpan(
                      text: l.text,
                      style: TextStyle(color: l.state == WorkLogState.failed ? bad : (l.state == WorkLogState.info ? dim : ink))),
                ]),
                style: base,
              );
            },
          ),
        ),
      ]),
    );
  }
}
