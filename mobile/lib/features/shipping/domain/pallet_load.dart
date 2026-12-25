import 'dart:math';

import '../../procurement/data/shipment_docs.dart' show cartonCm;
import '../../procurement/domain/carton.dart';
import '../../procurement/domain/procurement.dart';

/// What is on a pallet, reckoned as it stands (0318): moved, taken off or
/// the count changed, it is reckoned again. The same way the packing AI does
/// (pallet_plan.ts): a line weighs one piece × its count + its cartons and
/// their packing; one piece not known, by the carton's weight; nothing
/// known, by a typical carton.

/// How a line's weight was found.
enum PcLoadFrom { piece, carton, typical }

/// A typical carton of the past packing lists.
const _typicalM3 = 0.03, _typicalPcs = 200, _typicalKg = 5.0;

double _r1(double v) => (v * 10).roundToDouble() / 10;

typedef PcLineLoad = ({int cartons, double kg, double m3, PcLoadFrom from});

/// A full carton's volume (m³): its size; not known, by the like 品番s
/// (0320); else a typical one's.
double pcCartonM3(PcCarton c) =>
    c.sized ? c.l! * c.w! * c.h! / 1e6 : (c.m3Pc != null && (c.pcs ?? 0) > 0 ? c.m3Pc! * c.pcs! : _typicalM3);

/// An empty carton with its packing (kg).
double pcCartonTare(PcCarton c, double boardKgM2) =>
    (c.tare ?? (c.sized ? pcTareEstimate(c.l!, c.w!, c.h!, boardKgM2) : pcTareEstimate(40, 30, 25, boardKgM2))) + (c.packing ?? 0);

PcLineLoad pcLineLoad(int qty, {double? weightG, PcCarton? carton, required PcPalletSettings set}) {
  final c = carton;
  if (qty > 0 && c != null && (c.pcs ?? 0) > 0) {
    final n = (qty / c.pcs!).ceil();
    final empty = pcCartonTare(c, set.boardKgM2);
    final m3 = n * pcCartonM3(c);
    if (weightG != null) return (cartons: n, kg: qty * weightG / 1000 + n * empty, m3: m3, from: PcLoadFrom.piece);
    if (c.kg != null) {
      final kg = qty / c.pcs! * max(0.0, c.kg! - empty) + n * min(c.kg!, empty);
      return (cartons: n, kg: kg, m3: m3, from: PcLoadFrom.carton);
    }
    return (cartons: n, kg: n * _typicalKg, m3: m3, from: PcLoadFrom.typical);
  }
  // Its volume by the like 品番s, when there are any.
  final m3 = c?.m3Pc == null ? null : qty * c!.m3Pc!;
  final by = m3 == null ? null : max(1, (m3 / _typicalM3).ceil());
  if (weightG != null && weightG > 0) {
    final goods = qty * weightG / 1000;
    final n = by ?? max(1, (goods / _typicalKg).ceil());
    return (cartons: n, kg: goods + n * pcTareEstimate(40, 30, 25, set.boardKgM2), m3: m3 ?? n * _typicalM3, from: PcLoadFrom.piece);
  }
  final n = by ?? max(1, (qty / _typicalPcs).ceil());
  return (cartons: n, kg: n * _typicalKg, m3: m3 ?? n * _typicalM3, from: PcLoadFrom.typical);
}

class PcPalletLoad {
  const PcPalletLoad({this.cartons = 0, this.loadKg = 0, this.baseKg = 0, this.m3 = 0, this.heightCm = 0, this.byCarton = 0, this.typical = 0, this.over = const []});

  final int cartons;

  /// The goods in their cartons, and the pallet with its wrap (kg).
  final double loadKg, baseKg;
  final double m3;

  /// With the pallet, cartons stacked.
  final int heightCm;

  /// Products weighed by the carton's estimate, and by a typical carton.
  final int byCarton, typical;

  /// The cartons (their numbers; null: not numbered) longer or wider than
  /// the pallet: they stick out of it.
  final List<int?> over;

  double get kg => _r1(loadKg + baseKg);
}

/// The pallet and its wrap: nothing for a carton sent as it is (a size well
/// under a pallet's).
double pcPalletBaseKg(String? size, PcPalletSettings set) {
  final (l, w, _) = cartonCm(size);
  if (l != null && w != null && max(l, w) < 80) return 0;
  return _r1(set.palletKg + set.wrapKg);
}

/// The pallet's length and width (cm): as written; not written, or not yet
/// all of it (「1200×1」), the usual one.
(double, double) pcPalletDims(String? size, PcPalletSettings set) {
  final (l, w, _) = cartonCm(size);
  if (l == null || w == null || (max(l, w) >= 80 && min(l, w) < 40)) return (set.baseLCm, set.baseWCm);
  return (l, w);
}

/// How much of the space cartons usually fill: for what is not stacked one
/// by one (pallet_stack.dart), as pallet_plan.ts does.
const _fill = 0.72;

/// How high [m3] of cartons stands on the pallet by their volume alone,
/// with the pallet (cm).
int pcPalletHeight(double m3, String? size, PcPalletSettings set) {
  final (l, w) = pcPalletDims(size, set);
  final area = l * w / 1e4;
  return (set.deckCm + (area <= 0 ? 0 : m3 / (area * _fill) * 100)).round();
}

PcPalletLoad pcPalletLoad(Iterable<PcPackLine> lines, String? size, Map<String, PcCarton> cartons, PcPalletSettings set) {
  var n = 0, byCarton = 0, typical = 0;
  var kg = 0.0, m3 = 0.0;
  for (final e in lines) {
    final x = pcLineLoad(e.qty, weightG: e.unitWeightG, carton: pcCartonOf(cartons, e.productCode, supplierId: e.supplierId, supplier: e.supplierName), set: set);
    n += x.cartons;
    kg += x.kg;
    m3 += x.m3;
    if (x.from == PcLoadFrom.carton) byCarton++;
    if (x.from == PcLoadFrom.typical) typical++;
  }
  return PcPalletLoad(
    cartons: n,
    loadKg: _r1(kg),
    baseKg: pcPalletBaseKg(size, set),
    m3: m3,
    heightCm: pcPalletHeight(m3, size, set),
    byCarton: byCarton,
    typical: typical,
  );
}
