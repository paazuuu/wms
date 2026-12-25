import 'package:flutter/material.dart';

import '../../../core/ui/local_prefs.dart';
import '../../../core/ui/menu_button.dart';
import '../../../l10n/app_localizations.dart';
import '../../procurement/domain/procurement.dart';
import '../../procurement/domain/units.dart';
import '../../procurement/presentation/pc_ui.dart';
import '../domain/invoice_prices.dart';

/// インボイス単価 (0313): each product's price on the INV — empty, what it
/// was bought at — typed one by one, or in bulk over the products shown or
/// picked: one price, a % of the 定価 or the purchase price by a rate (0328),
/// back to the purchase price, or pasted from Excel. Gives what changed (line id → price, null
/// for the purchase price); null when cancelled.
class InvoicePricesDialog extends StatefulWidget {
  const InvoicePricesDialog({super.key, required this.shipment, this.lists = const {}});

  final PcShipment shipment;

  /// The 定価 found for the lines whose own paper has none.
  final Map<int, ListPrice> lists;

  @override
  State<InvoicePricesDialog> createState() => _InvoicePricesDialogState();
}

class _InvoicePricesDialogState extends State<InvoicePricesDialog> {
  late final _rows = invoicePriceRows(widget.shipment, lists: widget.lists);
  late final _fields = {
    for (final r in _rows)
      r.id: TextEditingController(
          text: widget.shipment.invoicePrices[r.id] == null ? '' : priceText(widget.shipment.invoicePrices[r.id]!)),
  };
  final _search = TextEditingController();
  final _bulkPrice = TextEditingController();
  final _bulkRate = TextEditingController();
  final _picked = <int>{};

  /// What the bulk rate is of: a % of the 定価, else the purchase price ×.
  /// As chosen last; at first the 定価 where any is known.
  static const _basisPref = 'inp.basis';
  /// The 定価 of a dozen or a box is made the price of one piece: only as
  /// chosen here, for where the quantity counts pieces.
  bool _perPiece = false;
  late bool _ofList = switch (readLocalPref(_basisPref)) { 'list' => true, 'cost' => false, _ => _rows.any((r) => r.list != null) };

  /// The fields before each bulk change, to go back to.
  final _before = <Map<int, String>>[];
  String? _description;
  String? _said;

  @override
  void dispose() {
    for (final c in [..._fields.values, _search, _bulkPrice, _bulkRate]) {
      c.dispose();
    }
    super.dispose();
  }

  String _text(InvoicePriceRow r) => _fields[r.id]!.text.trim();
  bool _wrong(InvoicePriceRow r) => _text(r).isNotEmpty && parsePrice(_text(r)) == null;

  /// The row's price as it stands: typed, else what it was bought at.
  double? _price(InvoicePriceRow r) => _text(r).isEmpty ? r.cost : parsePrice(_text(r));

  List<InvoicePriceRow> get _shown {
    final q = _search.text.trim().toLowerCase();
    return [
      for (final r in _rows)
        if ((_description == null || r.description.toLowerCase() == _description) &&
            (q.isEmpty ||
                [r.description, r.line.label, r.line.productCode, r.line.janCode, r.line.caseNo, r.line.orderNo]
                    .any((t) => (t ?? '').toLowerCase().contains(q))))
          r,
    ];
  }

  /// What a bulk change is for: the picked of those shown, else all shown.
  List<InvoicePriceRow> _targets(List<InvoicePriceRow> shown) {
    final picked = [for (final r in shown) if (_picked.contains(r.id)) r];
    return picked.isEmpty ? shown : picked;
  }

  void _bulk(Map<int, String> texts, {String? said}) {
    setState(() {
      _before.add({for (final e in _fields.entries) e.key: e.value.text});
      for (final e in texts.entries) {
        _fields[e.key]!.text = e.value;
      }
      _said = said;
    });
  }

  void _rate(List<InvoicePriceRow> targets, double rate) {
    final l = AppLocalizations.of(context);
    final none = targets.where((r) => r.cost == null).length;
    _bulk({for (final r in targets) if (r.cost != null) r.id: priceText(exactTimes(r.cost!, rate))},
        said: none == 0 ? null : l.inpNoCost('$none'));
  }

