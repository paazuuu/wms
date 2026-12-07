import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/ui/state_views.dart';
import '../../../core/ui/status_pill.dart';
import '../../../l10n/app_localizations.dart';
import '../../home/application/shell_state.dart';
import '../../procurement/data/procurement_repository.dart';
import '../../procurement/domain/procurement.dart';
import '../../procurement/presentation/pc_ui.dart';

String shipmentStatusLabel(AppLocalizations l, String s) => switch (s) {
      'planned' => l.pcShipPlanned,
      'shipped' => l.pcShipShipped,
      _ => l.pcShipCancelled,
    };

StatusTone shipmentTone(String s) => switch (s) {
      'planned' => StatusTone.warning,
      'shipped' => StatusTone.success,
      _ => StatusTone.neutral,
    };

/// The packing lists: those to go (planned) and those gone (shipped).
class ShipmentsScreen extends ConsumerWidget {
  const ShipmentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final warehouse = ref.watch(selectedWarehouseProvider);
    final list = ref.watch(pcShipmentsProvider)
        .whenData((all) => [for (final s in all) if (warehouse == null || s.warehouseId == warehouse) s]);
    final rights = ref.watch(pcRightsProvider);
    return Scaffold(
      floatingActionButton: rights.ship
          ? FloatingActionButton.extended(
              key: const ValueKey('shipment-new'),
              onPressed: () => context.go(AppRoutes.shipmentNew),
              icon: const Icon(Icons.add),
              label: Text(l.pcNewShipment),
            )
          : null,
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(l.pcNavShipments, style: Theme.of(context).textTheme.headlineSmall),
        ),
        Expanded(
          child: list.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => ErrorStateView(message: '$e', onRetry: () => ref.invalidate(pcShipmentsProvider)),
            data: (items) => items.isEmpty
                ? EmptyStateView(icon: Icons.local_shipping_outlined, title: l.pcNoShipments)
                : RefreshIndicator(
                    onRefresh: () async => ref.invalidate(pcShipmentsProvider),
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(8, 0, 8, 96),
                      itemCount: items.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (_, i) => _Tile(items[i]),
                    ),
                  ),
          ),
        ),
      ]),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile(this.s);

  final PcShipment s;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final pallets = {...s.pallets.map((p) => p.no), ...s.lines.map((e) => e.pallet)}.length;
    return ListTile(
      key: ValueKey('shipment-${s.id}'),
      onTap: () => context.go(AppRoutes.shipment(s.id)),
      title: Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
        Text(s.shipNo, style: const TextStyle(fontWeight: FontWeight.w700)),
        StatusPill(tone: shipmentTone(s.status), label: shipmentStatusLabel(l, s.status), dense: true),
        if (s.classCode != null) Text(s.classCode!),
        if (s.destination != null) Text(s.destination!),
        if (s.docs.any((d) => d.kind == 'invoice')) StatusPill(tone: StatusTone.info, label: l.pcDocInvoice, dense: true),
      ]),
      subtitle: Text([
        if (s.orders.isNotEmpty) s.orders.map((o) => o.$2).join('・'),
        fmtDay(s.shippedOn),
        if (s.warehouseName != null) s.warehouseName!,
        l.pcPalletCountN(pallets),
        '${l.pcColQty} ${fmtQty(s.totalQty)}',
      ].join(' · ')),
      trailing: const Icon(Icons.chevron_right),
    );
  }
}
