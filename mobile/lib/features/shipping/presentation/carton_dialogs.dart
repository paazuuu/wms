import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/api/api_result.dart';
import '../../../core/ui/menu_button.dart';
import '../../../l10n/app_localizations.dart';
import '../../procurement/data/procurement_repository.dart';
import '../../procurement/domain/carton.dart';
import '../../procurement/presentation/pc_ui.dart';

/// A product to pack, for the carton dialog: its 品番, name, one piece's
/// weight; [supplier]: whom it was bought from (0319).
typedef PcCartonItem = ({String code, String name, double? weightG, String? maker, int? supplierId, String? supplier});

double? _n(TextEditingController c) => double.tryParse(c.text.trim().replaceAll(',', ''));
String _t(num? v) => v == null ? '' : (v == v.roundToDouble() ? '${v.toInt()}' : '$v');

/// パレット・梱包の設定 (0290): the pallets' sizes, with the usual one marked
/// (0317: 1100×1100 mm at first), the height not to pass, the wrap, the packing put in when a product needs it, the board's weight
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

/// One pallet size as edited: mm on the screen, cm kept.
class _SizeRow {
  _SizeRow([PcPalletSize? s])
      : name = TextEditingController(text: s?.name ?? ''),
        l = TextEditingController(text: s == null ? '' : _t(s.lCm * 10)),
        w = TextEditingController(text: s == null ? '' : _t(s.wCm * 10)),
        kg = TextEditingController(text: _t(s?.kg));

  final TextEditingController name, l, w, kg;

  List<TextEditingController> get all => [name, l, w, kg];
  bool get blank => all.every((c) => c.text.trim().isEmpty);

  PcPalletSize? get size {
    final (a, b) = (_n(l), _n(w));
    if (a == null || b == null || a < 300 || a > 3000 || b < 300 || b > 3000) return null;
    return PcPalletSize(lCm: a / 10, wCm: b / 10, kg: _n(kg), name: name.text.trim().isEmpty ? null : name.text.trim());
  }
}

class _SettingsDialogState extends State<_SettingsDialog> {
  late final _sizes = [for (final s in widget.s.choices) _SizeRow(s)];
  late _SizeRow _usual = _sizes.first;
  final _gone = <_SizeRow>[];
  bool _bad = false;
  late bool _mix = widget.s.mixCodes;
  late final _height = TextEditingController(text: _t(widget.s.maxHeightCm));
  late final _maxKg = TextEditingController(text: _t(widget.s.maxKg));
  late final _wrap = TextEditingController(text: _t(widget.s.wrapKg));
  late final _packing = TextEditingController(text: _t(widget.s.packingKg));
  late final _board = TextEditingController(text: _t(widget.s.boardKgM2));

