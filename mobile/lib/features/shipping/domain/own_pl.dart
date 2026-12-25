// 自作のPL (packing list made by hand, in Excel or CSV): read here, its
// lines put on the stock being packed. Its header row is found by its
// columns: 品番 (or JAN) and 数量 at least; 箱番号, パレット, 品名, サイズ and
// 重量 when it has them. A row with a number but no 品番 is its total. A PL
// whose cartons name no 品番 is read all the same (0328): the invoice in the
// same workbook, when its lines stand in the same order with the same
// counts, says what each row is.

import '../../procurement/domain/procurement.dart' show pcCodeKey;

class PcOwnPlRow {
  const PcOwnPlRow({
    required this.row,
    required this.qty,
    this.code,
    this.jan,
    this.name,
    this.box,
    this.pallet,
    this.size,
    this.weightKg,
    this.count,
    this.more = false,
  });

  /// The row's number in the file (1-based).
  final int row;
  final String? code, jan, name, box, pallet, size;
  final int qty;

  /// One carton's weight (单箱重量), in kilograms.
  final double? weightKg;

  /// 箱量, when the file has the column.
  final int? count;

  /// In the carton of the row above (its 箱番号 left empty): a mixed carton.
  final bool more;

  /// The cartons the row is: its 箱量, else 1 for "27", 3 for "1-3"; none
  /// of its own when it is in the carton above; null when not said.
  int? get boxes => more ? 0 : (count != null && count! > 0 ? count : pcOwnPlBoxes(box));

  /// The pallet's number when the file says one ("P2", "2", "パレット2").
  int? get palletNo => int.tryParse(RegExp(r'\d+').firstMatch(pallet ?? '')?.group(0) ?? '');

  PcOwnPlRow withCode(String c, String? n) => PcOwnPlRow(
      row: row, qty: qty, code: c, jan: jan, name: name ?? n, box: box, pallet: pallet, size: size, weightKg: weightKg, count: count, more: more);

  /// The carton's size in centimetres, as "35*27.5*15" says.
  (double, double, double)? get dims => pcOwnPlDims(size);
}

class PcOwnPl {
  const PcOwnPl({required this.rows, this.total, this.hasPallet = false, this.hasBox = false, this.fromInvoice = 0, this.differ = const []});

  /// How many rows took their 品番 from the invoice beside the PL, and the
  /// rows whose count is not the invoice's: (the row, the invoice's count).
  final int fromInvoice;
  final List<(PcOwnPlRow, int)> differ;

  /// The rows that say a carton and a count, and no product.
  int get unnamed => rows.where((r) => r.code == null && r.jan == null).length;

  final List<PcOwnPlRow> rows;

  /// The total the file gives itself (its last row), when it does.
  final int? total;
  final bool hasPallet, hasBox;

  int get qty => rows.fold(0, (a, r) => a + r.qty);

  /// The cartons, as the 箱番号 count them (rows without one count one).
  int get boxes => rows.fold(0, (a, r) => a + (r.boxes ?? 1));

  /// The cartons' weight together, when every row says its carton's.
  double? get weightKg =>
      rows.isEmpty || rows.any((r) => r.weightKg == null && !r.more) ? null : rows.fold<double>(0, (a, r) => a + (r.weightKg ?? 0) * (r.boxes ?? 1));
}

enum _Col { box, boxes, pallet, jan, code, name, qty, size, weight, long, wide, high, volume }

/// Q'TY and QTY are one.
String _norm(String s) => s.replaceAll(RegExp(r"[\s　'’`]"), '').toLowerCase();

