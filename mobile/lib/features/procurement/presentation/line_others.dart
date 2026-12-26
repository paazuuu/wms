import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/line_others.dart';
import 'pc_ui.dart';

int _count(Iterable<PcOthers> all) => all.fold(0, (a, g) => a + g.values.length);

/// Headings and values, as the file has them.
class _Values extends StatelessWidget {
  const _Values(this.values);

  final Map<String, String> values;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Wrap(spacing: 16, runSpacing: 4, children: [
      for (final e in values.entries)
        Text.rich(TextSpan(children: [
          TextSpan(text: '${e.key}  ', style: t.textTheme.bodySmall),
          TextSpan(text: e.value),
        ])),
    ]);
  }
}

/// その他の項目 (0329), step by step: which file said what.
class PcOthersList extends StatelessWidget {
  const PcOthersList(this.all, {super.key});

  final List<PcOthers> all;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      for (final (i, g) in all.indexed) ...[
        if (i > 0) const Divider(height: 20),
        Text(
          g.kind == null ? l.othBefore : [pcStepLabel(l, g.kind!), if (g.at != null) fmtDay(g.at), if (g.who != null) g.who!].join('  '),
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        _Values(g.values),
      ],
    ]);
  }
}

/// In a table's row: a small mark, only where there is something; a tap
/// shows it. The table gets no wider for a supplier's own columns.
class PcOthersMark extends StatelessWidget {
  const PcOthersMark({super.key, required this.all, required this.title});

  final List<PcOthers> all;
  final String title;

  @override
  Widget build(BuildContext context) {
    final n = _count(all);
    if (n == 0) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    return Tooltip(
      message: l.othTitle('$n'),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => showDialog<void>(
          context: context,
          builder: (c) => AlertDialog(
            title: Text(title),
            content: SizedBox(width: 560, child: SingleChildScrollView(child: PcOthersList(all))),
            actions: [TextButton(onPressed: () => Navigator.of(c).pop(), child: Text(l.othClose))],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Icon(Icons.notes, size: 16, color: Theme.of(context).colorScheme.primary),
        ),
      ),
    );
  }
}

/// On a card: closed to one line, opened in place.
class PcOthersFold extends StatefulWidget {
  const PcOthersFold({super.key, required this.values});

  final Map<String, String> values;

  @override
  State<PcOthersFold> createState() => _PcOthersFoldState();
}

class _PcOthersFoldState extends State<PcOthersFold> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final n = widget.values.length;
    if (n == 0) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      TextButton.icon(
        style: TextButton.styleFrom(visualDensity: VisualDensity.compact, padding: const EdgeInsets.symmetric(horizontal: 4)),
        onPressed: () => setState(() => _open = !_open),
        icon: Icon(_open ? Icons.expand_less : Icons.expand_more, size: 18),
        label: Text(AppLocalizations.of(context).othTitle('$n')),
      ),
      if (_open)
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 6),
          child: _Values(widget.values),
        ),
    ]);
  }
}

/// The 備考 a paper's row has: always in sight.
class PcRowNote extends StatelessWidget {
  const PcRowNote(this.note, {super.key});

  final String? note;

  @override
  Widget build(BuildContext context) => (note ?? '').trim().isEmpty
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text('${AppLocalizations.of(context).pcColNote}  ${note!.trim()}', style: Theme.of(context).textTheme.bodySmall),
        );
}
