import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/ui/state_views.dart';
import '../../../core/ui/status_pill.dart';
import '../../../l10n/app_localizations.dart';
import '../../home/application/shell_state.dart';
import '../../home/domain/nav.dart';
import '../data/procurement_repository.dart';
import '../domain/order.dart';
import 'flow_guide.dart';
import 'pc_ui.dart';

/// The 注文: each with its suppliers and how far it has come (発注 → … →
/// インボイス), filtered by open/closed, 識別コード, the days goods came in
/// and a word (注文番号, 仕入先, JAN, 品番, 品名). [waiting] narrows it to the
/// orders waiting at one step (answer, confirm, pay, delivery); the warehouse
/// picked at the top narrows it to that warehouse.
class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key, this.waiting, this.q});

  final String? waiting;
  final String? q;

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  late PcFilter _f = PcFilter(q: _blank(widget.q));
  late final _q = TextEditingController(text: widget.q ?? '');
  final _cls = TextEditingController();

  /// Only the orders with a bill not paid (0283).
  bool _unpaidOnly = false;

  static String? _blank(String? v) => v == null || v.trim().isEmpty ? null : v.trim();

  @override
  void didUpdateWidget(OrdersScreen old) {
    super.didUpdateWidget(old);
    if (old.q != widget.q) {
      _q.text = widget.q ?? '';
      _apply();
    }
  }

  @override
  void dispose() {
    _q.dispose();
    _cls.dispose();
    super.dispose();
  }

  void _apply({String? status, bool keepStatus = true, DateTime? from, DateTime? to, bool clearDates = false}) => setState(() {
        _f = PcFilter(
          status: keepStatus ? _f.status : status,
          classCode: _cls.text.trim().isEmpty ? null : _cls.text.trim().toUpperCase(),
          q: _q.text.trim().isEmpty ? null : _q.text.trim(),
          deliveredFrom: clearDates ? null : (from ?? _f.deliveredFrom),
          deliveredTo: clearDates ? null : (to ?? _f.deliveredTo),
        );
      });

  /// Where in the flow this list stands (for the guide).
  int? get _step => switch (widget.waiting) {
        'answer' => 2,
        'confirm' => 3,
        'delivery' => 4,
        'pay' => 5,
        _ => null,
      };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final warehouse = ref.watch(selectedWarehouseProvider);
    final list = ref.watch(pcOrdersProvider(_f)).whenData((all) => [
          for (final o in all)
            if ((warehouse == null || o.warehouseId == warehouse) && (widget.waiting == null || o.waitingAt(widget.waiting!))) o
        ]);
    final unpaidN = list.valueOrNull?.where((o) => o.unpaid.isNotEmpty).length ?? 0;
    final shown = list.whenData((all) => _unpaidOnly ? [for (final o in all) if (o.unpaid.isNotEmpty) o] : all);
    final entry = widget.waiting == null ? null : navFor('/orders?waiting=${widget.waiting}').$2;
    final rights = ref.watch(pcRightsProvider);
    final statuses = <(String?, String)>[('open', l.pcFilterOpen), ('closed', l.pcStatusClosed), (null, l.pcFilterAll), ('removed', l.pcFilterRemoved)];
    return Scaffold(
      floatingActionButton: rights.edit
          ? FloatingActionButton.extended(
              key: const ValueKey('order-new'),
              onPressed: () => context.go(AppRoutes.orderNew),
              icon: const Icon(Icons.add),
              label: Text(l.pcNewInquiry),
            )
          : null,
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(entry?.label(l) ?? l.pcNavCases, style: Theme.of(context).textTheme.headlineSmall),
            if (entry?.help != null)
              Text(entry!.help!(l),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
            SizedBox(
              width: 260,
              child: TextField(
                key: const ValueKey('orders-q'),
                controller: _q,
                decoration: InputDecoration(
                    isDense: true, prefixIcon: const Icon(Icons.search), hintText: l.pcSearchHint, border: const OutlineInputBorder()),
                onSubmitted: (_) => _apply(),
              ),
            ),
            SizedBox(
              width: 150,
              child: TextField(
                key: const ValueKey('orders-class'),
                controller: _cls,
                decoration: InputDecoration(isDense: true, labelText: l.pcClassCode, border: const OutlineInputBorder()),
                onSubmitted: (_) => _apply(),
              ),
            ),
            OutlinedButton.icon(
              key: const ValueKey('orders-undelivered'),
              icon: const Icon(Icons.hourglass_bottom, size: 18),
              label: Text(l.unButton),
              onPressed: () => context.go(AppRoutes.undelivered),
            ),
            DropdownButton<String?>(
              value: _f.status,
              items: [for (final (v, t) in statuses) DropdownMenuItem(value: v, child: Text(t))],
              onChanged: (v) => _apply(status: v, keepStatus: false),
            ),
            OutlinedButton.icon(
              icon: const Icon(Icons.event, size: 18),
              label: Text(_f.deliveredFrom == null && _f.deliveredTo == null
                  ? l.pcDeliveredRange
                  : '${l.pcDeliveredRange} ${fmtDay(_f.deliveredFrom)} – ${fmtDay(_f.deliveredTo)}'),
              onPressed: () async {
                final now = DateTime.now();
                final r = await showDateRangePicker(
                  context: context,
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                  initialDateRange: _f.deliveredFrom == null
                      ? DateTimeRange(start: DateTime(now.year, now.month), end: now)
                      : DateTimeRange(start: _f.deliveredFrom!, end: _f.deliveredTo ?? _f.deliveredFrom!),
                );
                if (r != null) _apply(from: r.start, to: r.end);
              },
            ),
            if (_f.deliveredFrom != null)
              IconButton(tooltip: l.pcClearDates, icon: const Icon(Icons.clear), onPressed: () => _apply(clearDates: true)),
            FilledButton.tonal(onPressed: _apply, child: Text(l.search)),
          ]),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: shown.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => ErrorStateView(message: '$e', onRetry: () => ref.invalidate(pcOrdersProvider(_f))),
            data: (orders) => orders.isEmpty
                ? ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 96), children: [
                    PcFlowGuide(current: _step),
                    const SizedBox(height: 24),
                    Text(l.pcNoCases, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
                  ])
                : RefreshIndicator(
                    onRefresh: () async => ref.invalidate(pcOrdersProvider(_f)),
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(8, 0, 8, 96),
                      itemCount: orders.length + 2,
                      separatorBuilder: (_, i) => i == 0 ? const SizedBox(height: 8) : const Divider(height: 1),
                      itemBuilder: (_, i) => i == 0
                          ? Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: PcFlowGuide(expanded: false, current: _step))
                          : i == 1
                              ? _ListHead(orders,
                                  filter: _f,
                                  unpaid: unpaidN,
                                  unpaidOnly: _unpaidOnly,
                                  onUnpaidOnly: (v) => setState(() => _unpaidOnly = v))
                              : _OrderTile(orders[i - 2]),
                    ),
                  ),
          ),
        ),
      ]),
    );
  }
}

