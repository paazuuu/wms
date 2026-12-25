import 'dart:typed_data';

import '../../../core/export/xlsx.dart' show XlsxFormula;
import '../../../core/export/xlsx_styled.dart';
import '../../../l10n/app_localizations.dart';
import '../../procurement/data/shipment_docs.dart';
import '../../procurement/domain/carton.dart' show PcPenInk;
import '../../procurement/domain/procurement.dart';
import '../../procurement/domain/units.dart';
import '../domain/house_pl.dart';

String _n(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : '$v';

String _flag(AppLocalizations l, HousePlFlag f) => switch (f) {
      HousePlFlag.part => l.hplPart,
      HousePlFlag.mixed => l.hplMixed,
      HousePlFlag.noPcs => l.hplNoPcs,
      HousePlFlag.noSize => l.hplNoSize,
      HousePlFlag.family => l.hplFamily,
      HousePlFlag.estimate => l.hplEstimate,
    };

/// 箱ごと: the columns as our packing lists have them (水性 and 油性 when
/// there are pens), then ours to check with (name, note). No pallets.
XStyledSheet housePlSheet(AppLocalizations l, HousePl pl, {Map<String, PcPenInk> inks = const {}, String? unit}) {
  final units = qtyByUnit([for (final b in pl.boxes) for (final i in b.items) (i.line, i.qty)], unit);
  PcPenInk inkOf(PcPackLine x) => inks[(x.productCode ?? '').trim()] ?? const PcPenInk();
  final ink = pl.boxes.any((b) => b.items.any((x) => inkOf(x.line).applies));
  final rows = <List<XC?>>[
    [
      for (final h in [l.hplBox, l.hplBoxes, l.hplName, l.pcColProductCode, l.pcColQty, l.prColUnit, 'サイズ', l.hplVolume, l.hplWeight,
        if (ink) ...[l.inkWater, l.inkOil], l.hplNameJa, l.hplNote])
        XC(h, XStyle.head),
    ],
  ];
  for (final b in pl.boxes) {
    for (final (i, x) in b.items.indexed) {
      final en = (x.line.nameEn ?? '').trim();
      final first = i == 0;
      rows.add([
        XC(first ? (b.no ?? '?') : null, XStyle.center, 1, 1, first && b.no == null),
        XC(first && b.no != null ? 1 : null, XStyle.int0),
        XC(en.isEmpty ? null : en, XStyle.text, 1, 1, en.isEmpty),
        XC(x.line.productCode ?? x.line.janCode ?? '', XStyle.text),
        XC(x.qty, XStyle.int0),
        XC(lineUnit(x.line, unit), XStyle.center, 1, 1, !unitKnown(lineUnit(x.line, unit))),
        XC(first && b.size != null ? '${_n(b.size!.$1)}*${_n(b.size!.$2)}*${_n(b.size!.$3)}' : null, XStyle.center, 1, 1,
            first && b.size == null),
        XC(first ? (b.m3 * 100000).roundToDouble() / 100000 : null, XStyle.price, 1, 1, first && b.size == null),
        XC(first ? b.kg : null, XStyle.num2, 1, 1, first && b.kg == null),
        if (ink)
          for (final k in ['water', 'oil'])
            XC(inkOf(x.line).ink == k ? '○' : null, XStyle.center, 1, 1, inkOf(x.line).missing),
        XC(x.line.label, XStyle.text),
        XC(first ? b.flags.map((f) => _flag(l, f)).join('・') : null, XStyle.text),
      ]);
    }
  }
  final last = rows.length;
  XC sum(String c, num cached, XStyle s) => XC(XlsxFormula('SUM(${c}2:$c$last)', cached: cached), s);
  rows.add([
    XC(l.pcTotal, XStyle.totalLabel),
    sum('B', pl.cartons, XStyle.totalInt0),
    const XC(null, XStyle.totalLabel),
    const XC(null, XStyle.totalLabel),
    if (units.length > 1) const XC(null, XStyle.totalLabel) else sum('E', pl.qty, XStyle.totalInt0),
    XC(units.length > 1 ? null : units.keys.firstOrNull, XStyle.totalLabel),
    const XC(null, XStyle.totalLabel),
    sum('H', pl.m3, XStyle.totalNum3),
    sum('I', pl.boxes.fold<double>(0, (a, b) => a + (b.kg ?? 0)), XStyle.totalNum2),
    if (ink) ...[const XC(null, XStyle.totalLabel), const XC(null, XStyle.totalLabel)],
    const XC(null, XStyle.totalLabel),
    const XC(null, XStyle.totalLabel),
  ]);
  return XStyledSheet(
      name: l.hplSheet, widths: [9, 7, 24, 20, 9, 7, 16, 11, 11, if (ink) ...[7, 7], 44, 34], rows: rows, landscape: true, freezeRows: 1);
}

/// What is still to be put right, and how.
XStyledSheet housePlTodoSheet(AppLocalizations l, HousePl pl, {Map<String, PcPenInk> inks = const {}}) {
  final noInk = <String, PcPackLine>{
    for (final b in pl.boxes)
      for (final x in b.items)
        if (inks[(x.line.productCode ?? '').trim()]?.missing ?? false) x.line.productCode!: x.line,
  };
  final rows = <List<XC?>>[
    [XC(l.hplTodoWhat, XStyle.head), XC(l.pcColProductCode, XStyle.head), XC(l.hplTodoWhere, XStyle.head), XC(l.hplTodoFix, XStyle.head)],
    for (final (what, xs, fix) in [
      (l.hplTodoDesc, pl.noEnglish, l.hplTodoDescFix),
      (l.hplTodoPcs, pl.noPcs, l.hplTodoPcsFix),
      (l.hplTodoSize, pl.noSize, l.hplTodoSizeFix),
      (l.hplTodoWeight, pl.noWeight, l.hplTodoWeightFix),
      (l.hplTodoInk, noInk.values, l.hplTodoInkFix),
    ])
      for (final x in xs)
        [XC(what, XStyle.text, 1, 1, true), XC(x.productCode ?? x.janCode ?? '', XStyle.text), XC(x.label, XStyle.text), XC(fix, XStyle.text)],
  ];
  if (rows.length == 1) rows.add([XC(l.hplTodoOk, XStyle.text, 4), null, null, null]);
  return XStyledSheet(name: l.hplTodoSheet, widths: const [26, 20, 46, 60], rows: rows, landscape: true, freezeRows: 1);
}

/// The workbook to check a proposal with, before it is saved (request: PL
/// in Excel or ONLYOFFICE): the PL as it goes out, the same with our names
/// and notes, and what to put right.
Uint8List buildPackingCheckXlsx(AppLocalizations l, PcShipment s, HousePl pl,
        {PcInvoiceTerms? terms, Map<String, PcPenInk> inks = const {}}) =>
    buildStyledXlsx([
      packingListSheet(l, s, pl, terms: terms, inks: inks),
      housePlSheet(l, pl, inks: inks, unit: (terms ?? s.invoice).unit),
      housePlTodoSheet(l, pl, inks: inks),
    ]);
