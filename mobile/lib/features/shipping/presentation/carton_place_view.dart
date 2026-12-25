import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../procurement/presentation/pc_ui.dart' show fmtQty;
import '../domain/carton_place.dart';

String _n(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : '$v';

/// Over the pallets: by product or by carton; by carton, the cartons chosen
/// by their numbers, those spread over pallets put on one, and the sheet for
/// our own use.
class CartonBar extends StatefulWidget {
  const CartonBar({
    super.key,
    required this.byBox,
    required this.places,
    required this.onView,
    this.onNos,
    this.onAlign,
    this.onSheet,
    this.on3d,
  });

  final bool byBox;
  final List<CartonPlace> places;
  final ValueChanged<bool> onView;

  /// The cartons of these numbers chosen (null: not to be changed).
  final ValueChanged<Set<int>>? onNos;
  final VoidCallback? onAlign, onSheet, on3d;

  @override
  State<CartonBar> createState() => _CartonBarState();
}

class _CartonBarState extends State<CartonBar> {
  final _nos = TextEditingController();
  bool _wrong = false;

  @override
  void dispose() {
    _nos.dispose();
    super.dispose();
  }

  void _pick() {
    final got = cartonNosFrom(_nos.text);
    final has = {for (final c in widget.places) if (c.box.no != null) c.box.no!};
    final ok = got != null && got.any(has.contains);
    setState(() => _wrong = !ok);
    if (!ok) return;
    widget.onNos!(got.intersection(has));
    _nos.clear();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final split = [for (final c in widget.places) if (c.split) c];
    final n = widget.places.fold(0, (a, c) => a + c.box.count);
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Wrap(spacing: 12, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
          SegmentedButton<bool>(
            key: const ValueKey('carton-view'),
            showSelectedIcon: false,
            style: const ButtonStyle(visualDensity: VisualDensity.compact),
            segments: [
              ButtonSegment(value: false, label: Text(l.cpGoods, softWrap: false), icon: const Icon(Icons.list, size: 18)),
              ButtonSegment(value: true, label: Text(l.cpBoxes('$n'), softWrap: false), icon: const Icon(Icons.inventory_2_outlined, size: 18)),
            ],
            selected: {widget.byBox},
            onSelectionChanged: (v) => widget.onView(v.single),
          ),
          if (widget.on3d != null)
            OutlinedButton.icon(
              key: const ValueKey('carton-3d'),
              onPressed: widget.on3d,
              // As high as the choice beside it: the pallets start no lower.
              style: OutlinedButton.styleFrom(visualDensity: VisualDensity.compact, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
              icon: const Icon(Icons.view_in_ar, size: 18),
              label: Text(l.s3Open),
            ),
          if (widget.byBox && widget.onNos != null)
            SizedBox(
              width: 290,
              child: TextField(
                key: const ValueKey('carton-nos'),
                controller: _nos,
                onSubmitted: (_) => _pick(),
                decoration: InputDecoration(
                  isDense: true,
                  hintText: l.cpNosHint,
                  errorText: _wrong ? l.cpNosWrong : null,
                  suffixIcon: TextButton(key: const ValueKey('carton-nos-pick'), onPressed: _pick, child: Text(l.cpPick)),
                ),
              ),
            ),
          if (widget.byBox && widget.onSheet != null)
            Tooltip(
              message: l.cpOnlyUs,
              child: TextButton.icon(
                key: const ValueKey('carton-sheet'),
                onPressed: widget.onSheet,
                icon: const Icon(Icons.download, size: 18),
                label: Text(l.cpSheet),
              ),
            ),
        ]),
        if (widget.byBox && split.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Wrap(key: const ValueKey('carton-split'), spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
              Icon(Icons.call_split, size: 18, color: t.colorScheme.error),
              Text(l.cpSplit('${split.length}', cartonNos(split.map((c) => c.box.no!))),
                  style: TextStyle(color: t.colorScheme.error, fontWeight: FontWeight.w600)),
              if (widget.onAlign != null)
                OutlinedButton(key: const ValueKey('carton-align'), onPressed: widget.onAlign, child: Text(l.cpAlign)),
            ]),
          ),
      ]),
    );
  }
}