/// How many are shown, and — when they are picked by the day goods came
/// in or by 識別コード — a re-order of them all.
class _ListHead extends ConsumerWidget {
  const _ListHead(this.orders,
      {required this.filter, this.unpaid = 0, this.unpaidOnly = false, required this.onUnpaidOnly});

  final List<PcOrderRow> orders;
  final PcFilter filter;

  /// How many of the orders have something unpaid, and showing only them.
  final int unpaid;
  final bool unpaidOnly;
  final ValueChanged<bool> onUnpaidOnly;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final picked = filter.deliveredFrom != null || filter.classCode != null;
    final rights = ref.watch(pcRightsProvider);
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
      child: Wrap(spacing: 12, crossAxisAlignment: WrapCrossAlignment.center, children: [
        Text(l.pcCasesShown(orders.length), style: Theme.of(context).textTheme.bodySmall),
        if (unpaid > 0 || unpaidOnly)
          Tooltip(
            message: l.upOnlyTip,
            child: FilterChip(
              key: const ValueKey('orders-unpaid'),
              avatar: Icon(Icons.payments_outlined, size: 16, color: Theme.of(context).colorScheme.error),
              label: Text(l.upOnly(unpaid), style: TextStyle(color: Theme.of(context).colorScheme.error, fontWeight: FontWeight.w700)),
              selected: unpaidOnly,
              onSelected: onUnpaidOnly,
              side: BorderSide(color: Theme.of(context).colorScheme.error),
            ),
          ),
        if (picked && rights.edit)
          OutlinedButton.icon(
            key: const ValueKey('orders-reorder'),
            onPressed: () async {
              final day = await pickDay(context, DateTime.now());
              if (day == null || !context.mounted) return;
              final ok = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  content: Text(l.pcReorderAllConfirm(orders.length, fmtDay(day))),
                  actions: [
                    TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l.pcCancel)),
                    FilledButton(onPressed: () => Navigator.of(context).pop(true), child: Text(l.pcReorder)),
                  ],
                ),
              );
              if (ok != true || !context.mounted) return;
              final repo = ref.read(procurementRepositoryProvider);
              var n = 0;
              for (final o in orders) {
                final id = await pcRun(context, repo.reorderOrder(o.id, wishDate: day));
                if (id != null) n++;
                if (!context.mounted) return;
              }
              ref.invalidate(pcOrdersProvider);
              ref.invalidate(pcDashboardProvider);
              pcToast(context, l.pcReorderedN(n));
            },
            icon: const Icon(Icons.replay),
            label: Text(l.pcReorderAll(orders.length)),
          ),
      ]),
    );
  }
}

