import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/ui/state_views.dart';
import '../../../l10n/app_localizations.dart';
import '../../procurement/data/procurement_repository.dart';
import '../../procurement/domain/procurement.dart';
import '../../procurement/presentation/alert_panel.dart';
import '../../procurement/presentation/flow_guide.dart';
import '../../procurement/domain/receipt.dart' show PcIrregular;
import '../../procurement/presentation/irregular.dart' show pcShowIntegrity;
import '../../procurement/presentation/order_ask_card.dart';
import '../../procurement/presentation/pay_reports.dart';
import '../../procurement/presentation/undelivered_screen.dart' show pcDeliverySearchProvider;
import '../../procurement/presentation/pc_ui.dart';
import '../../procurement/presentation/needs_screen.dart' show NeedsSection;
import 'owed_section.dart';

/// Where things stand: the cases at each step, what waits to be shipped,
/// and — first — the lines still not out 35 days after their first wish;
/// and the 注文AI, to ask of the orders in plain words.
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
      ref.invalidate(pcDeliverySearchProvider);
      ref.invalidate(pcPayReportsProvider);
      ref.invalidate(pcIrregularProvider);
      ref.invalidate(pcNeedsProvider);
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
            data: (d) => _Tiles(d, owed: ref.watch(pcOwedCasesProvider).valueOrNull,
                odd: ref.watch(pcIrregularProvider).valueOrNull, onCheck: () => pcShowIntegrity(context, ref)),
          ),
          const SizedBox(height: 16),
          // 未納の案件: whose goods have not all come, the late first.
          const OwedSection(),
          const SizedBox(height: 16),
          // 不足の書類 (0331): shown only when there are any.
          const NeedsSection(),
          // 二重払いの資料, made in the background (0304).
          const PcPayReportsSection(),
          // 注文AI: a loose question about orders, answered from them.
          const PcAskCard(),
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
                  : PcAlertPanel(list: list),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tiles extends StatelessWidget {
  const _Tiles(this.d, {this.owed, this.odd, required this.onCheck});

  final PcDashboard d;

  /// 未納の案件 (null: not read yet).
  final List<OwedCase>? owed;

  /// 予定外の入荷 no one looked at yet, and counts that do not agree (0330):
  /// shown only when there are any.
  final PcIrregular? odd;
  final VoidCallback onCheck;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = Theme.of(context).colorScheme;
    Widget tile(String label, int n, IconData icon, {Color? color, String? note, Key? key, VoidCallback? onTap}) => SizedBox(
          key: key,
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
                      Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
                        Text(fmtQty(n),
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: color, fontWeight: FontWeight.w700)),
                        if (note != null) ...[
                          const SizedBox(width: 8),
                          Flexible(child: Text(note, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall)),
                        ],
                      ]),
                    ]),
                  ),
                ]),
              ),
            ),
          ),
        );
    return Wrap(spacing: 12, runSpacing: 12, children: [
      tile(l.pcAlertsTile, d.alerts, Icons.warning_amber_rounded, color: d.alerts > 0 ? s.error : null),
      if (owed case final o?)
        tile(l.hoOwed, o.length, Icons.hourglass_bottom,
            key: const ValueKey('tile-owed'),
            color: o.isEmpty ? null : (o.any((x) => x.past) ? s.error : Colors.amber.shade800),
            note: o.isEmpty ? null : l.fdItemsOnly('${o.fold<int>(0, (a, x) => a + x.lines.length)}'),
            onTap: () => context.go(AppRoutes.undelivered)),
      if (odd case final x? when x.rows > 0)
        tile(l.irTile, x.rows, Icons.rule,
            key: const ValueKey('tile-irregular'),
            color: Colors.amber.shade800,
            note: l.irTilePapers('${x.papers}'),
            onTap: () => context.go(AppRoutes.receipts)),
      if (odd case final x? when x.bad > 0)
        tile(l.irCheck, x.bad, Icons.error_outline,
            key: const ValueKey('tile-integrity'), color: s.error, onTap: onCheck),
      tile(l.pcOpenOrders, d.openOrders, Icons.request_quote_outlined, onTap: () => context.go(AppRoutes.orders)),
      for (final st in [PcStatus.inquiry, PcStatus.answered, PcStatus.replied, PcStatus.confirmed, PcStatus.delivered])
        tile(pcStatusLabel(l, st), d.byStatus[st] ?? 0, Icons.circle_outlined),
      tile(l.pcStockLines, d.stockLines, Icons.inventory_2_outlined, onTap: () => context.go(AppRoutes.stock)),
      tile(l.pcPlannedShipments, d.plannedShipments, Icons.local_shipping_outlined,
          onTap: () => context.go(AppRoutes.shipments)),
    ]);
  }
}