  void _percent(List<InvoicePriceRow> targets, double percent) {
    final l = AppLocalizations.of(context);
    final known = [for (final r in targets) if (r.list != null) r];
    final none = targets.length - known.length;
    final texts = <int, String>{};
    final packs = <String>[], pieces = <String>[], left = <String>[];
    for (final r in known) {
      final v = percentOf(r.list!, percent), n = r.pieces;
      final name = '${r.line.productCode ?? r.line.label}（${unitWord(r.listOf!.unit ?? '')}${n == null ? '' : '=$n'}）';
      if (!r.listByPack || !_perPiece) {
        texts[r.id] = priceText(v);
        if (r.listByPack) packs.add(name);
        continue;
      }
      final one = n == null ? null : pieceOf(v, n);
      if (one != null) texts[r.id] = priceText(one);
      (one == null ? left : pieces).add(name);
    }
    String names(List<String> x) => '${x.take(8).join('、')}${x.length > 8 ? ' …' : ''}';
    _bulk(texts,
        said: [
          if (none > 0) l.inpNoList('$none'),
          if (packs.isNotEmpty) l.inpListPacks('${packs.length}', names(packs)),
          if (pieces.isNotEmpty) l.inpPiecesDone('${pieces.length}', names(pieces)),
          if (left.isNotEmpty) l.inpPiecesLeft('${left.length}', names(left)),
        ].join('\n'));
  }

  Future<void> _paste() async {
    final l = AppLocalizations.of(context);
    final text = await showDialog<String>(context: context, builder: (_) => const _PasteDialog());
    if (text == null || !mounted) return;
    final (:prices, :unread) = readPastedPrices(text, _rows);
    _bulk({for (final e in prices.entries) e.key: priceText(e.value)},
        said: [
          l.inpPasted('${prices.length}'),
          if (unread.isNotEmpty) l.inpNotFound('${unread.take(8).join('、')}${unread.length > 8 ? ' …（${unread.length}）' : ''}'),
        ].join('\n'));
  }

