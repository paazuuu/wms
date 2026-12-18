import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/api/api_result.dart';
import '../../../l10n/app_localizations.dart';
import '../../procurement/data/procurement_repository.dart';
import '../../procurement/domain/carton.dart';
import '../../procurement/presentation/pc_ui.dart';

/// A product to pack, for the carton dialog: its 品番, name and one piece's
/// weight (the knowledge's, grams).
typedef PcCartonItem = ({String code, String name, double? weightG, String? maker});

double? _n(TextEditingController c) => double.tryParse(c.text.trim().replaceAll(',', ''));
String _t(num? v) => v == null ? '' : (v == v.roundToDouble() ? '${v.toInt()}' : '$v');

/// パレット・梱包の設定 (0290): the height not to pass, the pallet and its
/// wrap, the packing put in when a product needs it, the board's weight
/// (for an empty carton's estimate). Saved for everyone who packs.
Future<PcPalletSettings?> pcPalletSettingsDialog(BuildContext context, ProcurementRepository repo) async {
  final got = await repo.palletSettings();
  if (!context.mounted) return null;
  final now = got is ApiSuccess<PcPalletSettings> ? got.data : const PcPalletSettings();
  final s = await showDialog<PcPalletSettings>(context: context, builder: (_) => _SettingsDialog(now));
  if (s == null || !context.mounted) return null;
  final saved = await pcRun(context, repo.savePalletSettings(s));
  if (saved != null && context.mounted) pcToast(context, AppLocalizations.of(context).cbSettingsSaved);
  return saved;
}

class _SettingsDialog extends StatefulWidget {
  const _SettingsDialog(this.s);

  final PcPalletSettings s;

  @override
  State<_SettingsDialog> createState() => _SettingsDialogState();
}

class _SettingsDialogState extends State<_SettingsDialog> {
  late final _height = TextEditingController(text: _t(widget.s.maxHeightCm));
  late final _maxKg = TextEditingController(text: _t(widget.s.maxKg));
  late final _pallet = TextEditingController(text: _t(widget.s.palletKg));
  late final _wrap = TextEditingController(text: _t(widget.s.wrapKg));
  late final _packing = TextEditingController(text: _t(widget.s.packingKg));
  late final _board = TextEditingController(text: _t(widget.s.boardKgM2));

  @override
  void dispose() {
    for (final c in [_height, _maxKg, _pallet, _wrap, _packing, _board]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    Widget field(String key, TextEditingController c, String label, String unit, {String? help}) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: TextField(
            key: ValueKey(key),
            controller: c,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
            decoration: InputDecoration(
                isDense: true, border: const OutlineInputBorder(), labelText: label, suffixText: unit, helperText: help, helperMaxLines: 2),
          ),
        );
    return AlertDialog(
      title: Text(l.cbSettingsTitle),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            field('cb-height', _height, l.cbMaxHeight, 'cm', help: l.cbMaxHeightHelp),
            field('cb-max-kg', _maxKg, l.cbMaxKg, 'kg'),
            field('cb-pallet-kg', _pallet, l.cbPalletKg, 'kg'),
            field('cb-wrap-kg', _wrap, l.cbWrapKg, 'kg'),
            field('cb-packing-kg', _packing, l.cbPackingKg, 'kg', help: l.cbPackingKgHelp),
            field('cb-board', _board, l.cbBoard, 'kg/m²', help: l.cbBoardHelp),
          ]),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(MaterialLocalizations.of(context).cancelButtonLabel)),
        FilledButton(
          key: const ValueKey('cb-settings-save'),
          onPressed: () {
            final d = widget.s;
            Navigator.of(context).pop(PcPalletSettings(
              maxHeightCm: _n(_height) ?? d.maxHeightCm,
              baseLCm: d.baseLCm,
              baseWCm: d.baseWCm,
              deckCm: d.deckCm,
              maxKg: _n(_maxKg) ?? d.maxKg,
              palletKg: _n(_pallet) ?? d.palletKg,
              wrapKg: _n(_wrap) ?? d.wrapKg,
              packingKg: _n(_packing) ?? d.packingKg,
              boardKgM2: _n(_board) ?? d.boardKgM2,
            ));
          },
          child: Text(l.cbSave),
        ),
      ],
    );
  }
}

