// 3Dの積み付け: what the 3D page (web/stack3d) is told of the cartons, and
// what it says back. The page keeps nothing: a carton moved there goes to its
// pallet as when moved here, and where it stands is kept beside it.

import 'dart:math';

import '../../procurement/data/shipment_docs.dart' show cartonCm;
import '../../procurement/domain/carton.dart';
import '../../procurement/domain/procurement.dart';
import 'carton_place.dart';

/// Cartons only reckoned are several under one key; they stand together.
String _id(CartonPlace c, int n) => c.box.no == null ? '${c.key}~$n' : c.key;

/// The size of a carton whose own is not known: of the volume reckoned, in
/// the shape of a usual one (4 : 3 : 2.5).
(double, double, double) _guess(double m3) {
  final k = pow(max(m3, 0.001) * 1e6 / 30, 1 / 3).toDouble();
  double r(double v) => (v * 10).roundToDouble() / 10;
  return (r(4 * k), r(3 * k), r(2.5 * k));
}

/// Where each carton was put, while it is still on that pallet.
Map<String, List<num>> stackKept(Map<String, List<num>> at, List<CartonPlace> places) => {
      for (final c in places)
        for (var n = 0; n < c.box.count; n++)
          if (at[_id(c, n)] case final p? when p.first == c.pallet) _id(c, n): p,
    };

/// All the page needs to show [places].
Map<String, Object?> stackPlan({
  required List<CartonPlace> places,
  required List<PcPallet> pallets,
  required Map<String, List<num>> at,
  required PcPalletSettings set,
  required String name,
  required String lang,
  required bool dark,
  required bool edit,
  int? pallet,
}) {
  final kept = stackKept(at, places);
  return {
    'type': 'stack3d-plan',
    'name': name,
    'lang': lang,
    'dark': dark,
    'edit': edit,
    'pallet': pallet,
    'deck': set.deckCm,
    'maxH': set.maxHeightCm,
    'maxKg': set.maxKg,
    'usual': {'l': set.baseLCm, 'w': set.baseWCm},
    'pallets': [
      for (final p in pallets)
        if (cartonCm(p.size) case (final l, final w, _)) {'no': p.no, 'l': l ?? set.baseLCm, 'w': w ?? set.baseWCm},
    ],
    'cartons': [
      for (final c in places)
        for (var n = 0; n < c.box.count; n++)
          if (c.box.size ?? _guess(c.box.m3 / c.box.count) case (final l, final w, final h))
            {
              'id': _id(c, n),
              'group': c.box.no == null ? c.key : null,
              'no': c.box.no,
              'pallet': c.pallet,
              'l': l,
              'w': w,
              'h': h,
              'guess': c.box.size == null,
              'kg': c.box.estKg / c.box.count,
              'cls': (c.box.items.first.line.classCode ?? '').toUpperCase(),
              'items': [for (final i in c.box.items) {'name': i.line.label, 'qty': c.box.no == null ? (i.qty / c.box.count).round() : i.qty}],
              'at': kept[_id(c, n)]?.sublist(1),
            },
    ],
  };
}

typedef StackBack = ({Map<CartonPlace, int> to, Map<String, List<num>> at});

/// What the page put where: the cartons gone to another pallet, and where
/// each stands. Null when it is not of these cartons (they changed since).
StackBack? stackBack(Map<String, Object?> m, List<CartonPlace> places) {
  final at = <String, List<num>>{};
  for (final e in (m['at'] is Map ? m['at'] as Map : const {}).entries) {
    final v = e.value;
    if (v is! List || v.length != 5 || v.any((x) => x is! num || !x.isFinite)) return null;
    if ((v.first as num) < 1 || v.first != (v.first as num).toInt()) return null;
    at['${e.key}'] = [(v.first as num).toInt(), ...v.skip(1).cast<num>()];
  }
  final ids = {for (final c in places) for (var n = 0; n < c.box.count; n++) _id(c, n)};
  if (ids.isEmpty || ids.length != at.length || !at.keys.every(ids.contains)) return null;
  final to = <CartonPlace, int>{};
  for (final c in places) {
    final no = at[_id(c, 0)]!.first.toInt();
    for (var n = 1; n < c.box.count; n++) {
      if (at[_id(c, n)]!.first != no) return null;
    }
    if (no != c.pallet) to[c] = no;
  }
  return (to: to, at: at);
}
