import 'dart:typed_data';

import '../../../core/export/xlsx.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/order.dart';
import '../domain/procurement.dart';
import '../presentation/pc_ui.dart';

String _d(DateTime? d) => d == null ? '' : fmtDay(d);

/// The inquiry to send to the supplier: for whom, the 識別コード, and per
/// line what is wished — with empty columns for 有無 and 提供可能数, so the
/// answer can come back on the same sheet (and be read in again).
Uint8List buildInquiryXlsx(AppLocalizations l, PcCase c) => buildXlsx(
      sheetName: l.pcStepInquiry,
      top: [
        [l.pcInquiryHeading],
        [l.pcCaseNo, c.caseNo],
        [l.pcSupplier, c.supplierName ?? ''],
        [l.pcWarehouse, c.warehouseName ?? ''],
        [l.pcClassCode, c.classCode ?? ''],
        [l.pcWishDate, _d(c.wishDate)],
        [],
      ],
      headers: [
        l.pcColNo, l.pcColJan, l.pcColMaker, l.pcColProductCode, l.pcColName, l.pcClassCode,
        l.pcColWished, l.pcColAvailable, l.pcColAvailableQty, l.pcColNote,
      ],
      rows: [
        for (final x in c.lines)
          [x.lineNo, x.janCode ?? '', x.maker ?? '', x.productCode ?? '', x.name ?? '', x.classCode ?? c.classCode ?? '',
            x.wished, '', '', x.note ?? ''],
      ],
      bottom: [
        ['', '', '', '', l.pcTotal, '', c.lines.fold<int>(0, (a, x) => a + (x.wished ?? 0))],
      ],
      widths: const [6, 16, 14, 16, 36, 12, 10, 10, 12, 24],
      landscape: true,
    );

/// The order sheet sent back to the supplier after its answer: the final
/// offer (回信修正・最終案, [stage] reply) or the purchase order (正式発注書,
/// [stage] confirm) — per line what was wished, what the supplier can give,
/// and the count now asked for.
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
      [l.pcWarehouse, c.warehouseName ?? ''],
      [l.pcClassCode, c.classCode ?? ''],
      [l.pcWishDate, _d(c.wishDate)],
      [],
    ],
    headers: [
      l.pcColNo, l.pcColJan, l.pcColMaker, l.pcColProductCode, l.pcColName, l.pcClassCode,
      l.pcColWished, l.pcColAvailableQty, confirm ? l.pcColConfirmed : l.pcColReply, l.pcColNote,
    ],
    rows: [
      for (final x in c.lines)
        if (!confirm || (qty(x) ?? 0) > 0)
          [x.lineNo, x.janCode ?? '', x.maker ?? '', x.productCode ?? '', x.name ?? '',
            x.classCode ?? c.classCode ?? '', x.wished, x.availableQty, qty(x), x.note ?? ''],
    ],
    bottom: [
      ['', '', '', '', l.pcTotal, '', c.lines.fold<int>(0, (a, x) => a + (x.wished ?? 0)), '',
        c.lines.fold<int>(0, (a, x) => a + (qty(x) ?? 0))],
    ],
    widths: const [6, 16, 14, 16, 36, 12, 10, 12, 12, 24],
    landscape: true,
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