/// 箱の情報 (0290): for each product to pack, its 入数, the carton's size,
/// the empty carton's weight (ダンボールだけ; blank: estimated from the size)
/// and its packing (梱包材; blank: none) — where each came from, and what one
/// carton then weighs. What is changed is kept as put in by hand. The number
/// kept.
Future<int?> pcCartonDialog(BuildContext context, ProcurementRepository repo, List<PcCartonItem> items) async {
  final codes = [for (final i in items) i.code];
  final settings = await repo.palletSettings();
  final s = settings is ApiSuccess<PcPalletSettings> ? settings.data : const PcPalletSettings();
  List<Map<String, dynamic>>? changed;
  // Asked to look on the web: looked for, then the list again.
  while (true) {
    final facts = await repo.cartonFacts(codes);
    if (!context.mounted) return null;
    final known = facts is ApiSuccess<Map<String, PcCarton>> ? facts.data : const <String, PcCarton>{};
    final got = await showDialog<Object>(
      context: context,
      builder: (_) => _CartonDialog(items: items, known: known, settings: s),
    );
    if (got is List<PcCartonItem>) {
      if (!context.mounted) return null;
      final n = await pcRun(context, repo.cartonLookup([for (final i in got.take(30)) (code: i.code, maker: i.maker, name: i.name)]));
      if (n != null && context.mounted) {
        pcToast(context, AppLocalizations.of(context).cbAiResult(n.found, n.estimated, got.length.clamp(0, 30)));
      }
      continue;
    }
    changed = got is List<Map<String, dynamic>> ? got : null;
    break;
  }
  if (changed == null || changed.isEmpty || !context.mounted) return null;
  final n = await pcRun(context, repo.cartonLearn(changed));
  if (n != null && context.mounted) pcToast(context, AppLocalizations.of(context).cbSaved(n));
  return n;
}

class _Row {
  _Row(this.item, this.fact)
      : pcs = TextEditingController(text: _t(fact?.pcs)),
        l = TextEditingController(text: _t(fact?.l)),
        w = TextEditingController(text: _t(fact?.w)),
        h = TextEditingController(text: _t(fact?.h)),
        tare = TextEditingController(text: _t(fact?.tare)),
        packing = TextEditingController(text: _t(fact?.packing));

  final PcCartonItem item;
  final PcCarton? fact;
  final TextEditingController pcs, l, w, h, tare, packing;

  List<TextEditingController> get all => [pcs, l, w, h, tare, packing];

  bool get missing => _n(pcs) == null || _n(l) == null || _n(w) == null || _n(h) == null;

  bool get changed =>
      _t(fact?.pcs) != pcs.text.trim() ||
      _t(fact?.l) != l.text.trim() ||
      _t(fact?.w) != w.text.trim() ||
      _t(fact?.h) != h.text.trim() ||
      _t(fact?.tare) != tare.text.trim() ||
      _t(fact?.packing) != packing.text.trim();

  /// The empty carton: as put in, else estimated from the size.
  double? tareOr(PcPalletSettings s) {
    final t = _n(tare);
    if (t != null) return t;
    final (a, b, c) = (_n(l), _n(w), _n(h));
    return a == null || b == null || c == null ? null : pcTareEstimate(a, b, c, s.boardKgM2);
  }

  /// One carton: the pieces (the knowledge's weight) + the empty carton +
  /// its packing.
  double? cartonKg(PcPalletSettings s) {
    final n = _n(pcs), t = tareOr(s), g = item.weightG;
    if (n == null || t == null || g == null) return null;
    return ((n * g / 1000 + t + (_n(packing) ?? 0)) * 100).roundToDouble() / 100;
  }

  Map<String, dynamic> toJson() => {
        'code': item.code,
        if (_n(pcs) != null) 'pcs': _n(pcs)!.round(),
        if (_n(l) != null && _n(w) != null && _n(h) != null) ...{'l': _n(l), 'w': _n(w), 'h': _n(h)},
        if (_n(tare) != null) 'tare': _n(tare),
        // Cleared: no packing.
        'packing': _n(packing) ?? 0,
      };
}

class _CartonDialog extends StatefulWidget {
  const _CartonDialog({required this.items, required this.known, required this.settings});

  final List<PcCartonItem> items;
  final Map<String, PcCarton> known;
  final PcPalletSettings settings;

  @override
  State<_CartonDialog> createState() => _CartonDialogState();
}

class _CartonDialogState extends State<_CartonDialog> {
  late final _rows = [for (final i in widget.items) _Row(i, widget.known[i.code])];
  late bool _onlyMissing = _rows.any((r) => r.missing);

  @override
  void dispose() {
    for (final r in _rows) {
      for (final c in r.all) {
        c.dispose();
      }
    }
    super.dispose();
  }

