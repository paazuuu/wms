// 箱の実績と梱包の設定 (0289–0291): what is known of a product's carton
// — pieces in it (入数), its size, the empty carton (ダンボールだけ) and its
// packing (梱包材, only some) — and the pallet packed for. A carton weighs
// one piece (the knowledge) × 入数 + the empty carton + its packing.

double? _d(Object? v) => v is num ? v.toDouble() : double.tryParse('${v ?? ''}');
int? _i(Object? v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}');
String? _s(Object? v) => v == null || '$v'.trim().isEmpty ? null : '$v'.trim();

/// Where a part of a carton came from: pl (past packing lists), web (the
/// maker's catalog or site, found in the 下調べ), measured (put in here),
/// pl_ratio (an old list's weight split by ratio: for reference),
/// estimate (the AI's estimate when nothing was found: 0292).
enum PcCartonFrom { pl, web, measured, plRatio, estimate, none }

PcCartonFrom pcCartonFrom(Object? v) => switch ('$v') {
      'pl' => PcCartonFrom.pl,
      'web' => PcCartonFrom.web,
      'measured' => PcCartonFrom.measured,
      'pl_ratio' => PcCartonFrom.plRatio,
      'estimate' => PcCartonFrom.estimate,
      _ => PcCartonFrom.none,
    };

/// Looked for (0291–0292): found on the web, and estimated by the AI where
/// nothing was found.
typedef PcCartonLookup = ({int found, int estimated});

/// What one supplier usually sends a product in (0319): the 入数 and size
/// seen in the most of its cartons, or put in by hand for it. With no
/// supplier: seen on a packing list that does not say whose it was.
class PcSupplierCarton {
  const PcSupplierCarton({this.supplierId, this.supplier, this.pcs, this.l, this.w, this.h, this.kg, this.cartons = 1, this.last,
      this.typed = false, this.others = const []});

  factory PcSupplierCarton.fromJson(Map<String, dynamic> j) => PcSupplierCarton(
        supplierId: _i(j['supplier_id']),
        supplier: _s(j['supplier']),
        pcs: _i(j['pcs']),
        l: _d(j['l']),
        w: _d(j['w']),
        h: _d(j['h']),
        kg: _d(j['kg']),
        cartons: _i(j['cartons']) ?? 1,
        last: DateTime.tryParse('${j['last'] ?? ''}'),
        typed: j['typed'] == true,
        others: pcSupplierCartons(j['others']),
      );

  final int? supplierId;
  final String? supplier;
  final int? pcs;
  final double? l, w, h, kg;

  /// The cartons seen, and when last.
  final int cartons;
  final DateTime? last;

  /// Put in by hand for this supplier.
  final bool typed;

  /// The other cartons it has come in.
  final List<PcSupplierCarton> others;

  bool get hasSize => l != null && w != null && h != null;

  /// 36×32×30.
  String? get size {
    String n(double v) => v == v.roundToDouble() ? '${v.toInt()}' : '$v';
    return hasSize ? '${n(l!)}×${n(w!)}×${n(h!)}' : null;
  }

  /// The same carton but for how it was measured: the 入数 the same, and
  /// each side within 3 cm, whichever way it was laid.
  bool alike(PcSupplierCarton o) {
    if (pcs != null && o.pcs != null && pcs != o.pcs) return false;
    if (!hasSize || !o.hasSize) return true;
    final a = [l!, w!, h!]..sort(), b = [o.l!, o.w!, o.h!]..sort();
    return [0, 1, 2].every((i) => (a[i] - b[i]).abs() <= 3);
  }
}

List<PcSupplierCarton> pcSupplierCartons(Object? v) =>
    [for (final e in v is List ? v : const []) if (e is Map) PcSupplierCarton.fromJson(e.cast<String, dynamic>())];

/// Whether the suppliers of [by] send it in different cartons.
bool pcCartonsDiffer(List<PcSupplierCarton> by) => by.skip(1).any((x) => !x.alike(by.first));

/// The carton of a product as its supplier sends it (its own when nothing
/// is known of that supplier's).
PcCarton? pcCartonOf(Map<String, PcCarton> facts, String? code, {int? supplierId, String? supplier}) =>
    facts[(code ?? '').trim()]?.forSupplier(supplierId, supplier);

class PcCarton {
  const PcCarton({
    this.pcs,
    this.l,
    this.w,
    this.h,
    this.kg,
    this.kgFrom = PcCartonFrom.none,
    this.tare,
    this.tareFrom = PcCartonFrom.none,
    this.packing,
    this.dimsFrom = PcCartonFrom.none,
    this.family = false,
    this.note,
    this.by = const [],
    this.of,
    this.m3Pc,
    this.m3Like,
  });

