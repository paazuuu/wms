import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/export/xlsx.dart';
import '../../../core/ui/table_first.dart';
import '../../../l10n/app_localizations.dart';
import '../data/procurement_repository.dart';
import '../domain/procurement.dart';
import 'lines_editor.dart';
import 'order_complete.dart';
import 'order_proposal.dart' show pcDayStamp;
import 'pc_ui.dart';

/// 納品書との照合 (0285): what is not here yet of each product ordered
/// (正式発注 less what came before) set against this delivery — all of it, a
/// part, none this time, or more than was left. When the rest comes is not
/// known and never said; past our day to ask the supplier it turns red.
enum PcPlanState { full, part, none, more }

typedef PcPlanLine = ({PcLine line, int left, int now, PcPlanState state});

int _ordered(PcLine x) => x.confirmed ?? x.reply ?? (x.available == 'no' ? 0 : x.availableQty) ?? x.wished ?? 0;

/// The products still to come, each with this delivery's count ([now] by
/// line id; none: 0).
List<PcPlanLine> pcDeliveryPlan(List<PcLine> lines, Map<int, int?> now) => [
      for (final x in lines)
        if (x.id != null && _ordered(x) - (x.delivered ?? 0) > 0)
          () {
            final left = _ordered(x) - (x.delivered ?? 0);
            final n = now[x.id] ?? 0;
            final state = n <= 0
                ? PcPlanState.none
                : (n < left ? PcPlanState.part : (n > left ? PcPlanState.more : PcPlanState.full));
            return (line: x, left: left, now: n, state: state);
          }(),
    ];

/// The plan as an Excel to check the delivery note against (and keep).
Uint8List pcDeliveryPlanXlsx(AppLocalizations l, PcCase c, List<PcPlanLine> plan, {DateTime? due, bool past = false}) {
  final rows = <List<Object?>>[];
  final flagged = <(int, int)>{}, red = <(int, int)>{};
  for (final p in plan) {
    final at = rows.length;
    final state = switch (p.state) {
      PcPlanState.full => l.dpFull,
      PcPlanState.more => l.dpMore,
      PcPlanState.part || PcPlanState.none => past ? l.unPast : l.unWaiting,
    };
    if (p.state == PcPlanState.part || p.state == PcPlanState.none) (past ? red : flagged).add((at, 9));
    rows.add([
      p.line.lineNo, p.line.productCode ?? '', p.line.janCode ?? '', p.line.name ?? '', _ordered(p.line), p.line.delivered ?? 0,
      p.left, p.now == 0 ? null : p.now, p.now - p.left, state,
    ]);
  }
  return buildXlsxBook([
    XlsxSheet(
      name: l.dpTitle,
      top: [
        [l.dpTitle],
        [l.pcCaseNo, c.caseNo],
        if (c.orderNo != null) [l.pcOrderNo, c.orderNo!],
        [l.pcSupplier, c.supplierName ?? ''],
        if (due != null) [l.unDue(fmtDay(due))],
        [l.dpSheetNote],
        [],
      ],
      headers: [
        l.pcColNo, l.shColCode, l.shColJan, l.pcColName, l.pcColConfirmed, l.pcColDeliveredSoFar, l.dpColLeft, l.dpColNow,
        l.pcColGap, l.dpColState,
      ],
      rows: rows,
      flagged: flagged,
      red: red,
      widths: const [6, 18, 16, 36, 10, 10, 12, 12, 8, 30],
    ),
  ]);
}

/// The same, folded: how many products are not here yet once this delivery
/// is in (yellow; red past our day to ask), or that all came.
FoldItem? pcDeliveryFold(BuildContext context, WidgetRef ref, PcCase c, List<PcEditRow> rows) {
  final l = AppLocalizations.of(context);
  final t = Theme.of(context);
  final now = {for (final r in rows) if (r.fixed && r.base.id != null) r.base.id!: r.count};
  final plan = pcDeliveryPlan(c.lines, now);
  if (plan.isEmpty) return null;
  final entered = now.values.any((v) => v != null);
  final rest = plan.where((p) => p.state == PcPlanState.part || p.state == PcPlanState.none).length;
  final past = pcPastDue(null, c, ref.watch(pcSettingsProvider).valueOrNull?.$1 ?? 35) ?? false;
  return FoldItem('plan', rest == 0 ? l.fdPlanAll : l.fdPlan('$rest'), Icons.fact_check_outlined, PcDeliveryPlanCard(c: c, rows: rows),
      color: rest == 0 ? pcFixColor : (past ? t.colorScheme.error : (entered ? Colors.amber.shade800 : null)));
}

