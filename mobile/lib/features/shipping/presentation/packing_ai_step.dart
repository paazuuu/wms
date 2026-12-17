import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../packing_ai/domain/packing_ai.dart';
import '../../procurement/domain/procurement.dart';
import '../../procurement/presentation/pc_ui.dart';

/// パッキングのAI提案 at step ⑦ (0282): the stock not yet on a pallet, as
/// the lines the AI is asked to sort (line_no: their place in the list).
List<(PcStockLine, int)> pcPackingLeft(List<PcStockLine> stock, int Function(int lineId) packed) => [
      for (final s in stock)
        if (s.line.id != null && s.free - packed(s.line.id!) > 0) (s, s.free - packed(s.line.id!)),
    ];

List<PkLine> pcPackingInput(List<(PcStockLine, int)> left) => [
      for (var i = 0; i < left.length; i++)
        PkLine(
          lineNo: i + 1,
          code: left[i].$1.line.productCode,
          jan: left[i].$1.line.janCode,
          name: left[i].$1.line.label,
          maker: left[i].$1.line.maker,
          qty: left[i].$2.toDouble(),
          weightG: left[i].$1.line.unitWeightG,
          note: [left[i].$1.orderNo, left[i].$1.caseNo].whereType<String>().where((x) => x.isNotEmpty).join(' '),
        ),
    ];

/// What a person kept of the lines the AI was asked about: each with its
/// pallet, as the packing taken (for the AI to weigh against its own).
PkPacking pcPackingTaken(List<PcPallet> pallets, List<PcPackLine> lines, Map<int, int> lineNoOf) {
  final kept = [
    for (final e in lines)
      if (lineNoOf.containsKey(e.lineId)) e
  ];
  final used = {for (final e in kept) e.pallet};
  return (
    pallets: [
      for (final p in pallets)
        if (used.contains(p.no)) PkPallet(no: p.no, size: p.size, weightKg: p.weightKg)
    ],
    lines: [
      for (final e in kept)
        PkLine(
          lineNo: lineNoOf[e.lineId],
          palletNo: e.pallet,
          code: e.productCode,
          jan: e.janCode,
          name: e.label,
          maker: e.maker,
          qty: e.qty.toDouble(),
        ),
    ],
  );
}

/// The conditions for a proposal asked for; null when cancelled.
Future<String?> pcAskPackingConditions(BuildContext context, {required int products, required int qty, String? initial}) =>
    showDialog<String>(context: context, builder: (_) => _ConditionsDialog(products: products, qty: qty, initial: initial));

class _ConditionsDialog extends StatefulWidget {
  const _ConditionsDialog({required this.products, required this.qty, this.initial});

  final int products;
  final int qty;
  final String? initial;

  @override
  State<_ConditionsDialog> createState() => _ConditionsDialogState();
}

class _ConditionsDialogState extends State<_ConditionsDialog> {
  late final _c = TextEditingController(text: widget.initial ?? '');

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l.paiAskTitle),
      content: SizedBox(
        width: 520,
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.paiAskBody(widget.products, fmtQty(widget.qty))),
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey('pai-conditions'),
            controller: _c,
            minLines: 2,
            maxLines: 4,
            decoration: InputDecoration(labelText: l.paiConditions, hintText: l.paiConditionsHint, border: const OutlineInputBorder()),
          ),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.pcCancel)),
        FilledButton.icon(
          key: const ValueKey('pai-go'),
          onPressed: () => Navigator.of(context).pop(_c.text.trim()),
          icon: const Icon(Icons.auto_awesome, size: 18),
          label: Text(l.paiGo),
        ),
      ],
    );
  }
}

/// The proposal on the screen, not yet taken: why the AI packed it so,
/// what to check, what it followed; discard it, or ask again.
class PcPackingAiNote extends StatelessWidget {
  const PcPackingAiNote({super.key, required this.proposal, required this.onUndo, required this.onAgain, this.busy = false});

  final PkProposal proposal;
  final VoidCallback onUndo;
  final VoidCallback onAgain;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final small = t.textTheme.bodySmall;
    final problems = [
      ...proposal.warnings,
      for (final p in proposal.harness?.problems ?? const []) p.message,
    ];
    return Card(
      key: const ValueKey('pai-note'),
      margin: EdgeInsets.zero,
      color: t.colorScheme.primaryContainer.withValues(alpha: 0.35),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(Icons.auto_awesome, color: t.colorScheme.primary),
            const SizedBox(width: 8),
            Expanded(child: Text(l.paiTitle, style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700))),
            TextButton(key: const ValueKey('pai-again'), onPressed: busy ? null : onAgain, child: Text(l.paiAgain)),
            TextButton(key: const ValueKey('pai-undo'), onPressed: busy ? null : onUndo, child: Text(l.paiUndo)),
          ]),
          Text(l.paiPallets(proposal.pallets.length)),
          if ((proposal.rationale ?? '').isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(proposal.rationale!, key: const ValueKey('pai-rationale')),
          ],
          if (problems.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(l.paiWarnings, style: small?.copyWith(fontWeight: FontWeight.w700, color: t.colorScheme.error)),
            for (final w in problems) Text('・$w', style: small?.copyWith(color: t.colorScheme.error)),
          ],
          const SizedBox(height: 8),
          Text(
            [
              proposal.exampleIds.isEmpty ? l.paiNoExamples : l.paiExamples(proposal.exampleIds.length),
              if (proposal.rulesVersion != null) l.paiRules(proposal.rulesVersion!),
              if ((proposal.constraints ?? '').isNotEmpty) '${l.paiConditions}: ${proposal.constraints}',
            ].join(' · '),
            style: small,
          ),
          const SizedBox(height: 4),
          Text(l.paiSaveHint, style: small),
        ]),
      ),
    );
  }
}
