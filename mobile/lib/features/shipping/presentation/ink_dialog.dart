import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../procurement/data/procurement_repository.dart';
import '../../procurement/domain/carton.dart';
import '../../procurement/presentation/pc_ui.dart';

String inkLabel(AppLocalizations l, String? ink) => switch (ink) {
      'water' => l.inkWater,
      'oil' => l.inkOil,
      'other' => l.inkOther,
      _ => l.inkUnknown,
    };

String inkHow(AppLocalizations l, String? how) => switch (how) {
      'hand' => l.inkHowHand,
      'pl' => l.inkHowPl,
      'name' => l.inkHowName,
      'family' => l.inkHowFamily,
      _ => '',
    };

/// The ink of one product, chosen from a pull-down.
class PcInkField extends StatelessWidget {
  const PcInkField({required this.ink, required this.onInk, super.key});

  final String? ink;
  final ValueChanged<String>? onInk;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return DropdownButton<String>(
      value: ink,
      isDense: true,
      hint: Text(l.inkUnknown, style: TextStyle(color: Colors.amber.shade800, fontWeight: FontWeight.w600)),
      items: [for (final k in const ['water', 'oil', 'other']) DropdownMenuItem(value: k, child: Text(inkLabel(l, k)))],
      onChanged: onInk == null ? null : (v) => v == null ? null : onInk!(v),
    );
  }
}

/// 水性・油性 (0320): the pens of a shipment with their ink, those not known
/// first; what is chosen is kept for the product. True when kept.
Future<bool> pcInkDialog(
        BuildContext context, ProcurementRepository repo, List<({String code, String name})> items, Map<String, PcPenInk> inks) async =>
    await showDialog<bool>(context: context, builder: (_) => _InkDialog(repo: repo, items: items, inks: inks)) ?? false;

class _InkDialog extends StatefulWidget {
  const _InkDialog({required this.repo, required this.items, required this.inks});

  final ProcurementRepository repo;
  final List<({String code, String name})> items;
  final Map<String, PcPenInk> inks;

  @override
  State<_InkDialog> createState() => _InkDialogState();
}

class _InkDialogState extends State<_InkDialog> {
  final _set = <String, String>{};
  bool _busy = false;
  late final _items = [
    for (final missing in const [true, false])
      for (final x in widget.items)
        if ((widget.inks[x.code]?.applies ?? false) && (widget.inks[x.code]!.ink == null) == missing) x,
  ];

  Future<void> _save() async {
    setState(() => _busy = true);
    final ok = await pcRun(context, widget.repo.setInks(_set));
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok != null) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final small = Theme.of(context).textTheme.bodySmall;
    return AlertDialog(
      title: Text(l.inkTitle),
      content: SizedBox(
        width: 720,
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(l.inkBody, style: small),
          const SizedBox(height: 8),
          if (_items.isEmpty) Text(l.inkNone),
          Flexible(
            child: ListView(shrinkWrap: true, children: [
              for (final x in _items)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text('${x.code}  ${x.name}'),
                  subtitle: _set.containsKey(x.code) || widget.inks[x.code]?.how == null ? null : Text(inkHow(l, widget.inks[x.code]!.how)),
                  trailing: PcInkField(
                    key: ValueKey('ink-${x.code}'),
                    ink: _set[x.code] ?? widget.inks[x.code]?.ink,
                    onInk: (v) => setState(() => _set[x.code] = v),
                  ),
                ),
            ]),
          ),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.pcCancel)),
        FilledButton(key: const ValueKey('ink-save'), onPressed: _busy || _set.isEmpty ? null : _save, child: Text(l.pcSave)),
      ],
    );
  }
}
