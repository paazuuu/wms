import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../l10n/app_localizations.dart';
import '../data/procurement_repository.dart';
import '../domain/receipt.dart';
import 'pc_ui.dart';

// 予定外の入荷 (0330): what came is kept as the paper says it, what was
// promised is not rewritten — and where the two part, the row says how, so
// that a person can find it, look at it, and mark it looked at.

String pcFlagLabel(AppLocalizations l, PcFlag f) => switch (f) {
      PcFlag.sameSlip => l.irSameSlip,
      PcFlag.noOrder => l.irNoOrder,
      PcFlag.extra => l.irExtra,
      PcFlag.jan => l.irJan,
      PcFlag.code => l.irCode,
      PcFlag.amount => l.irAmount,
      PcFlag.wasNone => l.irWasNone,
      PcFlag.overPromise => l.irOverPromise,
      PcFlag.closed => l.irClosed,
      PcFlag.cancelled => l.irCancelled,
      PcFlag.early => l.irEarly,
      PcFlag.price => l.irPrice,
      PcFlag.returned => l.irReturn,
      PcFlag.free => l.irFree,
      PcFlag.zero => l.irZero,
      PcFlag.edited => l.irEdited,
    };

Color _color(BuildContext context, PcFlag f) => !f.look
    ? Theme.of(context).colorScheme.primary
    : f.grave
        ? Theme.of(context).colorScheme.error
        : Colors.amber.shade800;

/// A row's flags as small tags: red (may be counted wrong), amber (parts
/// from the plan), blue (only says what the row is). [hide]: said otherwise
/// on the same row.
class PcFlagTags extends StatelessWidget {
  const PcFlagTags(this.flags, {super.key, this.hide = const {PcFlag.returned}});

  final List<PcFlag> flags;
  final Set<PcFlag> hide;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final show = [for (final f in flags) if (!hide.contains(f)) f];
    if (show.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Wrap(spacing: 6, runSpacing: 4, children: [for (final f in show) PcTag(pcFlagLabel(l, f), color: _color(context, f))]),
    );
  }
}

/// A word in a coloured frame.
class PcTag extends StatelessWidget {
  const PcTag(this.text, {super.key, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(border: Border.all(color: color), borderRadius: BorderRadius.circular(4)),
        child: Text(text, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
      );
}

/// Which rows of a paper are shown: all, those to look at, or one kind.
sealed class PcRowShow {
  const PcRowShow();

  bool takes(List<PcFlag> flags, bool look);
}

class PcShowAll extends PcRowShow {
  const PcShowAll();

  @override
  bool takes(List<PcFlag> flags, bool look) => true;
}

class PcShowLook extends PcRowShow {
  const PcShowLook();

  @override
  bool takes(List<PcFlag> flags, bool look) => look;
}

class PcShowFlag extends PcRowShow {
  const PcShowFlag(this.flag);

  final PcFlag flag;

  @override
  bool takes(List<PcFlag> flags, bool look) => flags.contains(flag);

  @override
  bool operator ==(Object other) => other is PcShowFlag && other.flag == flag;

  @override
  int get hashCode => flag.hashCode;
}

/// The pull-down above a paper's rows; nothing when every row is as planned.
class PcRowShowMenu extends StatelessWidget {
  const PcRowShowMenu({super.key, required this.rows, required this.value, required this.onChanged});

  final List<({List<PcFlag> flags, bool look})> rows;
  final PcRowShow value;
  final ValueChanged<PcRowShow> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    int count(PcRowShow s) => rows.where((r) => s.takes(r.flags, r.look)).length;
    final flags = [for (final f in PcFlag.values) if (count(PcShowFlag(f)) > 0) f];
    if (flags.isEmpty) return const SizedBox.shrink();
    final look = count(const PcShowLook());
    final entries = <(PcRowShow, String, Color?)>[
      (const PcShowAll(), l.irShowAll('${rows.length}'), null),
      if (look > 0) (const PcShowLook(), l.irShowLook('$look'), Colors.amber.shade800),
      for (final f in flags) (PcShowFlag(f), l.irShowFlag(pcFlagLabel(l, f), '${count(PcShowFlag(f))}'), _color(context, f)),
    ];
    return SizedBox(
      width: 320,
      child: InputDecorator(
        decoration: InputDecoration(labelText: l.irTitle, isDense: true, border: const OutlineInputBorder()),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<PcRowShow>(
            key: const ValueKey('ir-show'),
            isDense: true,
            isExpanded: true,
            value: entries.any((e) => e.$1 == value) ? value : const PcShowAll(),
            items: [
              for (final (s, text, color) in entries)
                DropdownMenuItem(value: s, child: Text(text, overflow: TextOverflow.ellipsis, style: TextStyle(color: color))),
            ],
            onChanged: (v) => onChanged(v ?? const PcShowAll()),
          ),
        ),
      ),
    );
  }
}

