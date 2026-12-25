import 'dart:typed_data';

import '../../../core/export/xlsx.dart';
import '../../../core/export/xlsx_styled.dart';
import '../../../l10n/app_localizations.dart';
import '../../shipping/domain/house_pl.dart';
import '../domain/carton.dart' show PcPenInk;
import '../domain/procurement.dart';
import '../domain/units.dart';
import 'doc_name.dart';

// The invoice and the packing list of a shipment, in the form they go out
// in: who sends and who receives, the terms, the goods, the totals, a line
// to sign on — in English, as customs and the forwarder read them. What is
// missing (an English name, a price, a weight, a size) is filled yellow, to
// be seen to before they go. They are 社外用: only what goes out. What is
// ours — every line with its Japanese name, JAN, case and the columns kept
// behind, and what to put right before they go — is its own file, the
// 社内確認 (buildShipmentCheckXlsx), never sent.

const _months = ['JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN', 'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'];

/// 10 DEC 2026.
String invoiceDate(DateTime d) => '${d.day.toString().padLeft(2, '0')} ${_months[d.month - 1]} ${d.year}';

double _r(double v, int places) {
  final f = places == 3 ? 1000 : (places == 2 ? 100 : 1);
  return (v * f).roundToDouble() / f;
}

/// A carton's volume as it is, to 5 places (36×32×30 cm = 0.03456 m³).
double _r5(double v) => (v * 100000).roundToDouble() / 100000;

String _norm(String k) => k.toLowerCase().replaceAll(RegExp(r'[\s._/()（）・:：-]'), '');

/// A value kept behind on a line (0263) under one of [keys], however the
/// file wrote its heading.
String? _pick(Map<String, String> extra, List<String> keys) {
  final want = {for (final k in keys) _norm(k)};
  for (final e in extra.entries) {
    if (want.contains(_norm(e.key)) && e.value.trim().isNotEmpty) return e.value.trim();
  }
  return null;
}

const _originKeys = ['原産国', '原産地', 'CO', 'C/O', 'Origin', 'Country of Origin', 'Made in'];
String _plain(double v) => v == v.roundToDouble() ? '${v.toInt()}' : '$v';

/// A carton's or pallet's size in cm (length, width, height) from how it was
/// written: 56*38*33.5, 1100x1100x1500 (mm), 56×38×33.5cm. Figures over 300
/// (or a size marked mm) are millimetres.
(double?, double?, double?) cartonCm(String? size) {
  final s = size ?? '';
  final n = RegExp(r'\d+(?:\.\d+)?').allMatches(s).map((m) => double.parse(m.group(0)!)).take(3).toList();
  if (n.isEmpty) return (null, null, null);
  final mm = RegExp('mm', caseSensitive: false).hasMatch(s) || (!RegExp('cm', caseSensitive: false).hasMatch(s) && n.any((v) => v > 300));
  double? at(int i) => i < n.length ? _r(mm ? n[i] / 10 : n[i], 2) : null;
  return (at(0), at(1), at(2));
}

const _small = ['ZERO', 'ONE', 'TWO', 'THREE', 'FOUR', 'FIVE', 'SIX', 'SEVEN', 'EIGHT', 'NINE', 'TEN', 'ELEVEN', 'TWELVE',
  'THIRTEEN', 'FOURTEEN', 'FIFTEEN', 'SIXTEEN', 'SEVENTEEN', 'EIGHTEEN', 'NINETEEN'];
const _tens = ['', '', 'TWENTY', 'THIRTY', 'FORTY', 'FIFTY', 'SIXTY', 'SEVENTY', 'EIGHTY', 'NINETY'];

/// A whole number in English words: 12,345 → TWELVE THOUSAND THREE HUNDRED
/// FORTY-FIVE.
String numberWords(int n) {
  if (n < 0) return 'MINUS ${numberWords(-n)}';
  if (n < 20) return _small[n];
  if (n < 100) return n % 10 == 0 ? _tens[n ~/ 10] : '${_tens[n ~/ 10]}-${_small[n % 10]}';
  if (n < 1000) return n % 100 == 0 ? '${_small[n ~/ 100]} HUNDRED' : '${_small[n ~/ 100]} HUNDRED ${numberWords(n % 100)}';
  for (final (size, name) in const [(1000000000, 'BILLION'), (1000000, 'MILLION'), (1000, 'THOUSAND')]) {
    if (n >= size) {
      final rest = n % size;
      return '${numberWords(n ~/ size)} $name${rest == 0 ? '' : ' ${numberWords(rest)}'}';
    }
  }
  return '$n';
}

