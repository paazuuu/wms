import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/procurement.dart';

String pcDeliveryStateLabel(AppLocalizations l, PcDeliveryState s) => switch (s) {
      PcDeliveryState.waiting => l.dsWaiting,
      PcDeliveryState.partial => l.dsPartial,
      PcDeliveryState.complete => l.dsComplete,
      PcDeliveryState.over => l.dsOver,
      PcDeliveryState.extra => l.dsExtra,
    };

Color pcDeliveryStateColor(ColorScheme s, PcDeliveryState d) => switch (d) {
      PcDeliveryState.waiting => s.error,
      PcDeliveryState.partial => Colors.orange.shade800,
      PcDeliveryState.complete => Colors.green.shade700,
      PcDeliveryState.over => Colors.purple.shade700,
      PcDeliveryState.extra => Colors.blue.shade700,
    };

PcDeliveryState pcStateOf(PcOverviewLine x) => pcDeliveryState(ordered: x.ordered, delivered: x.delivered, extra: x.extra);

/// A small coloured label of how a line stands between order and delivery.
class PcDeliveryChip extends StatelessWidget {
  const PcDeliveryChip(this.state, {super.key});

  final PcDeliveryState state;

  @override
  Widget build(BuildContext context) {
    final c = pcDeliveryStateColor(Theme.of(context).colorScheme, state);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.1),
        border: Border.all(color: c.withValues(alpha: 0.5)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(pcDeliveryStateLabel(AppLocalizations.of(context), state),
          style: TextStyle(color: c, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}

/// 発注と納品の差: how many lines have not come, came in part, came over or
/// were not ordered, then those lines (the complete ones on request) — so a
/// product the supplier left out is seen at once.
class PcDeliveryDiff extends StatefulWidget {
  const PcDeliveryDiff({super.key, required this.lines, this.showCase = false});

  final List<PcOverviewLine> lines;

  /// Several cases: each line says which (and from whom).
  final bool showCase;

  @override
  State<PcDeliveryDiff> createState() => _PcDeliveryDiffState();
}

class _PcDeliveryDiffState extends State<PcDeliveryDiff> {
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final counts = {for (final s in PcDeliveryState.values) s: 0};
    for (final x in widget.lines) {
      counts[pcStateOf(x)] = counts[pcStateOf(x)]! + 1;
    }
    const order = [PcDeliveryState.waiting, PcDeliveryState.partial, PcDeliveryState.over, PcDeliveryState.extra, PcDeliveryState.complete];
    final shown = [
      for (final x in widget.lines)
        if (_all || pcStateOf(x) != PcDeliveryState.complete) x
    ]..sort((a, b) => order.indexOf(pcStateOf(a)).compareTo(order.indexOf(pcStateOf(b))));
    final open = widget.lines.length - counts[PcDeliveryState.complete]!;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: Wrap(spacing: 12, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
          Text(
            l.stDiffSummary(counts[PcDeliveryState.waiting]!, counts[PcDeliveryState.partial]!, counts[PcDeliveryState.over]!,
                counts[PcDeliveryState.extra]!, counts[PcDeliveryState.complete]!),
            key: const ValueKey('diff-summary'),
            style: t.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          FilterChip(
            key: const ValueKey('diff-show-all'),
            label: Text(l.stShowComplete),
            selected: _all,
            onSelected: (v) => setState(() => _all = v),
          ),
        ]),
      ),
      if (open == 0 && !_all)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Row(children: [
            Icon(Icons.check_circle_outline, color: Colors.green.shade700),
            const SizedBox(width: 8),
            Expanded(child: Text(l.stDiffAllDone)),
          ]),
        ),
      for (final x in shown)
        ListTile(
          key: ValueKey('diff-line-${x.id}'),
          dense: true,
          leading: PcDeliveryChip(pcStateOf(x)),
          title: Text(x.label.isEmpty ? (x.janCode ?? '#${x.lineNo}') : x.label, maxLines: 2, overflow: TextOverflow.ellipsis),
          subtitle: Text([
            if (x.janCode != null) x.janCode!,
            if (widget.showCase) [x.caseNo, if (x.supplierName != null) x.supplierName!].join(' '),
            if (x.days != null && pcStateOf(x) != PcDeliveryState.complete) l.stDays(x.days!),
          ].join(' · ')),
          trailing: Text(
            l.stDiffDetail(x.ordered, x.delivered, x.extra ? 0 : x.ordered - x.delivered),
            textAlign: TextAlign.end,
            style: t.textTheme.bodySmall?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
          ),
        ),
    ]);
  }
}

/// A case's lines as the difference shows them.
List<PcOverviewLine> pcCaseOverview(PcCase c) => [for (final x in c.lines) PcOverviewLine.fromLine(c, x)];

