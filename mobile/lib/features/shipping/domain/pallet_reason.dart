// なぜこのパレットなのか (0322): the reasons a pallet is as it is, worked
// out from what is on the pallets now — so they are true whether the AI, the
// calculation or a person put the goods there — and, where the agent moved
// something, what it said.

import 'dart:math';

import '../../packing_ai/domain/packing_ai.dart';
import '../../procurement/domain/carton.dart';
import '../../procurement/domain/procurement.dart';
import 'pallet_load.dart';

enum PalletWhyKind {
  /// Only goods of one 識別コード ([code]): others are kept apart.
  oneClass,

  /// Only goods with no 識別コード.
  noClass,

  /// Several ([codes]): to be looked at.
  mixed,

  /// Several ([codes]), as the settings let them.
  shares,

  /// Whose goods weigh most here: [makers].
  makers,

  /// Heavier, or lighter, for its size than the shipment as a whole:
  /// [here] and [all], kg to a m³.
  heavy,
  light,

  /// As high ([cm]) as may be ([max]): what followed went on another.
  full,

  /// Room left: [cm] more.
  room,

  /// Room for the goods of pallet [no] too, but of another 識別コード.
  apart,

  /// Could stand on one with pallet [no]: [cm] high, [kg].
  joins,

  /// [n] products are on other pallets ([nos]) as well.
  shared,

  /// The agent moved it here: [what], [why].
  agent,

  /// Put here after the AI's proposal: [what] ([n] products).
  after,
}

class PalletWhy {
  const PalletWhy(this.kind, [this.args = const []]);

  final PalletWhyKind kind;
  final List<String> args;

  /// To be looked at, or could be better.
  bool get look => kind == PalletWhyKind.mixed;
  bool get hint => kind == PalletWhyKind.joins;

  @override
  String toString() => '${kind.name}(${args.join(', ')})';
}

String _cls(PcPackLine e) => (e.classCode ?? '').trim().toUpperCase();
String _key(PcPackLine e) => pcCodeKey(e.productCode) ?? e.janCode ?? e.label;
String _some(Iterable<String> xs, [int n = 3]) => xs.length <= n ? xs.join('・') : '${xs.take(n).join('・')} …';