const _currencyNames = {'JPY': 'JAPANESE YEN', 'USD': 'US DOLLARS', 'CNY': 'CHINESE YUAN', 'RMB': 'CHINESE YUAN', 'EUR': 'EUROS',
  'HKD': 'HONG KONG DOLLARS', 'TWD': 'NEW TAIWAN DOLLARS', 'KRW': 'KOREAN WON', 'GBP': 'POUNDS STERLING'};

/// SAY TOTAL JAPANESE YEN ONE HUNDRED TWENTY THOUSAND ONLY.
String sayTotal(double amount, String currency) {
  final whole = amount.truncate();
  final cents = ((amount - whole) * 100).round();
  final name = _currencyNames[currency.toUpperCase()] ?? currency.toUpperCase();
  return 'SAY TOTAL $name ${numberWords(whole)}${cents > 0 ? ' AND CENTS ${numberWords(cents)}' : ''} ONLY';
}

/// The shipper and the consignee on the left, [right] (label, value,
/// flagged) on the right, as many rows as the longer side.
List<List<XC?>> _parties(PcInvoiceTerms t, List<(String, Object?, bool)> right, Map<int, double> heights, int at,
    {required int left, required int labels, required int values}) {
  final n = right.length < 8 ? 8 : right.length;
  final extra = n - 8, a = 1 + extra ~/ 2, b = 1 + extra - extra ~/ 2;
  final leftCells = <int, XC>{
    0: XC('SHIPPER / EXPORTER', XStyle.label, left),
    1: XC(t.shipperName ?? '', XStyle.valueBold, left, 1, (t.shipperName ?? '').isEmpty),
    2: XC(t.shipperAddress ?? '', XStyle.value, left, a),
    2 + a: XC('TEL: ${t.shipperTel ?? ''}', XStyle.value, left),
    3 + a: XC('CONSIGNEE', XStyle.label, left),
    4 + a: XC(t.consigneeName ?? '', XStyle.valueBold, left, 1, (t.consigneeName ?? '').isEmpty),
    5 + a: XC(t.consigneeAddress ?? '', XStyle.value, left, b),
    5 + a + b: XC('TEL: ${t.consigneeTel ?? ''}', XStyle.value, left),
  };
  for (final (i, address, span) in [(2, t.shipperAddress, a), (5 + a, t.consigneeAddress, b)]) {
    final lines = (address ?? '').split('\n').length;
    if (span == 1 && lines > 1) heights[at + i] = 13.0 * lines;
  }
  return [
    for (var i = 0; i < n; i++)
      [
        leftCells[i],
        for (var c = 1; c < left; c++) null,
        if (i < right.length) ...[
          XC(right[i].$1, XStyle.label, labels),
          for (var c = 1; c < labels; c++) null,
          XC(right[i].$2, XStyle.value, values, 1, right[i].$3),
        ] else ...[
          XC.blank(XStyle.label, labels),
          for (var c = 1; c < labels; c++) null,
          XC.blank(XStyle.value, values),
        ],
      ],
  ];
}

/// For and on behalf of the shipper, a line to sign on, and what it is —
/// from column [col], [span] wide.
List<List<XC?>> _signature(PcInvoiceTerms t, int col, int span, Map<int, double> heights, int at) {
  List<XC?> at0(XC c) => [for (var i = 0; i < col; i++) null, c];
  heights[at + 1] = 36;
  return [
    at0(XC('For and on behalf of ${t.shipperName ?? ''}'.trim(), XStyle.note, span)),
    [],
    at0(XC.blank(XStyle.signLine, span)),
    at0(XC('Authorized Signature', XStyle.note, span)),
  ];
}

List<XC?> _labelValue(String label, Object? value, {XStyle style = XStyle.value, bool flag = false, String? unit, int valueSpan = 2}) => [
      null,
      XC(label, XStyle.label),
      XC(value, style, valueSpan, 1, flag),
      for (var c = 1; c < valueSpan; c++) null,
      if (unit != null) XC(unit, XStyle.bold),
    ];

String _extraText(Map<String, String> extra) =>
    [for (final e in extra.entries) '${e.key}: ${unitKeys.contains(e.key.trim()) ? unitWord(e.value) : e.value}'].join(' / ');

/// 49,000 PCS + 2,620 DOZ.
String _unitsText(Map<String, int> by) => [for (final e in by.entries) '${_groups(e.value.toDouble())} ${e.key}'].join(' + ');

class _Group {
  _Group(this.description, this.japanese, this.origin, this.unit);
  final String description;
  final bool japanese;
  final String origin;
  final String unit;
  int qty = 0;
  double amount = 0;
  bool noPrice = false;