/// The nine steps in a row of small dots: reached (filled) or not.
class PcStageStrip extends StatelessWidget {
  const PcStageStrip(this.reached, {super.key});

  final Set<PcStage> reached;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = Theme.of(context).colorScheme;
    return Row(mainAxisSize: MainAxisSize.min, children: [
      for (final (i, st) in PcStage.values.indexed) ...[
        if (i > 0) Container(width: 8, height: 2, color: s.outlineVariant),
        Tooltip(
          message: pcStageLabel(l, st),
          child: Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: st == PcStage.order || reached.contains(st) ? s.primary : s.surfaceContainerHighest,
              border: Border.all(color: s.outline, width: 0.5),
            ),
          ),
        ),
      ],
    ]);
  }
}

class _OrderTile extends StatelessWidget {
  const _OrderTile(this.o);

  final PcOrderRow o;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final gap = o.confirmed == null || o.wished == null ? null : o.confirmed! - o.wished!;
    final s = t.colorScheme;
    // 未払い (0283): red; goods come with nothing about the bill recorded: yellow.
    final owed = o.unpaid.isNotEmpty;
    final unrecorded = !owed && o.unrecorded.isNotEmpty;
    final edge = owed ? s.error : (unrecorded ? Colors.amber.shade700 : null);
    final tile = ListTile(
      key: ValueKey('order-${o.id}'),
      onTap: () => context.go(o.draft ? AppRoutes.orderDraft(o.id) : AppRoutes.order(o.id)),
      title: Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
        Text(o.orderNo, style: const TextStyle(fontWeight: FontWeight.w700)),
        StatusPill(
          tone: o.closed ? StatusTone.neutral : (o.draft ? StatusTone.warning : StatusTone.info),
          label: o.closed ? l.pcStatusClosed : (o.draft ? l.ordDraft : pcStageLabel(l, o.furthest)),
          dense: true,
        ),
        if (o.classCode != null) Chip(label: Text(o.classCode!), visualDensity: VisualDensity.compact),
        if (o.title != null) Text(o.title!, style: t.textTheme.bodySmall),
        if (owed)
          StatusPill(
            key: ValueKey('order-unpaid-${o.id}'),
            tone: StatusTone.danger,
            label: o.unpaid.every((x) => x.$2 == null)
                ? l.upUnpaidNoAmount(o.unpaid.fold(0, (a, x) => a + x.$3), o.unpaid.map((x) => x.$1).join('・'))
                : l.upUnpaid(fmtMoney(o.unpaidTotal), o.unpaid.map((x) => x.$1).join('・')),
            dense: true,
          ),
        if (o.unrecorded.isNotEmpty && !owed)
          StatusPill(
            key: ValueKey('order-unrecorded-${o.id}'),
            tone: StatusTone.warning,
            label: l.upUnrecorded(o.unrecorded.join('・')),
            dense: true,
          ),
      ]),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          PcStageStrip(o.reached),
          const SizedBox(height: 4),
          Wrap(spacing: 14, runSpacing: 2, children: [
            Text(l.pcWishDateShort(fmtDay(o.wishDate))),
            if (o.days != null) Text(l.pcDaysSince(o.days!)),
            Text([for (final s in o.suppliers) s.$2].join('・')),
            Text(l.pcLinesCount(o.lineCount)),
            Text('${l.pcColWished} ${fmtQty(o.wished)}'),
            Row(mainAxisSize: MainAxisSize.min, children: [
              Text('${l.pcColConfirmed} ${fmtQty(o.confirmed)} '),
              if (gap != null) GapText(gap),
            ]),
            Text('${l.pcColDelivered} ${fmtQty(o.delivered)}'),
            Text('${l.pcColShipped} ${fmtQty(o.shipped)}'),
            if (o.deliveredOn != null) Text(l.pcDeliveredOn(fmtDay(o.deliveredOn))),
          ]),
        ]),
      ),
      trailing: const Icon(Icons.chevron_right),
    );
    if (edge == null) return tile;
    return Material(
      color: edge.withValues(alpha: 0.08),
      shape: Border(left: BorderSide(color: edge, width: 4)),
      child: tile,
    );
  }
}