_Col? _colOf(String header) {
  final h = _norm(header);
  if (h.isEmpty) return null;
  bool any(List<String> xs) => xs.any(h.contains);
  if (['no.ofcartons', 'noofcartons', 'cartons'].contains(h)) return _Col.boxes;
  if (any(['箱番号', '箱号', '箱號', 'carton', 'ctnno', 'c/no', 'boxno', 'ケース番号', 'ｃ／ｎｏ'])) return _Col.box;
  if (['箱量', '箱数', 'ctns', 'ctn'].contains(h)) return _Col.boxes;
  if (any(['パレット', '托盘', '栈板', 'pallet', 'plt'])) return _Col.pallet;
  if (any(['jan', 'ean', 'barcode', '条码', 'バーコード'])) return _Col.jan;
  if (any(['品番', '货号', '貨號', '型番', '商品コード', '品目コード', 'itemno', 'item#', 'code', 'model', 'sku', 'partno'])) return _Col.code;
  if (any(['品名', '商品名', '品名称', 'description', 'name', '名称'])) return _Col.name;
  // 箱数・箱量 count the cartons, not the pieces.
  // 长.cm / 宽.cm / 高.cm, a column each; 体积 beside them.
  if (RegExp(r'^(长|長|縦|長さ|length|l)([(（.]?(cm|mm)[)）]?)?$').hasMatch(h)) return _Col.long;
  if (RegExp(r'^(宽|寬|幅|横|width|w)([(（.]?(cm|mm)[)）]?)?$').hasMatch(h)) return _Col.wide;
  if (RegExp(r'^(高|高さ|height|h)([(（.]?(cm|mm)[)）]?)?$').hasMatch(h)) return _Col.high;
  if (any(['体积', '体積', '容積', 'm³', 'm3', 'cbm'])) return _Col.volume;
  if (RegExp(r'(縦|長さ|长|長).*[*×xX＊].*(高|高さ)').hasMatch(h)) return _Col.size;
  if (any(['数量', '個数', '数', 'qty', 'quantity', 'pcs']) && !h.contains('箱') && !h.contains('ctn')) return _Col.qty;
  if (any(['サイズ', '尺寸', 'size', 'dimension', '寸法', 'meas'])) return _Col.size;
  if (any(['n.w', 'netweight', '净重', '正味'])) return null;
  // 合計重量 is the row's, beside the carton's own (重量（1箱）).
  if (any(['合計重', '総重', '总重', 'totalweight'])) return null;
  if (any(['重量', '重さ', '毛重', 'weight', 'g.w', 'kg'])) return _Col.weight;
  return null;
}

String? _cell(List<String> row, int? i) {
  if (i == null || i >= row.length) return null;
  final v = row[i].trim();
  return v.isEmpty ? null : v;
}

int? _int(String? s) {
  final v = double.tryParse((s ?? '').replaceAll(RegExp(r'[,，\s個pcsPCS]'), ''));
  return v == null || v != v.truncateToDouble() ? null : v.toInt();
}

double? _num(String? s) => double.tryParse((s ?? '').replaceAll(RegExp(r'[,，\skgKG]'), ''));

/// The PL in a workbook (0328): the sheet of cartons, whichever it is and
/// whatever it is called; rows that name no 品番 given the one the invoice
/// beside it says, when the two run side by side (nine in ten of the counts
/// the same, in the same order). A row that could be either of two lines is
/// left without a 品番.
PcOwnPl? pcReadOwnPlBook(List<List<List<String>>> sheets, {int pick = 0}) {
  if (sheets.isEmpty) return null;
  PcOwnPl? best;
  var from = -1;
  for (final i in [pick, for (var k = 0; k < sheets.length; k++) if (k != pick) k]) {
    final pl = i < sheets.length ? pcReadOwnPl(sheets[i]) : null;
    if (pl == null || pl.rows.isEmpty) continue;
    // The one chosen, unless another has the cartons and it has not.
    if (best == null || (pl.hasBox && !best.hasBox)) (best, from) = (pl, i);
  }
  if (best == null || best.unnamed < best.rows.length) return best;
  for (final (i, s) in sheets.indexed) {
    if (i == from) continue;
    final inv = _invoiceLines(s);
    final (:pairs, :same) = _sideBySide([for (final r in best.rows) r.qty], [for (final e in inv) e.qty]);
    if (inv.isEmpty || same < inv.length * 0.9 || same < best.rows.length * 0.9) continue;
    PcOwnPlRow named(int k, PcOwnPlRow r) => pairs[k] == null ? r : r.withCode(inv[pairs[k]!].code, inv[pairs[k]!].name);
    return PcOwnPl(
      rows: [for (final (k, r) in best.rows.indexed) named(k, r)],
      total: best.total,
      hasPallet: best.hasPallet,
      hasBox: best.hasBox,
      fromInvoice: pairs.nonNulls.length,
      differ: [
        for (final (k, r) in best.rows.indexed)
          if (pairs[k] case final j? when r.qty != inv[j].qty) (named(k, r), inv[j].qty),
      ],
    );
  }
  return best;
}

