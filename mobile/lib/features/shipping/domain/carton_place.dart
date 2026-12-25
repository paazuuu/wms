// 箱をどのパレットに置くか: which carton stands on which pallet. What is on
// each pallet stays the lines' (line, pallet, pieces) — so a carton put on a
// pallet takes its pieces there, and the weights follow — and which of the
// like cartons is where is kept beside them, by what is in the carton: a
// product packed later, or a number that changes, moves nothing.

import '../../procurement/domain/carton.dart';
import '../../procurement/domain/procurement.dart';
import 'house_pl.dart';
import 'pallet_load.dart';

class CartonPlace {
  const CartonPlace({required this.box, required this.key, required this.parts});

  final HousePlBox box;

  /// What is in it, and which one of the like it is.
  final String key;

  /// The pallets its pieces are on: product → pallet → pieces.
  final Map<String, Map<int, int>> parts;

  Map<int, int> get _qty {
    final by = <int, int>{};
    for (final m in parts.values) {
      m.forEach((p, q) => by[p] = (by[p] ?? 0) + q);
    }
    return by;
  }

  /// Its pieces are on more than one pallet: not possible for a carton that
  /// is counted, so to be put on one.
  bool get split => box.no != null && _qty.length > 1;

  /// Where it stands: the pallet with most of it (of as many, the first).
  int get pallet {
    final by = _qty;
    return (by.keys.toList()..sort((a, b) => by[a] == by[b] ? a.compareTo(b) : by[b]!.compareTo(by[a]!))).firstOrNull ?? 1;
  }

  /// How much of it is on pallet [p]: 1 all, 0 none; by weight, else (not
  /// known) by pieces.
  double shareOn(int p) {
    final heavy = box.items.every((i) => (i.nw ?? 0) > 0);
    var on = 0.0, all = 0.0;
    for (final i in box.items) {
      final each = heavy ? i.nw! / i.qty : 1.0;
      on += each * (parts[i.key]?[p] ?? 0);
      all += each * i.qty;
    }
    return all == 0 ? 0 : on / all;
  }

  /// The pallets it is on, in order.
  List<int> get pallets => _qty.keys.toList()..sort();
}

/// Where each carton of [pl] stands: as kept ([saved]: key → pallet) while
/// the pieces on that pallet allow it, the others filled in, in their
/// order, from what is left on each pallet.
List<CartonPlace> placeCartons(HousePl pl, Map<String, int> saved) {
  final free = <String, Map<int, int>>{};
  for (final b in pl.boxes) {
    for (final i in b.items) {
      free.putIfAbsent(i.key, () {
        final by = <int, int>{};
        for (final x in i.of) {
          by[x.pallet] = (by[x.pallet] ?? 0) + x.qty;
        }
        return by;
      });
    }
  }
  final seen = <String, int>{};
  final keys = [
    for (final b in pl.boxes)
      switch ([for (final i in b.items) '${i.key}×${i.qty}'].join('+')) { final k => '$k#${seen[k] = (seen[k] ?? 0) + 1}' },
  ];
  final got = List<CartonPlace?>.filled(pl.boxes.length, null);
  bool fits(HousePlBox b, int p) => b.items.every((i) => (free[i.key]![p] ?? 0) >= i.qty);
  void take(int n, Map<String, Map<int, int>> parts) {
    parts.forEach((k, by) => by.forEach((p, q) => free[k]![p] = free[k]![p]! - q));
    got[n] = CartonPlace(box: pl.boxes[n], key: keys[n], parts: parts);
  }

  void whole(int n, int p) => take(n, {for (final i in pl.boxes[n].items) i.key: {p: i.qty}});
  for (final (n, b) in pl.boxes.indexed) {
    final p = saved[keys[n]];
    if (p != null && fits(b, p)) whole(n, p);
  }
  // The full ones come first in the list: as many of them whole as can be.
  for (final (n, b) in pl.boxes.indexed) {
    if (got[n] != null) continue;
    final p = (free[b.items.first.key]!.keys.toList()..sort()).where((p) => fits(b, p)).firstOrNull;
    if (p != null) whole(n, p);
  }
  for (final (n, b) in pl.boxes.indexed) {
    if (got[n] != null) continue;
    final parts = <String, Map<int, int>>{};
    for (final i in b.items) {
      var need = i.qty;
      final from = free[i.key]!;
      final by = parts[i.key] = {};
      for (final p in from.keys.toList()..sort((a, b) => from[a] == from[b] ? a.compareTo(b) : from[b]!.compareTo(from[a]!))) {
        final q = from[p]! < need ? from[p]! : need;
        if (q <= 0) continue;
        by[p] = q;
        need -= q;
      }
    }
    take(n, parts);
  }
  return [for (final g in got) g!];
}

