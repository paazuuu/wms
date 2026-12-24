// 箱ごとのPL: the packing list as ours have always been written — a row to
// each carton, the products of a mixed one under it — made from the lines
// packed and what is known of each product's carton. The pallets are our own
// affair (which carton stands where): the cartons are the same whichever
// pallet the goods are on, and no pallet is on the paper.

import 'dart:math';

import '../../procurement/domain/carton.dart';
import '../../procurement/domain/procurement.dart';
import 'pallet_load.dart';

/// Why a carton is to be looked at.
enum HousePlFlag {
  /// A carton of one product, not full.
  part,

  /// What was left of several products, put together.
  mixed,

  /// Its pieces to a carton not known: the cartons are not counted.
  noPcs,

  /// Its size not known: the volume by the like 品番s (0320).
  noSize,

  /// The carton of another of its series.
  family,

  /// The AI's estimate.
  estimate,
}

class HousePlItem {
  const HousePlItem({required this.line, required this.qty, this.nw, this.key = '', this.of = const []});

  /// The product as the cartons are counted, and all the lines packed of it
  /// (of any order, on any pallet).
  final String key;
  final List<PcPackLine> of;

  final PcPackLine line;
  final int qty;

  /// The goods alone (kg); null: not known.
  final double? nw;
}

class HousePlBox {
  const HousePlBox({required this.no, required this.items, required this.m3, required this.estKg, this.count = 1, this.size, this.kg, this.flags = const {}});

  /// Its 箱番号; null when the cartons cannot be counted.
  final int? no;
  final List<HousePlItem> items;

  /// The cartons it is: 1, or as many as reckoned when not counted.
  final int count;

  /// L × W × H, in centimetres.
  final (double, double, double)? size;

  /// Its volume: by its size, else reckoned ([size] null).
  final double m3;

  /// The carton's weight with what is in it; [estKg]: that, or a stand-in.
  final double? kg;
  final double estKg;
  final Set<HousePlFlag> flags;

  double? get nw => items.any((i) => i.nw == null) ? null : items.fold<double>(0, (a, i) => a + i.nw!);
}

class HousePl {
  const HousePl({required this.boxes, this.noPcs = const [], this.noSize = const [], this.noWeight = const [], this.noEnglish = const []});

  final List<HousePlBox> boxes;

  /// The products whose carton, its size, weight or Description is not
  /// known (once each).
  final List<PcPackLine> noPcs, noSize, noWeight, noEnglish;

  /// The cartons numbered, and with those only reckoned.
  int get cartons => boxes.where((b) => b.no != null).length;
  int get allCartons => boxes.fold(0, (a, b) => a + b.count);
  int get qty => boxes.fold(0, (a, b) => a + b.items.fold(0, (c, i) => c + i.qty));

  /// In all: the goods, the cartons, the volume; what is not known reckoned.
  double get nw => boxes.fold(0, (a, b) => a + b.items.fold(0, (c, i) => c + (i.nw ?? 0)));

  /// Only the cartons whose weight is known (what the papers add up).
  double get gw => boxes.fold(0, (a, b) => a + (b.kg ?? 0));
  double get kg => boxes.fold(0, (a, b) => a + b.estKg);
  double get m3 => boxes.fold(0, (a, b) => a + b.m3);

  bool get counted => boxes.every((b) => b.no != null);
  bool get weighed => boxes.every((b) => b.kg != null);
  bool get sized => boxes.every((b) => b.size != null);
}

typedef _Rest = ({String key, PcPackLine line, int qty, PcCarton c, Set<HousePlFlag> flags});