/// What came of a line against what was promised, said beside the count:
/// 欠品→入荷, or more than the plan. Null when it is as planned.
String? pcCameNote(AppLocalizations l, int? promised, int? delivered) {
  final came = delivered ?? 0;
  if (promised == null || came <= promised) return null;
  return promised == 0 ? l.irCame : l.irCameMore(fmtQty(came - promised));
}

/// The 納品 count with [pcCameNote] beside it.
class PcCameText extends StatelessWidget {
  const PcCameText({super.key, required this.promised, required this.delivered});

  final int? promised, delivered;

  @override
  Widget build(BuildContext context) {
    final note = pcCameNote(AppLocalizations.of(context), promised, delivered);
    if (note == null) return Text(fmtQty(delivered));
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Text(fmtQty(delivered)),
      const SizedBox(width: 6),
      PcTag(note, color: Colors.amber.shade800),
    ]);
  }
}

/// Asked before marking as looked at: a note, or none. Null: called off.
Future<String?> pcAskSeen(BuildContext context, String title) =>
    showDialog<String>(context: context, builder: (_) => _SeenDialog(title));

class _SeenDialog extends StatefulWidget {
  const _SeenDialog(this.title);

  final String title;

  @override
  State<_SeenDialog> createState() => _SeenDialogState();
}

class _SeenDialogState extends State<_SeenDialog> {
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 400,
        child: TextField(
          key: const ValueKey('ir-seen-note'),
          controller: _note,
          maxLength: 300,
          decoration: InputDecoration(labelText: l.irSeenNote, border: const OutlineInputBorder()),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.pcCancel)),
        FilledButton(
          key: const ValueKey('ir-seen-ok'),
          onPressed: () => Navigator.of(context).pop(_note.text.trim()),
          child: Text(MaterialLocalizations.of(context).okButtonLabel),
        ),
      ],
    );
  }
}

/// データの照合: each count worked out again from its records.
Future<void> pcShowIntegrity(BuildContext context, WidgetRef ref) async {
  final got = await pcRun(context, ref.read(procurementRepositoryProvider).integrity());
  if (got == null || !context.mounted) return;
  final to = await showDialog<int>(context: context, builder: (_) => _IntegrityDialog(got));
  if (to != null && context.mounted) context.go(AppRoutes.order(to));
}

class _IntegrityDialog extends StatelessWidget {
  const _IntegrityDialog(this.r);

  final PcIntegrity r;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = Theme.of(context).colorScheme;
    String what(String w) => switch (w) {
          'delivered' => l.irBadDelivered,
          'received' => l.irBadReceived,
          'shipped' => l.irBadShipped,
          'stock' => l.irBadStock,
          'paper' => l.irBadPaper,
          _ => l.irBadPlace,
        };
    final ok = r.bad.isEmpty;
    return AlertDialog(
      title: Text(l.irCheck),
      content: SizedBox(
        width: 560,
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(l.irCheckHelp, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 12),
          Row(children: [
            Icon(ok ? Icons.check_circle_outline : Icons.error_outline, color: ok ? s.primary : s.error),
            const SizedBox(width: 8),
            Expanded(
              child: Text(ok ? l.irCheckOk(fmtQty(r.checked)) : l.irCheckBad(fmtQty(r.bad.length)),
                  key: const ValueKey('ir-check'), style: TextStyle(color: ok ? s.primary : s.error, fontWeight: FontWeight.w700)),
            ),
          ]),
          if (!ok)
            Flexible(
              child: ListView(shrinkWrap: true, children: [
                for (final b in r.bad)
                  ListTile(
                    dense: true,
                    title: Text([b.no, b.label].whereType<String>().join('  ')),
                    subtitle: Text(l.irBadRow(what(b.what), fmtQty(b.have), fmtQty(b.want))),
                    onTap: b.orderId == null ? null : () => Navigator.of(context).pop(b.orderId),
                  ),
              ]),
            ),
        ]),
      ),
      actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(MaterialLocalizations.of(context).closeButtonLabel))],
    );
  }
}
