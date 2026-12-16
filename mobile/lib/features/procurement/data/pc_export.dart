import 'dart:typed_data';

import '../../../core/export/xlsx.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/order.dart';
import '../domain/procurement.dart';
import '../presentation/order_fill.dart';
import '../presentation/pc_ui.dart';

export 'shipment_docs.dart'
    show buildPackingListXlsx, buildShipmentCheckXlsx, buildShipmentInvoiceXlsx, cartonCm, numberWords, sayTotal, shipDocName,
        shipmentAmount, shipmentChecks, shipmentPermitChecks;

String _d(DateTime? d) => d == null ? '' : fmtDay(d);

/// The inquiry to send to the supplier: the order sheet's own columns (注番,
/// メーカー, 品番, ジャパンコード, 発注数量) and, empty, what the supplier
/// answers on it (在庫, 提供可能数, 備考) — so it comes back on the same sheet
/// and is read in again. Nothing else: the name, weight and the rest are kept
/// behind (0263).
Uint8List buildInquiryXlsx(AppLocalizations l, PcCase c) => buildXlsx(
      sheetName: l.pcStepInquiry,
      top: [
        [l.pcInquiryHeading],
        [l.pcCaseNo, c.caseNo],
        [l.pcSupplier, c.supplierName ?? ''],
        [l.pcWishDate, _d(c.wishDate)],
        [],
      ],
      headers: [...pcOrderSheetHeads(l), l.shColStock, l.shColAvailableQty, l.shColNote],
      rows: [
        for (final x in c.lines)
          [x.classCode ?? c.classCode ?? '', x.maker ?? '', x.productCode ?? '', x.janCode ?? '', x.wished, '', '', x.note ?? ''],
      ],
      bottom: [
        ['', '', l.pcTotal, '', c.lines.fold<int>(0, (a, x) => a + (x.wished ?? 0))],
      ],
      widths: const [8, 14, 20, 18, 10, 8, 12, 24],
    );

/// The order sheet sent back to the supplier after its answer: the final
/// offer (最終案, [stage] reply) or the purchase order (正式発注書,
/// [stage] confirm) — the order sheet's columns, what the supplier can give,
/// and the count now asked for (返答数 / 確定数); nothing else (0263).
Uint8List buildOrderSheetXlsx(AppLocalizations l, PcCase c, PcStepKind stage) {
  final confirm = stage == PcStepKind.confirm;
  int? qty(PcLine x) => confirm ? (x.confirmed ?? x.reply ?? x.availableQty) : (x.reply ?? x.availableQty);
  return buildXlsx(
    sheetName: confirm ? l.purchaseOrderHeading : l.finalOfferHeading,
    top: [
      [confirm ? l.purchaseOrderHeading : l.finalOfferHeading],
      [l.pcCaseNo, c.caseNo],
      if (c.orderNo != null) [l.pcOrderNo, c.orderNo!],
      [l.pcSupplier, c.supplierName ?? ''],
      [l.pcWishDate, _d(c.wishDate)],
      [],
    ],
    headers: [...pcOrderSheetHeads(l), l.shColAvailableQty, confirm ? l.shColConfirmedQty : l.shColReplyQty, l.shColNote],
    rows: [
      for (final x in c.lines)
        if (!confirm || (qty(x) ?? 0) > 0)
          [x.classCode ?? c.classCode ?? '', x.maker ?? '', x.productCode ?? '', x.janCode ?? '', x.wished, x.availableQty, qty(x),
            x.note ?? ''],
    ],
    bottom: [
      ['', '', l.pcTotal, '', c.lines.fold<int>(0, (a, x) => a + (x.wished ?? 0)), '',
        c.lines.fold<int>(0, (a, x) => a + (qty(x) ?? 0))],
    ],
    widths: const [8, 14, 20, 18, 10, 12, 10, 24],
  );
}