/// The cartons of [lines]: each product's full cartons first, then what is
/// left over put together in as few cartons as hold it (by volume; heavier
/// than [maxKg] is not put together). Goods of different 識別コード are never
/// in one carton.
HousePl housePl(List<PcPackLine> lines, Map<String, PcCarton> facts, {double boardKgM2 = 0.65, double maxKg = 25}) {
  final set = PcPalletSettings(boardKgM2: boardKgM2);
  final boxes = <HousePlBox>[];
  final byKey = {for (final e in facts.entries) pcCodeKey(e.key) ?? e.key: e.value};
  final noPcs = <String, PcPackLine>{}, noSize = <String, PcPackLine>{};
  final noWeight = <String, PcPackLine>{}, noEnglish = <String, PcPackLine>{};
  String keyOf(PcPackLine x) => pcCodeKey(x.productCode) ?? x.janCode ?? x.label;
  // As its supplier sends it (0319).
  PcCarton? cartonOf(PcPackLine x) => byKey[keyOf(x)]?.forSupplier(x.supplierId, x.supplierName);
  double tare(PcCarton c) => pcCartonTare(c, boardKgM2);

  /// What [qty] of it weighs, without the carton.
  double? goods(PcPackLine x, PcCarton? c, int qty) {
    if (x.unitWeightG != null) return x.unitWeightG! * qty / 1000;
    if (c?.kg == null || (c!.pcs ?? 0) <= 0) return null;
    final net = c.kg! - tare(c);
    return net <= 0 ? null : net * qty / c.pcs!;
  }

  double r2(double v) => (v * 100).roundToDouble() / 100;
  double r3(double v) => (v * 1000).roundToDouble() / 1000;
  (double, double, double)? sizeOf(PcCarton c) => c.sized ? (c.l!, c.w!, c.h!) : null;

  // The numbers are the same whichever pallet the goods are on, and once
  // saved and opened again: by case and line, not as they were packed.
  final sorted = [...lines]..sort((a, b) => switch (a.caseNo.compareTo(b.caseNo)) { 0 => a.lineId.compareTo(b.lineId), final d => d });
  var no = 0;
  for (final cls in {for (final x in sorted) (x.classCode ?? '').toUpperCase()}) {
    // One product to a group: the same one of two orders is packed together,
    // unless its suppliers send it in different cartons.
    final groups = <String, (PcPackLine, int)>{};
    final of = <String, List<PcPackLine>>{};
    HousePlItem item(PcPackLine x, PcCarton? c, int qty, String k) => HousePlItem(
        line: x, qty: qty, nw: switch (goods(x, c, qty)) { final g? => r3(g), _ => null }, key: '$cls|$k', of: of[k]!);
    for (final x in sorted.where((e) => (e.classCode ?? '').toUpperCase() == cls && e.qty > 0)) {
      final c = cartonOf(x);
      final k = c?.of == null ? keyOf(x) : '${keyOf(x)}|${c!.pcs}|${c.l}|${c.w}|${c.h}';
      final had = groups[k];
      groups[k] = (had?.$1 ?? x, (had?.$2 ?? 0) + x.qty);
      (of[k] ??= []).add(x);
    }
    final rest = <_Rest>[];
    for (final e in groups.entries) {
      final (x, qty) = e.value;
      if ((x.nameEn ?? '').trim().isEmpty) noEnglish.putIfAbsent(e.key, () => x);
      final c = cartonOf(x);
      if (goods(x, c, 1) == null) noWeight.putIfAbsent(e.key, () => x);
      if (c == null || (c.pcs ?? 0) <= 0) {
        noPcs.putIfAbsent(e.key, () => x);
        final est = pcLineLoad(qty, weightG: x.unitWeightG, carton: c, set: set);
        boxes.add(HousePlBox(
            no: null, count: est.cartons, items: [item(x, c, qty, e.key)], m3: est.m3, estKg: est.kg, flags: const {HousePlFlag.noPcs}));
        continue;
      }
      if (!c.sized) noSize.putIfAbsent(e.key, () => x);
      final flags = {
        if (!c.sized) HousePlFlag.noSize,
        if (c.family) HousePlFlag.family,
        if (c.sized && c.dimsFrom == PcCartonFrom.estimate) HousePlFlag.estimate,
      };
      // A full carton weighed before is as it was weighed; its goods are
      // then no more than that without the carton.
      final full = c.kg ?? switch (goods(x, c, c.pcs!)) { final g? => r2(g + tare(c)), _ => null };
      var one = item(x, c, c.pcs!, e.key);
      if (full != null && one.nw != null && one.nw! >= full) {
        one = HousePlItem(line: x, qty: c.pcs!, nw: r3(max(0, full - tare(c))), key: one.key, of: one.of);
      }
      for (var i = 0; i < qty ~/ c.pcs!; i++) {
        boxes.add(HousePlBox(
            no: ++no,
            items: [one],
            size: sizeOf(c),
            m3: pcCartonM3(c),
            kg: full,
            estKg: full ?? pcLineLoad(c.pcs!, carton: c, set: set).kg,
            flags: flags));
      }
      if (qty % c.pcs! > 0) rest.add((key: e.key, line: x, qty: qty % c.pcs!, c: c, flags: flags));
    }
    double takes(_Rest r) => pcCartonM3(r.c) * r.qty / r.c.pcs!;
    rest.sort((a, b) => switch (takes(b).compareTo(takes(a))) { 0 => a.key.compareTo(b.key), final d => d });
    final bins = <List<_Rest>>[];
    double room(List<_Rest> b) => b.map((r) => pcCartonM3(r.c)).reduce(max);
    double weight(List<_Rest> b) => b.fold(0.0, (a, r) => a + (goods(r.line, r.c, r.qty) ?? 0));
    for (final r in rest) {
      final to = bins.where((b) {
        final all = [...b, r];
        return all.fold(0.0, (a, x) => a + takes(x)) <= room(all) && weight(all) <= maxKg;
      }).firstOrNull;
      to == null ? bins.add([r]) : to.add(r);
    }
    for (final b in bins) {
      final big = b.reduce((a, x) => pcCartonM3(x.c) > pcCartonM3(a.c) ? x : a).c;
      final known = b.every((r) => goods(r.line, r.c, r.qty) != null);
      final kg = r2(weight(b) + tare(big));
      boxes.add(HousePlBox(
        no: ++no,
        items: [for (final r in b) item(r.line, r.c, r.qty, r.key)],
        size: sizeOf(big),
        m3: pcCartonM3(big),
        kg: known ? kg : null,
        estKg: known ? kg : max(kg, 5),
        flags: {b.length > 1 ? HousePlFlag.mixed : HousePlFlag.part, for (final r in b) ...r.flags},
      ));
    }
  }
  return HousePl(
      boxes: boxes,
      noPcs: noPcs.values.toList(),
      noSize: noSize.values.toList(),
      noWeight: noWeight.values.toList(),
      noEnglish: noEnglish.values.toList());
}
