import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/ui/menu_button.dart';
import '../../../l10n/app_localizations.dart';
import '../../packing_ai/domain/packing_ai.dart';
import '../../packing_ai/presentation/pk_runs.dart';
import '../../procurement/domain/procurement.dart';
import '../../procurement/presentation/pc_ui.dart';
import '../domain/pallet_reason.dart';
import 'packing_agent_view.dart';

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
          classCode: left[i].$1.classCode,
          supplierId: left[i].$1.supplierId,
          supplier: left[i].$1.supplierName,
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
/// What the AI is asked with (0307): the conditions written, and how the
/// pallets are made — 'auto' (the draft by calculation, bettered by Gemini,
/// else by Claude), 'gemini', 'claude', or 'draft' (calculation only).
typedef PcPackingAsk = ({String conditions, String engine});

const pcPackingEngines = ['auto', 'gemini', 'claude', 'draft'];

Future<PcPackingAsk?> pcAskPackingConditions(BuildContext context,
        {required int products, required int qty, String? initial, String engine = 'auto'}) =>
    showDialog<PcPackingAsk>(
        context: context, builder: (_) => _ConditionsDialog(products: products, qty: qty, initial: initial, engine: engine));

class _ConditionsDialog extends StatefulWidget {
  const _ConditionsDialog({required this.products, required this.qty, this.initial, this.engine = 'auto'});

  final int products;
  final int qty;
  final String? initial;
  final String engine;

  @override
  State<_ConditionsDialog> createState() => _ConditionsDialogState();
}

class _ConditionsDialogState extends State<_ConditionsDialog> {
  late final _c = TextEditingController(text: widget.initial ?? '');
  late String _engine = pcPackingEngines.contains(widget.engine) ? widget.engine : 'auto';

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
          const SizedBox(height: 14),
          Text(l.paeEngine, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 6),
          SegmentedButton<String>(
            key: const ValueKey('pai-engine'),
            segments: [
              ButtonSegment(value: 'auto', label: Text(l.paeAuto, key: const ValueKey('pai-engine-auto'))),
              ButtonSegment(value: 'gemini', label: Text(l.paeGemini, key: const ValueKey('pai-engine-gemini'))),
              ButtonSegment(value: 'claude', label: Text(l.paeClaude, key: const ValueKey('pai-engine-claude'))),
              ButtonSegment(value: 'draft', label: Text(l.paeDraft, key: const ValueKey('pai-engine-draft'))),
            ],
            selected: {_engine},
            showSelectedIcon: false,
            onSelectionChanged: (v) => setState(() => _engine = v.first),
          ),
          const SizedBox(height: 6),
          Text(_engine == 'draft' ? l.paeDraftHint : l.paeAutoHint, style: Theme.of(context).textTheme.bodySmall),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.pcCancel)),
        FilledButton.icon(
          key: const ValueKey('pai-go'),
          onPressed: () => Navigator.of(context).pop((conditions: _c.text.trim(), engine: _engine)),
          icon: const Icon(Icons.auto_awesome, size: 18),
          label: Text(l.paiGo),
        ),
      ],
    );
  }
}

String pcPackingAiName(String ai) => switch (ai) { 'claude' => 'Claude', 'gemini' => 'Gemini', _ => ai };

String pcPackingSourceLabel(AppLocalizations l, String source) => switch (source) {
      'gemini' => l.paeSourceGemini,
      'claude' => l.paeSourceClaude,
      _ => l.paeSourceDraft,
    };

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
          if (proposal.source != null)
            Text(l.paeMade(pcPackingSourceLabel(l, proposal.source!)), key: const ValueKey('pai-source'), style: small),
          for (final x in proposal.tried)
            Text(
              x.ok
                  ? l.paeTriedOk(pcPackingAiName(x.ai), ((x.ms ?? 0) / 1000).toStringAsFixed(0), '${x.moves ?? 0}')
                  : l.paeTriedNg(pcPackingAiName(x.ai), x.error ?? '—'),
              style: small?.copyWith(color: x.ok ? null : Colors.amber.shade800),
            ),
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