/// Every count side by side: 希望, 有無, 提供可能, 差, 返答, 確定, 納品, 差,
/// 出庫, 在庫 — the short and the over filled yellow.
Uint8List buildComparisonXlsx(AppLocalizations l, PcCase c) {
  final flagged = <(int, int)>{};
  final rows = <List<Object?>>[];
  for (final x in c.lines) {
    final r = rows.length;
    if (x.janMismatch) flagged.addAll({(r, 1), (r, 2)});
    if ((x.offerGap ?? 0) != 0) flagged.add((r, 10));
    if ((x.deliveryGap ?? 0) != 0) flagged.add((r, 14));
    rows.add([
      x.lineNo, x.janCode ?? '', x.janFound ?? '', x.maker ?? '', x.productCode ?? '', x.name ?? '', x.classCode ?? c.classCode ?? '',
      x.wished, pcAvailableLabel(l, x.available), x.availableQty, x.offerGap, x.reply, x.confirmed, x.delivered,
      x.deliveryGap, x.shipped, x.stock,
    ]);
  }
  int sum(int? Function(PcLine) f) => c.lines.fold(0, (a, x) => a + (f(x) ?? 0));
  return buildXlsx(
    sheetName: c.caseNo,
    top: [
      [l.pcComparisonHeading],
      [l.pcCaseNo, c.caseNo],
      [l.pcSupplier, c.supplierName ?? ''],
      [l.pcWarehouse, c.warehouseName ?? ''],
      [l.pcClassCode, c.classCode ?? ''],
      [l.pcWishDate, _d(c.wishDate)],
      [l.pcStatus, pcStatusLabel(l, c.status)],
      [],
    ],
    headers: [
      l.pcColNo, l.pcColJan, l.pcColJanFound, l.pcColMaker, l.pcColProductCode, l.pcColName, l.pcClassCode,
      l.pcColWished, l.pcColAvailable, l.pcColAvailableQty, l.pcColOfferGap, l.pcColReply, l.pcColConfirmed,
      l.pcColDelivered, l.pcColDeliveryGap, l.pcColShipped, l.pcColStock,
    ],
    rows: rows,
    flagged: flagged,
    bottom: [
      ['', '', '', '', '', l.pcTotal, '', sum((x) => x.wished), '', sum((x) => x.availableQty), '', sum((x) => x.reply),
        sum((x) => x.confirmed), sum((x) => x.delivered), '', sum((x) => x.shipped), sum((x) => x.stock)],
    ],
    widths: const [6, 16, 16, 12, 14, 32, 10, 8, 8, 10, 8, 8, 8, 8, 8, 8, 8],
    landscape: true,
  );
}

/// An order's products side by side with every supplier: 発注, then per
/// supplier 提供可能 and 正式発注, the sums and gaps, 納品, 出庫, 在庫.
Uint8List buildOrderComparisonXlsx(AppLocalizations l, PcOrder o) {
  final flagged = <(int, int)>{};
  final rows = <List<Object?>>[];
  final n = o.cases.length;
  for (final x in o.lines) {
    final r = rows.length;
    if (x.janMismatch) flagged.addAll({(r, 2), (r, 3)});
    if ((x.offerGap ?? 0) < 0) flagged.add((r, 8 + 2 * n));
    if ((x.orderGap ?? 0) != 0) flagged.add((r, 10 + 2 * n));
    rows.add([
      x.lineNo, x.productCode ?? '', x.janCode ?? '', x.janFound ?? '', x.maker ?? '', x.label, x.nameEn ?? '', x.wished,
      for (final c in o.cases) ...[
        x.per.where((p) => p.caseId == c.id).firstOrNull?.availableQty,
        x.per.where((p) => p.caseId == c.id).firstOrNull?.confirmed,
      ],
      x.availableQty, x.offerGap, x.confirmed, x.orderGap, x.delivered, x.shipped, x.stock,
    ]);
  }
  return buildXlsx(
    sheetName: o.orderNo,
    top: [
      [l.pcComparisonHeading],
      [l.pcOrderNo, o.orderNo],
      [l.pcWishDate, _d(o.wishDate)],
      [l.pcClassCode, o.classCode ?? ''],
      [l.pcWarehouse, o.warehouseName ?? ''],
      [l.pcSupplier, o.cases.map((c) => c.supplierName ?? c.caseNo).join('・')],
      [],
    ],
    headers: [
      l.pcColNo, l.pcColProductCode, l.pcColJan, l.pcColJanFound, l.pcColMaker, l.pcColName, l.pcColNameEn, l.pcColWished,
      for (final c in o.cases) ...['${c.supplierName ?? c.caseNo} ${l.pcColAvailableQty}', '${c.supplierName ?? c.caseNo} ${l.pcColConfirmed}'],
      l.pcColAvailableQty, l.pcColOfferGap, l.pcColConfirmed, l.pcColOrderGap, l.pcColDelivered, l.pcColShipped, l.pcColStock,
    ],
    rows: rows,
    flagged: flagged,
    widths: [6, 14, 16, 16, 12, 30, 20, 8, for (var i = 0; i < 2 * n; i++) 12, 10, 10, 10, 10, 8, 8, 8],
    landscape: true,
  );
}