  /// The lines' unit prices: one alone is the group's price as it is.
  final prices = <double>{};
}

/// The invoice of a shipment: the goods by English description (lines of
/// the same description, origin and unit together, those priced by hand by
/// their price too; the unit price the amount over the quantity), the total in figures and in words, packages
/// and weights, and the signature. [terms] — the shipment's own over the
/// defaults — say who sends, who receives and how.
Uint8List buildShipmentInvoiceXlsx(AppLocalizations l, PcShipment s, HousePl pl,
    {PcInvoiceTerms? terms, Map<String, PcPenInk> inks = const {}}) {
  final t = terms ?? s.invoice;
  final currency = (t.currency ?? 'JPY').toUpperCase();
  final heights = <int, double>{};
  final rows = <List<XC?>>[
    [const XC('INVOICE', XStyle.title, 7)],
    [],
  ];
  heights[0] = 32;
  rows.addAll(_parties(
      t,
      [
        ('Invoice No.', t.invoiceNo ?? s.shipNo, false),
        ('Date', invoiceDate(t.invoiceDate ?? s.shippedOn ?? DateTime.now()), false),
        ('Shipment No.', s.shipNo, false),
        ('Terms of Delivery', t.terms ?? '', (t.terms ?? '').isEmpty),
        ('Payment', t.payment ?? '', false),
        ('Mode of Transport', t.mode ?? '', (t.mode ?? '').isEmpty),
        ('Vessel / Voy.', t.vessel ?? '', false),
        ('Port of Loading', t.portLoading ?? '', (t.portLoading ?? '').isEmpty),
        ('Port of Discharge', t.portDischarge ?? '', (t.portDischarge ?? '').isEmpty),
        ('Currency', currency, false),
      ],
      heights,
      rows.length,
      left: 3,
      labels: 2,
      values: 2));
  rows.add([]);

  final groups = <String, _Group>{};
  for (final x in s.lines) {
    // Oil-based ballpoint pens apart: customs count them apart (0320).
    final desc = (x.nameEn ?? '').trim().isEmpty ? '' : _inkOf(inks, x).over(x.nameEn!.trim());
    final origin = _pick(x.extra, _originKeys) ?? t.origin ?? 'JAPAN';
    final unit = lineUnit(x, t.unit);
    final price = s.invoicePriceOf(x);
    // A price set by hand is printed as it was set: lines of the same
    // description at another price are a row of their own.
    final hand = s.invoicePrices.containsKey(x.lineId) ? '|$price' : '';
    final key = desc.isEmpty ? 'ja:${x.lineId}' : '${desc.toLowerCase()}|${origin.toLowerCase()}|${unit.toLowerCase()}$hand';
    final g = groups.putIfAbsent(key, () => _Group(desc.isEmpty ? x.label : desc, desc.isEmpty, origin, unit));
    g.qty += x.qty;
    if (price == null) {
      g.noPrice = true;
    } else {
      g.amount += price * x.qty;
      g.prices.add(price);
    }
  }

  heights[rows.length] = 30;
  rows.add([
    for (final h in ['No.', 'Description of Goods\n品名', 'Origin\n原産国', "Q'TY\n数量", 'Unit\n単位', 'Unit Price ($currency)\n単価',
      'Amount ($currency)\n金額'])
      XC(h, XStyle.head),
  ]);
  final first = rows.length + 1;
  var qty = 0, amount = 0.0, missing = false;
  for (final (i, g) in groups.values.indexed) {
    final r = rows.length + 1;
    // 単価 never rounded (0297): one price as it is; several, their mean.
    final price = g.noPrice || g.qty == 0 ? null : (g.prices.length == 1 ? g.prices.first : g.amount / g.qty);
    final line = price == null ? null : g.amount;
    qty += g.qty;
    amount += line ?? 0;
    missing = missing || price == null;
    rows.add([
      XC(i + 1, XStyle.center),
      XC(g.description, XStyle.text, 1, 1, g.japanese),
      XC(g.origin, XStyle.center),
      XC(g.qty, XStyle.int0),
      XC(g.unit, XStyle.center, 1, 1, !unitKnown(g.unit)),
      XC(price, XStyle.price, 1, 1, price == null),
      XC(price == null ? null : XlsxFormula('D$r*F$r', cached: line), XStyle.num2, 1, 1, price == null),
    ]);
  }
  final last = rows.length;
  final units = {for (final g in groups.values) g.unit};
  rows.add([
    const XC('TOTAL', XStyle.totalLabel, 3),
    null,
    null,
    // Pieces and dozens are no one number: each unit's own below.
    XC(units.length > 1 ? null : XlsxFormula('SUM(D$first:D$last)', cached: qty), XStyle.totalInt0),
    XC(units.length == 1 ? units.first : '', XStyle.totalLabel),
    const XC.blank(XStyle.totalLabel),
    XC(XlsxFormula('SUM(G$first:G$last)', cached: _r(amount, 2)), XStyle.totalNum2, 1, 1, missing),
  ]);
  rows.add([XC(sayTotal(_r(amount, 2), currency), XStyle.bold, 7, 1, missing)]);
  rows.add([]);

  // The same cartons, weights and volume as the packing list says.
  if (units.length > 1) {
    rows.add(_labelValue('Total Quantity', _unitsText(qtyByUnit([for (final x in s.lines) (x, x.qty)], t.unit)), valueSpan: 5));
  }
  rows
    ..add(_labelValue('Total Packages', cartonsText(pl), flag: !pl.counted))
    ..add(_labelValue('Net Weight (N.W.)', '${pl.nw.toStringAsFixed(2)} KG', flag: pl.noWeight.isNotEmpty))
    ..add(_labelValue('Gross Weight (G.W.)', '${pl.gw.toStringAsFixed(2)} KG', flag: !pl.weighed))
    ..add(_labelValue('Measurement', '${pl.boxes.fold<double>(0, (a, b) => a + _r5(b.m3)).toStringAsFixed(3)} M3', flag: !pl.sized));
  if ((t.remarks ?? '').isNotEmpty) rows.add(_labelValue('Remarks', t.remarks, valueSpan: 5));
  rows.add([]);
  rows.addAll(_signature(t, 5, 2, heights, rows.length));

  return buildStyledXlsx([
    XStyledSheet(name: 'Invoice', widths: const [6, 40, 12, 11, 8, 15, 17], rows: rows, heights: heights),
  ]);
}