/// The packing list: per pallet, what is on it (品名, 品番, JAN, 数量,
/// 識別コード, 案件), each pallet closed with its total, and the whole.
Uint8List buildPackingListXlsx(AppLocalizations l, PcShipment s) {
  final rows = <List<Object?>>[];
  final flagged = <(int, int)>{};
  final pallets = {for (final p in s.pallets) p.no: p};
  final nos = {...pallets.keys, ...s.lines.map((e) => e.pallet)}.toList()..sort();
  double kg(double v) => (v * 100).roundToDouble() / 100;
  for (final no in nos) {
    final on = s.lines.where((e) => e.pallet == no).toList();
    final p = pallets[no];
    for (final (i, x) in on.indexed) {
      // A line whose weight is not known: yellow, to be seen to.
      if (x.unitWeightG == null) flagged.add((rows.length, 11));
      rows.add([
        i == 0 ? no : '', x.label, x.nameEn ?? '', x.maker ?? '', x.productCode ?? '', x.janCode ?? '', x.qty, x.classCode ?? '',
        x.caseNo, i == 0 ? (p?.size ?? '') : '', i == 0 ? (p?.weightKg ?? '') : '',
        x.unitWeightG ?? '', x.weightKg == null ? '' : kg(x.weightKg!),
      ]);
    }
    rows.add([
      '', l.pcPalletTotal(no), '', '', '', '', on.fold<int>(0, (a, x) => a + x.qty), '', '', '', '', '', kg(s.palletGoodsKg(no)),
    ]);
  }
  return buildXlsx(
    sheetName: l.pcPackingList,
    top: [
      [l.pcPackingList],
      [l.pcShipNo, s.shipNo],
      [l.pcShipDate, _d(s.shippedOn)],
      [l.pcDestination, s.destination ?? ''],
      [l.pcWarehouse, s.warehouseName ?? ''],
      [l.pcClassCode, s.classCode ?? ''],
      [l.pcPalletCount, nos.length],
      [l.pkGoodsKg, kg(s.goodsKg)],
      [l.pkPalletsKg, kg(s.palletsKg)],
      if (s.unweighed > 0) [l.pkUnweighed, s.unweighed],
      [],
    ],
    headers: [
      l.pcColPallet, l.pcColName, l.pcColNameEn, l.pcColMaker, l.pcColProductCode, l.pcColJan, l.pcColQty, l.pcClassCode,
      l.pcCaseNo, l.pcColPalletSize, l.pcColWeight, l.pkUnitG, l.pkLineKg,
    ],
    rows: rows,
    flagged: flagged,
    bottom: [
      ['', l.pcTotal, '', '', '', '', s.lines.fold<int>(0, (a, x) => a + x.qty), '', '', '', kg(s.palletsKg), '', kg(s.goodsKg)],
    ],
    widths: const [8, 34, 24, 14, 16, 16, 10, 12, 12, 12, 12, 12, 12],
    landscape: true,
  );
}

/// The invoice that goes with a shipment (国内配送): per product the English
/// general name (the description), 品名, 品番, JAN, quantity, unit price and
/// amount, its weight (one, and all of it: 正味), and on which pallets it is
/// — with the net and gross weight of the whole; a missing English name,
/// price or weight filled yellow, to be seen to before it goes.
Uint8List buildShipmentInvoiceXlsx(AppLocalizations l, PcShipment s) {
  final byLine = <int, List<PcPackLine>>{};
  for (final x in s.lines) {
    byLine.putIfAbsent(x.lineId, () => []).add(x);
  }
  final rows = <List<Object?>>[];
  final flagged = <(int, int)>{};
  var total = 0.0;
  var count = 0;
  double kg(double v) => (v * 100).roundToDouble() / 100;
  for (final (i, e) in byLine.entries.indexed) {
    final x = e.value.first;
    final qty = e.value.fold<int>(0, (a, p) => a + p.qty);
    final amount = x.unitPrice == null ? null : x.unitPrice! * qty;
    if ((x.nameEn ?? '').isEmpty) flagged.add((i, 1));
    if (x.unitPrice == null) flagged.add((i, 6));
    // The weight of one and of all (0247); not known: yellow, to be seen to.
    final net = x.unitWeightG == null ? null : kg(x.unitWeightG! * qty / 1000);
    if (x.unitWeightG == null) flagged.add((i, 8));
    total += amount ?? 0;
    count += qty;
    rows.add([
      i + 1, x.nameEn ?? '', x.label, x.productCode ?? '', x.janCode ?? '', qty, x.unitPrice, amount, x.unitWeightG, net,
      ({for (final p in e.value) p.pallet}.toList()..sort()).join(', '), x.classCode ?? '', x.caseNo,
    ]);
  }
  return buildXlsx(
    sheetName: 'Invoice',
    top: [
      ['INVOICE'],
      [l.pcShipNo, s.shipNo],
      [l.pcShipDate, _d(s.shippedOn)],
      [l.pcDestination, s.destination ?? ''],
      [l.pcWarehouse, s.warehouseName ?? ''],
      [l.pcClassCode, s.classCode ?? ''],
      [l.pcPalletCount, {...s.pallets.map((p) => p.no), ...s.lines.map((e) => e.pallet)}.length],
      [l.pkNetKg, kg(s.goodsKg)],
      [l.pkGrossKg, kg(s.palletsKg)],
      if (s.unweighed > 0) [l.pkUnweighed, s.unweighed],
      [],
    ],
    headers: [
      l.pcColNo, l.pcColDescriptionEn, l.pcColName, l.pcColProductCode, l.pcColJan, l.pcColQty, l.pcColUnitPrice,
      l.pcColAmount, l.pkUnitG, l.pkNetKg, l.pcColPallet, l.pcClassCode, l.pcCaseNo,
    ],
    rows: rows,
    flagged: flagged,
    bottom: [
      ['', l.pcTotal, '', '', '', count, '', total, '', kg(s.goodsKg), '', '', ''],
    ],
    widths: const [6, 30, 34, 16, 16, 8, 12, 14, 12, 12, 10, 10, 12],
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
