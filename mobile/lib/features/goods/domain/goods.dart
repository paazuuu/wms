import '../../procurement/domain/carton.dart' show PcPenInk, PcSupplierCarton, pcSupplierCartons;

String? _s(Object? v) => v == null || '$v'.trim().isEmpty ? null : '$v'.trim();
double? _d(Object? v) => v is num ? v.toDouble() : double.tryParse('${v ?? ''}');
int? _i(Object? v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}');
List<String> _path(Object? v) => [for (final e in (v is List ? v : const [])) if (_s(e) != null) _s(e)!];
List<Map<String, dynamic>> _list(Object? v) => [for (final e in (v is List ? v : const [])) if (e is Map) e.cast<String, dynamic>()];

/// A general name of goods (Description, 0309) and the categories above it.
class GoodsKind {
  const GoodsKind({required this.id, required this.nameEn, this.nameJa, this.path = const []});

  final int id;
  final String nameEn;
  final String? nameJa;
  final List<String> path;

  factory GoodsKind.fromJson(Map<String, dynamic> j) =>
      GoodsKind(id: _i(j['id']) ?? 0, nameEn: _s(j['name_en']) ?? '', nameJa: _s(j['name_ja']), path: _path(j['path']));
}

/// One product of the tree. [how]: how its Description is known — hand, pl
/// (a packing list made before), ai, name (the words of its name), family
/// (its series).
class Good {
  const Good({required this.key, this.code, this.jan, this.maker, this.name, this.kindId, this.how, this.path, this.cases = 0, this.past = false});

  final String key;
  final String? code, jan, maker, name, how;
  final int? kindId;

  /// Its own category in the product master, when it has one.
  final List<String>? path;

  /// In how many orders (cases) it is.
  final int cases;

  /// Only on the packing lists made before, in no order of the system.
  final bool past;

  String get label => name ?? code ?? jan ?? key;

  factory Good.fromJson(Map<String, dynamic> j) => Good(
        key: _s(j['key']) ?? '',
        code: _s(j['code']),
        jan: _s(j['jan']),
        maker: _s(j['maker']),
        name: _s(j['name']),
        kindId: _i(j['kind_id']),
        how: _s(j['how']),
        path: j['path'] is List ? _path(j['path']) : null,
        cases: _i(j['cases']) ?? 0,
        past: j['past'] == true,
      );
}

class GoodsData {
  const GoodsData({this.kinds = const [], this.goods = const []});

  final List<GoodsKind> kinds;
  final List<Good> goods;

  GoodsKind? kind(int? id) => id == null ? null : kinds.where((k) => k.id == id).firstOrNull;

  factory GoodsData.fromJson(Map<String, dynamic> j) => GoodsData(
        kinds: [for (final e in _list(j['kinds'])) GoodsKind.fromJson(e)],
        goods: [for (final e in _list(j['goods'])) Good.fromJson(e)],
      );
}

/// A branch of the tree: a category (or a kind of goods, its last branch)
/// with what is under it.
class GoodsNode {
  GoodsNode(this.name, this.id, {this.kind});

  final String name;

  /// Its place in the tree, unique (the names from the top).
  final String id;

  /// The kind of goods it is, when it is one.
  final GoodsKind? kind;
  final List<GoodsNode> children = [];
  final List<Good> goods = [];

  int get total => goods.length + children.fold(0, (a, c) => a + c.total);
}

bool _hit(String q, Iterable<String?> of) {
  final words = q.toLowerCase().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
  final hay = of.whereType<String>().join(' ').toLowerCase();
  final bare = hay.replaceAll(RegExp(r'[^0-9a-z]'), '');
  return words.every((w) {
    final b = w.replaceAll(RegExp(r'[^0-9a-z]'), '');
    return hay.contains(w) || (b.length >= 3 && bare.contains(b));
  });
}

/// The tree: the categories from the top, the kind under them, the products
/// under that. Products whose kind is not known are a branch of their own
/// ([unknown]), first. [q]: only what has these words; [past]: with the
/// products that are only on packing lists made before.
List<GoodsNode> goodsTree(GoodsData d, {String q = '', bool past = false, required String unknown}) {
  final top = <GoodsNode>[];
  GoodsNode under(List<GoodsNode> at, String parent, String name, {GoodsKind? kind}) {
    final id = '$parent/${kind == null ? '' : '#'}$name';
    final has = at.where((n) => n.id == id).firstOrNull;
    if (has != null) return has;
    final n = GoodsNode(name, id, kind: kind);
    at.add(n);
    return n;
  }

  final kinds = {for (final k in d.kinds) k.id: k};
  GoodsNode? none;
  for (final g in d.goods) {
    if (g.past && !past) continue;
    final k = kinds[g.kindId];
    // The master's own category is finer; the kind's is used when it is not
    // under the same top.
    final path = k == null ? (g.path ?? const <String>[]) : (k.path.isEmpty ? (g.path ?? const <String>[]) : k.path);
    if (q.trim().isNotEmpty && !_hit(q, [g.code, g.jan, g.maker, g.name, k?.nameEn, k?.nameJa, ...path])) continue;
    if (k == null && path.isEmpty) {
      (none ??= GoodsNode(unknown, '/?')).goods.add(g);
      continue;
    }
    var at = top;
    var parent = '';
    GoodsNode? node;
    for (final p in path) {
      node = under(at, parent, p);
      at = node.children;
      parent = node.id;
    }
    if (k != null) node = under(at, parent, k.nameEn, kind: k);
    node!.goods.add(g);
  }
  void sort(List<GoodsNode> ns) {
    ns.sort((a, b) => a.name.compareTo(b.name));
    for (final n in ns) {
      sort(n.children);
    }
  }

  sort(top);
  return [if (none != null) none, ...top];
}