/// On the delivery step: what this delivery should bring, and — once the
/// note is read or the counts typed — what came of it.
class PcDeliveryPlanCard extends ConsumerWidget {
  const PcDeliveryPlanCard({super.key, required this.c, required this.rows});

  final PcCase c;
  final List<PcEditRow> rows;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final days = ref.watch(pcSettingsProvider).valueOrNull?.$1 ?? 35;
    final now = {for (final r in rows) if (r.fixed && r.base.id != null) r.base.id!: r.count};
    final entered = now.values.any((v) => v != null);
    final plan = pcDeliveryPlan(c.lines, now);
    if (plan.isEmpty) return const SizedBox.shrink();
    final first = pcFirstWish(null, c);
    final due = first == null ? null : pcDueOf(first, days);
    final past = pcPastDue(null, c, days) ?? false;
    int n(PcPlanState s) => plan.where((p) => p.state == s).length;
    final rest = [for (final p in plan) if (p.state == PcPlanState.part || p.state == PcPlanState.none) p];
    final ink = past ? t.colorScheme.error : Colors.amber.shade800;
    final rights = ref.watch(pcRightsProvider);
    return Container(
      key: const ValueKey('delivery-plan'),
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: entered && rest.isNotEmpty ? ink : t.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Wrap(spacing: 12, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
          Text(l.dpHead(plan.length, fmtQty(plan.fold<int>(0, (a, p) => a + p.left))),
              style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
          OutlinedButton.icon(
            key: const ValueKey('delivery-plan-xlsx'),
            onPressed: () => pcKeepDoc(
                context,
                ref.read(procurementRepositoryProvider),
                rights.edit || rights.receive ? PcDocOwner.pcCase(c.id) : null,
                'comparison',
                '${pcDayStamp()}_${c.caseNo}_${l.dpTitle}.xlsx',
                pcDeliveryPlanXlsx(l, c, plan, due: due, past: past),
                title: l.dpTitle,
                slot: 4),
            icon: const Icon(Icons.file_download_outlined, size: 18),
            label: Text(l.dpSave),
          ),
        ]),
        Text(entered ? l.dpHelpRead : l.dpHelp, style: t.textTheme.bodySmall),
        if (entered) ...[
          const SizedBox(height: 8),
          Wrap(spacing: 16, runSpacing: 4, key: const ValueKey('delivery-plan-counts'), children: [
            Text(l.dpCountFull(n(PcPlanState.full)), style: const TextStyle(color: pcFixColor, fontWeight: FontWeight.w700)),
            Text(l.dpCountPart(n(PcPlanState.part)), style: TextStyle(color: ink, fontWeight: FontWeight.w700)),
            Text(l.dpCountNone(n(PcPlanState.none)), style: TextStyle(color: ink, fontWeight: FontWeight.w700)),
            if (n(PcPlanState.more) > 0)
              Text(l.dpCountMore(n(PcPlanState.more)), style: const TextStyle(color: pcUpColor, fontWeight: FontWeight.w700)),
          ]),
          if (rest.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              past ? l.dpRestPast(rest.length) : l.dpRestWaiting(rest.length, due == null ? '—' : fmtDay(due)),
              key: const ValueKey('delivery-plan-rest'),
              style: t.textTheme.bodyMedium?.copyWith(color: ink, fontWeight: FontWeight.w700),
            ),
            for (final p in rest.take(10))
              Text(
                '・${p.line.productCode ?? p.line.janCode ?? '#${p.line.lineNo}'}  ${p.line.name ?? ''}  '
                '${l.dpLeftNow(fmtQty(p.left), fmtQty(p.now), fmtQty(p.left - p.now))}',
                style: t.textTheme.bodySmall,
              ),
            if (rest.length > 10) Text('… +${rest.length - 10}', style: t.textTheme.bodySmall),
          ],
        ],
      ]),
    );
  }
}
