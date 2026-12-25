import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/export/save_bytes.dart';
import '../../../core/router/app_router.dart';
import '../../../core/ui/state_views.dart';
import '../../../core/ui/status_pill.dart';
import '../../../l10n/app_localizations.dart';
import '../../home/application/shell_state.dart';
import '../../procurement/data/export_tax.dart';
import '../../procurement/data/procurement_repository.dart';
import '../../procurement/domain/procurement.dart';
import '../../procurement/presentation/order_proposal.dart' show pcDayStamp;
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
          child: Wrap(spacing: 12, runSpacing: 8, alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center, children: [
            Text(l.pcNavShipments, style: Theme.of(context).textTheme.headlineSmall),
            if (rights.edit)
              OutlinedButton.icon(
                key: const ValueKey('tax-period'),
                onPressed: () => _taxPeriod(context, ref),
                icon: const Icon(Icons.receipt_long_outlined, size: 18),
                label: Text(l.etPeriodButton),
              ),
          ]),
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

/// 還付用の一覧: the exports and the purchases of a taxable period (the last
/// three months at first), as Excel.
Future<void> _taxPeriod(BuildContext context, WidgetRef ref) async {
  final l = AppLocalizations.of(context);
  final repo = ref.read(procurementRepositoryProvider);
  final now = DateTime.now();
  final range = await showDateRangePicker(
    context: context,
    helpText: l.etPeriodPick,
    firstDate: DateTime(now.year - 7),
    lastDate: DateTime(now.year + 1, 12, 31),
    initialDateRange: DateTimeRange(start: DateTime(now.year, now.month - 2), end: DateTime(now.year, now.month + 1, 0)),
  );
  if (range == null || !context.mounted) return;
  final bought = await pcRun(context, repo.taxPurchases(range.start, range.end));
  if (bought == null || !context.mounted) return;
  final out = await pcRun(context, repo.shipments());
  if (out == null || !context.mounted) return;
  await saveBytes('${pcDayStamp(range.start)}-${pcDayStamp(range.end)}_${l.etPeriodButton}.xlsx',
      pcTaxPeriodXlsx(l, range.start, range.end, out, bought));
  if (context.mounted) pcToast(context, l.etPeriodDone);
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
        if (s.totalKg > 0) (s.withPallets ? l.frListWith : l.frList)(s.totalKg.toStringAsFixed(1)),
      ].join(' · ')),
      trailing: const Icon(Icons.chevron_right),
    );
  }
}
