import 'dart:math' as math;
import 'dart:typed_data';

import '../../../core/export/xlsx.dart';
import '../../../core/export/xlsx_styled.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/procurement.dart';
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
const _unitKeys = ['単位', 'Unit', 'UOM'];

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

String _extraText(Map<String, String> extra) => [for (final e in extra.entries) '${e.key}: ${e.value}'].join(' / ');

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
Uint8List buildShipmentInvoiceXlsx(AppLocalizations l, PcShipment s, {PcInvoiceTerms? terms}) {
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
    final desc = (x.nameEn ?? '').trim();
    final origin = _pick(x.extra, _originKeys) ?? t.origin ?? 'JAPAN';
    final unit = _pick(x.extra, _unitKeys) ?? t.unit ?? 'PCS';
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
      XC(g.unit, XStyle.center),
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
    XC(XlsxFormula('SUM(D$first:D$last)', cached: qty), XStyle.totalInt0),
    XC(units.length == 1 ? units.first : '', XStyle.totalLabel),
    const XC.blank(XStyle.totalLabel),
    XC(XlsxFormula('SUM(G$first:G$last)', cached: _r(amount, 2)), XStyle.totalNum2, 1, 1, missing),
  ]);
  rows.add([XC(sayTotal(_r(amount, 2), currency), XStyle.bold, 7, 1, missing)]);
  rows.add([]);

  final packages = {...s.lines.map((e) => e.pallet)}.length;
  final cbm = _cbm(s);
  rows
    ..add(_labelValue('Total Packages', '$packages PKGS'))
    ..add(_labelValue('Net Weight (N.W.)', '${s.goodsKg.toStringAsFixed(2)} KG', flag: s.unweighed > 0))
    ..add(_labelValue('Gross Weight (G.W.)', '${s.palletsKg.toStringAsFixed(2)} KG', flag: s.unweighed > 0))
    ..add(_labelValue('Measurement', cbm == null ? '' : '${cbm.toStringAsFixed(3)} CBM'));
  if ((t.remarks ?? '').isNotEmpty) rows.add(_labelValue('Remarks', t.remarks, valueSpan: 5));
  rows.add([]);
  rows.addAll(_signature(t, 5, 2, heights, rows.length));

  return buildStyledXlsx([
    XStyledSheet(name: 'Invoice', widths: const [6, 40, 12, 11, 8, 15, 17], rows: rows, heights: heights),
  ]);
}

double? _cbm(PcShipment s) {
  final pallets = {for (final p in s.pallets) p.no: p};
  double? sum;
  for (final no in {...s.lines.map((e) => e.pallet)}) {
    final (a, b, c) = cartonCm(pallets[no]?.size);
    if (a != null && b != null && c != null) sum = (sum ?? 0) + a * b * c / 1000000;
  }
  return sum;
}

/// Ours: per product its English and Japanese name, 品番, JAN, quantity,
/// price, weight, pallets, 識別コード, case and what was kept behind.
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
    if (_belowCost(s, x)) flagged.add((i, 14));
    total += amount ?? 0;
    count += qty;
    rows.add([
      i + 1, x.nameEn ?? '', x.label, x.productCode ?? '', x.janCode ?? '', qty, price, amount, x.unitWeightG,
      x.unitWeightG == null ? null : _r(x.unitWeightG! * qty / 1000, 3),
      ({for (final p in e.value) p.pallet}.toList()..sort()).join(', '), x.classCode ?? '', x.caseNo, _extraText(x.extra),
      x.unitPrice,
    ]);
  }
  return styledTable(
    name: l.shcInvDetail,
    headers: [
      l.pcColNo, l.pcColDescriptionEn, l.pcColName, l.pcColProductCode, l.pcColJan, l.pcColQty, l.etColInvPrice,
      l.pcColAmount, l.pkUnitG, l.pkNetKg, l.pcColPallet, l.pcClassCode, l.pcCaseNo, l.ivColExtra, l.etColPrice,
    ],
    rows: rows,
    flagged: flagged,
    total: ['', l.pcTotal, '', '', '', count, null, total, null, _r(s.goodsKg, 3), '', '', '', '', null],
    widths: const [6, 30, 32, 16, 16, 9, 11, 13, 11, 11, 10, 10, 12, 30, 14],
  );
}

