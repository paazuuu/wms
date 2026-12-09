import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/ui/state_views.dart';
import '../../../l10n/app_localizations.dart';
import '../../home/application/shell_state.dart';
import '../data/procurement_repository.dart';
import '../domain/procurement.dart';
import 'delivery_diff.dart';
import 'pc_ui.dart';

/// 在庫と納品の差 (0253): the stock of all open cases — or of one order —
/// by product (the same product added up across cases, each case under it),
/// and the differences of order and delivery: what has not come, came in
/// part, came over, or came unordered.
class StockScreen extends ConsumerStatefulWidget {
  const StockScreen({super.key, this.orderId});

  final int? orderId;

  @override
  ConsumerState<StockScreen> createState() => _StockScreenState();
}

/// One product across the cases.
class _Product {
  _Product(this.key, this.first);

  final String key;
  final PcOverviewLine first;
  final lines = <PcOverviewLine>[];

  int get ordered => lines.fold(0, (a, x) => a + (x.extra ? 0 : x.ordered));
  int get delivered => lines.fold(0, (a, x) => a + x.delivered);
  int get awaiting => lines.fold(0, (a, x) => a + x.awaiting);
  int get shipped => lines.fold(0, (a, x) => a + x.shipped);
  int get stock => lines.fold(0, (a, x) => a + x.inStock);
  int get planned => lines.fold(0, (a, x) => a + x.planned);
  int get free => stock - planned;
}

class _StockScreenState extends ConsumerState<StockScreen> {
  final _q = TextEditingController();
  bool _onlyStock = false;

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  bool _hit(PcOverviewLine x) {
    final q = _q.text.trim().toUpperCase();
    if (q.isEmpty) return true;
    return [x.productCode, x.janCode, x.name, x.maker].any((v) => (v ?? '').toUpperCase().contains(q)) ||
        (pcCodeKey(q) != null && (pcCodeKey(x.productCode) ?? '').contains(pcCodeKey(q)!));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final wh = ref.watch(selectedWarehouseProvider);
    final data = ref.watch(pcOverviewProvider(widget.orderId));
    Future<void> reload() async {
      ref.invalidate(pcOverviewProvider(widget.orderId));
      await ref.read(pcOverviewProvider(widget.orderId).future);
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(l.stNav, style: t.textTheme.headlineSmall)),
                IconButton(tooltip: l.retry, onPressed: reload, icon: const Icon(Icons.refresh)),
              ]),
              const SizedBox(height: 4),
              Text(l.stHelp, style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant)),
              const SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
                ChoiceChip(
                  key: const ValueKey('stock-all'),
                  label: Text(l.stAllOrders),
                  selected: widget.orderId == null,
                  onSelected: (_) => context.go(AppRoutes.stock),
                ),
                if (widget.orderId != null)
                  ChoiceChip(
                    label: Text(l.stForOrder(data.valueOrNull?.firstOrNull?.orderNo ?? '#${widget.orderId}')),
                    selected: true,
                    onSelected: (_) {},
                  ),
                SizedBox(
                  width: 280,
                  child: TextField(
                    key: const ValueKey('stock-search'),
                    controller: _q,
                    decoration: InputDecoration(isDense: true, prefixIcon: const Icon(Icons.search), hintText: l.stSearch),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                FilterChip(
                  key: const ValueKey('stock-only'),
                  label: Text(l.stOnlyInStock),
                  selected: _onlyStock,
                  onSelected: (v) => setState(() => _onlyStock = v),
                ),
              ]),
            ]),
          ),
          TabBar(isScrollable: true, tabAlignment: TabAlignment.start, tabs: [
            Tab(key: const ValueKey('stock-tab-stock'), text: l.stTabStock),
            Tab(key: const ValueKey('stock-tab-diff'), text: l.stTabDiff),
          ]),
          const Divider(height: 1),
          Expanded(
            child: data.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => ErrorStateView(message: '$e', onRetry: reload),
              data: (all) {
                final lines = [
                  for (final x in all)
                    if ((wh == null || x.warehouseId == null || x.warehouseId == wh) && _hit(x)) x
                ];
                return TabBarView(children: [
                  _StockList(lines: lines, onlyStock: _onlyStock),
                  ListView(padding: const EdgeInsets.only(top: 12, bottom: 24), children: [
                    PcDeliveryDiff(lines: [for (final x in lines) if (x.ordered > 0 || x.extra) x], showCase: true),
                  ]),
                ]);
              },
            ),
          ),
        ]),
      ),
    );
  }
}

class _StockList extends StatelessWidget {
  const _StockList({required this.lines, required this.onlyStock});

  final List<PcOverviewLine> lines;
  final bool onlyStock;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final byKey = <String, _Product>{};
    for (final x in lines) {
      byKey.putIfAbsent(x.productKey, () => _Product(x.productKey, x)).lines.add(x);
    }
    final products = [
      for (final p in byKey.values)
        if (!onlyStock || p.stock > 0) p
    ]..sort((a, b) => b.stock.compareTo(a.stock) != 0 ? b.stock.compareTo(a.stock) : a.first.label.compareTo(b.first.label));
    final stock = products.fold(0, (a, p) => a + p.stock);
    final awaiting = products.fold(0, (a, p) => a + p.awaiting);
    final num = t.textTheme.bodyMedium?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
    Widget cols(List<(String, int)> v, {bool head = false}) => Wrap(spacing: 14, children: [
          for (final (k, n) in v)
            Text('$k ${fmtQty(n)}', style: head ? num?.copyWith(fontWeight: FontWeight.w700) : num),
        ]);
    if (products.isEmpty) return Center(child: Text(l.stEmpty));
    return ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), children: [
      Text(l.stTotals(stock, awaiting, products.length),
          key: const ValueKey('stock-totals'), style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
      const SizedBox(height: 8),
      for (final p in products)
        Card(
          key: ValueKey('stock-${p.key}'),
          margin: const EdgeInsets.only(bottom: 6),
          child: ExpansionTile(
            title: Text(p.first.label.isEmpty ? (p.first.janCode ?? p.key) : p.first.label,
                maxLines: 2, overflow: TextOverflow.ellipsis),
            subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (p.first.janCode != null || p.first.maker != null)
                Text([p.first.janCode, p.first.maker].whereType<String>().join(' · '), style: t.textTheme.bodySmall),
              const SizedBox(height: 2),
              cols([
                (l.stColStock, p.stock),
                (l.stColFree, p.free),
                (l.stColAwaiting, p.awaiting),
                (l.stColOrdered, p.ordered),
                (l.stColDelivered, p.delivered),
                (l.stColShipped, p.shipped),
              ], head: true),
            ]),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            children: [
              for (final x in p.lines)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: PcDeliveryChip(pcStateOf(x)),
                  title: Text([if (x.orderNo != null) x.orderNo!, x.caseNo, if (x.supplierName != null) x.supplierName!].join(' · ')),
                  subtitle: cols([
                    (l.stColOrdered, x.ordered),
                    (l.stColDelivered, x.delivered),
                    (l.stColShipped, x.shipped),
                    (l.stColStock, x.inStock),
                    (l.stColPlanned, x.planned),
                  ]),
                  onTap: () => context.go(AppRoutes.caseDetail(x.caseId)),
                ),
            ],
          ),
        ),
    ]);
  }
}