  Map<int, double?> _changed() {
    final out = <int, double?>{};
    for (final r in _rows) {
      final now = _text(r).isEmpty ? null : parsePrice(_text(r));
      if (now != widget.shipment.invoicePrices[r.id]) out[r.id] = now;
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final amber = Colors.amber.shade800;
    final shown = _shown, targets = _targets(shown);
    final anyPicked = shown.any((r) => _picked.contains(r.id));
    final wrong = _rows.any(_wrong);
    double total(double? Function(InvoicePriceRow) of) => _rows.fold(0.0, (a, r) => a + (of(r) ?? 0) * r.qty);
    bool below(InvoicePriceRow r) => r.cost != null && (_price(r) ?? r.cost!) < r.cost!;
    final cheap = _rows.where(below).length;
    final names = <String, (String, int)>{};
    for (final r in _rows) {
      final k = r.description.toLowerCase();
      names[k] = (names[k]?.$1 ?? r.description, (names[k]?.$2 ?? 0) + 1);
    }
    final price = parsePrice(_bulkPrice.text), rate = _ofList ? parsePercent(_bulkRate.text) : parsePrice(_bulkRate.text);

    Widget box(TextEditingController c, String label, Key key, {VoidCallback? onEnter}) => SizedBox(
          width: 110,
          child: TextField(
            key: key,
            controller: c,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
            onSubmitted: onEnter == null ? null : (_) => onEnter(),
            decoration: InputDecoration(labelText: label, isDense: true, border: const OutlineInputBorder()),
          ),
        );
    final setPrice = price == null || targets.isEmpty ? null : () => _bulk({for (final r in targets) r.id: priceText(price)});
    final setRate = rate == null || targets.isEmpty ? null : () => _ofList ? _percent(targets, rate) : _rate(targets, rate);

    return Dialog(
      insetPadding: const EdgeInsets.all(12),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 980),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            // The controls scroll with the list, so that a phone still has
            // room for the products.
            Expanded(
              child: CustomScrollView(slivers: [
                SliverToBoxAdapter(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(l.inpTitle, style: t.textTheme.titleLarge),
                    const SizedBox(height: 4),
                    Text(l.inpAbout, style: t.textTheme.bodySmall),
                    const SizedBox(height: 12),
                    TextField(
                      key: const ValueKey('inp-search'),
                      controller: _search,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.search), labelText: l.inpSearch, isDense: true, border: const OutlineInputBorder()),
                    ),
                    if (names.length > 1) ...[
                      const SizedBox(height: 8),
                      Wrap(spacing: 6, runSpacing: 6, children: [
                        ChoiceChip(
                          label: Text('${l.inpAll} ${_rows.length}'),
                          selected: _description == null,
                          onSelected: (_) => setState(() => _description = null),
                        ),
                        for (final e in names.entries)
                          ChoiceChip(
                            key: ValueKey('inp-name-${e.key}'),
                            label: Text('${e.value.$1.isEmpty ? l.inpNoName : e.value.$1} ${e.value.$2}'),
                            selected: _description == e.key,
                            onSelected: (v) => setState(() => _description = v ? e.key : null),
                          ),
                      ]),
                    ],
                    const SizedBox(height: 12),
                    Text(anyPicked ? l.inpTargetPicked('${targets.length}') : l.inpTargetShown('${targets.length}'),
                        key: const ValueKey('inp-target'), style: t.textTheme.labelLarge?.copyWith(color: t.colorScheme.primary)),
                    const SizedBox(height: 8),
                    Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
                      box(_bulkPrice, l.inpPrice, const ValueKey('inp-bulk-price'), onEnter: setPrice),
                      FilledButton.tonal(key: const ValueKey('inp-set-price'), onPressed: setPrice, child: Text(l.inpSetPrice)),
                      const SizedBox(width: 8),
                      MenuButton(key: const ValueKey('inp-basis'), label: _ofList ? l.inpOfList : l.inpSetRate, actions: [
                        for (final list in const [true, false])
                          MenuAction(list ? l.inpOfList : l.inpSetRate, () {
                            writeLocalPref(_basisPref, list ? 'list' : 'cost');
                            // 50 % is no 50 times: what was typed goes.
                            if (list != _ofList) _bulkRate.clear();
                            setState(() => _ofList = list);
                          }, icon: list == _ofList ? Icons.check : null, key: ValueKey(list ? 'inp-of-list' : 'inp-of-cost')),
                      ]),
                      box(_bulkRate, _ofList ? '％' : l.inpRate, const ValueKey('inp-bulk-rate'), onEnter: setRate),
                      if (_ofList && _rows.any((r) => r.listByPack))
                        MenuButton(key: const ValueKey('inp-packs'), label: _perPiece ? l.inpPiece : l.inpPack, actions: [
                          for (final one in const [false, true])
                            MenuAction(one ? l.inpPieceWhen : l.inpPackWhen, () => setState(() => _perPiece = one),
                                icon: one == _perPiece ? Icons.check : null, key: ValueKey(one ? 'inp-per-piece' : 'inp-per-pack')),
                        ]),
                      FilledButton.tonal(key: const ValueKey('inp-set-rate'), onPressed: setRate, child: Text(l.inpPasteOk)),
                      const SizedBox(width: 8),
                      TextButton.icon(
                          key: const ValueKey('inp-undo'),
                          onPressed: _before.isEmpty
                              ? null
                              : () => setState(() {
                                    for (final e in _before.removeLast().entries) {
                                      _fields[e.key]!.text = e.value;
                                    }
                                    _said = null;
                                  }),
                          icon: const Icon(Icons.undo, size: 18),
                          label: Text(l.inpUndo)),
                      MenuButton(key: const ValueKey('inp-more'), tooltip: l.mnMore, actions: [
                        MenuAction(l.inpPaste, _paste, icon: Icons.content_paste, key: const ValueKey('inp-paste')),
                        MenuAction(l.inpReset, targets.isEmpty ? null : () => _bulk({for (final r in targets) r.id: ''}),
                            icon: Icons.restart_alt, key: const ValueKey('inp-reset')),
                      ]),
                    ]),
                    if ((_said ?? '').isNotEmpty)
                      Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(_said!, key: const ValueKey('inp-said'), style: t.textTheme.bodySmall?.copyWith(color: amber))),
                    const Divider(height: 20),
                    CheckboxListTile(
                      key: const ValueKey('inp-pick-all'),
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      tristate: true,
                      value: !anyPicked ? false : (shown.every((r) => _picked.contains(r.id)) ? true : null),
                      onChanged: (_) => setState(() {
                        final all = shown.every((r) => _picked.contains(r.id));
                        for (final r in shown) {
                          all ? _picked.remove(r.id) : _picked.add(r.id);
                        }
                      }),
                      title: Text('${l.inpAll} ${shown.length}'),
                    ),
                  ]),
                ),
                SliverList.builder(
                  itemCount: shown.length,
                  itemBuilder: (_, i) {
                    final r = shown[i], p = _price(r);
                    return Padding(
                      key: ValueKey('inp-row-${r.id}'),
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(children: [
                        Checkbox(
                          key: ValueKey('inp-pick-${r.id}'),
                          value: _picked.contains(r.id),
                          onChanged: (v) => setState(() => v == true ? _picked.add(r.id) : _picked.remove(r.id)),
                        ),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text([if (r.description.isNotEmpty) r.description, r.line.productCode ?? r.line.label].join(' · '),
                                style: const TextStyle(fontWeight: FontWeight.w600)),
                            if (r.line.productCode != null) Text(r.line.label, maxLines: 1, overflow: TextOverflow.ellipsis),
                            Text(
                              [
                                '${l.pcColQty} ${fmtQty(r.qty)}',
                                l.inpCost(r.cost == null ? '—' : priceText(r.cost!)),
                                if (r.list != null) l.inpList([priceText(r.list!), if (r.listByPack) '${unitWord(r.listOf!.unit!)}${r.pieces == null ? '' : '（${r.pieces}）'}'].join(' / ')),
                                l.inpAmount(p == null ? '—' : fmtMoney(p * r.qty)),
                              ].join(' ・ '),
                              style: t.textTheme.bodySmall?.copyWith(color: below(r) ? amber : null),
                            ),
                          ]),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          width: 120,
                          child: TextField(
                            key: ValueKey('inp-price-${r.id}'),
                            controller: _fields[r.id],
                            textAlign: TextAlign.right,
                            textInputAction: TextInputAction.next,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            onChanged: (_) => setState(() {}),
                            decoration: InputDecoration(
                              isDense: true,
                              border: const OutlineInputBorder(),
                              hintText: r.cost == null ? null : priceText(r.cost!),
                              errorText: _wrong(r) || p == null ? l.inpWrong : null,
                            ),
                          ),
                        ),
                      ]),
                    );
                  },
                ),
              ]),
            ),
            const Divider(height: 16),
            Text(l.inpTotals(fmtMoney(total(_price)), fmtMoney(total((r) => r.cost))),
                key: const ValueKey('inp-totals'), style: const TextStyle(fontWeight: FontWeight.w700)),
            if (cheap > 0) Text(l.inpBelow('$cheap'), key: const ValueKey('inp-below'), style: TextStyle(color: amber)),
            const SizedBox(height: 8),
            Row(mainAxisAlignment: MainAxisAlignment.end, children: [
              TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.pcCancel)),
              const SizedBox(width: 8),
              FilledButton(
                key: const ValueKey('inp-save'),
                onPressed: wrong ? null : () => Navigator.of(context).pop(_changed()),
                child: Text(l.pcSave),
              ),
            ]),
          ]),
        ),
      ),
    );
  }
}

class _PasteDialog extends StatefulWidget {
  const _PasteDialog();

  @override
  State<_PasteDialog> createState() => _PasteDialogState();
}

class _PasteDialogState extends State<_PasteDialog> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l.inpPaste),
      content: SizedBox(
        width: 480,
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.inpPasteAbout),
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey('inp-paste-text'),
            controller: _text,
            autofocus: true,
            minLines: 8,
            maxLines: 14,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'ABC-01\t99\nABC-02\t120.5'),
          ),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.pcCancel)),
        FilledButton(
          key: const ValueKey('inp-paste-ok'),
          onPressed: _text.text.trim().isEmpty ? null : () => Navigator.of(context).pop(_text.text),
          child: Text(l.inpPasteOk),
        ),
      ],
    );
  }
}