/// The packing list: per carton (pallet) what is in it, the net weight of
/// each line, the carton's gross weight and size (L × W × H cm), its
/// measurement (CBM), volume weight (L×W×H/5000; by sea 1 CBM = 1,000 kg)
/// and the weight charged (the larger, the pallet and its wrap left out); the totals; the goods summed by
/// description; the signature.
Uint8List buildPackingListXlsx(AppLocalizations l, PcShipment s, {PcInvoiceTerms? terms}) =>
    buildStyledXlsx([packingListSheet(l, s, terms: terms)]);

/// The packing list's sheet, for a workbook with others beside it.
XStyledSheet packingListSheet(AppLocalizations l, PcShipment s, {PcInvoiceTerms? terms}) {
  final t = terms ?? s.invoice;
  final sea = RegExp(r'sea|ocean|vessel|船|海', caseSensitive: false).hasMatch(t.mode ?? '');
  final div = sea ? 1000 : 5000;
  final pallets = {for (final p in s.pallets) p.no: p};
  final nos = {...s.lines.map((e) => e.pallet)}.toList()..sort();
  final heights = <int, double>{};
  final rows = <List<XC?>>[
    [const XC('PACKING LIST', XStyle.title, 12)],
    [],
  ];
  heights[0] = 32;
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
        ('Total Packages', '${nos.length} PKGS', false),
      ],
      heights,
      rows.length,
      left: 4,
      labels: 3,
      values: 5));
  rows.add([]);

  heights[rows.length] = 30;
  rows.add([
    for (final h in ['C/No.', 'Description of Goods', 'Item No.', "Q'TY", 'N.W.\n(kg)', 'G.W.\n(kg)', 'L\n(cm)', 'W\n(cm)', 'H\n(cm)',
      'CBM', 'Vol. Wt (kg)\nL×W×H/$div', s.pallets.any((p) => (p.tareKg ?? 0) > 0) ? 'Chargeable\n(kg, ex. pallet)' : 'Chargeable\n(kg)'])
      XC(h, XStyle.head),
  ]);
  final first = rows.length + 1;
  final descriptions = <String>[];
  var qty = 0, nw = 0.0, gw = 0.0, cbm = 0.0, vol = 0.0, charged = 0.0;
  for (final no in nos) {
    final on = s.lines.where((e) => e.pallet == no).toList();
    final p = pallets[no];
    final (a, b, c) = cartonCm(p?.size);
    final known = on.fold<double>(0, (sum, x) => sum + (x.weightKg ?? 0));
    final g = _r(p?.weightKg ?? known, 2);
    final dims = a != null && b != null && c != null;
    final r0 = rows.length + 1;
    final m3 = dims ? _r(a * b * c / 1000000, 3) : null;
    final v = dims ? _r(a * b * c / div, 2) : null;
    // Freight is paid for without the pallet and its wrap (0318).
    final tare = p?.weightKg == null ? 0.0 : _r(p?.tareKg ?? 0, 2);
    final paid = _r(math.max(0.0, g - tare), 2);
    final ch = v == null ? paid : (v > paid ? v : paid);
    gw += g;
    cbm += m3 ?? 0;
    vol += v ?? 0;
    charged += ch;
    final n = on.length;
    for (final (i, x) in on.indexed) {
      final desc = (x.nameEn ?? '').trim().isEmpty ? x.label : x.nameEn!.trim();
      if (!descriptions.contains(desc)) descriptions.add(desc);
      final lineKg = x.weightKg == null ? null : _r(x.weightKg!, 3);
      qty += x.qty;
      nw += lineKg ?? 0;
      rows.add([
        i == 0 ? XC(no, XStyle.center, 1, n) : null,
        XC(desc, XStyle.text, 1, 1, (x.nameEn ?? '').trim().isEmpty),
        XC(x.productCode ?? '', XStyle.text),
        XC(x.qty, XStyle.int0),
        XC(lineKg, XStyle.num3, 1, 1, lineKg == null),
        if (i == 0) ...[
          XC(g, XStyle.num2, 1, n, p?.weightKg == null),
          XC(a, XStyle.center, 1, n, a == null),
          XC(b, XStyle.center, 1, n, b == null),
          XC(c, XStyle.center, 1, n, c == null),
          XC(dims ? XlsxFormula('ROUND(G$r0*H$r0*I$r0/1000000,3)', cached: m3) : null, XStyle.num3, 1, n),
          XC(dims ? XlsxFormula('ROUND(G$r0*H$r0*I$r0/$div,2)', cached: v) : null, XStyle.num2, 1, n),
          XC(
              XlsxFormula(
                  switch ((dims, tare > 0)) {
                    (true, true) => 'MAX(F$r0-${_plain(tare)},K$r0)',
                    (true, false) => 'MAX(F$r0,K$r0)',
                    (false, true) => 'F$r0-${_plain(tare)}',
                    (false, false) => 'F$r0',
                  },
                  cached: ch),
              XStyle.num2,
              1,
              n),
        ],
      ]);
    }
  }
  final last = rows.length;
  final total = rows.length + 1;
  XC sum(String col, double cached, XStyle style) => XC(XlsxFormula('SUM($col$first:$col$last)', cached: cached), style);
  rows.add([
    const XC('TOTAL', XStyle.totalLabel, 3),
    null,
    null,
    sum('D', qty.toDouble(), XStyle.totalInt0),
    sum('E', _r(nw, 3), XStyle.totalNum3),
    sum('F', _r(gw, 2), XStyle.totalNum2),
    XC('${nos.length} PKGS', XStyle.totalLabel, 3),
    null,
    null,
    sum('J', _r(cbm, 3), XStyle.totalNum3),
    sum('K', _r(vol, 2), XStyle.totalNum2),
    sum('L', _r(charged, 2), XStyle.totalNum2),
  ]);
  rows
    ..add([])
    ..add([null, const XC('SUMMARY BY DESCRIPTION', XStyle.subtitle, 2)])
    ..add([null, const XC('Description of Goods', XStyle.head, 2), null, const XC("Q'TY", XStyle.head), const XC('N.W. (kg)', XStyle.head)]);
  final s1 = rows.length + 1;
  for (final d in descriptions) {
    final r = rows.length + 1;
    final lines = s.lines.where((x) => ((x.nameEn ?? '').trim().isEmpty ? x.label : x.nameEn!.trim()) == d);
    rows.add([
      null,
      XC(d, XStyle.text, 2),
      null,
      XC(XlsxFormula('SUMIF(\$B\$$first:\$B\$$last,B$r,\$D\$$first:\$D\$$last)', cached: lines.fold<int>(0, (a, x) => a + x.qty)),
          XStyle.int0),
      XC(XlsxFormula('SUMIF(\$B\$$first:\$B\$$last,B$r,\$E\$$first:\$E\$$last)',
          cached: _r(lines.fold<double>(0, (a, x) => a + (x.weightKg ?? 0)), 3)), XStyle.num3),
    ]);
  }
  final s2 = rows.length;
  rows
    ..add([
      null,
      const XC('TOTAL', XStyle.totalLabel, 2),
      null,
      XC(XlsxFormula('SUM(D$s1:D$s2)', cached: qty), XStyle.totalInt0),
      XC(XlsxFormula('SUM(E$s1:E$s2)', cached: _r(nw, 3)), XStyle.totalNum3),
    ])
    ..add([])
    ..add(_labelValue('Total Packages', '${nos.length} PKGS', valueSpan: 1))
    ..add(_labelValue('Net Weight (N.W.)', XlsxFormula('E$total', cached: _r(nw, 3)),
        style: XStyle.num3, flag: s.unweighed > 0, unit: 'KG', valueSpan: 1))
    ..add(_labelValue('Gross Weight (G.W.)', XlsxFormula('F$total', cached: _r(gw, 2)), style: XStyle.num2, unit: 'KG', valueSpan: 1))
    ..add(_labelValue('Measurement', XlsxFormula('J$total', cached: _r(cbm, 3)), style: XStyle.num3, unit: 'CBM', valueSpan: 1))
    ..add(_labelValue('Chargeable Weight', XlsxFormula('L$total', cached: _r(charged, 2)), style: XStyle.num2, unit: 'KG', valueSpan: 1))
    ..add([]);
  rows.addAll(_signature(t, 9, 3, heights, rows.length));

  return XStyledSheet(
      name: 'Packing List', widths: const [7, 34, 18, 9, 10, 10, 7, 7, 7, 9, 12, 12], rows: rows, heights: heights, landscape: true);
}