/// Ours: per product its English and Japanese name, 品番, JAN, quantity,
/// price, weight, 識別コード, case and what was kept behind.
XStyledSheet _invoiceDetail(AppLocalizations l, PcShipment s) {
  final byLine = <int, List<PcPackLine>>{};
  for (final x in s.lines) {
    byLine.putIfAbsent(x.lineId, () => []).add(x);
  }
  final rows = <List<Object?>>[];
  final flagged = <(int, int)>{};
  var total = 0.0, count = 0;
  for (final (i, e) in byLine.entries.indexed) {
    final x = e.value.first;
    final qty = e.value.fold<int>(0, (a, p) => a + p.qty);
    final price = s.invoicePriceOf(x);
    final amount = price == null ? null : price * qty;
    if ((x.nameEn ?? '').isEmpty) flagged.add((i, 1));
    if (price == null) flagged.add((i, 6));
    if (x.unitWeightG == null) flagged.add((i, 8));
    if (_belowCost(s, x)) flagged.add((i, 13));
    total += amount ?? 0;
    count += qty;
    rows.add([
      i + 1, x.nameEn ?? '', x.label, x.productCode ?? '', x.janCode ?? '', qty, price, amount, x.unitWeightG,
      x.unitWeightG == null ? null : _r(x.unitWeightG! * qty / 1000, 3),
      x.classCode ?? '', x.caseNo, _extraText(x.extra),
      x.unitPrice,
    ]);
  }
  return styledTable(
    name: l.shcInvDetail,
    headers: [
      l.pcColNo, l.pcColDescriptionEn, l.pcColName, l.pcColProductCode, l.pcColJan, l.pcColQty, l.etColInvPrice,
      l.pcColAmount, l.pkUnitG, l.pkNetKg, l.pcClassCode, l.pcCaseNo, l.ivColExtra, l.etColPrice,
    ],
    rows: rows,
    flagged: flagged,
    total: ['', l.pcTotal, '', '', '', count, null, total, null, _r(s.goodsKg, 3), '', '', '', null],
    widths: const [6, 30, 32, 16, 16, 9, 11, 13, 11, 11, 10, 12, 30, 14],
  );
}

/// The packing list (包装明細書) that goes out with the invoice: who sends
/// and who receives, the ports, then carton by carton ([pl]) its number, how
/// many cartons, what is in it, N.W. and G.W., its size and volume; the
/// totals; the goods summed by description; the signature. No pallets: they
/// are ours. [inks]: the ink of pens by 品番 (0320), a column when any has.
Uint8List buildPackingListXlsx(AppLocalizations l, PcShipment s, HousePl pl, {PcInvoiceTerms? terms, Map<String, PcPenInk> inks = const {}}) =>
    buildStyledXlsx([packingListSheet(l, s, pl, terms: terms, inks: inks)]);