/// Two lists of counts set side by side in their order: for each of [a],
/// the one of [b] it is — only where the earliest way to pair them and the
/// latest agree, or one alone of each stands between two such pairs. [same]:
/// how many counts pair at best.
({List<int?> pairs, int same}) _sideBySide(List<int> a, List<int> b) {
  final n = a.length, m = b.length;
  // The most pairs from i, j on (tail), and up to i, j (head).
  final tail = List.generate(n + 1, (_) => List.filled(m + 1, 0));
  final head = List.generate(n + 1, (_) => List.filled(m + 1, 0));
  int max(int x, int y) => x > y ? x : y;
  for (var i = n - 1; i >= 0; i--) {
    for (var j = m - 1; j >= 0; j--) {
      tail[i][j] = a[i] == b[j] ? tail[i + 1][j + 1] + 1 : max(tail[i + 1][j], tail[i][j + 1]);
    }
  }
  for (var i = 1; i <= n; i++) {
    for (var j = 1; j <= m; j++) {
      head[i][j] = a[i - 1] == b[j - 1] ? head[i - 1][j - 1] + 1 : max(head[i - 1][j], head[i][j - 1]);
    }
  }
  final early = List<int?>.filled(n, null), late = List<int?>.filled(n, null);
  for (var i = 0, j = 0; i < n && j < m;) {
    if (a[i] == b[j]) {
      early[i++] = j++;
    } else if (tail[i + 1][j] >= tail[i][j + 1]) {
      i++;
    } else {
      j++;
    }
  }
  for (var i = n, j = m; i > 0 && j > 0;) {
    if (a[i - 1] == b[j - 1]) {
      late[--i] = --j;
    } else if (head[i - 1][j] >= head[i][j - 1]) {
      i--;
    } else {
      j--;
    }
  }
  final pairs = [for (var i = 0; i < n; i++) early[i] != null && early[i] == late[i] ? early[i] : null];
  for (var i = 0; i < n; i++) {
    if (pairs[i] != null || early[i] != null || late[i] != null) continue;
    final before = i == 0 ? -1 : pairs[i - 1], after = i == n - 1 ? m : pairs[i + 1];
    if (before != null && after != null && after - before == 2) pairs[i] = before + 1;
  }
  // What is left on both sides: a count that stands once on each is one.
  final restA = [for (var i = 0; i < n; i++) if (pairs[i] == null) i];
  final taken = pairs.nonNulls.toSet();
  final restB = [for (var j = 0; j < m; j++) if (!taken.contains(j)) j];
  for (final i in restA) {
    final at = restB.where((j) => b[j] == a[i]).toList();
    if (at.length == 1 && restA.where((x) => a[x] == a[i]).length == 1) pairs[i] = at.single;
  }
  return (pairs: pairs, same: tail[0][0]);
}

/// An invoice sheet's lines: 型番, 品名 and 数量, in its order.
List<({String code, String? name, int qty})> _invoiceLines(List<List<String>> rows) {
  for (var h = 0; h < rows.length && h < 80; h++) {
    final cols = <_Col, int>{};
    for (var i = 0; i < rows[h].length; i++) {
      final c = _colOf(rows[h][i]);
      if (c != null) cols.putIfAbsent(c, () => i);
    }
    if (!cols.containsKey(_Col.code) || !cols.containsKey(_Col.qty)) continue;
    final out = <({String code, String? name, int qty})>[];
    for (final row in rows.skip(h + 1)) {
      final code = _cell(row, cols[_Col.code]);
      final qty = _int(_cell(row, cols[_Col.qty]));
      if (code != null && qty != null && qty > 0) out.add((code: code, name: _cell(row, cols[_Col.name]), qty: qty));
    }
    if (out.isNotEmpty) return out;
  }
  return const [];
}

