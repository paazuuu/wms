// 3Dの積み付け: what the 3D page (web/stack3d) is told of the cartons, and
// what it says back. The page keeps nothing: a carton moved there goes to its
// pallet as when moved here, and where it stands is kept beside it.

import '../../procurement/domain/carton.dart';
import '../../procurement/domain/procurement.dart';
import 'carton_place.dart';
import 'pallet_load.dart';
import 'pallet_stack.dart';

/// All the page needs to show [places]. [saves]: the shipment can be saved
/// from there too.
Map<String, Object?> stackPlan({
  required List<CartonPlace> places,
  required List<PcPallet> pallets,
  required Map<String, List<num>> at,
  required PcPalletSettings set,
  required String name,
  required String lang,
  required bool dark,
  required bool edit,
  bool saves = false,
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
    'mixOk': set.mixCodes,
    'usual': {'l': set.baseLCm, 'w': set.baseWCm, 'size': set.standard.label},
    'sizes': [for (final x in set.choices) {'l': x.lCm, 'w': x.wCm, 'size': x.label, 'name': x.name}],
    'saves': saves,
    'pallets': [
      for (final p in pallets)
        if (pcPalletDims(p.size, set) case (final l, final w)) {'no': p.no, 'l': l, 'w': w, 'size': p.size, 'tallOk': p.tallOk},
    ],
    'cartons': [
      for (final c in places)
        for (var n = 0; n < c.box.count; n++)
          if (stackSize(c) case (final l, final w, final h))
            {
              'id': stackId(c, n),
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
              'at': kept[stackId(c, n)]?.sublist(1),
            },
    ],
  };
}

typedef StackBack = ({Map<CartonPlace, int> to, Map<String, List<num>> at, Map<int, ({String? size, bool tallOk})> pallets});

/// What the page put where: the cartons gone to another pallet, where each
/// stands, and the pallets' sizes and heights allowed there. Null when it is not of these cartons (they changed since).
StackBack? stackBack(Map<String, Object?> m, List<CartonPlace> places) {
  final at = <String, List<num>>{};
  for (final e in (m['at'] is Map ? m['at'] as Map : const {}).entries) {
    final v = e.value;
    if (v is! List || v.length != 5 || v.any((x) => x is! num || !x.isFinite)) return null;
    if ((v.first as num) < 1 || v.first != (v.first as num).toInt()) return null;
    at['${e.key}'] = [(v.first as num).toInt(), ...v.skip(1).cast<num>()];
  }
  final ids = {for (final c in places) for (var n = 0; n < c.box.count; n++) stackId(c, n)};
  if (ids.isEmpty || ids.length != at.length || !at.keys.every(ids.contains)) return null;
  final to = <CartonPlace, int>{};
  for (final c in places) {
    final no = at[stackId(c, 0)]!.first.toInt();
    for (var n = 1; n < c.box.count; n++) {
      if (at[stackId(c, n)]!.first != no) return null;
    }
    if (no != c.pallet) to[c] = no;
  }
  final pallets = {
    for (final p in (m['pallets'] is List ? m['pallets'] as List : const []).whereType<Map>())
      if (p['no'] case final num no when no >= 1 && no == no.toInt())
        no.toInt(): (size: p['size'] is String ? p['size'] as String : null, tallOk: p['tallOk'] == true),
  };
  return (to: to, at: at, pallets: pallets);
}