PcPenInk _inkOf(Map<String, PcPenInk> inks, PcPackLine x) => inks[(x.productCode ?? '').trim()] ?? const PcPenInk();

String _descriptionOf(PcPackLine x) => (x.nameEn ?? '').trim().isEmpty ? x.label : x.nameEn!.trim();

/// 36×32×30.
String cartonSizeText((double, double, double) d) => [d.$1, d.$2, d.$3].map(_plain).join('×');

/// The cartons in words: 12 CTNS; with ? when some are not counted.
String cartonsText(HousePl pl) => '${pl.cartons} CTNS${pl.counted ? '' : ' + ?'}';

/// The packing list's sheet, for a workbook with others beside it.
XStyledSheet packingListSheet(AppLocalizations l, PcShipment s, HousePl pl,
    {PcInvoiceTerms? terms, Map<String, PcPenInk> inks = const {}}) {
  final t = terms ?? s.invoice;
  final ink = s.lines.any((x) => _inkOf(inks, x).need);
  final cols = ink ? 11 : 10;
  final units = qtyByUnit([for (final b in pl.boxes) for (final i in b.items) (i.line, i.qty)], t.unit);
  final heights = <int, double>{0: 32};
  final rows = <List<XC?>>[
    [XC('PACKING LIST', XStyle.title, cols)],
    [],
  ];
  rows.addAll(_parties(
      t,
      [
        ('Invoice No.', t.invoiceNo ?? s.shipNo, false),
        ('Date', invoiceDate(t.invoiceDate ?? s.shippedOn ?? DateTime.now()), false),
        ('Shipment No.', s.shipNo, false),
        ('Mode of Transport', t.mode ?? '', (t.mode ?? '').isEmpty),
        ('Vessel / Voy.', t.vessel ?? '', false),
        ('Port of Loading', t.portLoading ?? '', (t.portLoading ?? '').isEmpty),
        ('Port of Discharge', t.portDischarge ?? '', (t.portDischarge ?? '').isEmpty),
        ('Total Packages', cartonsText(pl), !pl.counted),
      ],
      heights,
      rows.length,
      left: 4,
      labels: 2,
      values: cols - 6));
  rows.add([]);

  heights[rows.length] = 30;
  rows.add([
    for (final h in ['C/No.', 'No. of\nCartons', 'Description of Goods', 'Item No.', "Q'TY", 'Unit', 'N.W.\n(kg)', 'G.W.\n(kg)',
      'Size (cm)\nL×W×H', 'M3', if (ink) 'Ink'])
      XC(h, XStyle.head),
  ]);
  final first = rows.length + 1;
  for (final b in pl.boxes) {
    final n = b.items.length;
    for (final (i, x) in b.items.indexed) {
      final k = _inkOf(inks, x.line);
      rows.add([
        i == 0 ? XC(b.no ?? '?', XStyle.center, 1, n, b.no == null) : null,
        i == 0 ? XC(b.no == null ? null : 1, XStyle.int0, 1, n, b.no == null) : null,
        XC(_descriptionOf(x.line), XStyle.text, 1, 1, (x.line.nameEn ?? '').trim().isEmpty),
        XC(x.line.productCode ?? x.line.janCode ?? '', XStyle.text),
        XC(x.qty, XStyle.int0),
        XC(lineUnit(x.line, t.unit), XStyle.center, 1, 1, !unitKnown(lineUnit(x.line, t.unit))),
        XC(x.nw, XStyle.num3, 1, 1, x.nw == null),
        if (i == 0) ...[
          XC(b.kg, XStyle.num2, 1, n, b.kg == null),
          XC(b.size == null ? null : cartonSizeText(b.size!), XStyle.center, 1, n, b.size == null),
          // Reckoned (its size not known): yellow, to be measured.
          XC(_r5(b.m3), XStyle.price, 1, n, b.size == null),
        ] else ...[null, null, null],
        if (ink) XC(k.need ? k.label : null, XStyle.center, 1, 1, k.missing),
      ]);
    }
  }
  final last = rows.length;
  final total = rows.length + 1;
  final nw = _r(pl.nw, 3);
  final gw = _r(pl.gw, 2);
  final m3 = _r(pl.boxes.fold<double>(0, (a, b) => a + _r5(b.m3)), 3);
  XC sum(String col, num cached, XStyle style) => XC(XlsxFormula('SUM($col$first:$col$last)', cached: cached), style);
  rows.add([
    const XC('TOTAL', XStyle.totalLabel),
    sum('B', pl.cartons, XStyle.totalInt0),
    const XC.blank(XStyle.totalLabel),
    const XC.blank(XStyle.totalLabel),
    // Pieces and dozens are no one number: each unit's own below.
    if (units.length > 1) const XC.blank(XStyle.totalLabel) else sum('E', pl.qty, XStyle.totalInt0),
    XC(units.length > 1 ? null : units.keys.firstOrNull, XStyle.totalLabel),
    sum('G', nw, XStyle.totalNum3),
    sum('H', gw, XStyle.totalNum2),
    const XC.blank(XStyle.totalLabel),
    sum('J', m3, XStyle.totalNum3),
    if (ink) const XC.blank(XStyle.totalLabel),
  ]);
  rows
    ..add([])
    ..add([null, null, const XC('SUMMARY BY DESCRIPTION', XStyle.subtitle, 2)])
    ..add([null, null, const XC('Description of Goods', XStyle.head, 2), null, const XC("Q'TY", XStyle.head), const XC('Unit', XStyle.head), const XC('N.W. (kg)', XStyle.head)]);
  // Pens of oil and of water ink apart, as the INV has them.
  final kinds = <(String, String), (String, String?, int, double)>{};
  for (final b in pl.boxes) {
    for (final x in b.items) {
      final d = _descriptionOf(x.line), k = _inkOf(inks, x.line);
      final label = k.over(d);
      final key = (label, lineUnit(x.line, t.unit));
      final had = kinds[key];
      kinds[key] = (d, label == d ? null : k.label, (had?.$3 ?? 0) + x.qty, (had?.$4 ?? 0) + (x.nw ?? 0));
    }
  }
  final split = {for (final k in kinds.values) if (k.$2 != null) k.$1};
  final s1 = rows.length + 1;
  for (final e in kinds.entries) {
    final (d, i, qty, kg) = e.value;
    final unit = e.key.$2;
    String of(String col) {
      final by = '\$C\$$first:\$C\$$last,"${d.replaceAll('"', '""')}",\$F\$$first:\$F\$$last,"${unit.replaceAll('"', '""')}"';
      final all = 'SUMIFS(\$$col\$$first:\$$col\$$last,$by)';
      if (!split.contains(d)) return all;
      String only(String ink) => 'SUMIFS(\$$col\$$first:\$$col\$$last,$by,\$K\$$first:\$K\$$last,"$ink")';
      // The rest of that description: neither of the two.
      return i != null ? only(i) : '$all-${only('Water-based')}-${only('Oil-based')}';
    }

    rows.add([
      null,
      null,
      XC(e.key.$1, XStyle.text, 2),
      null,
      XC(XlsxFormula(of('E'), cached: qty), XStyle.int0),
      XC(unit, XStyle.center, 1, 1, !unitKnown(unit)),
      XC(XlsxFormula(of('G'), cached: _r(kg, 3)), XStyle.num3),
    ]);
  }
  final s2 = rows.length;
  final u1 = units.isEmpty ? ('PCS', 0) : (units.keys.first, units.values.first);
  List<XC?> tell(String label, Object? value, String unit, {XStyle style = XStyle.value, bool flag = false}) =>
      [null, null, XC(label, XStyle.label, 2), null, XC(value, style, 2, 1, flag), null, XC(unit, XStyle.bold)];
  rows
    ..add([
      null,
      null,
      const XC('TOTAL', XStyle.totalLabel, 2),
      null,
      XC(XlsxFormula('SUMIF(F$s1:F$s2,"${u1.$1}",E$s1:E$s2)', cached: u1.$2), XStyle.totalInt0),
      XC(u1.$1, XStyle.totalLabel),
      XC(XlsxFormula('SUM(G$s1:G$s2)', cached: nw), XStyle.totalNum3),
    ])
    ..addAll([
      for (final u in units.entries.skip(1))
        [
          null,
          null,
          const XC(null, XStyle.totalLabel, 2),
          null,
          XC(XlsxFormula('SUMIF(F$s1:F$s2,"${u.key}",E$s1:E$s2)', cached: u.value), XStyle.totalInt0),
          XC(u.key, XStyle.totalLabel),
          const XC(null, XStyle.totalLabel),
        ],
    ])
    ..add([])
    ..add(tell('Total Packages', XlsxFormula('B$total', cached: pl.cartons), 'CTNS', style: XStyle.int0, flag: !pl.counted))
    ..add(tell('Net Weight (N.W.)', XlsxFormula('G$total', cached: nw), 'KG', style: XStyle.num3, flag: pl.noWeight.isNotEmpty))
    ..add(tell('Gross Weight (G.W.)', XlsxFormula('H$total', cached: gw), 'KG', style: XStyle.num2, flag: !pl.weighed))
    ..add(tell('Measurement', XlsxFormula('J$total', cached: m3), 'M3', style: XStyle.num3, flag: !pl.sized))
    ..add([]);
  rows.addAll(_signature(t, cols - 4, 4, heights, rows.length));

  return XStyledSheet(
      name: 'Packing List',
      widths: [7, 9, 30, 20, 10, 7, 11, 11, 15, 10, if (ink) 13],
      rows: rows,
      heights: heights,
      landscape: true);
}