  @override
  void dispose() {
    for (final c in [_height, _maxKg, _wrap, _packing, _board, for (final r in [..._sizes, ..._gone]) ...r.all]) {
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
    final t = Theme.of(context);
    Widget cell(String key, TextEditingController c, String label, double width, {bool text = false}) => SizedBox(
          width: width,
          child: TextField(
            key: ValueKey(key),
            controller: c,
            keyboardType: text ? null : const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: text ? null : [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
            decoration: InputDecoration(isDense: true, border: const OutlineInputBorder(), labelText: label),
          ),
        );
    return AlertDialog(
      title: Text(l.cbSettingsTitle),
      content: SizedBox(
        width: 580,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(l.pzSizes, style: t.textTheme.titleSmall),
            Text(l.pzSizesHelp, style: t.textTheme.bodySmall),
            const SizedBox(height: 10),
            for (final (i, r) in _sizes.indexed)
              Padding(
                key: ObjectKey(r),
                padding: const EdgeInsets.only(bottom: 10),
                child: Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
                  IconButton(
                    key: ValueKey('cb-size-usual-$i'),
                    tooltip: l.pzDefault,
                    isSelected: r == _usual,
                    icon: Icon(r == _usual ? Icons.radio_button_checked : Icons.radio_button_unchecked),
                    onPressed: () => setState(() => _usual = r),
                  ),
                  cell('cb-size-l-$i', r.l, l.pzLength, 88),
                  const Text('×'),
                  cell('cb-size-w-$i', r.w, l.pzWidth, 88),
                  cell('cb-size-kg-$i', r.kg, l.pzKg, 88),
                  cell('cb-size-name-$i', r.name, l.pzName, 130, text: true),
                  if (r != _usual)
                    IconButton(
                      key: ValueKey('cb-size-remove-$i'),
                      tooltip: l.pzRemove,
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: () => setState(() => _gone.add(_sizes.removeAt(i))),
                    ),
                ]),
              ),
            if (_bad) Text(l.pzBad, style: TextStyle(color: t.colorScheme.error)),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                key: const ValueKey('cb-size-add'),
                onPressed: () => setState(() => _sizes.add(_SizeRow())),
                icon: const Icon(Icons.add),
                label: Text(l.pzAdd),
              ),
            ),
            const Divider(),
            const SizedBox(height: 8),
            Text(l.pzCodes, style: t.textTheme.titleSmall),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: SegmentedButton<bool>(
                key: const ValueKey('cb-mix'),
                segments: [
                  ButtonSegment(value: true, label: Text(l.pzCodesFit)),
                  ButtonSegment(value: false, label: Text(l.pzCodesNever)),
                ],
                selected: {_mix},
                onSelectionChanged: (v) => setState(() => _mix = v.single),
              ),
            ),
            const SizedBox(height: 4),
            Text(_mix ? l.pzCodesFitHelp : l.pzCodesNeverHelp, style: t.textTheme.bodySmall),
            const SizedBox(height: 14),
            field('cb-height', _height, l.cbMaxHeight, 'cm', help: l.cbMaxHeightHelp),
            field('cb-max-kg', _maxKg, l.cbMaxKg, 'kg'),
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
            final rows = [for (final r in _sizes) if (!r.blank || r == _usual) r];
            if (rows.any((r) => r.size == null)) return setState(() => _bad = true);
            final usual = _usual.size!;
            Navigator.of(context).pop(PcPalletSettings(
              maxHeightCm: _n(_height) ?? d.maxHeightCm,
              baseLCm: usual.lCm,
              baseWCm: usual.wCm,
              deckCm: d.deckCm,
              maxKg: _n(_maxKg) ?? d.maxKg,
              palletKg: usual.kg ?? d.palletKg,
              wrapKg: _n(_wrap) ?? d.wrapKg,
              packingKg: _n(_packing) ?? d.packingKg,
              boardKgM2: _n(_board) ?? d.boardKgM2,
              sizes: [for (final r in rows) r.size!],
              mixCodes: _mix,
            ));
          },
          child: Text(l.cbSave),
        ),
      ],
    );
  }
}

/// 段ボールの種類 (0317): the cartons often used — size and empty weight — to
/// choose from in 箱の情報. Not needed: a blank weight is estimated.
Future<bool> pcCartonTypesDialog(BuildContext context, ProcurementRepository repo) async {
  final got = await pcRun(context, repo.cartonTypes());
  if (got == null || !context.mounted) return false;
  final want = await showDialog<List<(PcCartonType, bool)>>(context: context, builder: (_) => _TypesDialog(got));
  if (want == null || want.isEmpty || !context.mounted) return false;
  for (final (x, active) in want) {
    if (await pcRun(context, repo.saveCartonType(x, active: active)) == null || !context.mounted) return false;
  }
  pcToast(context, AppLocalizations.of(context).ctSaved);
  return true;
}

class _TypeRow {
  _TypeRow([this.was])
      : name = TextEditingController(text: was?.name ?? ''),
        l = TextEditingController(text: _t(was?.l)),
        w = TextEditingController(text: _t(was?.w)),
        h = TextEditingController(text: _t(was?.h)),
        kg = TextEditingController(text: _t(was?.tare));

  final PcCartonType? was;
  final TextEditingController name, l, w, h, kg;

  List<TextEditingController> get all => [name, l, w, h, kg];
  bool get blank => all.every((c) => c.text.trim().isEmpty);
  bool get bad => name.text.trim().isEmpty || [l, w, h].any((c) => (_n(c) ?? 0) <= 0);
  bool get changed =>
      was == null ||
      was!.name != name.text.trim() ||
      _t(was!.l) != l.text.trim() ||
      _t(was!.w) != w.text.trim() ||
      _t(was!.h) != h.text.trim() ||
      _t(was!.tare) != kg.text.trim();

  PcCartonType get type => PcCartonType(
      id: was?.id, name: name.text.trim(), l: _n(l), w: _n(w), h: _n(h), tare: _n(kg), packing: was?.packing, raw: was?.raw ?? const {});
}

class _TypesDialog extends StatefulWidget {
  const _TypesDialog(this.types);

  final List<PcCartonType> types;

  @override
  State<_TypesDialog> createState() => _TypesDialogState();
}

class _TypesDialogState extends State<_TypesDialog> {
  late final _rows = [for (final x in widget.types) _TypeRow(x)];
  final _gone = <_TypeRow>[];
  bool _bad = false;

