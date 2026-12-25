// What stands on a pallet by its cartons (0325): how many, how heavy, and how
// high they come to stand — stacked one by one as the 3D page does, and as
// they were left there.

import 'dart:math';

import '../../procurement/domain/carton.dart';
import 'carton_place.dart';
import 'carton_stack.dart';
import 'pallet_load.dart';

/// A carton's name on the 3D page. Cartons only reckoned are several under
/// one key; they stand together.
String stackId(CartonPlace c, int n) => c.box.no == null ? '${c.key}~$n' : c.key;

/// A carton's length, width and height (cm); its own not known: of the
/// volume reckoned, in the shape of a usual one (4 : 3 : 2.5).
(double, double, double) stackSize(CartonPlace c) {
  if (c.box.size case final s?) return s;
  final k = pow(max(c.box.m3 / c.box.count, 0.001) * 1e6 / 30, 1 / 3).toDouble();
  double r(double v) => (v * 10).roundToDouble() / 10;
  return (r(4 * k), r(3 * k), r(2.5 * k));
}

/// Their numbers, written short: 3, 5, ?.
String pcBoxNos(List<int?> nos) {
  final known = nos.whereType<int>().toList()..sort();
  return [...known.take(12).map((n) => '$n'), if (known.length > 12) '…', if (known.length < nos.length) '?'].join(', ');
}

/// Where each carton was put, while it is still on that pallet.
Map<String, List<num>> stackKept(Map<String, List<num>> at, List<CartonPlace> places) => {
      for (final c in places)
        for (var n = 0; n < c.box.count; n++)
          if (at[stackId(c, n)] case final p? when p.first == c.pallet) stackId(c, n): p,
    };

/// More cartons than this are not stacked one by one (as pallet_plan.ts).
const _most = 200;

/// Heights found already, by the cartons and the pallet: the same pallet is
/// asked for at every change of the screen.
final _known = <String, int>{};

int _height(List<StackBox> kept, List<StackBox> added, double m3, String? size, PcPalletSettings set) {
  if (kept.isEmpty && added.isEmpty) return set.deckCm.round();
  if (kept.length + added.length > _most) return pcPalletHeight(m3, size, set);
  final (l, w) = pcPalletDims(size, set);
  final by = [
    '$l,$w,${set.deckCm}',
    for (final b in kept) '${b.l},${b.w},${b.h},${b.kg}@${b.x},${b.y},${b.z},${b.r}',
    '+',
    for (final b in added) '${b.l},${b.w},${b.h},${b.kg}',
  ].join('/');
  if (_known[by] case final h?) return h;
  if (_known.length >= 400) _known.clear();
  return _known[by] = (set.deckCm + restoreHeight(kept, added, l, w)).round();
}

/// What pallet [no] holds, by the cartons as the PL has them: what is left
/// of several products is one carton together, not one each. [byLine]: the
/// same by its lines, for how the weights were found; [at]: where cartons
/// were put on the 3D page.
PcPalletLoad palletLoadOf(List<CartonPlace> places, int no, String? size, PcPalletSettings set, PcPalletLoad byLine,
    {Map<String, List<num>> at = const {}}) {
  var n = 0;
  var kg = 0.0, m3 = 0.0;
  final kept = <StackBox>[], added = <StackBox>[];
  final over = <int?>[];
  final (pl, pw) = pcPalletDims(size, set);
  for (final c in places) {
    final part = c.shareOn(no);
    if (part == 0) continue;
    kg += c.box.estKg * part;
    m3 += c.box.m3 * part;
    if (c.pallet != no) continue;
    n += c.box.count;
    final (l, w, h) = stackSize(c);
    for (var i = 0; i < c.box.count; i++) {
      final b = StackBox(l, w, h, c.box.estKg / c.box.count);
      if (at[stackId(c, i)] case [final p, final x, final y, final z, final r] when p == no) {
        kept.add(b
          ..x = x.toDouble()
          ..y = y.toDouble()
          ..z = z.toDouble()
          ..r = r == 0 ? 0 : 1);
      } else {
        added.add(b);
      }
      if (b.tooBig(pl, pw)) over.add(c.box.no);
    }
  }
  return PcPalletLoad(
    cartons: n,
    loadKg: (kg * 10).roundToDouble() / 10,
    baseKg: byLine.baseKg,
    m3: m3,
    heightCm: _height(kept, added, m3, size, set),
    byCarton: byLine.byCarton,
    typical: byLine.typical,
    // A carton sent as it is has no pallet to stick out of.
    over: byLine.baseKg == 0 ? const [] : over,
  );
}
