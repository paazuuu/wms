import 'dart:typed_data';

import '../../../core/export/xlsx.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/packing_ai.dart';

/// The AI's proposal as a packing list to look at, change and upload again
/// ("直したファイルで採用"): per pallet its lines — 品名, 品番, JAN, メーカー,
/// 数量, 1個の重量, why there — and the pallet's count and weight; above, what
/// it was made from and what to watch.
Uint8List buildProposalXlsx(AppLocalizations l, PkProposal p) {
  final rows = <List<Object?>>[];
  double? kg(double? v) => v == null ? null : (v * 100).roundToDouble() / 100;
  for (final pl in p.pallets) {
    for (final (i, x) in pl.lines.indexed) {
      rows.add([pl.no, x.name ?? '', x.code ?? '', x.jan ?? '', x.maker ?? '', x.qty, x.weightG, i == 0 ? (pl.size ?? '') : '',
        x.reason ?? '']);
    }
    rows.add([
      '', l.pcPalletTotal(pl.no), '', '', '', pl.lines.fold<double>(0, (a, x) => a + (x.qty ?? 0)), '', '',
      pl.weightKg == null ? '' : l.pkaEstKg('${kg(pl.weightKg)}'),
    ]);
  }
  return buildXlsx(
    sheetName: l.pkaSheet,
    top: [
      [l.pkaSheet],
      [l.pkaProposalNo, p.id],
      [l.pkaTitle, p.title],
      if (p.orderNo != null) [l.pcOrderNo, p.orderNo!],
      if (p.rulesVersion != null) [l.pkaRulesUsed, 'v${p.rulesVersion}'],
      if (p.constraints != null) [l.pkaConstraints, p.constraints!],
      if (p.rationale != null) [l.pkaRationale, p.rationale!],
      for (final w in p.warnings) [l.pkaWarning, w],
      [l.pkaEditHint],
      [],
    ],
    headers: [l.pcColPallet, l.pcColName, l.pcColProductCode, l.pcColJan, l.pcColMaker, l.pcColQty, l.pkUnitG, l.pcColPalletSize, l.pkaReason],
    rows: rows,
    widths: const [8, 34, 16, 16, 14, 10, 12, 14, 40],
    landscape: true,
  );
}