/// The PL in [rows] (a sheet as read); null when no row looks like its
/// header (数量, and 品番, JAN or 箱番号).
PcOwnPl? pcReadOwnPl(List<List<String>> rows) {
  for (var h = 0; h < rows.length && h < 80; h++) {
    final cols = <_Col, int>{};
    for (var i = 0; i < rows[h].length; i++) {
      final c = _colOf(rows[h][i]);
      if (c == null) continue;
      cols.putIfAbsent(c, () => i);
      // 合計数量 is the row's count; 分数量 are the parts it is made of.
      if (c == _Col.qty && RegExp(r'合計|总|総|total|pcs').hasMatch(_norm(rows[h][i])) && !RegExp(r'合計|总|総|total|pcs').hasMatch(_norm(rows[h][cols[c]!]))) {
        cols[c] = i;
      }
    }
    final named = cols.containsKey(_Col.code) || cols.containsKey(_Col.jan);
    if (!cols.containsKey(_Col.qty) || !(named || cols.containsKey(_Col.box))) continue;
    final hasBox = cols.containsKey(_Col.box);
    final oneBox = cols[_Col.weight] != null && RegExp(r'1箱|一箱|单箱|単箱|/箱|/ctn|percarton').hasMatch(_norm(rows[h][cols[_Col.weight]!]));
    final threeCols = cols.containsKey(_Col.long) && cols.containsKey(_Col.wide) && cols.containsKey(_Col.high);
    final out = <PcOwnPlRow>[];
    int? total;
    String? lastSize;
    for (var r = h + 1; r < rows.length; r++) {
      final row = rows[r];
      final code = _cell(row, cols[_Col.code]);
      final jan = _cell(row, cols[_Col.jan]);
      final qty = _int(_cell(row, cols[_Col.qty]));
      var size = _cell(row, cols[_Col.size]);
      if (size == null && threeCols) {
        final v = [for (final c in const [_Col.long, _Col.wide, _Col.high]) _num(_cell(row, cols[c]))];
        if (v.every((x) => x != null && x > 0)) size = v.map((x) => x == x!.roundToDouble() ? '${x.toInt()}' : '$x').join('*');
      }
      final box = _cell(row, cols[_Col.box]);
      if (code == null && jan == null && (named || (box == null && size == null && (out.isEmpty || r == rows.length - 1)))) {
        // 合計: the number under the 数量 with nothing to name it.
        if (qty != null && qty > 0) total = qty;
        continue;
      }
      if (qty == null || qty <= 0) continue;
      final count = _int(_cell(row, cols[_Col.boxes]));
      var kg = _num(_cell(row, cols[_Col.weight]));
      // A row of many cartons with its 体积 and 重量 of them all: the weight
      // is shared out (200 cartons, 1600 kg: 8 kg each).
      if (!oneBox && kg != null && count != null && count > 1 && pcOwnPlDims(size) != null) {
        final (a, b, c) = pcOwnPlDims(size)!;
        final all = _num(_cell(row, cols[_Col.volume])), one = a * b * c / 1000000;
        if (all != null && (all - one * count).abs() < one * 0.5) kg = kg / count;
      }
      final janOk = jan != null && RegExp(r'^\d{8,14}$').hasMatch(jan);
      out.add(PcOwnPlRow(
        row: r + 1,
        qty: qty,
        code: code,
        jan: janOk ? jan : null,
        name: _cell(row, cols[_Col.name]),
        box: box,
        pallet: _cell(row, cols[_Col.pallet]),
        size: size,
        weightKg: kg,
        count: count,
        // Its 箱番号 left empty, or written again with nothing of its own
        // (its size only repeated from the row above).
        more: hasBox &&
            out.isNotEmpty &&
            (size == null
                ? box == null || (box == out.last.box && kg == null)
                : box == null && count == null && kg == null && cols.containsKey(_Col.boxes) && size == lastSize),
      ));
      lastSize = size ?? lastSize;
    }
    return PcOwnPl(rows: out, total: total, hasPallet: cols.containsKey(_Col.pallet), hasBox: hasBox);
  }
  return null;
}

/// How many cartons a 箱番号 says: "27" one, "1-3" or "1~3" three.
int? pcOwnPlBoxes(String? box) {
  final s = (box ?? '').trim();
  if (s.isEmpty) return null;
  final m = RegExp(r'^(\D*)(\d+)\s*[-~〜～－‐]\s*(\D*)(\d+)\D*$').firstMatch(s);
  // "W25-W26" and "S1-3" are ranges; "2-Z5" is one carton's own name.
  if (m != null && (m.group(3)!.isEmpty || m.group(3) == m.group(1))) {
    final a = int.parse(m.group(2)!), b = int.parse(m.group(4)!);
    return b >= a && b - a < 10000 ? b - a + 1 : 1;
  }
  return 1;
}

/// A carton's size, as "35*27.5*15", "35x27.5x15" or "35×27.5×15" says.
(double, double, double)? pcOwnPlDims(String? size) {
  final parts = (size ?? '').split(RegExp(r'\s*[*xX×＊]\s*'));
  if (parts.length != 3) return null;
  final v = [for (final p in parts) double.tryParse(p.replaceAll(RegExp(r'[^\d.]'), ''))];
  if (v.any((x) => x == null || x <= 0)) return null;
  return (v[0]!, v[1]!, v[2]!);
}