/// Ours: every line with its Japanese name, maker, JAN, 識別コード, case, its
/// weight and what was kept behind.
XStyledSheet _packingDetail(AppLocalizations l, PcShipment s) {
  final rows = <List<Object?>>[];
  final flagged = <(int, int)>{};
  // A line on two pallets is one row: the pallets are not on paper.
  final by = <int, PcPackLine>{};
  for (final x in s.lines) {
    by[x.lineId] = by[x.lineId]?.copyWith(qty: by[x.lineId]!.qty + x.qty) ?? x;
  }
  for (final x in by.values) {
    if (x.unitWeightG == null) flagged.add((rows.length, 8));
    rows.add([
      x.label, x.nameEn ?? '', x.maker ?? '', x.productCode ?? '', x.janCode ?? '', x.qty, x.classCode ?? '', x.caseNo,
      x.unitWeightG, x.weightKg == null ? null : _r(x.weightKg!, 3), _extraText(x.extra),
    ]);
  }
  return styledTable(
    name: l.shcPlDetail,
    headers: [
      l.pcColName, l.pcColNameEn, l.pcColMaker, l.pcColProductCode, l.pcColJan, l.pcColQty, l.pcClassCode, l.pcCaseNo, l.pkUnitG,
      l.pkLineKg, l.ivColExtra,
    ],
    rows: rows,
    flagged: flagged,
    total: [l.pcTotal, '', '', '', '', s.lines.fold<int>(0, (a, x) => a + x.qty), '', '', null, _r(s.goodsKg, 3), ''],
    widths: const [32, 24, 14, 16, 16, 9, 11, 12, 11, 11, 30],
  );
}

