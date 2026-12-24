// 自社書式のPL (箱ごと): the packing list as ours have always been written —
// a row to each carton (箱番号), the products of a mixed one under it — made
// from the pallets' lines and what is known of each product's carton.

import '../../procurement/domain/carton.dart';
import '../../procurement/domain/procurement.dart';

/// Why a carton is to be looked at.
enum HousePlFlag {
  /// A carton of one product, not full.
  part,

  /// What was left of several products, put together.
  mixed,

  /// Its pieces to a carton not known: the cartons are not counted.
  noPcs,

  /// The carton of another of its series.
  family,

  /// The AI's estimate.
  estimate,
}

class HousePlItem {
  const HousePlItem({required this.line, required this.qty});

  final PcPackLine line;
  final int qty;
}

class HousePlBox {
  const HousePlBox({required this.no, required this.pallet, required this.items, this.size, this.kg, this.flags = const {}});

  /// Its 箱番号; null when the cartons cannot be counted.
  final int? no;
  final int pallet;
  final List<HousePlItem> items;

  /// L × W × H, in centimetres.
  final (double, double, double)? size;

  /// The carton's weight with what is in it.
  final double? kg;
  final Set<HousePlFlag> flags;

  double? get m3 => size == null ? null : size!.$1 * size!.$2 * size!.$3 / 1000000;
}

class HousePl {
  const HousePl({required this.boxes, this.noPcs = const [], this.noWeight = const [], this.noEnglish = const []});

  final List<HousePlBox> boxes;

  /// The products whose carton, weight or Description is not known (once
  /// each).
  final List<PcPackLine> noPcs, noWeight, noEnglish;

  int get cartons => boxes.where((b) => b.no != null).length;
  int get qty => boxes.fold(0, (a, b) => a + b.items.fold(0, (c, i) => c + i.qty));
}

/// The cartons of [lines]: pallet by pallet, each product's full cartons
/// first, then what is left over put together in as few cartons as hold it
/// (by volume; heavier than [maxKg] is not put together).
HousePl housePl(List<PcPackLine> lines, Map<String, PcCarton> facts, {double boardKgM2 = 0.65, double maxKg = 25}) {
  final boxes = <HousePlBox>[];
  final byKey = {for (final e in facts.entries) pcCodeKey(e.key) ?? e.key: e.value};
  final noPcs = <String, PcPackLine>{}, noWeight = <String, PcPackLine>{}, noEnglish = <String, PcPackLine>{};
  String keyOf(PcPackLine x) => pcCodeKey(x.productCode) ?? x.janCode ?? x.label;
  // As its supplier sends it (0319).
  PcCarton? cartonOf(PcPackLine x) => byKey[keyOf(x)]?.forSupplier(x.supplierId, x.supplierName);
  double tare(PcCarton c) => (c.tare ?? pcTareEstimate(c.l!, c.w!, c.h!, boardKgM2)) + (c.packing ?? 0);

  /// What [qty] of it weighs, without the carton.
  double? goods(PcPackLine x, PcCarton c, int qty) {
    if (x.unitWeightG != null) return x.unitWeightG! * qty / 1000;
    if (c.kg == null) return null;
    final net = c.kg! - tare(c);
    return net <= 0 ? null : net * qty / c.pcs!;
  }

  double r2(double v) => (v * 100).roundToDouble() / 100;
  var no = 0;
  final pallets = {for (final x in lines) x.pallet}.toList()..sort();
  for (final p in pallets) {
    // One product to a group: the same one of two orders is packed together,
    // unless its suppliers send it in different cartons.
    final groups = <String, (PcPackLine, int)>{};
    for (final x in lines.where((e) => e.pallet == p && e.qty > 0)) {
      final c = cartonOf(x);
      final k = c?.of == null ? keyOf(x) : '${keyOf(x)}|${c!.pcs}|${c.l}|${c.w}|${c.h}';
      final had = groups[k];
      groups[k] = (had?.$1 ?? x, (had?.$2 ?? 0) + x.qty);
    }
    final rest = <({PcPackLine line, int qty, PcCarton c, Set<HousePlFlag> flags})>[];
    for (final e in groups.entries) {
      final (x, qty) = e.value;
      if ((x.nameEn ?? '').trim().isEmpty) noEnglish.putIfAbsent(e.key, () => x);
      final c = cartonOf(x);
      if (c == null || !c.sized || c.pcs! <= 0) {
        noPcs.putIfAbsent(e.key, () => x);
        if (x.unitWeightG == null) noWeight.putIfAbsent(e.key, () => x);
        boxes.add(HousePlBox(no: null, pallet: p, items: [HousePlItem(line: x, qty: qty)], flags: const {HousePlFlag.noPcs}));
        continue;
      }
      final flags = {
        if (c.family) HousePlFlag.family,
        if (c.dimsFrom == PcCartonFrom.estimate) HousePlFlag.estimate,
      };
      if (goods(x, c, 1) == null) noWeight.putIfAbsent(e.key, () => x);
      // A full carton weighed before is as it was weighed.
      final full = c.kg ?? switch (goods(x, c, c.pcs!)) { final g? => r2(g + tare(c)), _ => null };
      for (var i = 0; i < qty ~/ c.pcs!; i++) {
        boxes.add(HousePlBox(
            no: ++no, pallet: p, items: [HousePlItem(line: x, qty: c.pcs!)], size: (c.l!, c.w!, c.h!), kg: full, flags: flags));
      }
      if (qty % c.pcs! > 0) rest.add((line: x, qty: qty % c.pcs!, c: c, flags: flags));
    }
    double vol(PcCarton c) => c.l! * c.w! * c.h!;
    double takes(({PcPackLine line, int qty, PcCarton c, Set<HousePlFlag> flags}) r) => vol(r.c) * r.qty / r.c.pcs!;
    rest.sort((a, b) => takes(b).compareTo(takes(a)));
    final bins = <List<({PcPackLine line, int qty, PcCarton c, Set<HousePlFlag> flags})>>[];
    double room(List<({PcPackLine line, int qty, PcCarton c, Set<HousePlFlag> flags})> b) =>
        b.map((r) => vol(r.c)).reduce((a, x) => a > x ? a : x);
    double weight(List<({PcPackLine line, int qty, PcCarton c, Set<HousePlFlag> flags})> b) =>
        b.fold(0.0, (a, r) => a + (goods(r.line, r.c, r.qty) ?? 0));
    for (final r in rest) {
      final to = bins.where((b) {
        final all = [...b, r];
        return all.fold(0.0, (a, x) => a + takes(x)) <= room(all) && weight(all) <= maxKg;
      }).firstOrNull;
      to == null ? bins.add([r]) : to.add(r);
    }
    for (final b in bins) {
      final big = b.reduce((a, x) => vol(x.c) > vol(a.c) ? x : a).c;
      final known = b.every((r) => goods(r.line, r.c, r.qty) != null);
      boxes.add(HousePlBox(
        no: ++no,
        pallet: p,
        items: [for (final r in b) HousePlItem(line: r.line, qty: r.qty)],
        size: (big.l!, big.w!, big.h!),
        kg: known ? r2(weight(b) + tare(big)) : null,
        flags: {b.length > 1 ? HousePlFlag.mixed : HousePlFlag.part, for (final r in b) ...r.flags},
      ));
    }
  }
  return HousePl(
      boxes: boxes, noPcs: noPcs.values.toList(), noWeight: noWeight.values.toList(), noEnglish: noEnglish.values.toList());
}