/// The reasons of each pallet that has goods, by its number. [kgOf]: what a
/// line weighs; [made]: the proposal the shipment was packed by.
Map<int, List<PalletWhy>> palletReasons({
  required List<PcPackLine> lines,
  required Map<int, PcPalletLoad> loads,
  required double Function(PcPackLine e) kgOf,
  required PcPalletSettings set,
  PkProposal? made,
}) {
  final on = <int, List<PcPackLine>>{};
  for (final e in lines) {
    (on[e.pallet] ??= []).add(e);
  }
  final nos = on.keys.toList()..sort();
  final classes = {for (final n in nos) n: {for (final e in on[n]!) _cls(e)}};
  final all = {for (final c in classes.values) ...c};
  final at = <String, Set<int>>{};
  for (final e in lines) {
    (at[_key(e)] ??= {}).add(e.pallet);
  }
  final used = [for (final n in nos) if (loads[n] != null) loads[n]!];
  final kg = used.fold(0.0, (a, x) => a + x.loadKg), m3 = used.fold(0.0, (a, x) => a + x.m3);
  final deck = set.deckCm;
  int together(PcPalletLoad a, PcPalletLoad b) => (a.heightCm + b.heightCm - deck).round();
  bool fits(PcPalletLoad a, PcPalletLoad b) => together(a, b) <= set.maxHeightCm && a.loadKg + b.kg <= set.maxKg;
  final proposed = made == null ? const <int, PkPallet>{} : proposedPallets(made, lines);

  return {
    for (final n in nos)
      n: () {
        final out = <PalletWhy>[];
        final here = on[n]!, load = loads[n], cls = classes[n]!;
        if (cls.length > 1) {
          out.add(PalletWhy(set.mixCodes ? PalletWhyKind.shares : PalletWhyKind.mixed, [(cls.map((c) => c.isEmpty ? '—' : c).toList()..sort()).join('・')]));
        } else if (all.length > 1) {
          out.add(cls.single.isEmpty ? const PalletWhy(PalletWhyKind.noClass) : PalletWhy(PalletWhyKind.oneClass, [cls.single, if (set.mixCodes) 'fit']));
        }
        final by = <String, double>{};
        for (final e in here) {
          final m = (e.maker ?? '').trim();
          if (m.isNotEmpty) by[m] = (by[m] ?? 0) + kgOf(e);
        }
        final sum = here.fold(0.0, (a, e) => a + kgOf(e));
        if (by.isNotEmpty && sum > 0) {
          final top = by.entries.toList()..sort((a, b) => b.value == a.value ? a.key.compareTo(b.key) : b.value.compareTo(a.value));
          out.add(PalletWhy(PalletWhyKind.makers, [
            _some([for (final x in top.take(3)) '${x.key} ${(x.value / sum * 100).round()}%']),
            '${by.length}',
          ]));
        }
        if (load != null && load.m3 > 0 && m3 > 0 && kg > 0 && nos.length > 1) {
          final d = load.loadKg / load.m3, a = kg / m3;
          if (d >= a * 1.25) out.add(PalletWhy(PalletWhyKind.heavy, ['${d.round()}', '${a.round()}']));
          if (d <= a * 0.75) out.add(PalletWhy(PalletWhyKind.light, ['${d.round()}', '${a.round()}']));
        }
        if (load != null) {
          final left = (set.maxHeightCm - load.heightCm).round();
          if (load.heightCm >= deck + (set.maxHeightCm - deck) * 0.85) {
            // Only where the same kind of goods goes on elsewhere.
            if (nos.any((o) => o != n && classes[o]!.intersection(cls).isNotEmpty)) {
              out.add(PalletWhy(PalletWhyKind.full, ['${load.heightCm}', '${set.maxHeightCm.round()}']));
            }
          } else {
            out.add(PalletWhy(PalletWhyKind.room, ['$left']));
            final o = nos.where((o) => o != n && loads[o] != null && fits(load, loads[o]!)).toList();
            // Said once, on the later of the two.
            final same = o
                .where((x) => x < n && (set.mixCodes || (cls.length == 1 && classes[x]!.length == 1 && classes[x]!.single == cls.single)))
                .firstOrNull;
            if (same != null) {
              out.add(PalletWhy(PalletWhyKind.joins, ['$same', '${together(load, loads[same]!)}', (load.loadKg + loads[same]!.kg).toStringAsFixed(0)]));
            } else if (!set.mixCodes) {
              final other = o.where((x) => classes[x]!.intersection(cls).isEmpty).firstOrNull;
              if (other != null) out.add(PalletWhy(PalletWhyKind.apart, ['$other']));
            }
          }
        }
        final split = {for (final e in here) if (at[_key(e)]!.length > 1) _key(e): e.productCode ?? e.label};
        if (split.isNotEmpty) {
          final others = {for (final k in split.keys) ...at[k]!}..remove(n);
          out.add(PalletWhy(PalletWhyKind.shared, ['${split.length}', (others.toList()..sort()).map((x) => 'P$x').join('・'), _some(split.values)]));
        }
        final was = proposed[n];
        if (was != null) {
          final keys = {for (final e in here) _key(e): e.productCode ?? e.label};
          for (final x in was.lines.where((x) => (x.reason ?? '').isNotEmpty && keys.containsKey(_lineKey(x))).take(3)) {
            out.add(PalletWhy(PalletWhyKind.agent, [keys[_lineKey(x)]!, x.reason!]));
          }
        }
        if (proposed.isNotEmpty) {
          final then = {for (final x in was?.lines ?? const <PkLine>[]) _lineKey(x)};
          final known = {for (final p in made!.pallets) for (final x in p.lines) _lineKey(x)};
          final came = {for (final e in here) if (known.contains(_key(e)) && !then.contains(_key(e))) _key(e): e.productCode ?? e.label};
          if (came.isNotEmpty) out.add(PalletWhy(PalletWhyKind.after, ['${came.length}', _some(came.values)]));
        }
        return out;
      }(),
  };
}

String _lineKey(PkLine x) => pcCodeKey(x.code) ?? x.jan ?? x.name ?? '#${x.lineNo}';

/// Which of the proposal's pallets each pallet here is: the one with most of
/// the same goods (the numbers may differ: a shipment that had pallets
/// already puts the AI's after them). A pallet like none of them: not here.
Map<int, PkPallet> proposedPallets(PkProposal p, List<PcPackLine> lines) {
  final qty = <int, Map<String, int>>{};
  for (final e in lines) {
    final by = qty[e.pallet] ??= {};
    by[_key(e)] = (by[_key(e)] ?? 0) + e.qty;
  }
  final pairs = <(int, PkPallet, double)>[];
  for (final x in p.pallets) {
    final by = <String, double>{};
    for (final e in x.lines) {
      by[_lineKey(e)] = (by[_lineKey(e)] ?? 0) + (e.qty ?? 0);
    }
    qty.forEach((no, m) {
      final same = m.entries.fold(0.0, (a, e) => a + min(e.value.toDouble(), by[e.key] ?? 0));
      if (same > 0) pairs.add((no, x, same));
    });
  }
  pairs.sort((a, b) => switch (b.$3.compareTo(a.$3)) { 0 => a.$1 == b.$1 ? a.$2.no.compareTo(b.$2.no) : a.$1.compareTo(b.$1), final d => d });
  final out = <int, PkPallet>{};
  for (final (no, x, _) in pairs) {
    if (!out.containsKey(no) && !out.values.contains(x)) out[no] = x;
  }
  return out;
}