/// A row of the tree as drawn: a branch or a product, and for each level
/// above it whether that level goes on below ([rails]) — the lines.
class GoodsRow {
  const GoodsRow({this.node, this.good, required this.rails, required this.last});

  final GoodsNode? node;
  final Good? good;
  final List<bool> rails;
  final bool last;

  int get depth => rails.length;
}

/// The rows to draw, the branches in [open] opened.
List<GoodsRow> goodsRows(List<GoodsNode> top, bool Function(GoodsNode) open) {
  final out = <GoodsRow>[];
  void add(GoodsNode n, List<bool> rails, bool last) {
    out.add(GoodsRow(node: n, rails: rails, last: last));
    if (!open(n)) return;
    final under = [...rails, !last];
    final count = n.children.length + n.goods.length;
    var i = 0;
    for (final c in n.children) {
      add(c, under, ++i == count);
    }
    for (final g in n.goods) {
      out.add(GoodsRow(good: g, rails: under, last: ++i == count));
    }
  }

  for (final (i, n) in top.indexed) {
    add(n, const [], i == top.length - 1);
  }
  return out;
}

/// Every product of the tree as rows of a table: its categories, kind, 品番 ….
List<List<Object?>> goodsTable(List<GoodsNode> top) {
  final out = <List<Object?>>[];
  void add(GoodsNode n, List<String> above) {
    final path = n.kind == null ? [...above, n.name] : above;
    for (final g in n.goods) {
      out.add([
        for (var i = 0; i < 4; i++) i < path.length ? path[i] : null,
        n.kind?.nameEn, n.kind?.nameJa, g.maker, g.code, g.jan, g.name,
      ]);
    }
    for (final c in n.children) {
      add(c, path);
    }
  }

  for (final n in top) {
    add(n, const []);
  }
  return out;
}

/// All that is known of one product.
class GoodsDetail {
  const GoodsDetail({
    required this.good,
    this.kind,
    this.plSeen,
    this.pcs,
    this.l,
    this.w,
    this.h,
    this.kg,
    this.cartonSource,
    this.cartonBy = const [],
    this.ink = const PcPenInk(),
    this.weightG,
    this.sizeText,
    this.sourceUrl,
    this.cases = const [],
    this.catalogs = const [],
  });

  final Good good;
  final GoodsKind? kind;
  final int? plSeen;
  final int? pcs;
  final double? l, w, h, kg;
  final String? cartonSource;

  /// What each supplier sends it in (0319).
  final List<PcSupplierCarton> cartonBy;

  /// Its ink, when it is a pen (0320).
  final PcPenInk ink;
  final double? weightG;
  final String? sizeText, sourceUrl;
  final List<({int caseId, int? orderId, String? orderNo, String? supplier, DateTime? madeOn, int? qty})> cases;
  final List<({String name, String? maker, int? page, String? url})> catalogs;

  factory GoodsDetail.fromJson(Map<String, dynamic> j) {
    final c = (j['carton'] is Map ? j['carton'] as Map : const {}).cast<String, dynamic>();
    final n = (j['known'] is Map ? j['known'] as Map : const {}).cast<String, dynamic>();
    final dims = [for (final k in ['width_mm', 'depth_mm', 'height_mm']) _d(n[k])];
    return GoodsDetail(
      good: Good.fromJson({...j, 'cases': _list(j['cases']).length}),
      kind: j['kind'] is Map ? GoodsKind.fromJson((j['kind'] as Map).cast()) : null,
      plSeen: _i(j['pl_seen']),
      pcs: _i(c['pcs']),
      l: _d(c['l']),
      w: _d(c['w']),
      h: _d(c['h']),
      kg: _d(c['kg']),
      cartonSource: _s(c['source']),
      cartonBy: pcSupplierCartons(j['carton_by']),
      ink: j['ink'] is Map ? PcPenInk.fromJson((j['ink'] as Map).cast<String, dynamic>()) : const PcPenInk(),
      weightG: _d(n['weight_g']),
      sizeText: _s(n['size_text']) ?? (dims.contains(null) ? null : '${dims.map((e) => e!.toStringAsFixed(0)).join('×')} mm'),
      sourceUrl: _s(n['source_url']),
      cases: [
        for (final e in _list(j['cases']))
          (
            caseId: _i(e['case_id']) ?? 0,
            orderId: _i(e['order_id']),
            orderNo: _s(e['order_no']),
            supplier: _s(e['supplier']),
            madeOn: DateTime.tryParse('${e['made_on']}'),
            qty: _i(e['qty']),
          ),
      ],
      catalogs: [
        for (final e in _list(j['catalogs']))
          (name: _s(e['name']) ?? _s(e['maker']) ?? '—', maker: _s(e['maker']), page: _i(e['page']), url: _s(e['url'])),
      ],
    );
  }
}
