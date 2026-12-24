import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/ui/menu_button.dart';
import '../../../core/ui/state_views.dart';
import '../../../l10n/app_localizations.dart';
import '../data/procurement_repository.dart';
import '../domain/procurement.dart';
import 'order_complete.dart';
import 'pc_ui.dart';

/// What was ordered and what came of it (0316), by the words looked for and
/// which of them to show.
final pcDeliverySearchProvider =
    FutureProvider.autoDispose.family<PcDeliverySearch, ({String q, PcDeliveryFilter filter})>((ref, a) async {
  final r = await ref.watch(procurementRepositoryProvider).deliverySearch(q: a.q, filter: a.filter);
  return r.when(success: (d) => d, failure: (m) => throw m);
});

/// 納品の確認（未納を探す）: whether a product ordered has come — looked for
/// by its code, name, supplier or order, and shown by one of five filters,
/// each saying its rule. When the rest of an order comes is not known, so no
/// day of arrival is given: only the day to ask the supplier by. What came
/// later stays to be found here, with the day of each delivery.
class UndeliveredScreen extends ConsumerStatefulWidget {
  const UndeliveredScreen({super.key, this.q = '', this.filter = PcDeliveryFilter.open});

  final String q;
  final PcDeliveryFilter filter;

  @override
  ConsumerState<UndeliveredScreen> createState() => _UndeliveredScreenState();
}

class _UndeliveredScreenState extends ConsumerState<UndeliveredScreen> {
  late final _text = TextEditingController(text: widget.q);
  late String _q = widget.q.trim();
  late PcDeliveryFilter _filter = widget.filter;
  Timer? _wait;

  /// What was shown last: kept while the next is looked for.
  PcDeliverySearch? _last;

  @override
  void dispose() {
    _wait?.cancel();
    _text.dispose();
    super.dispose();
  }

  void _typed(String v) {
    _wait?.cancel();
    _wait = Timer(const Duration(milliseconds: 350), () {
      if (mounted) setState(() => _q = v.trim());
    });
  }

  void _look(String v) {
    _wait?.cancel();
    setState(() => _q = v.trim());
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final muted = t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant);
    final (days, warn) = ref.watch(pcSettingsProvider).valueOrNull ?? (35, 7);
    final found = ref.watch(pcDeliverySearchProvider((q: _q, filter: _filter)));
    if (found.hasValue) _last = found.value;
    final d = found.valueOrNull ?? _last;
    void reload() => ref.invalidate(pcDeliverySearchProvider);

    // One group a supplier's case (an order's lines from one supplier).
    final groups = <int, List<PcUndeliveredLine>>{};
    for (final r in d?.rows ?? const <PcUndeliveredLine>[]) {
      groups.putIfAbsent(r.caseId, () => []).add(r);
    }
    final total = d?.count(_filter) ?? 0;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => context.go(AppRoutes.orders)),
        title: Text(l.unTitle),
        actions: [IconButton(tooltip: l.retry, onPressed: reload, icon: const Icon(Icons.refresh))],
      ),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        TextField(
          key: const ValueKey('delivery-search'),
          controller: _text,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search),
            hintText: l.unSearchHint,
            border: const OutlineInputBorder(),
            suffixIcon: _q.isEmpty
                ? null
                : IconButton(
                    key: const ValueKey('delivery-search-clear'),
                    tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      _text.clear();
                      _look('');
                    },
                  ),
          ),
          onChanged: _typed,
          onSubmitted: _look,
        ),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final f in PcDeliveryFilter.values)
            ChoiceChip(
              key: ValueKey('delivery-filter-${f.name}'),
              label: Text(d == null ? _filterLabel(l, f) : '${_filterLabel(l, f)}  ${d.count(f)}'),
              selected: f == _filter,
              onSelected: (_) => setState(() => _filter = f),
            ),
        ]),
        const SizedBox(height: 8),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.info_outline, size: 18, color: t.colorScheme.onSurfaceVariant),
          const SizedBox(width: 8),
          Expanded(
            child: Text(_rule(l, _filter, days),
                key: const ValueKey('delivery-rule'),
                style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant)),
          ),
        ]),
        SizedBox(height: 12, child: found.isLoading ? const Center(child: LinearProgressIndicator(minHeight: 2)) : null),
        if (found.hasError && !found.isLoading)
          ErrorStateView(message: '${found.error}', onRetry: reload)
        else if (d != null && d.rows.isEmpty && !found.isLoading)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(children: [
              Text(l.unNone),
              if (_filter != PcDeliveryFilter.all && d.count(PcDeliveryFilter.all) > 0) ...[
                const SizedBox(height: 8),
                Text(l.unElsewhere('${d.count(PcDeliveryFilter.all)}'), style: muted),
                const SizedBox(height: 8),
                FilledButton.tonal(
                  key: const ValueKey('delivery-show-all'),
                  onPressed: () => setState(() => _filter = PcDeliveryFilter.all),
                  child: Text(l.unShowAll),
                ),
              ],
            ]),
          ),
        if (d != null && total > d.rows.length && d.rows.isNotEmpty)
          Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(l.unFirst('${d.rows.length}'), style: muted)),
        for (final g in groups.values) ...[
          _CaseCard(g, warn: warn, onChanged: reload),
          const SizedBox(height: 8),
        ],
      ]),
    );
  }
}