  String _from(AppLocalizations l, _Row r) {
    final f = r.fact;
    if (f == null) return l.cbFromNone;
    final dims = switch (f.dimsFrom) {
      PcCartonFrom.measured => l.cbFromMeasured,
      PcCartonFrom.web => l.cbFromWeb,
      PcCartonFrom.pl => l.cbFromPl,
      PcCartonFrom.estimate => l.cbFromEstimate,
      _ => l.cbFromNone,
    };
    return f.family ? '$dims（${l.cbFromFamily}）' : dims;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final small = t.textTheme.bodySmall;
    final shown = [for (final r in _rows) if (!_onlyMissing || r.missing) r];
    final missing = _rows.where((r) => r.missing).length;
    Widget box(TextEditingController c, String key, {double width = 64, String? hint}) => SizedBox(
          width: width,
          child: TextField(
            key: ValueKey(key),
            controller: c,
            textAlign: TextAlign.end,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(isDense: true, hintText: hint, border: const OutlineInputBorder()),
          ),
        );
    Widget head(String s, double w) => SizedBox(width: w, child: Text(s, style: small?.copyWith(fontWeight: FontWeight.w700)));
    return AlertDialog(
      title: Text(l.cbTitle),
      content: SizedBox(
        width: 1100,
        height: 560,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(l.cbHelp, style: small),
          const SizedBox(height: 6),
          Row(children: [
            Text(l.cbCount(_rows.length - missing, _rows.length), key: const ValueKey('cb-count')),
            const Spacer(),
            FilterChip(
              key: const ValueKey('cb-only-missing'),
              label: Text(l.cbOnlyMissing(missing)),
              selected: _onlyMissing,
              onSelected: (v) => setState(() => _onlyMissing = v),
            ),
          ]),
          const Divider(),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: 1080,
                child: Column(children: [
                  Row(children: [
                    head(l.cbProduct, 300),
                    head(l.cbPcs, 72),
                    head(l.cbSize, 216),
                    head(l.cbTare, 96),
                    head(l.cbPacking, 96),
                    head(l.cbCartonKg, 100),
                    head(l.cbFrom, 160),
                  ]),
                  const SizedBox(height: 4),
                  Expanded(
                    child: ListView.builder(
                      itemCount: shown.length,
                      itemBuilder: (_, k) {
                        final r = shown[k];
                        final i = _rows.indexOf(r);
                        final est = _n(r.tare) == null ? r.tareOr(widget.settings) : null;
                        final kg = r.cartonKg(widget.settings);
                        return Padding(
                          key: ValueKey('cb-row-${r.item.code}'),
                          padding: const EdgeInsets.symmetric(vertical: 3),
                          child: Row(children: [
                            SizedBox(
                              width: 300,
                              child: Text('${r.item.code}  ${r.item.name}', maxLines: 2, overflow: TextOverflow.ellipsis,
                                  style: TextStyle(color: r.missing ? Colors.amber.shade800 : null)),
                            ),
                            SizedBox(width: 72, child: Padding(padding: const EdgeInsets.only(right: 8), child: box(r.pcs, 'cb-pcs-$i'))),
                            SizedBox(
                              width: 216,
                              child: Row(children: [
                                box(r.l, 'cb-l-$i', width: 60, hint: 'L'),
                                const Text('×'),
                                box(r.w, 'cb-w-$i', width: 60, hint: 'W'),
                                const Text('×'),
                                box(r.h, 'cb-h-$i', width: 60, hint: 'H'),
                              ]),
                            ),
                            SizedBox(
                              width: 96,
                              child: Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: box(r.tare, 'cb-tare-$i', width: 80, hint: est == null ? null : l.cbEstimate(_t(est))),
                              ),
                            ),
                            SizedBox(
                              width: 96,
                              child: Row(children: [
                                box(r.packing, 'cb-packing-$i', width: 56),
                                IconButton(
                                  key: ValueKey('cb-packing-std-$i'),
                                  tooltip: l.cbPackingStd(_t(widget.settings.packingKg)),
                                  visualDensity: VisualDensity.compact,
                                  iconSize: 18,
                                  icon: const Icon(Icons.add_circle_outline),
                                  onPressed: () => setState(() => r.packing.text = _t(widget.settings.packingKg)),
                                ),
                              ]),
                            ),
                            SizedBox(
                              width: 100,
                              child: Text(kg == null ? '—' : '$kg kg',
                                  key: ValueKey('cb-kg-$i'), textAlign: TextAlign.end, style: const TextStyle(fontWeight: FontWeight.w600)),
                            ),
                            const SizedBox(width: 12),
                            SizedBox(
                              width: 148,
                              // The AI's estimate (0292): amber, its reason on hover.
                              child: Tooltip(
                                message: r.fact?.note ?? '',
                                child: Text(_from(l, r),
                                    key: ValueKey('cb-from-$i'),
                                    style: r.fact?.dimsFrom == PcCartonFrom.estimate
                                        ? small?.copyWith(color: Colors.amber.shade800, fontWeight: FontWeight.w600)
                                        : small,
                                    maxLines: 2),
                              ),
                            ),
                          ]),
                        );
                      },
                    ),
                  ),
                ]),
              ),
            ),
          ),
        ]),
      ),
      actions: [
        if (missing > 0)
          OutlinedButton.icon(
            key: const ValueKey('cb-ai'),
            onPressed: () => Navigator.of(context).pop(<PcCartonItem>[for (final r in _rows) if (r.missing) r.item]),
            icon: const Icon(Icons.travel_explore, size: 18),
            label: Text(l.cbAiLookup(missing.clamp(0, 30))),
          ),
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(MaterialLocalizations.of(context).cancelButtonLabel)),
        FilledButton(
          key: const ValueKey('cb-save'),
          onPressed: () => Navigator.of(context).pop([for (final r in _rows) if (r.changed) r.toJson()]),
          child: Text(l.cbSave),
        ),
      ],
    );
  }
}
