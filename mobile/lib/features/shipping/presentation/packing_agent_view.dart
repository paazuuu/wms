import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../packing_ai/domain/packing_ai.dart';
import '../../procurement/domain/procurement.dart';
import '../../procurement/presentation/pc_ui.dart';
import '../domain/pallet_load.dart';
import '../domain/pallet_reason.dart';

/// A reason in words.
String palletWhyText(AppLocalizations l, PalletWhy w) {
  final a = w.args;
  return switch (w.kind) {
    PalletWhyKind.oneClass => a.length > 1 ? l.agOnlyClass(a[0]) : l.agOneClass(a[0]),
    PalletWhyKind.shares => l.agShares(a[0]),
    PalletWhyKind.noClass => l.agNoClass,
    PalletWhyKind.mixed => l.agMixed(a[0]),
    PalletWhyKind.makers => a[1] == '1' ? l.agMaker(a[0]) : l.agMakers(a[1], a[0]),
    PalletWhyKind.heavy => l.agHeavy(a[0], a[1]),
    PalletWhyKind.light => l.agLight(a[0], a[1]),
    PalletWhyKind.full => l.agFull(a[0], a[1]),
    PalletWhyKind.room => l.agRoom(a[0]),
    PalletWhyKind.apart => l.agApart(a[0]),
    PalletWhyKind.joins => l.agJoins(a[0], a[1], a[2]),
    PalletWhyKind.shared => l.agShared(a[0], a[1], a[2]),
    PalletWhyKind.agent => l.agMoved(a[0], a[1]),
    PalletWhyKind.after => l.agAfter(a[0], a[1]),
  };
}

/// Why a pallet is as it is, a line to each reason.
class PalletWhyList extends StatelessWidget {
  const PalletWhyList({super.key, required this.why});

  final List<PalletWhy> why;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      for (final w in why)
        Text('・${palletWhyText(l, w)}',
            style: t.textTheme.bodySmall?.copyWith(
                color: w.look ? Colors.amber.shade800 : (w.hint ? pcFixColor : null), fontWeight: w.hint || w.look ? FontWeight.w600 : null)),
    ]);
  }
}

/// A pallet before and after what the agent would move.
typedef AgentPreview = ({int no, PcPalletLoad? before, PcPalletLoad? after});

/// The agent's answer on the screen, not yet taken: the lines as they were
/// when it was asked, and as they would be.
class AgentOffer {
  const AgentOffer({required this.answer, required this.was, required this.lines, required this.pallets, required this.products});

  final PkAnswer answer;
  final List<PcPackLine> was, lines;
  final List<AgentPreview> pallets;

  /// How many products would be moved.
  final int products;
}

/// What was said with the agent about this shipment, kept by the screen (the
/// part above the table is built anew each time it is opened).
class AgentTalk {
  final said = <(bool agent, String text)>[];
  AgentOffer? offer;

  /// What it could not do, and what it was told to keep to from now on.
  List<String> skipped = const [];
  String? lesson;
  String? error;
  bool busy = false;
}

/// パッキング担当に聞く・頼む (0322): why the pallets are as they are, or
/// goods to be moved; what it would move is shown first, and moved only by
/// the button.
class PackingAgentBox extends StatefulWidget {
  const PackingAgentBox({
    super.key,
    required this.talk,
    required this.onAsk,
    required this.onTake,
    required this.onLeave,
    required this.onLearn,
    this.fresh = true,
    this.made,
    this.disabled = false,
  });

  final AgentTalk talk;

  /// How the pallets were made at first, in the AI's words.
  final String? made;
  final ValueChanged<String> onAsk;
  final VoidCallback onTake;
  final VoidCallback onLeave;

  /// Its [AgentTalk.lesson] kept (true) or not.
  final ValueChanged<bool> onLearn;

  /// The pallets are still as they were when it was asked.
  final bool fresh;
  final bool disabled;

  @override
  State<PackingAgentBox> createState() => _PackingAgentBoxState();
}

class _PackingAgentBoxState extends State<PackingAgentBox> {
  final _c = TextEditingController();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _send([String? text]) {
    final m = (text ?? _c.text).trim();
    if (m.isEmpty || widget.talk.busy || widget.disabled) return;
    _c.clear();
    widget.onAsk(m);
  }