String _filterLabel(AppLocalizations l, PcDeliveryFilter f) => switch (f) {
      PcDeliveryFilter.open => l.unFOpen,
      PcDeliveryFilter.past => l.unFPast,
      PcDeliveryFilter.later => l.unFLater,
      PcDeliveryFilter.cancelled => l.unFCancelled,
      PcDeliveryFilter.all => l.unFAll,
    };

String _rule(AppLocalizations l, PcDeliveryFilter f, int days) => switch (f) {
      PcDeliveryFilter.open => l.unROpen,
      PcDeliveryFilter.past => l.unRPast('$days'),
      PcDeliveryFilter.later => l.unRLater,
      PcDeliveryFilter.cancelled => l.unRCancelled,
      PcDeliveryFilter.all => l.unRAll,
    };

class _CaseCard extends ConsumerWidget {
  const _CaseCard(this.g, {required this.warn, required this.onChanged});

  final List<PcUndeliveredLine> g;
  final int warn;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final x = g.first;
    final canEdit = ref.watch(pcRightsProvider).edit;
    final open = [for (final e in g) if (e.state == PcCameState.open) e];
    final now = DateTime.now();
    final past = x.due != null && !DateTime(now.year, now.month, now.day).isBefore(x.due!);
    return Card(
      key: ValueKey('undelivered-case-${x.caseId}'),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Wrap(spacing: 12, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
                Text(x.supplierName ?? x.caseNo, style: t.textTheme.titleMedium),
                if (x.orderNo != null) Text(x.orderNo!, style: t.textTheme.bodyMedium),
                if (x.classCode != null) Chip(label: Text(x.classCode!), visualDensity: VisualDensity.compact),
                if (x.madeOn != null) Text(l.unMadeOn(fmtDay(x.madeOn)), style: t.textTheme.bodySmall),
                if (x.orderedOn != null) Text(l.unOrderedOn(fmtDay(x.orderedOn)), style: t.textTheme.bodySmall),
                if (open.isNotEmpty && x.due != null) Text.rich(pcDueSpan(context, x.due!, warn: warn)),
              ]),
            ),
            const SizedBox(width: 8),
            if (x.orderId != null)
              OutlinedButton(
                key: ValueKey('undelivered-open-${x.caseId}'),
                onPressed: () => context.go(AppRoutes.order(x.orderId!)),
                child: Text(l.unOpenOrder),
              ),
            if (open.isNotEmpty)
              MenuButton(key: ValueKey('undelivered-more-${x.caseId}'), tooltip: l.mnMore, actions: [
                // A memo: anyone (the warehouse too); cancelling: 発注・税務 only.
                MenuAction(l.unAsk, () => _ask(context, ref, open),
                    icon: Icons.edit_note, key: ValueKey('undelivered-ask-${x.caseId}')),
                if (canEdit)
                  MenuAction(l.crCancelBtn, () => _cancel(context, ref, open, past),
                      icon: Icons.remove_shopping_cart_outlined, key: ValueKey('undelivered-cancel-${x.caseId}')),
              ]),
          ]),
          const Divider(height: 16),
          for (final e in g) _LineRow(e, past: past),
          if (open.isNotEmpty && x.asked?.note != null) ...[
            const SizedBox(height: 4),
            Text(
              l.unAsked(fmtDay(x.asked!.at), x.asked!.by ?? '', x.asked!.note!),
              style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant),
            ),
          ],
        ]),
      ),
    );
  }

  Future<void> _ask(BuildContext context, WidgetRef ref, List<PcUndeliveredLine> open) async {
    final items = [
      for (final e in open)
        PcAlert(
            caseId: e.caseId,
            caseNo: e.caseNo,
            days: 0,
            label: e.line.label,
            target: e.line.confirmed ?? 0,
            shipped: 0,
            lineId: e.line.id,
            kind: 'not_delivered'),
    ];
    if (await pcAskFlow(context, ref, g.first.supplierName ?? g.first.caseNo, items)) onChanged();
  }

  Future<void> _cancel(BuildContext context, WidgetRef ref, List<PcUndeliveredLine> open, bool past) async {
    final x = g.first;
    final c = PcCase(
        id: x.caseId, caseNo: x.caseNo, status: PcStatus.confirmed, supplierName: x.supplierName, classCode: x.classCode);
    if (await pcCancelFlow(context, ref, c, [for (final e in open) e.line], orderNo: x.orderNo, pastDue: past)) {
      ref.invalidate(pcOrdersProvider);
      onChanged();
    }
  }
}

