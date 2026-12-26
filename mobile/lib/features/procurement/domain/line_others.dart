import 'order.dart';
import 'procurement.dart';

/// その他の項目 (0329): what one file said of a line beside the columns its
/// step needs, by heading. [kind] null: read before each step kept its own
/// (the latest of them only). [who]: the supplier, where several are asked.
typedef PcOthers = ({PcStepKind? kind, DateTime? at, String? who, Map<String, String> values});

bool _same(Map<String, String> a, Map<String, String> b) =>
    a.length == b.length && a.entries.every((e) => b[e.key] == e.value);

/// Of [line] in [c]: each step's own, in the order they were recorded; then
/// what is on the line and no step has.
List<PcOthers> pcOthersOf(PcCase c, PcLine line, {String? who}) {
  final out = <PcOthers>[
    for (final s in c.steps)
      for (final m in s.extras[line.id] ?? const <Map<String, String>>[]) (kind: s.kind, at: s.at, who: who, values: m),
  ];
  final rest = {
    for (final e in line.extra.entries)
      if (!out.any((o) => o.values[e.key]?.trim() == e.value.trim())) e.key: e.value,
  };
  if (rest.isNotEmpty) out.add((kind: null, at: null, who: who, values: rest));
  return out;
}

/// Of a product of the order: over every supplier asked. The wish is the
/// same file for all of them, so it stands once.
List<PcOthers> pcOrderOthersOf(PcOrder o, PcOrderLine x) {
  final out = <PcOthers>[];
  for (final p in x.per) {
    final c = o.cases.where((c) => c.id == p.caseId).firstOrNull;
    final line = c?.lines.where((l) => l.id == p.lineId).firstOrNull;
    if (c == null || line == null) continue;
    for (final g in pcOthersOf(c, line, who: c.supplierName ?? c.caseNo)) {
      if (g.kind != PcStepKind.inquiry) {
        out.add(g);
      } else if (!out.any((b) => b.kind == PcStepKind.inquiry && _same(b.values, g.values))) {
        out.add((kind: g.kind, at: g.at, who: null, values: g.values));
      }
    }
  }
  return out;
}
