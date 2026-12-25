import '../../procurement/domain/procurement.dart';

// The INV's unit prices, set by hand and in bulk (0313).

/// One product of the shipment, over all its pallets.
class InvoicePriceRow {
  const InvoicePriceRow({required this.line, required this.qty, this.listOf});

  final PcPackLine line;
  final int qty;

  int get id => line.lineId;
  double? get cost => line.unitPrice;

  /// Its 定価, and the unit that is for (箱, D …) when known.
  final ListPrice? listOf;
  double? get list => listOf?.price;

  /// The 定価 is for a box or a dozen, not for one piece (P is one).
  bool get listByPack => list != null && RegExp(r'^(D|DZ|DOZ|GS|GR|グロス|ｸﾞﾛｽ|ダース|ﾀﾞｰｽ|箱|ハコ|ﾊｺ|BOX|CS|CT|ケース|ｹｰｽ|PK|パック|ﾊﾟｯｸ|セット|ｾｯﾄ|SET)$', caseSensitive: false).hasMatch(_plain(listOf?.unit ?? '').trim());
  String get description => (line.nameEn ?? '').trim();

  /// How many pieces the unit of the 定価 holds: 12 a dozen, 144 a gross;
  /// else as its name says (10本入り, 5個セット). Null when not known.
  int? get pieces {
    if (!listByPack) return null;
    final u = _plain(listOf!.unit!).trim().toUpperCase();
    if (const ['D', 'DZ', 'DOZ', 'ダース', 'ﾀﾞｰｽ'].contains(u)) return 12;
    if (const ['GS', 'GR', 'グロス', 'ｸﾞﾛｽ'].contains(u)) return 144;
    final m = RegExp(r'(\d{1,4})\s*(?:本|個|枚|冊|ホン|ﾎﾝ|コ|ｺ|PCS|P)?\s*(?:入|イリ|ｲﾘ|セット|ｾｯﾄ|組)', caseSensitive: false).firstMatch(_plain(line.label));
    final n = int.tryParse(m?[1] ?? '') ?? 0;
    return n > 1 ? n : null;
  }
}

typedef ListPrice = ({double price, String? unit});

/// A product's 定価 as the paper it came on has it (0263: its other columns
/// are kept with the line).
ListPrice? listPriceOf(PcPackLine x) {
  for (final head in const ['定価', '上代', '上代単価', '希望小売価格', 'メーカー希望小売価格', '標準価格', '参考上代']) {
    final p = parsePrice([for (final e in x.extra.entries) if (e.key.trim() == head) e.value].firstOrNull ?? '');
    if (p != null) return (price: p, unit: [for (final e in x.extra.entries) if (e.key.trim() == '単位') e.value.trim()].firstOrNull);
  }
  return null;
}

/// The newest 定価 of [x] among the prices kept from the suppliers' papers
/// (0275): the same JAN; where one of the two has none, the same 品番.
ListPrice? listPriceIn(PcPackLine x, List<PcSupplierPrice> kept) {
  PcPricePoint? best;
  for (final k in kept) {
    final jan = (x.janCode ?? '').isNotEmpty && (k.jan ?? '').isNotEmpty;
    if (jan ? x.janCode != k.jan : pcCodeKey(x.productCode) == null || pcCodeKey(x.productCode) != pcCodeKey(k.code)) continue;
    for (final h in k.history) {
      if ((h.listPrice ?? 0) <= 0) continue;
      if (best == null || (h.on != null && (best.on == null || h.on!.isAfter(best.on!)))) best = h;
    }
  }
  return best == null ? null : (price: best.listPrice!, unit: best.unit);
}

List<InvoicePriceRow> invoicePriceRows(PcShipment s, {Map<int, ListPrice> lists = const {}}) {
  final by = <int, (PcPackLine, int)>{};
  for (final x in s.lines) {
    by[x.lineId] = (by[x.lineId]?.$1 ?? x, (by[x.lineId]?.$2 ?? 0) + x.qty);
  }
  return [for (final (x, q) in by.values) InvoicePriceRow(line: x, qty: q, listOf: listPriceOf(x) ?? lists[x.lineId])]
    ..sort((a, b) {
      final d = a.description.toLowerCase().compareTo(b.description.toLowerCase());
      return d != 0 ? d : (a.line.productCode ?? a.line.label).compareTo(b.line.productCode ?? b.line.label);
    });
}