/// The INV's total: each line's quantity by its unit price (a line with no
/// price counts nothing).
double shipmentAmount(PcShipment s) => _r(s.lines.fold<double>(0, (a, x) => a + (s.invoicePriceOf(x) ?? 0) * x.qty), 2);

/// Whether [x] goes on the INV for less than it was bought at.
bool _belowCost(PcShipment s, PcPackLine x) => x.unitPrice != null && s.invoicePriceOf(x)! < x.unitPrice!;

/// 1,234,567.
String _groups(num v) {
  final t = v.round().abs().toString();
  final b = StringBuffer(v < 0 ? '-' : '');
  for (var i = 0; i < t.length; i++) {
    if (i > 0 && (t.length - i) % 3 == 0) b.write(',');
    b.write(t[i]);
  }
  return b.toString();
}

/// A shipping paper's name as the papers are kept: the day, the INV's
/// amount, who it goes to, 売上高 and what it is —
/// 20261211_393,280_贝塔乐(天津)贸易有限公司_売上高_INV.xlsx. [kind]: PL, INV …
String shipDocName(AppLocalizations l, PcShipment s, PcInvoiceTerms? terms, String kind, {String ext = 'xlsx', DateTime? on}) {
  final t = terms ?? s.invoice;
  final d = on ?? t.invoiceDate ?? s.shippedOn ?? DateTime.now();
  String two(int v) => v.toString().padLeft(2, '0');
  final who = (t.consigneeName ?? '').split('\n').first.replaceAll(RegExp(r'[\\/:*?"<>|]'), ' ').trim();
  final parts = [
    '${d.year}${two(d.month)}${two(d.day)}',
    _groups(shipmentAmount(s)),
    if (who.isNotEmpty) who else s.shipNo,
    l.shcSales,
    kind,
  ];
  return '${parts.join('_')}.$ext';
}