  @override
  void dispose() {
    for (final r in [..._rows, ..._gone]) {
      for (final c in r.all) {
        c.dispose();
      }
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    Widget cell(String key, TextEditingController c, double width, {String? label, String? hint, bool text = false}) => SizedBox(
          width: width,
          child: TextField(
            key: ValueKey(key),
            controller: c,
            onChanged: (_) => setState(() {}),
            keyboardType: text ? null : const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: text ? null : [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
            decoration: InputDecoration(isDense: true, border: const OutlineInputBorder(), labelText: label, hintText: hint,
                floatingLabelBehavior: FloatingLabelBehavior.always),
          ),
        );
    String? estimate(_TypeRow r) {
      final (a, b, c) = (_n(r.l), _n(r.w), _n(r.h));
      return a == null || b == null || c == null ? null : l.cbEstimate(_t(pcTareEstimate(a, b, c, const PcPalletSettings().boardKgM2)));
    }

    return AlertDialog(
      title: Text(l.ctTitle),
      content: SizedBox(
        width: 600,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(l.ctHelp, style: t.textTheme.bodySmall),
            const SizedBox(height: 4),
            Text(l.ctSize, style: t.textTheme.bodySmall),
            const SizedBox(height: 12),
            for (final (i, r) in _rows.indexed)
              Padding(
                key: ObjectKey(r),
                padding: const EdgeInsets.only(bottom: 12),
                child: Wrap(spacing: 6, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
                  cell('ct-name-$i', r.name, 150, label: l.ctName, text: true),
                  cell('ct-l-$i', r.l, 72, label: 'L'),
                  const Text('×'),
                  cell('ct-w-$i', r.w, 72, label: 'W'),
                  const Text('×'),
                  cell('ct-h-$i', r.h, 72, label: 'H'),
                  cell('ct-kg-$i', r.kg, 96, label: l.ctTare, hint: estimate(r)),
                  IconButton(
                    key: ValueKey('ct-remove-$i'),
                    tooltip: l.pzRemove,
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: () => setState(() => _gone.add(_rows.removeAt(i))),
                  ),
                ]),
              ),
            if (_bad) Text(l.ctNeedName, style: TextStyle(color: t.colorScheme.error)),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                key: const ValueKey('ct-add'),
                onPressed: () => setState(() => _rows.add(_TypeRow())),
                icon: const Icon(Icons.add),
                label: Text(l.ctAdd),
              ),
            ),
          ]),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(MaterialLocalizations.of(context).cancelButtonLabel)),
        FilledButton(
          key: const ValueKey('ct-save'),
          onPressed: () {
            final kept = [for (final r in _rows) if (r.was != null || !r.blank) r];
            if (kept.any((r) => r.changed && r.bad)) return setState(() => _bad = true);
            Navigator.of(context).pop([
              for (final r in kept) if (r.changed) (r.type, true),
              for (final r in _gone) if (r.was != null) (r.was!, false),
            ]);
          },
          child: Text(l.cbSave),
        ),
      ],
    );
  }
}

String pcCartonByLine(AppLocalizations l, PcSupplierCarton x) => [
      x.supplier ?? l.cbyNoSupplier,
      [if (x.pcs != null) l.cbyPcs('${x.pcs}'), if (x.size != null) x.size!].join('・'),
    ].join(' ');

/// By supplier, in short (0319): whose goods these are; where another
/// supplier sends the same 品番 in another carton, that one in amber. All of
/// them, with the cartons seen, on hover.
class PcCartonByText extends StatelessWidget {
  const PcCartonByText({required this.by, this.supplierId, this.supplier, super.key});

  final List<PcSupplierCarton> by;
  final int? supplierId;
  final String? supplier;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final small = Theme.of(context).textTheme.bodySmall;
    bool own(PcSupplierCarton x) => x.supplierId != null ? x.supplierId == supplierId : x.supplier != null && x.supplier == supplier;
    final mine = by.where(own).firstOrNull;
    final ref = mine ?? by.firstOrNull;
    final off = [
      for (final x in by)
        if (!own(x) && ref != null && !identical(x, ref) && !x.alike(ref)) x
    ];
    if (supplier == null && off.isEmpty) return const SizedBox.shrink();
    return Tooltip(
      message: [
        for (final x in by) ...[
          '${pcCartonByLine(l, x)}（${l.cbyCartons('${x.cartons}')}）',
          for (final o in x.others) '　${[if (o.pcs != null) l.cbyPcs('${o.pcs}'), if (o.size != null) o.size!].join('・')}（${l.cbyCartons('${o.cartons}')}）',
        ],
      ].join('\n'),
      child: Text.rich(
        TextSpan(children: [
          if (supplier != null) TextSpan(text: supplier),
          if (off.isNotEmpty)
            TextSpan(
              text: '${supplier == null ? '' : '　'}${l.cbyDiffer(off.map((x) => pcCartonByLine(l, x)).join(' / '))}',
              style: TextStyle(color: Colors.amber.shade800, fontWeight: FontWeight.w600),
            ),
        ]),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: small,
      ),
    );
  }
}

