import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/ui/state_views.dart';
import '../../../l10n/app_localizations.dart';
import '../../procurement/data/procurement_repository.dart';
import '../../procurement/domain/procurement.dart';
import '../../procurement/presentation/flow_guide.dart';
import '../../procurement/presentation/pc_ui.dart';

/// Where things stand: the cases at each step, what waits to be shipped,
/// and — first — the lines still not out 35 days after their first wish.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final dash = ref.watch(pcDashboardProvider);
    final alerts = ref.watch(pcAlertsProvider);
    Future<void> reload() async {
      ref.invalidate(pcDashboardProvider);
      ref.invalidate(pcAlertsProvider);
      await ref.read(pcAlertsProvider.future);
    }

    return RefreshIndicator(
      onRefresh: reload,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(children: [
            Expanded(child: Text(l.pcNavDashboard, style: Theme.of(context).textTheme.headlineSmall)),
            IconButton(tooltip: l.retry, onPressed: reload, icon: const Icon(Icons.refresh)),
          ]),
          const SizedBox(height: 12),
          dash.when(
            loading: () => const SizedBox(height: 96, child: Center(child: CircularProgressIndicator())),
            error: (e, _) => Text('$e'),
            data: (d) => _Tiles(d),
          ),
          const SizedBox(height: 16),
          const PcFlowGuide(expanded: false),
          const SizedBox(height: 16),
          PcSection(
            title: l.pcAlertsTitle(35),
            padding: false,
            child: alerts.when(
              loading: () => const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator())),
              error: (e, _) => SizedBox(height: 240, child: ErrorStateView(message: '$e', onRetry: reload)),
              data: (list) => list.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: Row(children: [
                        Icon(Icons.check_circle_outline, color: Theme.of(context).colorScheme.primary),
                        const SizedBox(width: 8),
                        Expanded(child: Text(l.pcAlertsNone)),
                      ]),
                    )
                  : _AlertList(list),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tiles extends StatelessWidget {
  const _Tiles(this.d);

  final PcDashboard d;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = Theme.of(context).colorScheme;
    Widget tile(String label, int n, IconData icon, {Color? color, VoidCallback? onTap}) => SizedBox(
          width: 200,
          child: Card(
            margin: EdgeInsets.zero,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(children: [
                  Icon(icon, color: color ?? s.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(label, style: Theme.of(context).textTheme.bodySmall),
                      Text(fmtQty(n),
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: color, fontWeight: FontWeight.w700)),
                    ]),
                  ),
                ]),
              ),
            ),
          ),
        );
    return Wrap(spacing: 12, runSpacing: 12, children: [
      tile(l.pcAlertsTile, d.alerts, Icons.warning_amber_rounded, color: d.alerts > 0 ? s.error : null),
      tile(l.pcOpenOrders, d.openOrders, Icons.request_quote_outlined, onTap: () => context.go(AppRoutes.orders)),
      for (final st in [PcStatus.inquiry, PcStatus.answered, PcStatus.replied, PcStatus.confirmed, PcStatus.delivered])
        tile(pcStatusLabel(l, st), d.byStatus[st] ?? 0, Icons.circle_outlined),
      tile(l.pcStockLines, d.stockLines, Icons.inventory_2_outlined, onTap: () => context.go(AppRoutes.shipmentNew)),
      tile(l.pcPlannedShipments, d.plannedShipments, Icons.local_shipping_outlined,
          onTap: () => context.go(AppRoutes.shipments)),
    ]);
  }
}

class _AlertList extends StatelessWidget {
  const _AlertList(this.list);

  final List<PcAlert> list;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = Theme.of(context).colorScheme;
    return Column(children: [
      for (final a in list)
        ListTile(
          key: ValueKey('alert-${a.caseId}-${a.label}'),
          leading: CircleAvatar(
            backgroundColor: s.errorContainer,
            foregroundColor: s.onErrorContainer,
            child: Text('${a.days}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
          ),
          title: Text(a.label),
          subtitle: Text([
            if (a.orderNo != null) a.orderNo!,
            a.caseNo,
            if (a.supplierName != null) a.supplierName!,
            if (a.classCode != null) a.classCode!,
            l.pcWishDateShort(fmtDay(a.wishDate)),
          ].join(' · ')),
          trailing: Text(l.pcAlertQty(fmtQty(a.shipped), fmtQty(a.target), fmtQty(a.delivered - a.shipped)),
              textAlign: TextAlign.end),
          onTap: () => context.go(a.orderId == null ? AppRoutes.caseDetail(a.caseId) : AppRoutes.order(a.orderId!)),
        ),
    ]);
  }
}
