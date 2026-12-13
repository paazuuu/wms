import 'dart:typed_data';

import '../../../core/export/save_bytes.dart';
import '../../../core/export/xlsx.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/procurement.dart';
import 'lines_editor.dart';
import 'pc_ui.dart';

/// 読み取りと確認の結果 as an Excel workbook, to show someone what was read
/// and what was found: every row as the file had it and as it is now, the
/// JAN found for its 品番 and the 品番 found for its JAN (with where from),
/// what judging the file's own values found, the verdict and why, and what
/// a person settled. A second sheet holds the rows still to check. Cells
/// that changed from the file, that disagree, or that say 要確認 are yellow.
Uint8List pcCheckReportXlsx(AppLocalizations l, List<PcEditRow> rows, {String? fileName, DateTime? at}) {
  final all = [for (final r in rows) if (!r.isBlank) r];
  String t(String? v) => (v ?? '').trim();
  bool differs(String? a, String? b) => t(a).toUpperCase() != t(b).toUpperCase();
  String kindText(PcCheckKind k) => switch (k) {
        PcCheckKind.content => l.ckrKindContent,
        PcCheckKind.mismatch => l.ckrKindMismatch,
        PcCheckKind.codeDiff => l.ckrKindCodeDiff,
        PcCheckKind.notFound => l.ckrKindNotFound,
      };
  const status = 2, codeNow = 5, janNow = 7, janFound = 8, codeFound = 10;
  (List<Object?>, Set<int>) line(int i, PcEditRow r) {
    final read = r.read;
    final flag = <int>{};
    final String verdict;
    var why = '';
    if (r.fix != null) {
      verdict = l.ckrFixed;
    } else if (r.needsCheck) {
      final k = pcCheckKind(r);
      verdict = l.ckrNeeds;
      why = [
        kindText(k),
        switch (k) {
          PcCheckKind.content => r.contentNotes.join(' / '),
          PcCheckKind.mismatch => r.warning ?? '',
          PcCheckKind.codeDiff => r.foundCode?.code ?? '',
          PcCheckKind.notFound => pcMissLabel(l, r.found?.miss ?? r.foundCode?.miss),
        },
      ].where((s) => s.isNotEmpty).join(': ');
      flag.addAll([status, status + 1]);
    } else if (r.confirmed) {
      verdict = l.ckrOk;
    } else {
      verdict = l.ckrUnchecked;
    }
    if (read != null && differs(r.code.text, read.productCode)) flag.add(codeNow);
    if (read != null && differs(r.jan.text, read.janCode)) flag.add(janNow);
    if (r.found?.jan != null && differs(r.found!.jan, r.jan.text)) flag.add(janFound);
    if (r.foundCode?.code != null && r.foundCode!.match == 'different') flag.add(codeFound);
    return (
      [
        i + 1,
        r.rowNo,
        verdict,
        why,
        read?.productCode ?? '',
        t(r.code.text),
        read?.janCode ?? '',
        t(r.jan.text),
        r.found?.jan ?? '',
        r.found?.jan == null ? '' : pcJanSourceLabel(l, r.found!.source),
        r.foundCode?.code ?? '',
        r.foundCode?.code == null ? '' : pcJanSourceLabel(l, r.foundCode!.source),
        t(r.maker.text),
        t(r.name.text),
        t(r.cls.text).toUpperCase(),
        r.count,
        (read?.contentNotes ?? const <String>[]).join(' / '),
        r.fix == null ? '' : pcFixText(l, r.fix!),
        [for (final e in r.filled.entries) '${e.key}: ${e.value}'].join(' / '),
      ],
      flag,
    );
  }

  XlsxSheet sheet(String name, List<PcEditRow> list) {
    final out = <List<Object?>>[];
    final flagged = <(int, int)>{};
    for (final r in list) {
      final (cells, flag) = line(all.indexOf(r), r);
      for (final c in flag) {
        flagged.add((out.length, c));
      }
      out.add(cells);
    }
    final needs = all.where((r) => r.needsCheck).length;
    return XlsxSheet(
      name: name,
      landscape: true,
      top: [
        [l.ckrTitle],
        [l.ckrFile, fileName ?? ''],
        [l.ckrAt, fmtAt(at ?? DateTime.now())],
        [l.ckrRows, all.length, l.ckrNeeds, needs, l.nnCount, all.where(pcNoName).length],
        [l.ckrHow, l.ckrHowText],
        [l.ckrLegend],
        [],
      ],
      headers: [
        l.ckrColNo, l.ckrColRow, l.ckrColStatus, l.ckrColWhy, l.ckrColCodeFile, l.ckrColCodeNow, l.ckrColJanFile, l.ckrColJanNow,
        l.ckrColJanFound, l.ckrColSource, l.ckrColCodeFound, l.ckrColSource, l.pcColMaker, l.pcColName, l.pcClassCode, l.pcColWished,
        l.ckrColContent, l.ckrColFix, l.ckrColFilled,
      ],
      rows: out,
      flagged: flagged,
      widths: const [5, 7, 12, 40, 16, 16, 16, 16, 16, 14, 16, 14, 12, 28, 8, 8, 36, 30, 24],
    );
  }

  return buildXlsxBook([
    sheet(l.ckrSheetAll, all),
    sheet(l.ckrSheetNeeds, [for (final r in all) if (r.needsCheck) r]),
  ]);
}