  String _load(AppLocalizations l, PcPalletLoad? x) =>
      x == null || x.cartons == 0 ? l.agEmpty : l.agLoad('${x.cartons}', x.loadKg.toStringAsFixed(0), '${x.heightCm}');

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final small = t.textTheme.bodySmall;
    final k = widget.talk, offer = k.offer;
    final can = !k.busy && !widget.disabled;
    return PcSection(
      key: const ValueKey('agent-box'),
      title: l.agTitle,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (k.said.isEmpty) Text(l.agHelp, style: small),
        if ((widget.made ?? '').isNotEmpty && k.said.isEmpty)
          Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(l.agMade(widget.made!), key: const ValueKey('agent-made'), style: small)),
        for (final (agent, text) in k.said.length > 6 ? k.said.sublist(k.said.length - 6) : k.said)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(agent ? Icons.support_agent : Icons.person_outline, size: 18, color: agent ? t.colorScheme.primary : t.colorScheme.onSurfaceVariant),
              const SizedBox(width: 8),
              Expanded(child: agent ? SelectableText(text) : Text(text, style: TextStyle(color: t.colorScheme.onSurfaceVariant))),
            ]),
          ),
        if (k.busy)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Row(children: [
              const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
              const SizedBox(width: 8),
              Expanded(child: Text(l.agBusy, style: small)),
            ]),
          ),
        if (k.error != null)
          Padding(padding: const EdgeInsets.only(top: 8), child: Text(l.agFailed(k.error!), style: TextStyle(color: t.colorScheme.error))),
        if (offer != null) ...[
          const SizedBox(height: 8),
          Container(
            key: const ValueKey('agent-offer'),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(border: Border.all(color: t.colorScheme.primary), borderRadius: BorderRadius.circular(8)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(l.agOffer('${offer.products}'), style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              for (final p in offer.pallets) Text('${l.pcPalletNo(p.no)}:  ${_load(l, p.before)}  →  ${_load(l, p.after)}'),
              for (final why in {for (final m in offer.answer.moves) if ((m.reason ?? '').isNotEmpty) m.reason!}.take(4))
                Text('・$why', style: small),
              const SizedBox(height: 8),
              if (!widget.fresh)
                Text(l.agStale, key: const ValueKey('agent-stale'), style: small?.copyWith(color: Colors.amber.shade800))
              else
                Wrap(spacing: 8, runSpacing: 8, children: [
                  FilledButton.icon(
                      key: const ValueKey('agent-take'), onPressed: can ? widget.onTake : null, icon: const Icon(Icons.check, size: 18), label: Text(l.agTake)),
                  TextButton(key: const ValueKey('agent-leave'), onPressed: can ? widget.onLeave : null, child: Text(l.agLeave)),
                ]),
            ]),
          ),
        ],
        if (k.skipped.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(l.agSkipped(k.skipped.take(3).join(' / ')), style: small?.copyWith(color: Colors.amber.shade800)),
          ),
        if (k.lesson != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
              Text(l.agLearnAsk(k.lesson!)),
              OutlinedButton.icon(
                  key: const ValueKey('agent-learn'),
                  onPressed: can ? () => widget.onLearn(true) : null,
                  icon: const Icon(Icons.school_outlined, size: 18),
                  label: Text(l.agLearn)),
              TextButton(key: const ValueKey('agent-learn-no'), onPressed: can ? () => widget.onLearn(false) : null, child: Text(l.agLearnNo)),
            ]),
          ),
        const SizedBox(height: 10),
        TextField(
          key: const ValueKey('agent-input'),
          controller: _c,
          enabled: can,
          maxLength: 500,
          textInputAction: TextInputAction.send,
          onSubmitted: _send,
          decoration: InputDecoration(
            isDense: true,
            counterText: '',
            border: const OutlineInputBorder(),
            hintText: l.agHint,
            suffixIcon: IconButton(key: const ValueKey('agent-send'), tooltip: l.agSend, onPressed: can ? _send : null, icon: const Icon(Icons.send)),
          ),
        ),
        const SizedBox(height: 6),
        Wrap(spacing: 8, runSpacing: 4, children: [
          for (final (i, q) in [l.agAskWhy, l.agAskFewer, l.agAskEven].indexed)
            ActionChip(key: ValueKey('agent-quick-$i'), label: Text(q), onPressed: can ? () => _send(q) : null),
        ]),
      ]),
    );
  }
}