/// 箱の情報 (0290): for each product to pack, its 入数, the carton's size,
/// the empty carton's weight (ダンボールだけ; blank: estimated from the size)
/// and its packing (梱包材; blank: none) — where each came from, and what one
/// carton then weighs. What is changed is kept as put in by hand. The number
/// kept.
Future<int?> pcCartonDialog(BuildContext context, ProcurementRepository repo, List<PcCartonItem> items) async {
  final codes = {for (final i in items) i.code}.toList();
  final settings = await repo.palletSettings();
  final s = settings is ApiSuccess<PcPalletSettings> ? settings.data : const PcPalletSettings();
  final types = await repo.cartonTypes();
  List<Map<String, dynamic>>? changed;
  // Asked to look on the web: looked for, then the list again.
  while (true) {
    final facts = await repo.cartonFacts(codes);
    if (!context.mounted) return null;
    final known = facts is ApiSuccess<Map<String, PcCarton>> ? facts.data : const <String, PcCarton>{};
    final got = await showDialog<Object>(
      context: context,
      builder: (_) => _CartonDialog(items: items, known: known, settings: s, types: types is ApiSuccess<List<PcCartonType>> ? types.data : const []),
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
        // Kept as this supplier's (0319).
        if (item.supplierId != null) 'supplier_id': item.supplierId,
        if (item.supplier != null) 'supplier': item.supplier,
      };
}

class _CartonDialog extends StatefulWidget {
  const _CartonDialog({required this.items, required this.known, required this.settings, this.types = const []});

  final List<PcCartonItem> items;
  final Map<String, PcCarton> known;
  final PcPalletSettings settings;

  /// The kinds of carton registered (0317), to fill a size in from.
  final List<PcCartonType> types;

  @override
  State<_CartonDialog> createState() => _CartonDialogState();
}

class _CartonDialogState extends State<_CartonDialog> {
  late final _rows = [for (final i in widget.items) _Row(i, pcCartonOf(widget.known, i.code, supplierId: i.supplierId, supplier: i.supplier))];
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

  void _fill(_Row r, PcCartonType x) => setState(() {
        r.l.text = _t(x.l);
        r.w.text = _t(x.w);
        r.h.text = _t(x.h);
        if (x.tare != null) r.tare.text = _t(x.tare);
      });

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
    if (f.of case final x? when !x.typed) return l.cbyFrom(x.supplier ?? '', '${x.cartons}');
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
        width: 1160,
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
                width: 1160,
                child: Column(children: [
                  Row(children: [
                    head(l.cbProduct, 300),
                    head(l.cbPcs, 100),
                    head(l.cbSize, 256),
                    head(l.cbTare, 128),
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
                          key: ValueKey(_rows.indexWhere((e) => e.item.code == r.item.code) == i
                              ? 'cb-row-${r.item.code}'
                              : 'cb-row-${r.item.code}-${r.item.supplierId}'),
                          padding: const EdgeInsets.symmetric(vertical: 3),
                          child: Row(children: [
                            SizedBox(
                              width: 300,
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text('${r.item.code}  ${r.item.name}', maxLines: 2, overflow: TextOverflow.ellipsis,
                                    style: TextStyle(color: r.missing ? Colors.amber.shade800 : null)),
                                PcCartonByText(by: r.fact?.by ?? const [], supplierId: r.item.supplierId, supplier: r.item.supplier,
                                    key: ValueKey('cb-by-$i')),
                              ]),
                            ),
                            SizedBox(width: 100, child: Padding(padding: const EdgeInsets.only(right: 8), child: box(r.pcs, 'cb-pcs-$i', width: 92))),
                            SizedBox(
                              width: 256,
                              child: Row(children: [
                                box(r.l, 'cb-l-$i', width: 60, hint: 'L'),
                                const Text('×'),
                                box(r.w, 'cb-w-$i', width: 60, hint: 'W'),
                                const Text('×'),
                                box(r.h, 'cb-h-$i', width: 60, hint: 'H'),
                                if (widget.types.isNotEmpty)
                                  MenuButton(
                                    key: ValueKey('cb-type-$i'),
                                    icon: Icons.arrow_drop_down,
                                    tooltip: l.ctPick,
                                    actions: [
                                      for (final x in widget.types)
                                        MenuAction('${x.name}  ${_t(x.l)}×${_t(x.w)}×${_t(x.h)}', () => _fill(r, x),
                                            key: ValueKey('cb-type-$i-${x.id}')),
                                    ],
                                  ),
                              ]),
                            ),
                            SizedBox(
                              width: 128,
                              child: Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: box(r.tare, 'cb-tare-$i', width: 120, hint: est == null ? null : l.cbEstimate(_t(est))),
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