/// The check saved as `<file>_読み取りと確認の結果.xlsx`.
Future<void> pcSaveCheckReport(AppLocalizations l, List<PcEditRow> rows, {String? fileName}) {
  final base = (fileName ?? l.ckrTitle).replaceFirst(RegExp(r'\.[^.]+$'), '');
  return saveBytes('${base}_${l.ckrTitle}.xlsx', pcCheckReportXlsx(l, rows, fileName: fileName));
}

/// 発注との見比べ as an Excel workbook (a supplier's answer and the steps
/// after, 0279): each row of the order and of the file — 品番 and JAN of
/// the order beside the file's, what was set against what, the wish, 有無
/// and the count of this step with its difference. A second sheet holds
/// the rows that differ. Differing cells and results are yellow.
Uint8List pcOrderCheckXlsx(AppLocalizations l, List<PcEditRow> rows, PcStepKind kind, {String? fileName, String? caseNo, DateTime? at}) {
  final all = [for (final r in rows) if (r.fixed || !r.isBlank) r];
  final answer = kind == PcStepKind.answer;
  String result(PcEditRow r) {
    if (!r.fixed) return l.ocResExtra;
    if (r.read == null) return l.ocResMissing;
    if (r.codeDiffersFromOrder && r.janDiffersFromOrder) return l.ocResBoth;
    if (r.codeDiffersFromOrder) return l.ocResCode;
    if (r.janDiffersFromOrder) return l.ocResJan;
    return l.ocSame;
  }

  bool differs(PcEditRow r) => result(r) != l.ocSame;
  // Columns: 0 No, 1 Excel行, 2 結果, 3 品番(発注), 4 品番(ファイル), 5 JAN(発注), 6 JAN(ファイル), 7 メーカー, 8 品名, 9 希望, [10 有無], count, 差.
  XlsxSheet sheet(String name, List<PcEditRow> list) {
    final out = <List<Object?>>[];
    final flagged = <(int, int)>{};
    for (final r in list) {
      final at = out.length;
      final wished = r.base.wished;
      final count = r.count;
      if (differs(r)) flagged.add((at, 2));
      if (r.codeDiffersFromOrder) flagged.addAll({(at, 3), (at, 4)});
      if (r.janDiffersFromOrder) flagged.addAll({(at, 5), (at, 6)});
      if (answer && r.available == 'partial') flagged.add((at, 10));
      out.add([
        r.fixed ? r.base.lineNo : null,
        r.rowNo,
        result(r),
        r.fixed ? r.base.productCode ?? '' : '',
        r.fixed ? r.read?.productCode ?? '' : r.code.text.trim(),
        r.fixed ? r.base.janCode ?? '' : '',
        r.fixed ? r.read?.janCode ?? '' : r.jan.text.trim(),
        r.fixed ? r.base.maker ?? '' : r.maker.text.trim(),
        r.fixed ? r.base.name ?? '' : r.name.text.trim(),
        wished,
        if (answer) r.fixed && r.read == null && r.available == null ? l.pcAvailNone : pcAvailableLabel(l, r.available),
        count,
        count == null || wished == null ? null : count - wished,
      ]);
    }
    return XlsxSheet(
      name: name,
      landscape: true,
      top: [
        [l.ocTitle],
        [l.ckrFile, fileName ?? '', if (caseNo != null) caseNo],
        [l.ckrAt, fmtAt(at ?? DateTime.now())],
        [l.ckrRows, all.length, l.ocDiffCount, all.where(differs).length],
        [l.ocHelp],
        [l.ckrLegend],
        [],
      ],
      headers: [
        l.ckrColNo, l.ckrColRow, l.ocColResult, l.ocColCodeOrder, l.ocColCodeFile, l.ocColJanOrder, l.ocColJanFile, l.pcColMaker,
        l.pcColName, l.pcColWished, if (answer) l.pcColAvailable, pcCountLabel(l, kind), l.ocColDiff,
      ],
      rows: out,
      flagged: flagged,
      widths: [5, 7, 22, 16, 16, 16, 16, 12, 30, 9, if (answer) 9, 10, 9],
    );
  }

  return buildXlsxBook([
    sheet(l.ocSheetAll, all),
    sheet(l.ocSheetDiff, [for (final r in all) if (differs(r)) r]),
  ]);
}

/// The comparison saved as `<file>_発注との見比べ.xlsx`.
Future<void> pcSaveOrderCheck(AppLocalizations l, List<PcEditRow> rows, PcStepKind kind, {String? fileName, String? caseNo}) {
  final base = (fileName ?? caseNo ?? l.ocTitle).replaceFirst(RegExp(r'\.[^.]+$'), '');
  return saveBytes('${base}_${l.ocTitle}.xlsx', pcOrderCheckXlsx(l, rows, kind, fileName: fileName, caseNo: caseNo));
}