/// The cartons on one pallet: the like ones on one line (1-9), opened to
/// choose some of them.
class CartonRows extends StatefulWidget {
  const CartonRows({super.key, required this.places, required this.picked, this.onPick});

  final List<CartonPlace> places;
  final Set<String> picked;

  /// Null: only to be read.
  final void Function(Iterable<String> keys, bool on)? onPick;

  @override
  State<CartonRows> createState() => _CartonRowsState();
}

class _CartonRowsState extends State<CartonRows> {
  final _open = <String>{};

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    if (widget.places.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        child: Text(widget.onPick == null ? '—' : l.cpEmpty, style: t.textTheme.bodySmall),
      );
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final g in cartonGroups(widget.places)) _row(l, t, g),
    ]);
  }

  Widget _row(AppLocalizations l, ThemeData t, List<CartonPlace> g) {
    final c = g.first, b = c.box;
    final keys = [for (final x in g) x.key];
    final on = keys.where(widget.picked.contains).length;
    final open = _open.contains(c.key);
    final id = b.no == null ? 'x-${b.items.first.line.lineId}' : '${b.no}';
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      ListTile(
        key: ValueKey('carton-row-$id'),
        dense: true,
        selected: on > 0,
        onTap: g.length < 2 ? null : () => setState(() => open ? _open.remove(c.key) : _open.add(c.key)),
        leading: widget.onPick == null
            ? null
            : Checkbox(
                key: ValueKey('carton-pick-$id'),
                tristate: true,
                value: on == 0 ? false : (on == keys.length ? true : null),
                onChanged: (_) => widget.onPick!(keys, on != keys.length),
              ),
        title: Text(b.no == null ? l.cpNoCount('${b.count}') : l.cpNos(cartonNos(g.map((x) => x.box.no!)), '${g.length}'),
            style: TextStyle(fontWeight: FontWeight.w700, color: b.no == null ? Colors.amber.shade800 : null)),
        subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final i in b.items)
            Text([
              if (i.line.productCode != null) i.line.productCode!,
              i.line.label,
              g.length > 1 ? l.cpEach('${g.length}', fmtQty(i.qty)) : '× ${fmtQty(i.qty)}',
            ].join(' · ')),
          if (c.split)
            Text(l.cpSplitOn(c.pallets.map((p) => 'P$p').join('・')),
                style: TextStyle(color: t.colorScheme.error, fontWeight: FontWeight.w600)),
        ]),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
            if (b.size case (final a, final w, final h)) Text('${_n(a)}×${_n(w)}×${_n(h)} cm'),
            if (b.kg != null) Text(g.length > 1 ? l.cpKgEach(_n(b.kg!)) : '${_n(b.kg!)} kg'),
          ]),
          if (g.length > 1) Icon(open ? Icons.expand_less : Icons.expand_more),
        ]),
      ),
      if (open && g.length > 1)
        Padding(
          padding: const EdgeInsets.fromLTRB(56, 0, 12, 8),
          child: Wrap(spacing: 6, runSpacing: 6, children: [
            for (final x in g)
              FilterChip(
                key: ValueKey('carton-${x.box.no}'),
                visualDensity: VisualDensity.compact,
                label: Text('${x.box.no}'),
                selectedColor: t.colorScheme.primary,
                checkmarkColor: t.colorScheme.onPrimary,
                labelStyle: TextStyle(
                    color: widget.picked.contains(x.key) ? t.colorScheme.onPrimary : t.colorScheme.onSurface, fontWeight: FontWeight.w600),
                selected: widget.picked.contains(x.key),
                onSelected: widget.onPick == null ? null : (v) => widget.onPick!([x.key], v),
              ),
          ]),
        ),
    ]);
  }
}