/// What to put right (red) or look at (yellow) before the PL and the INV go.
List<(bool, String)> shipmentChecks(AppLocalizations l, PcShipment s, HousePl pl,
    {PcInvoiceTerms? terms, Map<String, PcPenInk> inks = const {}}) {
  final t = terms ?? s.invoice;
  final out = <(bool, String)>[];
  // Once each, on however many pallets.
  final noEnglish = {for (final x in s.lines) if ((x.nameEn ?? '').trim().isEmpty) x.lineId}.length;
  final noPrice = {for (final x in s.lines) if (s.invoicePriceOf(x) == null) x.lineId}.length;
  final below = {for (final x in s.lines) if (_belowCost(s, x)) x.lineId}.length;
  // Only what the PL has no weight for: a carton weighed before gives it.
  String keyOf(PcPackLine x) => pcCodeKey(x.productCode) ?? x.janCode ?? x.label;
  final unknown = {for (final x in pl.noWeight) keyOf(x)};
  final noWeight = {for (final x in s.lines) if (x.unitWeightG == null && unknown.contains(keyOf(x))) x.lineId}.length;
  if ((t.consigneeName ?? '').trim().isEmpty) out.add((true, l.shcNoConsignee));
  if (noEnglish > 0) out.add((true, l.shcNoEnglish(noEnglish)));
  if (noPrice > 0) out.add((true, l.shcNoPrice(noPrice)));
  if (below > 0) out.add((false, l.inpBelow('$below')));
  if (noWeight > 0) out.add((false, l.shcNoWeight(noWeight)));
  // Dozens and boxes: the 数量 is theirs, not pieces.
  final odd = {for (final x in s.lines) if (lineUnit(x, t.unit) != 'PCS') x.lineId: lineUnit(x, t.unit)};
  final unread = {for (final u in odd.values) if (!unitKnown(u)) u};
  if (unread.isNotEmpty) out.add((true, l.shcUnitUnknown(unread.join('・'))));
  if (odd.length > unread.length) out.add((false, l.shcUnitOdd('${odd.length}', {...odd.values}.join('・'))));
  if (pl.noPcs.isNotEmpty) out.add((true, l.shcNoPcs('${pl.noPcs.length}')));
  if (pl.noSize.isNotEmpty) out.add((false, l.shcNoSize('${pl.noSize.length}')));
  final noInk = {for (final x in s.lines) if (_inkOf(inks, x).missing) x.productCode}.length;
  if (noInk > 0) out.add((false, l.inkMissingN('$noInk')));
  if ([t.terms, t.mode, t.portLoading, t.portDischarge].any((v) => (v ?? '').trim().isEmpty)) out.add((false, l.shcNoTerms));
  out.addAll(shipmentPermitChecks(l, s, terms: t));
  return out;
}

/// The 輸出許可通知書 kept with the shipment, by its name (20260318_12,998,063_
/// 輸出許可通知書.pdf): its amount is the INV's total, and its day near the
/// INV's — else red (the amount) or yellow (the day).
List<(bool, String)> shipmentPermitChecks(AppLocalizations l, PcShipment s, {PcInvoiceTerms? terms}) {
  final t = terms ?? s.invoice;
  final total = shipmentAmount(s);
  final day = t.invoiceDate ?? s.shippedOn;
  final out = <(bool, String)>[];
  for (final d in s.docs.where((d) => d.kind == 'other:export_permit')) {
    final n = parseDocName(d.fileName);
    if (n.amount == null) continue;
    if ((n.amount! - total).abs() >= 1) {
      out.add((true, l.nmPermitAmount(_groups(n.amount!), _groups(total))));
    } else if (day != null && n.date != null && n.date!.difference(day).inDays.abs() > 10) {
      out.add((false, l.nmPermitLate(n.date!.difference(day).inDays.abs())));
    }
  }
  return out;
}

/// The 社内確認 of a shipment's papers (never sent): what to put right
/// before they go, the INV's lines and the PL's, with all that is ours.
Uint8List buildShipmentCheckXlsx(AppLocalizations l, PcShipment s, HousePl pl,
    {PcInvoiceTerms? terms, Map<String, PcPenInk> inks = const {}}) {
  final checks = shipmentChecks(l, s, pl, terms: terms, inks: inks);
  final boxes = pl.cartons;
  final qty = s.lines.fold<int>(0, (a, x) => a + x.qty);
  final rows = <List<Object?>>[
    for (final (red, text) in checks) [red ? l.lgLevelRed : l.lgLevelYellow, text],
    if (checks.isEmpty) ['', l.shcAllGood],
    ['', l.shcTotals(qty, boxes, _groups(shipmentAmount(s)))],
  ];
  return buildStyledXlsx([
    styledTable(
      name: l.shcSheet,
      headers: [l.lgColLevel, l.lgColCheck],
      rows: rows,
      flagged: {for (var i = 0; i < checks.length; i++) (i, 0)},
      widths: const [10, 80],
      landscape: false,
    ),
    _invoiceDetail(l, s),
    _packingDetail(l, s),
  ]);
}