/// Which of [products] a row names: by JAN, by 品番 as it is, else by the
/// one 品番 the row's ends with (or that ends with the row's: "TOMICA
/// TPU06" and "TPU06"). -1: none; -2: more than one.
int pcOwnPlMatch(PcOwnPlRow row, List<({String? code, String? jan})> products) {
  if (row.jan != null) {
    final i = products.indexWhere((p) => p.jan == row.jan);
    if (i >= 0) return i;
  }
  final key = pcCodeKey(row.code) ?? (row.jan == null ? null : pcCodeKey(row.jan));
  if (key == null) return -1;
  final exact = [
    for (var i = 0; i < products.length; i++)
      if (pcCodeKey(products[i].code) == key || products[i].jan == key) i
  ];
  if (exact.length == 1) return exact.single;
  if (exact.length > 1) return -2;
  final ends = [
    for (var i = 0; i < products.length; i++)
      if (pcCodeKey(products[i].code) case final k? when k.length >= 3 && (key.endsWith(k) || k.endsWith(key) && key.length >= 3)) i
  ];
  if (ends.length == 1) return ends.single;
  return ends.isEmpty ? -1 : -2;
}

/// The rows that are cartons of one product alone, full as they are: the
/// next row is another carton, and the cartons share the pieces evenly.
List<PcOwnPlRow> pcOwnPlAlone(PcOwnPl pl) => [
      for (final (i, r) in pl.rows.indexed)
        if (!r.more &&
            !(i + 1 < pl.rows.length && pl.rows[i + 1].more) &&
            (r.boxes ?? 0) > 0 &&
            r.qty % r.boxes! == 0 &&
            (r.dims != null || r.weightKg != null))
          r
    ];

Map<String, dynamic> _cartonOf(PcOwnPlRow r, String code) => {
      'code': code,
      'pcs': r.qty ~/ r.boxes!,
      if (r.dims case final d?) ...{'l': d.$1, 'w': d.$2, 'h': d.$3},
      if (r.weightKg != null) 'kg': r.weightKg,
    };

/// What finished packing lists teach, by themselves (no stock needed): each
/// 品番's carton as most often packed, and what its 品名 calls it.
({List<Map<String, dynamic>> cartons, List<({String code, String nameEn, String? maker})> names}) pcOwnPlLearn(
    Iterable<PcOwnPl> pls) {
  final seen = <String, List<Map<String, dynamic>>>{};
  final names = <String, Map<String, int>>{};
  final code = <String, String>{};
  for (final pl in pls) {
    final alone = {for (final r in pcOwnPlAlone(pl)) r.row};
    for (final r in pl.rows) {
      final k = pcCodeKey(r.code);
      if (k == null) continue;
      code.putIfAbsent(k, () => r.code!);
      if (alone.contains(r.row) && r.dims != null) (seen[k] ??= []).add(_cartonOf(r, code[k]!));
      final n = (r.name ?? '').trim();
      // A Description, not the product's Japanese name.
      if (RegExp(r"^[A-Za-z][A-Za-z0-9 &'/().-]{1,58}$").hasMatch(n)) {
        final by = names[k] ??= {};
        by[n] = (by[n] ?? 0) + 1;
      }
    }
  }
  T most<T>(Map<T, int> m) => m.entries.reduce((a, b) => b.value > a.value ? b : a).key;
  final cartons = <Map<String, dynamic>>[];
  for (final xs in seen.values) {
    final by = <String, int>{};
    for (final x in xs) {
      final id = '${x['pcs']}|${x['l']}|${x['w']}|${x['h']}';
      by[id] = (by[id] ?? 0) + 1;
    }
    final id = most(by);
    final same = [for (final x in xs) if ('${x['pcs']}|${x['l']}|${x['w']}|${x['h']}' == id) x];
    cartons.add(same.firstWhere((x) => x['kg'] != null, orElse: () => same.first));
  }
  return (cartons: cartons, names: [for (final e in names.entries) (code: code[e.key]!, nameEn: most(e.value), maker: null)]);
}

/// One 自作のPL put on the stock: what each stock line gives to which
/// pallet, and what could not be put.
class PcOwnPlPlan {
  const PcOwnPlPlan({
    required this.takes,
    required this.missing,
    required this.many,
    required this.short,
    required this.learn,
    this.seen = const [],
  });

  /// (the product's group, the stock line, the pallet, pieces).
  final List<({int group, int id, int pallet, int qty})> takes;
  final List<PcOwnPlRow> missing, many;