/// Full-width letters, digits and signs as the plain ones.
String _plain(String s) =>
    String.fromCharCodes([for (final c in s.runes) if (c >= 0xFF01 && c <= 0xFF5E) c - 0xFEE0 else if (c == 0x3000) 0x20 else c]);

/// A price or a rate as typed or pasted (1,234.5, ￥99, ９９円): above
/// nothing; null when it is no such number.
double? parsePrice(String s) {
  final t = _plain(s).replaceAll(RegExp(r'[\s,¥￥\\円]'), '');
  if (!RegExp(r'^\d*\.?\d+$|^\d+\.$').hasMatch(t)) return null;
  final v = double.tryParse(t);
  return v == null || v <= 0 || !v.isFinite ? null : v;
}

/// A % as typed: 50, 49.5%, ５０％.
double? parsePercent(String s) => parsePrice(_plain(s).trim().replaceFirst(RegExp(r'\s*%$'), ''));

/// [percent] % of [list]: 150 at 49.5 is 74.25. Nothing is rounded.
double percentOf(double list, double percent) => exactTimes(exactTimes(list, percent), 0.01);

/// [price] for [pieces], as the price of one: 300 for 12 is 25. Null when it
/// never ends (250 for 12): a 単価 is not rounded.
double? pieceOf(double price, int pieces) {
  for (var k = 0; k <= 6; k++) {
    final v = double.parse((price / pieces).toStringAsFixed(k));
    if (exactTimes(v, pieces.toDouble()) == price) return v;
  }
  return null;
}

/// A price as it is, no digit left off: 99, 99.715.
String priceText(double v) => v == v.truncateToDouble() && v.abs() < 1e15 ? v.toStringAsFixed(0) : '$v';

/// [a] × [b] as worked out by hand: 49 × 1.1 is 53.9, not
/// 53.900000000000006. Nothing is rounded.
double exactTimes(double a, double b) {
  (BigInt, int)? parts(double v) {
    final m = RegExp(r'^(\d+)(?:\.(\d+))?$').firstMatch('$v');
    if (m == null) return null;
    final f = m[2] ?? '';
    return (BigInt.parse('${m[1]}$f'), f.length);
  }

  final x = parts(a), y = parts(b);
  if (x == null || y == null) return a * b;
  final places = x.$2 + y.$2, digits = (x.$1 * y.$1).toString().padLeft(places + 1, '0');
  final at = digits.length - places;
  return double.parse('${digits.substring(0, at)}.${digits.substring(at)}0');
}

String _key(String? s) => _plain(s ?? '').toUpperCase().replaceAll(RegExp(r'[\s\-_]'), '');

/// Columns copied from Excel — a product's 品番 or JAN and its price (the
/// last number of the row) — as prices by line id; and the rows whose
/// product is not here, or whose price cannot be read. A heading is passed
/// over.
({Map<int, double> prices, List<String> unread}) readPastedPrices(String text, List<InvoicePriceRow> rows) {
  final by = <String, List<int>>{};
  for (final r in rows) {
    for (final k in {_key(r.line.productCode), _key(r.line.janCode)}) {
      if (k.isNotEmpty) (by[k] ??= []).add(r.id);
    }
  }
  final prices = <int, double>{};
  final unread = <String>[];
  for (final (n, raw) in text.split(RegExp(r'\r\n|\r|\n')).indexed) {
    if (raw.trim().isEmpty) continue;
    final tabbed = raw.contains('\t');
    final cells = [for (final c in raw.trim().split(tabbed ? '\t' : RegExp(r'[\s　]+'))) c.trim()];
    var at = cells.indexWhere((c) => by.containsKey(_key(c)));
    var ids = at < 0 ? null : by[_key(cells[at])];
    // Typed with spaces, a 品番 may hold one itself: all but the last.
    if (ids == null && !tabbed && cells.length > 2) {
      ids = by[_key(cells.sublist(0, cells.length - 1).join())];
      if (ids != null) at = 0;
    }
    final price = cells.length < 2 || at == cells.length - 1 ? null : parsePrice(cells.lastWhere((c) => c.isNotEmpty));
    if (ids == null || price == null) {
      final heading = n == 0 && !cells.any((c) => parsePrice(c) != null);
      if (!heading) unread.add(cells.join(' '));
      continue;
    }
    for (final id in ids) {
      prices[id] = price;
    }
  }
  return (prices: prices, unread: unread);
}