  factory PcCarton.fromJson(Map<String, dynamic> j) => PcCarton(
        pcs: _i(j['pcs']),
        l: _d(j['l']),
        w: _d(j['w']),
        h: _d(j['h']),
        kg: _d(j['kg']),
        kgFrom: pcCartonFrom(j['kg_from']),
        tare: _d(j['tare']),
        tareFrom: pcCartonFrom(j['tare_from']),
        packing: _d(j['packing']),
        dimsFrom: pcCartonFrom(j['dims_from']),
        family: _s(j['match']) == 'family',
        note: _s(j['note']),
        by: pcSupplierCartons(j['by']),
        m3Pc: _d(j['m3_pc']),
        m3Like: _s(j['m3_like']),
      );

  final int? pcs;
  final double? l, w, h;
  final double? kg;
  final PcCartonFrom kgFrom;

  /// The empty carton (ダンボールだけ), kg; null: estimated from its size.
  final double? tare;
  final PcCartonFrom tareFrom;

  /// Its packing material (梱包材), kg; null: none.
  final double? packing;
  final PcCartonFrom dimsFrom;

  /// Known only for another of the same series.
  final bool family;

  /// Why (the AI's reason for an estimate).
  final String? note;

  /// What each supplier sends it in (0319), and the one these figures are of.
  final List<PcSupplierCarton> by;
  final PcSupplierCarton? of;

  /// Its size not known: the volume (m³) a piece of the products with a
  /// like 品番 takes in its carton, and one of them (0320).
  final double? m3Pc;
  final String? m3Like;

  bool get sized => pcs != null && l != null && w != null && h != null;

  /// As this supplier sends it: its 入数, size and weight where they are
  /// known; the rest (the empty carton, its packing) as it is.
  PcCarton forSupplier(int? id, String? name) {
    final x = by
        .where((e) => id != null && e.supplierId == id || e.supplierId == null && e.supplier != null && e.supplier == name)
        .firstOrNull;
    if (x == null || x.pcs == null || (!x.hasSize && x.pcs != pcs)) return this;
    final from = x.typed ? PcCartonFrom.measured : PcCartonFrom.pl;
    return PcCarton(
      pcs: x.pcs,
      l: x.hasSize ? x.l : l,
      w: x.hasSize ? x.w : w,
      h: x.hasSize ? x.h : h,
      kg: x.kg ?? (x.pcs == pcs ? kg : null),
      kgFrom: x.kg != null ? from : (x.pcs == pcs ? kgFrom : PcCartonFrom.none),
      tare: tare,
      tareFrom: tareFrom,
      packing: packing,
      dimsFrom: x.hasSize ? from : dimsFrom,
      note: x.hasSize ? null : note,
      by: by,
      of: x,
      m3Pc: m3Pc,
      m3Like: m3Like,
    );
  }
}

/// An empty carton's weight from its size (cm): the board of a regular
/// carton × the board's weight per m² (as the packing AI estimates it).
double pcTareEstimate(double l, double w, double h, double boardKgM2) =>
    (((2 * l + 2 * w + 3) * (h + w)) / 10000 * boardKgM2 * 100).roundToDouble() / 100;

String _mm(double cm) {
  final v = (cm * 10).round();
  return '$v';
}

/// A pallet's size registered (0317): its length and width (cm), its own
/// weight, and a name when given one.
class PcPalletSize {
  const PcPalletSize({required this.lCm, required this.wCm, this.kg, this.name});

  final double lCm, wCm;
  final double? kg;
  final String? name;

  /// As written on a pallet: 1100×1100mm; with a height, 1100×1100×1400mm.
  String get label => '${_mm(lCm)}×${_mm(wCm)}mm';
  String withHeight(num hCm) => '${_mm(lCm)}×${_mm(wCm)}×${_mm(hCm.toDouble())}mm';

  bool same(double l, double w) => l == lCm && w == wCm;

  static PcPalletSize? read(Object? v) {
    if (v is! Map) return null;
    final (l, w) = (_d(v['l_cm']), _d(v['w_cm']));
    return l == null || w == null ? null : PcPalletSize(lCm: l, wCm: w, kg: _d(v['kg']), name: _s(v['name']));
  }

  Map<String, dynamic> toJson() => {'l_cm': lCm, 'w_cm': wCm, if (kg != null) 'kg': kg, if (name != null) 'name': name};
}

/// A kind of carton registered (carton_types, 0115): its size (cm) and the
/// empty carton's weight (kg; null: estimated from the size).
class PcCartonType {
  const PcCartonType({this.id, required this.name, this.l, this.w, this.h, this.tare, this.packing, this.raw = const {}});

  factory PcCartonType.fromJson(Map<String, dynamic> j) {
    double? kg(Object? g) => (_d(g) ?? 0) <= 0 ? null : _d(g)! / 1000;
    return PcCartonType(
      id: _i(j['id']),
      name: _s(j['name']) ?? '',
      l: _d(j['length_cm']),
      w: _d(j['width_cm']),
      h: _d(j['height_cm']),
      tare: kg(j['empty_weight_g']),
      packing: kg(j['packing_material_g']),
      raw: j,
    );
  }

  final int? id;
  final String name;
  final double? l, w, h, tare, packing;

