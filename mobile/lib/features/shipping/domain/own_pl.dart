// 自作のPL (packing list made by hand, in Excel or CSV): read here, its
// lines put on the stock being packed. Its header row is found by its
// columns: 品番 (or JAN) and 数量 at least; 箱番号, パレット, 品名, サイズ and
// 重量 when it has them. A row with a number but no 品番 is its total.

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

  /// The carton's size in centimetres, as "35*27.5*15" says.
  (double, double, double)? get dims => pcOwnPlDims(size);
}

class PcOwnPl {
  const PcOwnPl({required this.rows, this.total, this.hasPallet = false, this.hasBox = false});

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

enum _Col { box, boxes, pallet, jan, code, name, qty, size, weight }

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
  if (any(['数量', '個数', '数', 'qty', 'quantity', 'pcs']) && !h.contains('箱') && !h.contains('ctn')) return _Col.qty;
  if (any(['サイズ', '尺寸', 'size', 'dimension', '寸法', 'meas'])) return _Col.size;
  if (any(['n.w', 'netweight', '净重', '正味'])) return null;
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

/// The PL in [rows] (a sheet as read); null when no row looks like its
/// header (品番 or JAN, and 数量).
PcOwnPl? pcReadOwnPl(List<List<String>> rows) {
  for (var h = 0; h < rows.length && h < 80; h++) {
    final cols = <_Col, int>{};
    for (var i = 0; i < rows[h].length; i++) {
      final c = _colOf(rows[h][i]);
      if (c != null) cols.putIfAbsent(c, () => i);
    }
    if (!cols.containsKey(_Col.qty) || !(cols.containsKey(_Col.code) || cols.containsKey(_Col.jan))) continue;
    final hasBox = cols.containsKey(_Col.box);
    final out = <PcOwnPlRow>[];
    int? total;
    for (var r = h + 1; r < rows.length; r++) {
      final row = rows[r];
      final code = _cell(row, cols[_Col.code]);
      final jan = _cell(row, cols[_Col.jan]);
      final qty = _int(_cell(row, cols[_Col.qty]));
      if (code == null && jan == null) {
        // 合計: the number under the 数量 with nothing to name it.
        if (qty != null && qty > 0) total = qty;
        continue;
      }
      if (qty == null || qty <= 0) continue;
      final janOk = jan != null && RegExp(r'^\d{8,14}$').hasMatch(jan);
      out.add(PcOwnPlRow(
        row: r + 1,
        qty: qty,
        code: code,
        jan: janOk ? jan : null,
        name: _cell(row, cols[_Col.name]),
        box: _cell(row, cols[_Col.box]),
        pallet: _cell(row, cols[_Col.pallet]),
        size: _cell(row, cols[_Col.size]),
        weightKg: _num(_cell(row, cols[_Col.weight])),
        count: _int(_cell(row, cols[_Col.boxes])),
        more: hasBox && out.isNotEmpty && _cell(row, cols[_Col.box]) == null && _cell(row, cols[_Col.size]) == null,
      ));
    }
    return PcOwnPl(rows: out, total: total, hasPallet: cols.containsKey(_Col.pallet), hasBox: hasBox);
  }
  return null;
}

/// How many cartons a 箱番号 says: "27" one, "1-3" or "1~3" three.
int? pcOwnPlBoxes(String? box) {
  final s = (box ?? '').trim();
  if (s.isEmpty) return null;
  final m = RegExp(r'^\D*(\d+)\s*[-~〜～－‐]\s*\D*(\d+)\D*$').firstMatch(s);
  if (m != null) {
    final a = int.parse(m.group(1)!), b = int.parse(m.group(2)!);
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
