import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/app_localizations.dart';

/// 発注からインボイスまでの流れ: each step of the work, in order — what is done
/// there and the screen where it is done, one tap away. For someone who
/// comes to the system and wonders where to start and where to go next.
class PcFlowGuide extends StatelessWidget {
  const PcFlowGuide({super.key, this.expanded = true, this.current});

  final bool expanded;

  /// The step to mark as where one is (1–9).
  final int? current;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final steps = <(IconData, String, String, List<(String, String)>)>[
      (Icons.note_add_outlined, l.pcStageOrder, l.flowG1, [(l.pcNewInquiry, '/orders/new')]),
      (Icons.mark_email_unread_outlined, l.pcStageAnswer, l.flowG2, [(l.navWaitAnswer, '/orders?waiting=answer')]),
      (Icons.rule_outlined, l.pcStageConfirm, l.flowG3, [(l.navWaitConfirm, '/orders?waiting=confirm')]),
      (Icons.receipt_long_outlined, l.pcStageInvoice, l.flowG4, [(l.navWaitPay, '/orders?waiting=pay')]),
      (Icons.inventory_2_outlined, l.pcStageDelivery, l.flowG5, [(l.navWaitDelivery, '/orders?waiting=delivery')]),
      (Icons.pallet, l.pcStagePacking, l.flowG6, [(l.navPacking, '/shipments/new'), (l.pkaNav, '/packing-ai')]),
      (Icons.local_shipping_outlined, l.pcStageShipment, l.flowG7, [(l.navShipments, '/shipments')]),
      (Icons.request_page_outlined, l.pcStageShipmentInvoice, l.flowG8, [(l.ivaNav, '/invoice-ai'), (l.navDocuments, '/documents')]),
    ];
    return Card(
      key: const ValueKey('flow-guide'),
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        initiallyExpanded: expanded,
        shape: const Border(),
        collapsedShape: const Border(),
        leading: const Icon(Icons.route_outlined),
        title: Text(l.flowGuideTitle, style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        subtitle: Text(l.flowGuideSub, style: t.textTheme.bodySmall),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        children: [
          for (final (i, (icon, title, body, links)) in steps.indexed)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                CircleAvatar(
                  radius: 13,
                  backgroundColor: current == i + 1 ? t.colorScheme.primary : t.colorScheme.surfaceContainerHighest,
                  foregroundColor: current == i + 1 ? t.colorScheme.onPrimary : t.colorScheme.onSurfaceVariant,
                  child: Text('${i + 1}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Icon(icon, size: 18, color: t.colorScheme.onSurfaceVariant),
                      const SizedBox(width: 6),
                      Flexible(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w700))),
                    ]),
                    Text(body, style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
                    Wrap(spacing: 4, children: [
                      for (final (label, path) in links)
                        TextButton(
                          key: ValueKey('flow-go-$path'),
                          style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 4), visualDensity: VisualDensity.compact),
                          onPressed: () => context.go(path),
                          child: Text('$label →'),
                        ),
                    ]),
                  ]),
                ),
              ]),
            ),
        ],
      ),
    );
  }
}