  /// As read: what is not shown here (the load, the order) is kept.
  final Map<String, dynamic> raw;

  /// What save_carton_type takes; [active] false: no longer offered.
  Map<String, dynamic> toJson({bool active = true}) => {
        ...raw,
        'id': id,
        'name': name,
        'length_cm': l,
        'width_cm': w,
        'height_cm': h,
        'empty_weight_g': tare == null ? 0 : (tare! * 1000).round(),
        'packing_material_g': packing == null ? 0 : (packing! * 1000).round(),
        'status': active ? 'active' : 'inactive',
      };
}

/// The pallet and packing settings (pc_settings 'pallet').
class PcPalletSettings {
  const PcPalletSettings({
    this.maxHeightCm = 140,
    this.baseLCm = 110,
    this.baseWCm = 110,
    this.deckCm = 15,
    this.maxKg = 800,
    this.palletKg = 2,
    this.wrapKg = 0.5,
    this.packingKg = 0.1,
    this.boardKgM2 = 0.65,
    this.sizes = const [],
    this.mixCodes = true,
  });

  factory PcPalletSettings.fromJson(Object? v) {
    final j = (v is Map ? v : const {}).cast<String, dynamic>();
    const d = PcPalletSettings();
    return PcPalletSettings(
      maxHeightCm: _d(j['max_height_cm']) ?? d.maxHeightCm,
      baseLCm: _d(j['base_l_cm']) ?? d.baseLCm,
      baseWCm: _d(j['base_w_cm']) ?? d.baseWCm,
      deckCm: _d(j['deck_cm']) ?? d.deckCm,
      maxKg: _d(j['max_kg']) ?? d.maxKg,
      palletKg: _d(j['pallet_kg']) ?? d.palletKg,
      wrapKg: _d(j['wrap_kg']) ?? d.wrapKg,
      packingKg: _d(j['packing_kg']) ?? d.packingKg,
      boardKgM2: _d(j['board_kg_m2']) ?? d.boardKgM2,
      sizes: [for (final e in j['sizes'] is List ? j['sizes'] as List : const []) PcPalletSize.read(e)].whereType<PcPalletSize>().toList(),
      mixCodes: j['mix_codes'] != 'never',
    );
  }

  /// Goods of different 識別コード may share a pallet where all of two goes
  /// on one (0326); if not, they never do.
  final bool mixCodes;

  /// The sizes registered (0317), as kept.
  final List<PcPalletSize> sizes;

  /// The pallet used unless another is chosen: 1100×1100 mm at first.
  PcPalletSize get standard => PcPalletSize(
      lCm: baseLCm, wCm: baseWCm, kg: palletKg, name: sizes.where((s) => s.same(baseLCm, baseWCm)).firstOrNull?.name);

  /// All to choose from: the usual one first.
  List<PcPalletSize> get choices => [standard, for (final s in sizes) if (!s.same(baseLCm, baseWCm)) s];

  /// The height not to pass, with the pallet (cm).
  final double maxHeightCm;
  final double baseLCm, baseWCm, deckCm;

  /// The heaviest a pallet may be (kg).
  final double maxKg;

  /// The pallet itself, and its wrap and bands (kg, per pallet).
  final double palletKg, wrapKg;

  /// The packing material put in when a product needs it (kg per carton).
  final double packingKg;

  /// The board's weight per m², to estimate an empty carton.
  final double boardKgM2;

  Map<String, dynamic> toJson() => {
        'max_height_cm': maxHeightCm,
        'base_l_cm': baseLCm,
        'base_w_cm': baseWCm,
        'deck_cm': deckCm,
        'max_kg': maxKg,
        'pallet_kg': palletKg,
        'wrap_kg': wrapKg,
        'packing_kg': packingKg,
        'board_kg_m2': boardKgM2,
        'sizes': [for (final s in choices) s.toJson()],
        'mix_codes': mixCodes ? 'fit' : 'never',
      };
}

/// The ink of a pen, marker or refill (0320): customs count oil-based
/// ballpoint pens apart from the others.
class PcPenInk {
  const PcPenInk({this.applies = false, this.need = false, this.ink, this.how});

  factory PcPenInk.fromJson(Map<String, dynamic> j) =>
      PcPenInk(applies: j['applies'] == true, need: j['need'] == true, ink: _s(j['ink']), how: _s(j['how']));

  /// It has ink at all; it is asked which (not a refill).
  final bool applies, need;

  /// water, oil or other; null: not known.
  final String? ink;

  /// hand, pl (a past packing list), name (the words of its name), family.
  final String? how;

  bool get missing => need && ink == null;

  /// As the papers say it.
  String? get label => switch (ink) { 'water' => 'Water-based', 'oil' => 'Oil-based', 'other' => 'Other', _ => null };

  /// The Description on the INV: Ballpoint Pen (Oil-based).
  String over(String description) => need && (ink == 'water' || ink == 'oil') ? '$description ($label)' : description;
}