  /// The rows asking more than is left, and by how many.
  final List<(PcOwnPlRow, int)> short;

  /// The cartons the PL tells (one carton to the row), by 品番.
  final Map<String, Map<String, dynamic>> learn;

  /// Every carton of one product alone, with the stock line it went to
  /// (whose supplier sent it) and how many there were (0319).
  final List<({int id, int boxes, Map<String, dynamic> carton})> seen;

  int get took => takes.fold(0, (a, t) => a + t.qty);
  Set<int> get pallets => {for (final t in takes) t.pallet};
}

/// [pl] put on the stock: each row on the product it names ([products],
/// one to a group of [groups]), taken from the group's lines in order (the
/// oldest order first) as far as each has [left] — what was taken by the
/// rows before (and by the files before, when [used] is given; it is
/// added to) counted. The row's pallet is its パレット column (else 1),
/// plus [palletBase]: several PLs in one shipment go on after each other.
PcOwnPlPlan pcOwnPlPlan(
  PcOwnPl pl,
  List<({String? code, String? jan})> products,
  List<List<({int id, int left})>> groups, {
  int palletBase = 0,
  Map<int, int>? used,
}) {
  final use = used ?? <int, int>{};
  final takes = <({int group, int id, int pallet, int qty})>[];
  final missing = <PcOwnPlRow>[], many = <PcOwnPlRow>[];
  final short = <(PcOwnPlRow, int)>[];
  final learn = <String, Map<String, dynamic>>{};
  final seen = <({int id, int boxes, Map<String, dynamic> carton})>[];
  final alone = {for (final r in pcOwnPlAlone(pl)) r.row};
  for (final r in pl.rows) {
    final i = pcOwnPlMatch(r, products);
    if (i < 0) {
      (i == -1 ? missing : many).add(r);
      continue;
    }
    final no = (r.palletNo ?? 1) + palletBase;
    var rest = r.qty;
    final before = takes.length;
    for (final s in groups[i]) {
      if (rest <= 0) break;
      final free = s.left - (use[s.id] ?? 0);
      final t = free < rest ? (free < 0 ? 0 : free) : rest;
      if (t <= 0) continue;
      takes.add((group: i, id: s.id, pallet: no, qty: t));
      use[s.id] = (use[s.id] ?? 0) + t;
      rest -= t;
    }
    if (rest > 0) short.add((r, rest));
    // A carton of this product alone: its 入数, size and weight.
    final code = products[i].code;
    if (code != null && alone.contains(r.row)) {
      final c = _cartonOf(r, code);
      learn.putIfAbsent(code, () => c);
      final id = takes.length > before ? takes[before].id : groups[i].firstOrNull?.id;
      if (id != null) seen.add((id: id, boxes: r.boxes!, carton: c));
    }
  }
  return PcOwnPlPlan(takes: takes, missing: missing, many: many, short: short, learn: learn, seen: seen);
}

/// The cartons of one product alone on a past PL, the same ones counted
/// together (0319); whose they were is not said there.
List<Map<String, dynamic>> pcOwnPlCartons(PcOwnPl pl) => pcOwnPlSeen(
    PcOwnPlPlan(takes: const [], missing: const [], many: const [], short: const [], learn: const {}, seen: [
      for (final r in pcOwnPlAlone(pl))
        if (r.code != null) (id: 0, boxes: r.boxes!, carton: _cartonOf(r, r.code!)),
    ]),
    (_) => const {});

/// The cartons of one PL to keep (0319): the same ones counted together,
/// each with what [who] says of the stock line it went to.
List<Map<String, dynamic>> pcOwnPlSeen(PcOwnPlPlan plan, Map<String, dynamic> Function(int id) who) {
  final by = <String, Map<String, dynamic>>{};
  for (final x in plan.seen) {
    final m = {...x.carton, ...who(x.id)};
    final k = [for (final f in ['code', 'supplier_id', 'supplier', 'pcs', 'l', 'w', 'h']) '${m[f]}'].join('|');
    final had = by[k];
    by[k] = {...?had, if (had == null) ...m, 'cartons': ((had?['cartons'] as int?) ?? 0) + x.boxes};
  }
  return by.values.toList();
}

/// One file read in: its name, what it said, how it was put, and the
/// shipment it made (several PLs, a shipment to each).
typedef PcOwnPlDone = ({String name, PcOwnPl pl, PcOwnPlPlan plan, int? id});
