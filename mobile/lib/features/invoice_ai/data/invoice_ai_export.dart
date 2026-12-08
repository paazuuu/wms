import 'dart:typed_data';

import '../../../core/export/xlsx.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/invoice_ai.dart';

/// The label of one of the invoice's terms.
String ivHeaderLabel(AppLocalizations l, String key) => switch (key) {
      'invoice_no' => l.ivaHInvoiceNo,
      'invoice_date' => l.ivaHDate,
      'currency' => l.ivaHCurrency,
      'incoterms' => l.ivaHIncoterms,
      'payment_terms' => l.ivaHPayment,
      'origin' => l.ivaOrigin,
      'shipper' => l.ivaHShipper,
      'consignee' => l.ivaHConsignee,
      'marks' => l.ivaHMarks,
      'remarks' => l.ivaHRemarks,
      _ => key,
    };

/// The label of a field of an invoice line.
String ivFieldLabel(AppLocalizations l, String? field) => switch (field) {
      'description_en' => l.pcColDescriptionEn,
      'hs_code' => l.ivaHs,
      'origin' => l.ivaOrigin,
      'unit' => l.ivaUnit,
      'unit_price' => l.pcColUnitPrice,
      'qty' => l.pcColQty,
      null => '',
      _ => ivHeaderLabel(l, field),
    };

double _r(double v) => (v * 100).roundToDouble() / 100;

/// The AI's proposal as an invoice to look at, change and upload again
/// ("直したファイルで採用"): its terms above, then per product the English
/// description, 品名, 品番, JAN, HS code, origin, quantity, unit, unit price,
/// amount, net weight, pallets and why; what is missing filled yellow.
Uint8List buildInvoiceProposalXlsx(AppLocalizations l, IvProposal p) {
  final rows = <List<Object?>>[];
  final flagged = <(int, int)>{};
  for (final (i, x) in p.lines.indexed) {
    if (x.descriptionEn == null) flagged.add((i, 1));
    if (x.hsCode == null) flagged.add((i, 5));
    if (x.origin == null) flagged.add((i, 6));
    if (x.unitPrice == null) flagged.add((i, 9));
    rows.add([
      i + 1, x.descriptionEn ?? '', x.name ?? '', x.code ?? '', x.jan ?? '', x.hsCode ?? '', x.origin ?? '', x.qty, x.unit ?? '',
      x.unitPrice, x.amount, x.netKg, x.pallets ?? '', x.reason ?? '',
    ]);
  }
  return buildXlsx(
    sheetName: 'Invoice',
    top: [
      ['INVOICE', l.ivaSheet],
      [l.pkaProposalNo, p.id],
      [l.pkaTitle, p.title],
      if (p.shipNo != null) [l.ivaShipment, p.shipNo],
      for (final k in IvHeader.keys) [ivHeaderLabel(l, k), p.header[k] ?? ''],
      if (p.rulesVersion != null) [l.pkaRulesUsed, 'v${p.rulesVersion}'],
      if (p.constraints != null) [l.pkaConstraints, p.constraints],
      if (p.rationale != null) [l.pkaRationale, p.rationale],
      for (final w in p.warnings) [l.pkaWarning, w],
      [l.ivaEditHint],
      [],
    ],
    headers: [
      l.pcColNo, l.pcColDescriptionEn, l.pcColName, l.pcColProductCode, l.pcColJan, l.ivaHs, l.ivaOrigin, l.pcColQty, l.ivaUnit,
      l.pcColUnitPrice, l.pcColAmount, l.pkNetKg, l.pcColPallet, l.pkaReason,
    ],
    rows: rows,
    flagged: flagged,
    bottom: [
      ['', l.pcTotal, '', '', '', '', '', p.qty, '', p.header.currency ?? '', _r(p.total), _r(p.netKg), '', ''],
    ],
    widths: const [6, 30, 30, 16, 16, 12, 10, 8, 8, 12, 14, 10, 10, 36],
    landscape: true,
  );
}