/// What pallet [no] holds, by the cartons as the PL has them: what is left
/// of several products is one carton together, not one each. [byLine]: the
/// same by its lines, for how the weights were found.
PcPalletLoad palletLoadOf(List<CartonPlace> places, int no, String? size, PcPalletSettings set, PcPalletLoad byLine) {
  var n = 0;
  var kg = 0.0, m3 = 0.0;
  for (final c in places) {
    final part = c.shareOn(no);
    if (part == 0) continue;
    if (c.pallet == no) n += c.box.count;
    kg += c.box.estKg * part;
    m3 += c.box.m3 * part;
  }
  return PcPalletLoad(
    cartons: n,
    loadKg: (kg * 10).roundToDouble() / 10,
    baseKg: byLine.baseKg,
    m3: m3,
    heightCm: pcPalletHeight(m3, size, set),
    byCarton: byLine.byCarton,
    typical: byLine.typical,
  );
}

/// The lines with the cartons of [to] (carton → pallet) put there.
List<PcPackLine> moveCartons(List<PcPackLine> lines, Map<CartonPlace, int> to) {
  final out = [...lines];
  for (final MapEntry(key: c, value: no) in to.entries) {
    for (final i in c.box.items) {
      final ids = {for (final x in i.of) x.lineId};
      for (final MapEntry(key: from, value: q) in c.parts[i.key]!.entries) {
        if (from == no) continue;
        var need = q;
        for (final id in ids) {
          if (need == 0) break;
          final a = out.indexWhere((x) => x.lineId == id && x.pallet == from);
          if (a < 0) continue;
          final x = out[a];
          final n = x.qty < need ? x.qty : need;
          need -= n;
          final b = out.indexWhere((y) => y.lineId == id && y.pallet == no);
          b < 0 ? out.add(x.copyWith(pallet: no, qty: n)) : out[b] = out[b].copyWith(qty: out[b].qty + n);
          n == x.qty ? out.removeAt(a) : out[a] = x.copyWith(qty: x.qty - n);
        }
      }
    }
  }
  return out;
}

/// [qty] pieces of a line, from one pallet to another.
typedef LineMove = ({int lineId, int from, int to, int qty});

/// The lines with [moves] made; none when one cannot be (as many are not
/// there).
List<PcPackLine>? moveLines(List<PcPackLine> lines, List<LineMove> moves) {
  final out = [...lines];
  for (final m in moves) {
    final a = out.indexWhere((x) => x.lineId == m.lineId && x.pallet == m.from);
    if (a < 0 || m.qty <= 0 || out[a].qty < m.qty) return null;
    final x = out[a];
    final b = out.indexWhere((y) => y.lineId == m.lineId && y.pallet == m.to);
    b < 0 ? out.add(x.copyWith(pallet: m.to, qty: m.qty)) : out[b] = out[b].copyWith(qty: out[b].qty + m.qty);
    m.qty == x.qty ? out.removeAt(a) : out[a] = x.copyWith(qty: x.qty - m.qty);
  }
  return out;
}

/// To be kept: each counted carton that stands on one pallet.
Map<String, int> cartonPalletsOf(List<CartonPlace> places) => {
      for (final c in places)
        if (c.box.no != null && !c.split) c.key: c.pallet,
    };

/// The numbers written short: 1-3, 7.
String cartonNos(Iterable<int> nos) {
  final s = nos.toList()..sort();
  final out = <String>[];
  for (var i = 0; i < s.length;) {
    var j = i;
    while (j + 1 < s.length && s[j + 1] == s[j] + 1) {
      j++;
    }
    out.add(i == j ? '${s[i]}' : '${s[i]}-${s[j]}');
    i = j + 1;
  }
  return out.join(', ');
}

/// The numbers of 「1-9, 12」 as typed (full-width too); null: not read.
Set<int>? cartonNosFrom(String text) {
  final t = text
      .replaceAllMapped(RegExp('[０-９]'), (m) => String.fromCharCode(m[0]!.codeUnitAt(0) - 0xFEE0))
      .replaceAll(RegExp('[〜～~−－–—ー]'), '-')
      .replaceAll(RegExp(r'\s*-\s*'), '-');
  final got = <int>{};
  for (final p in t.split(RegExp(r'[,、，\s]+')).where((x) => x.isNotEmpty)) {
    final m = RegExp(r'^(\d{1,5})(?:-(\d{1,5}))?$').firstMatch(p);
    if (m == null) return null;
    final a = int.parse(m[1]!), b = int.parse(m[2] ?? m[1]!);
    if (b < a || b - a > 5000) return null;
    got.addAll([for (var i = a; i <= b; i++) i]);
  }
  return got.isEmpty ? null : got;
}

/// The like cartons together (what is in them the same, standing whole on
/// their pallet), in the order of their numbers.
List<List<CartonPlace>> cartonGroups(List<CartonPlace> places) {
  final by = <String, List<CartonPlace>>{};
  for (final c in places) {
    (by[c.split || c.box.no == null ? c.key : c.key.substring(0, c.key.lastIndexOf('#'))] ??= []).add(c);
  }
  return by.values.toList();
}
