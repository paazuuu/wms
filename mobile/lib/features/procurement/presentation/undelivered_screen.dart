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
            isDense: true,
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
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 6, children: [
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
                style: muted),
          ),
        ]),
        SizedBox(height: 10, child: found.isLoading ? const Center(child: LinearProgressIndicator(minHeight: 2)) : null),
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
          // Few: all open. Many: their headings, each opened by itself.
          _CaseCard(g,
              key: ValueKey('case-${g.first.caseId}-${groups.length <= 3}'), open: groups.length <= 3, warn: warn, onChanged: reload),
          const SizedBox(height: 6),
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

class _CaseCard extends ConsumerStatefulWidget {
  const _CaseCard(this.g, {super.key, required this.open, required this.warn, required this.onChanged});

  final List<PcUndeliveredLine> g;
  final bool open;
  final int warn;
  final VoidCallback onChanged;

  @override
  ConsumerState<_CaseCard> createState() => _CaseCardState();
}

class _CaseCardState extends ConsumerState<_CaseCard> {
  late bool _open = widget.open;

  List<PcUndeliveredLine> get g => widget.g;
  VoidCallback get onChanged => widget.onChanged;

  @override
  Widget build(BuildContext context) {
    final warn = widget.warn;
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
        padding: const EdgeInsets.fromLTRB(4, 4, 8, 6),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(
              child: InkWell(
                key: ValueKey('case-fold-${x.caseId}'),
                borderRadius: BorderRadius.circular(6),
                onTap: () => setState(() => _open = !_open),
                child: Row(children: [
                  Icon(_open ? Icons.expand_more : Icons.chevron_right, size: 22, color: t.colorScheme.onSurfaceVariant),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Wrap(spacing: 12, runSpacing: 2, crossAxisAlignment: WrapCrossAlignment.center, children: [
                      Text(x.supplierName ?? x.caseNo, style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                      Text([if (x.orderNo != null) x.orderNo!, if (x.classCode != null) x.classCode!].join(' · '), style: t.textTheme.bodySmall),
                      Text(open.isEmpty ? l.fdItemsOnly('${g.length}') : l.fdItems('${open.length}', fmtQty(open.fold<int>(0, (a, e) => a + e.rest))),
                          style: t.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700)),
                      if (open.isNotEmpty && x.due != null)
                        Text.rich(pcDueSpan(context, x.due!, warn: warn))
                      else if (x.madeOn != null)
                        Text(l.unMadeOn(fmtDay(x.madeOn)), style: t.textTheme.bodySmall),
                    ]),
                  ),
                ]),
              ),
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
          if (_open)
            Padding(
              padding: const EdgeInsets.only(left: 26, right: 4),
              child: LayoutBuilder(builder: (context, box) {
                final wide = box.maxWidth >= 760;
                return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  if (wide) const _LineHead(),
                  for (final e in g) _LineRow(e, past: past, wide: wide),
                  if (open.isNotEmpty && x.asked?.note != null)
                    Text(
                      l.unAsked(fmtDay(x.asked!.at), x.asked!.by ?? '', x.asked!.note!),
                      style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant),
                    ),
                ]);
              }),
            ),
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

const _wState = 136.0, _wCode = 150.0, _wNum = 64.0, _wCame = 230.0;

Widget _cells(List<Widget> c) => Row(children: [
      SizedBox(width: _wState, child: c[0]),
      SizedBox(width: _wCode, child: c[1]),
      Expanded(child: c[2]),
      for (final x in c.sublist(3, 6)) SizedBox(width: _wNum, child: x),
      const SizedBox(width: 16),
      SizedBox(width: _wCame, child: c[6]),
    ]);

class _LineHead extends StatelessWidget {
  const _LineHead();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final s = t.textTheme.labelSmall?.copyWith(color: t.colorScheme.onSurfaceVariant);
    return _cells([
      Text(l.dpColState, style: s),
      Text(l.pcColProductCode, style: s),
      Text(l.pcColName, style: s),
      for (final x in [l.pcColConfirmed, l.pcColDelivered, l.unColLeft]) Text(x, style: s, textAlign: TextAlign.end),
      Text(l.unColCame, style: s),
    ]);
  }
}

/// One product on one line: its state, the counts, and each delivery that
/// brought some. On a narrow screen the counts go below its name.
class _LineRow extends StatelessWidget {
  const _LineRow(this.x, {required this.past, required this.wide});

  final PcUndeliveredLine x;
  final bool past, wide;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final confirmed = x.line.confirmed ?? 0, delivered = x.line.delivered ?? 0, cancelled = x.line.cancelled ?? 0;
    final rest = x.rest > 0 ? x.rest : 0;
    final late = past ? t.colorScheme.error : Colors.amber.shade800;
    final (IconData icon, Color color, String label) = switch (x.state) {
      PcCameState.open => (Icons.hourglass_bottom, late, delivered > 0 ? l.unFPart : l.unFOpen),
      PcCameState.later => (Icons.check_circle, t.colorScheme.primary, l.unFLater),
      PcCameState.done => (Icons.check_circle_outline, t.colorScheme.primary, l.unFDone),
      PcCameState.cancelled => (Icons.remove_circle_outline, t.colorScheme.onSurfaceVariant, l.unFCancelled),
      PcCameState.stopped => (Icons.block, t.colorScheme.onSurfaceVariant, l.unFStopped),
    };
    final small = t.textTheme.bodySmall;
    final muted = small?.copyWith(color: t.colorScheme.onSurfaceVariant);
    final came = [
      if (x.deliveries.isNotEmpty)
        x.deliveries.map((e) => l.unLineCame(fmtDay(e.at), fmtQty(e.qty))).join('、')
      else if (delivered == 0)
        l.unLineNever,
      if (cancelled > 0) l.crCancelled(cancelled),
    ].join(' · ');
    final state = Row(children: [
      Icon(icon, size: 16, color: color),
      const SizedBox(width: 6),
      Expanded(child: Text(label, style: small?.copyWith(color: color, fontWeight: FontWeight.w700))),
    ]);
    final code = x.line.productCode ?? x.line.janCode ?? '—';
    return Container(
      key: ValueKey('delivery-line-${x.line.id}'),
      padding: const EdgeInsets.symmetric(vertical: 5),
      decoration: BoxDecoration(border: Border(top: BorderSide(color: t.colorScheme.outlineVariant, width: 0.5))),
      child: wide
          ? _cells([
              state,
              Text(code, style: small),
              Text(x.line.name ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: t.textTheme.bodyMedium),
              Text(fmtQty(confirmed), textAlign: TextAlign.end),
              Text(fmtQty(delivered), textAlign: TextAlign.end),
              Text(fmtQty(rest), textAlign: TextAlign.end, style: TextStyle(color: rest > 0 ? color : null, fontWeight: rest > 0 ? FontWeight.w700 : null)),
              Text(came, style: muted),
            ])
          : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              state,
              Text('$code  ${x.line.name ?? ''}', style: t.textTheme.bodyMedium),
              Text(l.crLine(confirmed, delivered, rest), style: small),
              Text(came, style: muted),
            ]),
    );
  }
}