/// Ours: every line on every pallet with its Japanese name, maker, JAN,
/// 識別コード, case, the pallet's size and weight, and what was kept behind.
XStyledSheet _packingDetail(AppLocalizations l, PcShipment s) {
  final pallets = {for (final p in s.pallets) p.no: p};
  final rows = <List<Object?>>[];
  final flagged = <(int, int)>{};
  final lines = [...s.lines]..sort((a, b) => a.pallet.compareTo(b.pallet));
  for (final x in lines) {
    if (x.unitWeightG == null) flagged.add((rows.length, 11));
    final p = pallets[x.pallet];
    rows.add([
      x.pallet, x.label, x.nameEn ?? '', x.maker ?? '', x.productCode ?? '', x.janCode ?? '', x.qty, x.classCode ?? '', x.caseNo,
      p?.size ?? '', p?.weightKg, x.unitWeightG, x.weightKg == null ? null : _r(x.weightKg!, 3), _extraText(x.extra),
    ]);
  }
  return styledTable(
    name: l.shcPlDetail,
    headers: [
      l.pcColPallet, l.pcColName, l.pcColNameEn, l.pcColMaker, l.pcColProductCode, l.pcColJan, l.pcColQty, l.pcClassCode,
      l.pcCaseNo, l.pcColPalletSize, l.pcColWeight, l.pkUnitG, l.pkLineKg, l.ivColExtra,
    ],
    rows: rows,
    flagged: flagged,
    total: ['', l.pcTotal, '', '', '', '', s.lines.fold<int>(0, (a, x) => a + x.qty), '', '', '', _r(s.palletsKg, 2), null,
      _r(s.goodsKg, 3), ''],
    widths: const [8, 32, 24, 14, 16, 16, 9, 11, 12, 14, 11, 11, 11, 30],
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
List<(bool, String)> shipmentChecks(AppLocalizations l, PcShipment s, {PcInvoiceTerms? terms}) {
  final t = terms ?? s.invoice;
  final out = <(bool, String)>[];
  final noEnglish = s.lines.where((x) => (x.nameEn ?? '').trim().isEmpty).length;
  final noPrice = s.lines.where((x) => s.invoicePriceOf(x) == null).length;
  final below = {for (final x in s.lines) if (_belowCost(s, x)) x.lineId}.length;
  if ((t.consigneeName ?? '').trim().isEmpty) out.add((true, l.shcNoConsignee));
  if (noEnglish > 0) out.add((true, l.shcNoEnglish(noEnglish)));
  if (noPrice > 0) out.add((true, l.shcNoPrice(noPrice)));
  if (below > 0) out.add((false, l.inpBelow('$below')));
  if (s.unweighed > 0) out.add((false, l.shcNoWeight(s.unweighed)));
  final pallets = {for (final p in s.pallets) p.no: p};
  final nos = {...s.lines.map((e) => e.pallet)}.toList()..sort();
  final bare = nos.where((n) => cartonCm(pallets[n]?.size).$3 == null || pallets[n]?.weightKg == null).length;
  if (bare > 0) out.add((false, l.shcBoxNoSize(bare)));
  if (nos.isNotEmpty) {
    final missing = [for (var n = 1; n < nos.last; n++) if (!nos.contains(n)) n];
    if (missing.isNotEmpty) out.add((false, l.shcBoxGap(missing.take(10).join('・'))));
  }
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
Uint8List buildShipmentCheckXlsx(AppLocalizations l, PcShipment s, {PcInvoiceTerms? terms}) {
  final checks = shipmentChecks(l, s, terms: terms);
  final boxes = {...s.lines.map((e) => e.pallet)}.length;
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
