import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/ui/state_views.dart';
import '../../../l10n/app_localizations.dart';
import '../data/procurement_repository.dart';
import '../domain/procurement.dart';
import 'order_complete.dart';
import 'pc_ui.dart';

/// The products ordered and not all delivered, across the open orders (0269).
final pcUndeliveredProvider = FutureProvider.autoDispose<List<PcUndeliveredLine>>((ref) async {
  final r = await ref.watch(procurementRepositoryProvider).undelivered();
  return r.when(success: (d) => d, failure: (m) => throw m);
});

/// 未納品（期日つき）: per supplier, then per order, what is still to come with
/// its due date (red once past) and the last word from the supplier; the
/// person in charge asks (and notes it), then cancels what will not come.
class UndeliveredScreen extends ConsumerWidget {
  const UndeliveredScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final all = ref.watch(pcUndeliveredProvider);
    final canEdit = ref.watch(pcRightsProvider).edit;
    final warn = (ref.watch(pcSettingsProvider).valueOrNull ?? (35, 7)).$2;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => context.go(AppRoutes.orders)),
        title: Text(l.unTitle),
        actions: [IconButton(onPressed: () => ref.invalidate(pcUndeliveredProvider), icon: const Icon(Icons.refresh))],
      ),
      body: all.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorStateView(message: '$e', onRetry: () => ref.invalidate(pcUndeliveredProvider)),
        data: (rows) {
          // One group a supplier's case (an order's lines from one supplier).
          final groups = <int, List<PcUndeliveredLine>>{};
          for (final r in rows) {
            groups.putIfAbsent(r.caseId, () => []).add(r);
          }
          return ListView(padding: const EdgeInsets.all(16), children: [
            Text(l.unHelp, style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant)),
            const SizedBox(height: 12),
            if (rows.isEmpty) Padding(padding: const EdgeInsets.all(24), child: Text(l.unNone)),
            for (final g in groups.values) ...[
              Card(
                key: ValueKey('undelivered-case-${g.first.caseId}'),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Wrap(spacing: 12, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
                      Text(g.first.supplierName ?? g.first.caseNo, style: t.textTheme.titleMedium),
                      if (g.first.orderNo != null)
                        ActionChip(
                          label: Text(g.first.orderNo!),
                          onPressed: g.first.orderId == null ? null : () => context.go(AppRoutes.order(g.first.orderId!)),
                        ),
                      if (g.first.classCode != null) Chip(label: Text(g.first.classCode!), visualDensity: VisualDensity.compact),
                      if (g.first.madeOn != null) Text(l.unMadeOn(fmtDay(g.first.madeOn)), style: t.textTheme.bodySmall),
                      if (g.first.orderedOn != null) Text(l.unOrderedOn(fmtDay(g.first.orderedOn)), style: t.textTheme.bodySmall),
                      if (g.first.due != null) Text.rich(pcDueSpan(context, g.first.due!, warn: warn)),
                    ]),
                    const SizedBox(height: 4),
                    for (final x in g)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          '${x.line.productCode ?? x.line.janCode ?? '—'}  ${x.line.name ?? ''}  —  '
                          '${l.crLine(x.line.confirmed ?? 0, x.line.delivered ?? 0, x.rest)}'
                          '${(x.line.delivered ?? 0) == 0 ? '  [${l.cnWhole}]' : ''}',
                          style: t.textTheme.bodySmall,
                        ),
                      ),
                    if (g.first.asked?.note != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        l.unAsked(fmtDay(g.first.asked!.at), g.first.asked!.by ?? '', g.first.asked!.note!),
                        style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant),
                      ),
                    ],
                    ...[
                      const SizedBox(height: 8),
                      Wrap(spacing: 8, children: [
                        // A memo: anyone (the warehouse too); cancelling: 発注・税務 only.
                        OutlinedButton.icon(
                          key: ValueKey('undelivered-ask-${g.first.caseId}'),
                          icon: const Icon(Icons.edit_note, size: 18),
                          label: Text(l.unAsk),
                          onPressed: () async {
                            final items = [
                              for (final x in g)
                                PcAlert(
                                    caseId: x.caseId,
                                    caseNo: x.caseNo,
                                    days: 0,
                                    label: x.line.label,
                                    target: x.line.confirmed ?? 0,
                                    shipped: 0,
                                    lineId: x.line.id,
                                    kind: 'not_delivered'),
                            ];
                            if (await pcAskFlow(context, ref, g.first.supplierName ?? g.first.caseNo, items)) {
                              ref.invalidate(pcUndeliveredProvider);
                            }
                          },
                        ),
                        if (canEdit)
                          FilledButton.tonalIcon(
                            key: ValueKey('undelivered-cancel-${g.first.caseId}'),
                            icon: const Icon(Icons.remove_shopping_cart_outlined, size: 18),
                            label: Text(l.crCancelBtn),
                            onPressed: () async {
                              final c = PcCase(
                                  id: g.first.caseId,
                                  caseNo: g.first.caseNo,
                                  status: PcStatus.confirmed,
                                  supplierName: g.first.supplierName,
                                  classCode: g.first.classCode);
                              final due = g.first.due;
                              final now = DateTime.now();
                              final past = due != null && !DateTime(now.year, now.month, now.day).isBefore(due);
                              if (await pcCancelFlow(context, ref, c, [for (final x in g) x.line],
                                  orderNo: g.first.orderNo, pastDue: past)) {
                                ref.invalidate(pcUndeliveredProvider);
                                ref.invalidate(pcOrdersProvider);
                              }
                            },
                          ),
                      ]),
                    ],
                  ]),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ]);
        },
      ),
    );
  }
}