/// One product: its state, the counts, and each delivery that brought some.
class _LineRow extends StatelessWidget {
  const _LineRow(this.x, {required this.past});

  final PcUndeliveredLine x;
  final bool past;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final confirmed = x.line.confirmed ?? 0, delivered = x.line.delivered ?? 0, cancelled = x.line.cancelled ?? 0;
    final late = past ? t.colorScheme.error : Colors.amber.shade800;
    final (IconData icon, Color color, String label) = switch (x.state) {
      PcCameState.open => (Icons.hourglass_bottom, late, delivered > 0 ? l.unFPart : l.unFOpen),
      PcCameState.later => (Icons.check_circle, t.colorScheme.primary, l.unFLater),
      PcCameState.done => (Icons.check_circle_outline, t.colorScheme.primary, l.unFDone),
      PcCameState.cancelled => (Icons.remove_circle_outline, t.colorScheme.onSurfaceVariant, l.unFCancelled),
      PcCameState.stopped => (Icons.block, t.colorScheme.onSurfaceVariant, l.unFStopped),
    };
    final muted = t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant);
    final came = x.deliveries.isEmpty
        ? (delivered > 0 ? null : l.unLineNever)
        : x.deliveries.map((e) => l.unLineCame(fmtDay(e.at), fmtQty(e.qty))).join('、');
    return Padding(
      key: ValueKey('delivery-line-${x.line.id}'),
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(
          width: 150,
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 6),
            Expanded(child: Text(label, style: t.textTheme.bodySmall?.copyWith(color: color, fontWeight: FontWeight.w700))),
          ]),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${x.line.productCode ?? x.line.janCode ?? '—'}  ${x.line.name ?? ''}', style: t.textTheme.bodyMedium),
            Text(
              '${l.crLine(confirmed, delivered, x.rest > 0 ? x.rest : 0)}'
              '${x.state == PcCameState.open && delivered == 0 ? '  [${l.cnWhole}]' : ''}'
              '${cancelled > 0 ? '  (${l.crCancelled(cancelled)})' : ''}',
              style: t.textTheme.bodySmall,
            ),
            if (came != null) Text(came, style: muted),
          ]),
        ),
      ]),
    );
  }
}
