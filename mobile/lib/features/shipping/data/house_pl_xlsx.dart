import 'dart:typed_data';

import '../../../core/export/xlsx.dart' show XlsxFormula;
import '../../../core/export/xlsx_styled.dart';
import '../../../l10n/app_localizations.dart';
import '../../procurement/data/shipment_docs.dart';
import '../../procurement/domain/procurement.dart';
import '../domain/house_pl.dart';

String _n(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : '$v';

String _flag(AppLocalizations l, HousePlFlag f) => switch (f) {
      HousePlFlag.part => l.hplPart,
      HousePlFlag.mixed => l.hplMixed,
      HousePlFlag.noPcs => l.hplNoPcs,
      HousePlFlag.family => l.hplFamily,
      HousePlFlag.estimate => l.hplEstimate,
    };

/// 箱ごと: the columns as our packing lists have them, then ours to check
/// with (pallet, name, note).
XStyledSheet housePlSheet(AppLocalizations l, HousePl pl) {
  final rows = <List<XC?>>[
    [
      for (final h in [l.hplBox, l.hplBoxes, l.hplName, l.pcColProductCode, l.pcColQty, 'サイズ', l.hplVolume, l.hplWeight,
        l.pcColPallet, l.hplNameJa, l.hplNote])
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
        XC(first && b.size != null ? '${_n(b.size!.$1)}*${_n(b.size!.$2)}*${_n(b.size!.$3)}' : null, XStyle.center, 1, 1,
            first && b.size == null),
        XC(first ? b.m3 : null, XStyle.num3, 1, 1, first && b.m3 == null),
        XC(first ? b.kg : null, XStyle.num2, 1, 1, first && b.kg == null),
        XC(b.pallet, XStyle.center),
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
    sum('E', pl.qty, XStyle.totalInt0),
    const XC(null, XStyle.totalLabel),
    sum('G', pl.boxes.fold<double>(0, (a, b) => a + (b.m3 ?? 0)), XStyle.totalNum3),
    sum('H', pl.boxes.fold<double>(0, (a, b) => a + (b.kg ?? 0)), XStyle.totalNum2),
    const XC(null, XStyle.totalLabel),
    const XC(null, XStyle.totalLabel),
    const XC(null, XStyle.totalLabel),
  ]);
  return XStyledSheet(
      name: l.hplSheet, widths: const [9, 7, 24, 20, 9, 16, 11, 11, 9, 44, 34], rows: rows, landscape: true, freezeRows: 1);
}

/// What is still to be put right, and how.
XStyledSheet housePlTodoSheet(AppLocalizations l, HousePl pl) {
  final rows = <List<XC?>>[
    [XC(l.hplTodoWhat, XStyle.head), XC(l.pcColProductCode, XStyle.head), XC(l.hplTodoWhere, XStyle.head), XC(l.hplTodoFix, XStyle.head)],
    for (final (what, xs, fix) in [
      (l.hplTodoDesc, pl.noEnglish, l.hplTodoDescFix),
      (l.hplTodoPcs, pl.noPcs, l.hplTodoPcsFix),
      (l.hplTodoWeight, pl.noWeight, l.hplTodoWeightFix),
    ])
      for (final x in xs)
        [XC(what, XStyle.text, 1, 1, true), XC(x.productCode ?? x.janCode ?? '', XStyle.text), XC(x.label, XStyle.text), XC(fix, XStyle.text)],
  ];
  if (rows.length == 1) rows.add([XC(l.hplTodoOk, XStyle.text, 4), null, null, null]);
  return XStyledSheet(name: l.hplTodoSheet, widths: const [26, 20, 46, 60], rows: rows, landscape: true, freezeRows: 1);
}

/// The workbook to check a proposal with, before it is saved (request: PL
/// in Excel or ONLYOFFICE): the PL by pallet, the same by carton in our own
/// format, and what to put right.
Uint8List buildPackingCheckXlsx(AppLocalizations l, PcShipment s, HousePl pl, {PcInvoiceTerms? terms}) =>
    buildStyledXlsx([packingListSheet(l, s, terms: terms), housePlSheet(l, pl), housePlTodoSheet(l, pl)]);
