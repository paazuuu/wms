import 'dart:typed_data';

import '../../../core/export/xlsx.dart' show XlsxFormula;
import '../../../core/export/xlsx_styled.dart';
import '../../../l10n/app_localizations.dart';
import '../../procurement/domain/procurement.dart';
import '../domain/carton_place.dart';

String _n(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : '$v';

/// For our own use: pallet by pallet, the cartons on it. The PL and the INV
/// never have the pallets, so this is a file of its own. [why]: the reasons
/// each pallet is as it is (0322), under its line.
Uint8List buildCartonPalletXlsx(AppLocalizations l, PcShipment s, List<CartonPlace> places, {Map<int, List<String>> why = const {}}) {
  final rows = <List<XC?>>[
    [XC('${s.shipNo}  ${l.cpOnlyUs}', XStyle.text, 8), for (var i = 0; i < 7; i++) null],
    [
      for (final h in [l.hplBox, l.hplBoxes, l.pcColProductCode, l.hplNameJa, l.pcColQty, l.pcTotal, 'サイズ', l.hplWeight]) XC(h, XStyle.head),
    ],
  ];
  for (final p in {for (final c in places) c.pallet}.toList()..sort()) {
    final on = [for (final c in places) if (c.pallet == p) c];
    final pallet = s.pallets.where((x) => x.no == p).firstOrNull;
    final n = on.fold(0, (a, c) => a + c.box.count);
    rows.add([
      XC([
        l.pcPalletNo(p),
        l.cpNos(cartonNos([for (final c in on) if (c.box.no != null) c.box.no!]), '$n'),
        if (pallet?.size != null) pallet!.size!,
        if (pallet?.weightKg != null) '${pallet!.weightKg} kg',
      ].join('   '), XStyle.totalLabel, 8),
      for (var i = 0; i < 7; i++) null,
    ]);
    for (final w in why[p] ?? const <String>[]) {
      rows.add([XC('${l.agWhy}: $w', XStyle.text, 8), for (var i = 0; i < 7; i++) null]);
    }
    for (final g in cartonGroups(on)) {
      final b = g.first.box;
      final count = b.no == null ? b.count : g.length;
      for (final (i, x) in b.items.indexed) {
        final r = rows.length + 1;
        final each = b.no != null;
        rows.add([
          XC(i > 0 ? null : (each ? cartonNos(g.map((c) => c.box.no!)) : '?'), XStyle.center, 1, 1, !each || g.first.split),
          XC(count, XStyle.int0),
          XC(x.line.productCode ?? x.line.janCode ?? '', XStyle.text),
          XC(x.line.label, XStyle.text),
          XC(each ? x.qty : null, XStyle.int0),
          XC(each ? XlsxFormula('B$r*E$r', cached: count * x.qty) : x.qty, XStyle.int0),
          XC(i == 0 && b.size != null ? '${_n(b.size!.$1)}*${_n(b.size!.$2)}*${_n(b.size!.$3)}' : null, XStyle.center),
          XC(i == 0 ? b.kg : null, XStyle.num2),
        ]);
      }
    }
  }
  return buildStyledXlsx([
    XStyledSheet(name: l.cpSheetName, widths: const [18, 8, 20, 46, 10, 10, 16, 11], rows: rows, landscape: true, freezeRows: 2),
  ]);
}