/// One pallet as it stands (0288): its number, how many products, how
/// many pieces, its size and weight when known, and why (0322).
typedef PcPalletSum = ({int no, int products, int qty, String? size, double? kg, int? cartons, int? heightCm, List<PalletWhy> why});

/// AIで振り分け, at the top of the shipment (0288): what there is to sort and
/// the button; while the AI works, how long it has been (150 products take
/// a minute or two); then the proposal — each pallet on one line, what the
/// AI said, and the way to the packing list below.
class PcPackingAiPanel extends StatefulWidget {
  const PcPackingAiPanel({
    super.key,
    required this.products,
    required this.qty,
    required this.busy,
    required this.proposal,
    required this.pallets,
    required this.onPropose,
    required this.onUndo,
    required this.onAgain,
    required this.onShowList,
    this.onExcel,
    this.onOffice,
    this.disabled = false,
    this.onSettings,
    this.onCartons,
    this.cartonNote,
    this.cartonBusy = false,
    this.run,
    this.onCancel,
    this.onLog,
  });

  /// The run as it goes, or the last one (0305): how far it has got; when
  /// it could not be made or was stopped, why and what to do.
  final PkRun? run;
  final VoidCallback? onCancel;
  final VoidCallback? onLog;

  /// The cartons looked up by themselves when the screen opened (0292):
  /// what is being done, or what was found.
  final String? cartonNote;
  final bool cartonBusy;

  /// パレット・梱包の設定, and 箱の情報 (入数・サイズ・ダンボール), 0290.
  final VoidCallback? onSettings;
  final VoidCallback? onCartons;

  /// Not yet on a pallet: products and pieces.
  final int products;
  final int qty;
  final bool busy;
  final PkProposal? proposal;
  final List<PcPalletSum> pallets;
  final VoidCallback onPropose;
  final VoidCallback onUndo;
  final VoidCallback onAgain;
  final VoidCallback onShowList;

  /// The proposal checked in Excel, or in ONLYOFFICE, before it is saved.
  final VoidCallback? onExcel, onOffice;
  final bool disabled;

  @override
  State<PcPackingAiPanel> createState() => _PcPackingAiPanelState();
}

class _PcPackingAiPanelState extends State<PcPackingAiPanel> {
  Timer? _tick;
  int _secs = 0;

  @override
  void didUpdateWidget(PcPackingAiPanel old) {
    super.didUpdateWidget(old);
    if (widget.busy && !old.busy) _start();
    if (!widget.busy && old.busy) _stop();
  }

  @override
  void initState() {
    super.initState();
    if (widget.busy) _start();
  }

  void _start() {
    // Folded and opened again while it works: from when it began.
    final at = widget.run?.startedAt;
    _secs = at == null ? 0 : DateTime.now().difference(at).inSeconds.clamp(0, 86400);
    _tick?.cancel();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _secs++);
    });
  }

  void _stop() {
    _tick?.cancel();
    _tick = null;
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final small = t.textTheme.bodySmall;
    final p = widget.proposal;
    final Widget body;
    if (widget.busy) {
      body = Column(key: const ValueKey('pai-panel-busy'), crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        PkRunProgress(run: widget.run, secs: _secs, now: DateTime.now(), onCancel: widget.onCancel),
        const SizedBox(height: 6),
        Text(l.paiBusyFor(widget.products, _secs)),
        Text(l.paiBusyHint, style: small),
      ]);
    } else if (p != null) {
      body = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        PcPackingAiNote(proposal: p, onUndo: widget.onUndo, onAgain: widget.onAgain, busy: widget.disabled),
        if (p.plan != null && p.plan!.totalM3 != null) ...[
          const SizedBox(height: 8),
          Text(
              l.paiPlan(p.plan!.totalM3!.toStringAsFixed(1), fmtQty((p.plan!.totalKg ?? 0).round()), p.plan!.minPallets ?? 1,
                  p.plan!.maxHeightCm ?? 140),
              key: const ValueKey('pai-plan'),
              style: const TextStyle(fontWeight: FontWeight.w600)),
          Text(l.paiPlanKnown(p.plan!.cartonKnown, p.plan!.unknown),
              style: small?.copyWith(color: p.plan!.unknown > 0 ? Colors.amber.shade800 : null)),
        ],
        if (widget.pallets.isNotEmpty) ...[
          const SizedBox(height: 10),
          for (final x in widget.pallets)
            Padding(
              key: ValueKey('pai-pallet-${x.no}'),
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(children: [
                Icon(Icons.pallet, size: 18, color: t.colorScheme.primary),
                const SizedBox(width: 6),
                Text(l.pcPalletNo(x.no), style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    [
                      l.paiPalletSum(x.products, fmtQty(x.qty)),
                      if (x.cartons != null && x.heightCm != null) l.paiPalletFig(x.cartons!, x.heightCm!),
                      if ((x.size ?? '').isNotEmpty) x.size!,
                      if (x.kg != null) '${x.kg!.toStringAsFixed(0)} kg',
                    ].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        color: x.heightCm != null && p.plan?.maxHeightCm != null && x.heightCm! > p.plan!.maxHeightCm! + 2
                            ? t.colorScheme.error
                            : null),
                  ),
                ),
              ]),
                if (x.why.isNotEmpty) Padding(padding: const EdgeInsets.fromLTRB(24, 2, 0, 6), child: PalletWhyList(why: x.why)),
              ]),
            ),
        ],
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          FilledButton.icon(
            key: const ValueKey('pai-show-list'),
            onPressed: widget.onShowList,
            icon: const Icon(Icons.south, size: 18),
            label: Text(l.paiShowList),
          ),
          MenuButton(key: const ValueKey('pai-look'), label: l.mnMakePl, icon: Icons.grid_on, enabled: !widget.disabled, actions: [
            if (widget.onExcel != null) MenuAction(l.paiExcel, widget.onExcel, icon: Icons.grid_on, key: const ValueKey('pai-excel')),
            if (widget.onOffice != null) MenuAction(l.paiOffice, widget.onOffice, icon: Icons.open_in_new, key: const ValueKey('pai-office')),
          ]),
        ]),
        if (widget.onExcel != null) ...[
          const SizedBox(height: 4),
          Text(l.paiCheckNote, style: small),
        ],
      ]);
    } else {
      final last = widget.run;
      final ask = Wrap(spacing: 12, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
        FilledButton.icon(
          key: const ValueKey('pai-propose-top'),
          onPressed: widget.disabled || widget.products == 0 ? null : widget.onPropose,
          icon: const Icon(Icons.auto_awesome, size: 18),
          label: Text(l.paiProposeTop),
        ),
        Text(widget.products == 0 ? l.paiNothing : l.paiToSort(widget.products, fmtQty(widget.qty)), style: small),
      ]);
      // The last run, when it could not be made or was stopped (0305).
      body = last != null && (last.failed || last.status == PkRunStatus.cancelled)
          ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              PkRunEndNote(run: last, onLog: widget.onLog),
              const SizedBox(height: 8),
              ask,
            ])
          : ask;
    }
    final tools = MenuButton(key: const ValueKey('pai-more'), tooltip: l.mnMore, actions: [
      if (widget.onCartons != null)
        MenuAction(l.paiCartons, widget.onCartons, icon: Icons.inventory_2_outlined, key: const ValueKey('pai-cartons')),
      if (widget.onSettings != null) MenuAction(l.paiSettings, widget.onSettings, icon: Icons.tune, key: const ValueKey('pai-settings')),
    ]);
    final note = widget.cartonNote;
    return PcSection(
      key: const ValueKey('pai-panel'),
      title: l.paiPanelTitle,
      trailing: tools,
      child: note == null
          ? body
          : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              body,
              const SizedBox(height: 8),
              Row(key: const ValueKey('pai-carton-auto'), children: [
                if (widget.cartonBusy)
                  const Padding(
                    padding: EdgeInsets.only(right: 8),
                    child: SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2)),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: Icon(Icons.inventory_2_outlined, size: 16, color: Colors.amber.shade800),
                  ),
                Expanded(child: Text(note, style: small)),
              ]),
            ]),
    );
  }
}
