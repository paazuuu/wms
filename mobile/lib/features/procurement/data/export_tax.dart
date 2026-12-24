import 'dart:typed_data';

import 'package:archive/archive.dart';

import '../../../core/export/xlsx.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/order.dart';
import '../domain/procurement.dart';
import '../presentation/pc_ui.dart';
import 'doc_name.dart' show parseDocName;
import 'shipment_docs.dart' show shipmentAmount;
import 'tax_bundle.dart';

// 輸出ごとの書類一式 and 還付用の一覧（期間）.
//
// One export holds the goods of several orders. Its invoice, packing list
// and 輸出許可通知書 are one set, whatever the orders; what is asked for is to
// be able to go back from it to what was bought. So: the shipment's papers,
// the bills of every order in it, and a table of each line — its order, its
// supplier, its bill. The refund itself is claimed for a taxable period:
// the list of every purchase and every export of it.

/// A bill of the period (0311): a supplier's bill, or one entered on a case.
class PcTaxPurchase {
  const PcTaxPurchase({this.supplier, this.regNo, this.no, this.day, this.amount, this.orders, this.hasFile = false, this.paidOn});

  final String? supplier, regNo, no, orders;
  final DateTime? day, paidOn;

  /// With the tax, without what was carried over from the bill before.
  final double? amount;
  final bool hasFile;

  factory PcTaxPurchase.fromJson(Map<String, dynamic> j) => PcTaxPurchase(
        supplier: j['supplier_name'] as String?,
        regNo: j['registration_number'] as String?,
        no: j['no'] as String?,
        orders: j['orders'] as String?,
        day: DateTime.tryParse('${j['day'] ?? ''}'),
        paidOn: DateTime.tryParse('${j['paid_on'] ?? ''}'),
        amount: double.tryParse('${j['amount'] ?? ''}'),
        hasFile: j['has_file'] == true,
      );
}

/// One line of the shipment and where it was bought.
typedef PcTraceRow = ({PcPackLine line, PcOrder? order, PcCase? from});

/// Each line of [s] with its order and its supplier's case.
List<PcTraceRow> pcExportTrace(PcShipment s, List<PcOrder> orders) {
  final at = <int?, (PcOrder, PcCase)>{
    for (final o in orders)
      for (final c in o.cases)
        for (final x in c.lines) x.id: (o, c),
  };
  return [for (final x in s.lines) (line: x, order: at[x.lineId]?.$1, from: at[x.lineId]?.$2)];
}

List<PcInvoice> _bills(PcCase? c) => [for (final i in c?.invoices ?? const <PcInvoice>[]) if (!i.skipped) i];

/// The files of the export [s]: its own papers, and — of the [orders] in it
/// — only what is of the suppliers whose goods went. A bill several orders
/// share goes in once.
PcBundlePlan pcExportPlan(AppLocalizations l, PcShipment s, List<PcOrder> orders) {
  final trace = pcExportTrace(s, orders);
  final used = {for (final t in trace) if (t.from != null) t.from!.id};
  final files = <PcBundleFile>[];
  final missing = <(String, String)>[];
  final seen = <String>{};
  void add(PcBundlePlan p, [String? orderNo]) {
    for (final f in p.files) {
      if (!seen.add(f.storagePath)) continue;
      final own = orderNo != null && f.group == l.tbGroupOrder;
      files.add(PcBundleFile(
          path: own ? f.path.replaceFirst('/', '/${orderNo.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_')}/') : f.path,
          storagePath: f.storagePath, group: f.group, doc: f.doc, date: f.date, party: f.party, amount: f.amount, number: f.number));
    }
    missing.addAll(p.missing);
  }

  add(pcBundlePlan(l, PcOrder(id: 0, orderNo: s.shipNo, shipments: [s])));
  for (final o in orders) {
    add(
        pcBundlePlan(
            l, PcOrder(id: o.id, orderNo: o.orderNo, docs: o.docs, cases: [for (final c in o.cases) if (used.contains(c.id)) c])),
        o.orderNo);
  }
  for (final t in trace) {
    if (t.from == null) missing.add((l.etNoOrigin, t.line.productCode ?? t.line.label));
  }
  return (files: files, missing: missing);
}

/// What the 輸出許可通知書's name says it was declared for (null: no name
/// says it).
double? pcPermitAmount(PcShipment s) {
  final all = [for (final d in s.docs) if (d.kind == 'other:export_permit') parseDocName(d.fileName).amount].nonNulls;
  return all.isEmpty ? null : all.last;
}

String _day(DateTime? d) => d == null ? '' : fmtDay(d).replaceAll('/', '-');

double _sum(Iterable<double?> xs) => xs.fold(0.0, (a, x) => a + (x ?? 0));

/// 対応表: the export, what to look at, each line with its order and bill,
/// by order, by supplier, the files, and what is still missing.
Uint8List pcExportTraceXlsx(AppLocalizations l, PcShipment s, List<PcOrder> orders, PcBundlePlan plan) {
  final trace = pcExportTrace(s, orders);
  final rows = <List<Object?>>[];
  final flagged = <(int, int)>{};
  for (final (i, t) in trace.indexed) {
    final x = t.line, bills = _bills(t.from), r = i + 2, price = s.invoicePriceOf(x);
    if ((x.nameEn ?? '').isEmpty) flagged.add((i, 0));
    if (t.order == null) flagged.add((i, 5));
    if (bills.isEmpty) flagged.add((i, 8));
    if (x.unitPrice == null) flagged.add((i, 11));
    rows.add([
      x.nameEn ?? '', x.productCode ?? '', x.janCode ?? '', x.label, x.qty,
      t.order?.orderNo ?? x.orderNo ?? '', t.from?.caseNo ?? x.caseNo, t.from?.supplierName ?? '',
      bills.map((b) => b.invoiceNo ?? _day(b.invoicedAt?.toLocal())).join('・'),
      bills.map((b) => _day(b.invoicedAt?.toLocal())).toSet().join('・'),
      bills.map((b) => _day(b.paidAt?.toLocal())).where((d) => d.isNotEmpty).toSet().join('・'),
      x.unitPrice, x.unitPrice == null ? null : XlsxFormula('E$r*L$r', cached: x.unitPrice! * x.qty),
      price, price == null ? null : XlsxFormula('E$r*N$r', cached: price * x.qty),
    ]);
  }
  final n = rows.length;
  final cost = _sum([for (final t in trace) t.line.unitPrice == null ? null : t.line.unitPrice! * t.line.qty]);
  if (n > 0) {
    rows.add([l.etTotal, '', '', '', XlsxFormula('SUM(E2:E${n + 1})', cached: trace.fold<int>(0, (a, t) => a + t.line.qty)), '', '', '', '', '',
      '', '', XlsxFormula('SUM(M2:M${n + 1})', cached: cost), '', XlsxFormula('SUM(O2:O${n + 1})', cached: shipmentAmount(s))]);
  }

  final byOrder = <String, List<PcTraceRow>>{}, bySupplier = <String, List<PcTraceRow>>{};
  for (final t in trace) {
    (byOrder[t.order?.orderNo ?? t.line.orderNo ?? '—'] ??= []).add(t);
    (bySupplier[t.from?.supplierName ?? '—'] ??= []).add(t);
  }
  double value(List<PcTraceRow> xs) => _sum([for (final t in xs) (t.line.unitPrice ?? 0) * t.line.qty]);
  int pieces(List<PcTraceRow> xs) => xs.fold(0, (a, t) => a + t.line.qty);

  final permit = pcPermitAmount(s), inv = shipmentAmount(s);
  final low = permit != null && permit < cost - 1;
  return buildXlsxBook([
    XlsxSheet(
      name: l.etSheetExport,
      headers: [l.tbColField, l.etColValue],
      rows: [
        [l.etShipNo, s.shipNo],
        [l.etInvNo, s.invoice.invoiceNo ?? s.shipNo],
        [l.etShippedOn, _day(s.shippedOn)],
        [l.etConsignee, s.invoice.consigneeName ?? s.destination ?? ''],
        [l.etOrders, byOrder.keys.join('・')],
        [l.etInvTotal, inv],
        [l.etPermitTotal, permit ?? l.etNotKnown],
        [l.etCost, cost],
        if (low) [l.tbColNote, l.etPermitLow],
      ],
      flagged: {if (permit == null) (6, 1), if (low) (8, 1)},
      widths: const [30, 70],
    ),
    XlsxSheet(
      name: l.etSheetTrace,
      headers: [l.etColDescription, l.etColCode, 'JAN', l.etColName, l.etColQty, l.etColOrder, l.etColCase, l.etColSupplier, l.etColBill,
        l.etColBillDay, l.etColPaidDay, l.etColPrice, l.etColAmount, l.etColInvPrice, l.etColInvAmount],
      rows: rows,
      flagged: flagged,
      boldRows: {if (n > 0) n},
      widths: const [22, 18, 16, 32, 10, 14, 14, 16, 20, 14, 14, 12, 14, 14, 14],
      landscape: true,
    ),
    XlsxSheet(
      name: l.etSheetByOrder,
      headers: [l.etColOrder, l.etColLines, l.etColQty, l.etColAmount],
      rows: [for (final e in byOrder.entries) [e.key, e.value.length, pieces(e.value), value(e.value)]],
      widths: const [18, 10, 12, 16],
    ),
    XlsxSheet(
      name: l.etSheetBySupplier,
      headers: [l.etColSupplier, l.etColLines, l.etColQty, l.etColAmount, l.etColBill],
      rows: [
        for (final e in bySupplier.entries)
          [
            e.key, e.value.length, pieces(e.value), value(e.value),
            {for (final t in e.value) for (final b in _bills(t.from)) b.invoiceNo ?? _day(b.invoicedAt?.toLocal())}.join('・'),
          ],
      ],
      widths: const [22, 10, 12, 16, 40],
    ),
    XlsxSheet(
      name: l.tbSheetIndex,
      headers: [l.tbColGroup, l.tbColDoc, l.tbColDate, l.tbColParty, l.tbColAmount, l.tbColNumber, l.tbColFile],
      rows: [for (final f in plan.files) [f.group, f.doc, _day(f.date?.toLocal()), f.party ?? '', f.amount, f.number ?? '', f.path]],
      widths: const [10, 26, 12, 26, 14, 18, 70],
      landscape: true,
    ),
    XlsxSheet(
      name: l.tbSheetMissing,
      headers: [l.tbColDoc, l.tbColWhere],
      rows: [for (final (what, where) in plan.missing) [what, where]],
      flagged: {for (var i = 0; i < plan.missing.length; i++) (i, 0)},
      widths: const [34, 40],
    ),
    XlsxSheet(name: l.tbSheetAbout, headers: [l.tbSheetAbout], rows: [[l.etAbout1], [l.etAbout2], [l.tbAbout2], [l.tbAbout4]], widths: const [120]),
  ]);
}

/// The ZIP of the export: 対応表 first, then each file as [fetch] gives it.
/// (the ZIP, the files in it, what is missing).
Future<(Uint8List, int, int)> pcExportZip(
    AppLocalizations l, PcShipment s, List<PcOrder> orders, Future<Uint8List?> Function(String path) fetch) async {
  final plan = pcExportPlan(l, s, orders);
  final got = <(PcBundleFile, Uint8List)>[];
  final missing = [...plan.missing];
  final used = <String>{};
  for (final f in plan.files) {
    final b = await fetch(f.storagePath);
    if (b == null) {
      missing.add((f.doc, f.path));
      continue;
    }
    var path = f.path;
    for (var n = 2; !used.add(path); n++) {
      path = f.path.replaceFirstMapped(RegExp(r'(\.[^./]+)?$'), (m) => '($n)${m[1] ?? ''}');
    }
    got.add((
      PcBundleFile(path: path, storagePath: f.storagePath, group: f.group, doc: f.doc, date: f.date, party: f.party, amount: f.amount,
          number: f.number),
      b
    ));
  }
  final table = pcExportTraceXlsx(l, s, orders, (files: [for (final (f, _) in got) f], missing: missing));
  final a = Archive()..add(ArchiveFile('00_${l.etSheetTrace}_${s.shipNo}.xlsx', table.length, table));
  for (final (f, b) in got) {
    a.add(ArchiveFile(f.path, b.length, b));
  }
  return (Uint8List.fromList(ZipEncoder().encode(a)), got.length, missing.length);
}

/// 還付用の一覧 of [from]–[to]: the exports and the purchases, each summed by
/// who it was with (largest first, as the 還付申告の明細書 asks), and what is
/// missing.
Uint8List pcTaxPeriodXlsx(AppLocalizations l, DateTime from, DateTime to, List<PcShipment> shipments, List<PcTaxPurchase> purchases) {
  bool within(DateTime? d) => d != null && !d.isBefore(from) && !d.isAfter(to);
  final out = [for (final s in shipments) if (s.status == 'shipped' && within(s.shippedOn)) s]
    ..sort((a, b) => a.shippedOn!.compareTo(b.shippedOn!));
  final missing = <List<Object?>>[];
  bool has(PcShipment s, String kind) => s.docs.any((d) => d.kind == kind);
  String mark(bool v) => v ? '○' : l.etNone;
  String who(PcShipment s) => (s.invoice.consigneeName ?? s.destination ?? '').split('\n').first.trim();

  final ex = <List<Object?>>[];
  final exFlag = <(int, int)>{};
  for (final (i, s) in out.indexed) {
    final permit = pcPermitAmount(s), inv = shipmentAmount(s);
    ex.add([_day(s.shippedOn), s.invoice.invoiceNo ?? s.shipNo, who(s), inv, permit, s.orders.map((o) => o.$2).join('・'), mark(has(s, 'invoice')),
      mark(has(s, 'packing_list')), mark(has(s, 'other:export_permit')), mark(has(s, 'other:bl_awb'))]);
    if (permit != null && (permit - inv).abs() >= 1) {
      exFlag.addAll({(i, 3), (i, 4)});
      missing.add([l.etPermitDiffers, s.shipNo]);
    }
    for (final (c, kind, label) in [
      (6, 'invoice', l.pcDocInvoice),
      (7, 'packing_list', l.pcDocPackingList),
      (8, 'other:export_permit', l.docExportPermit),
      (9, 'other:bl_awb', l.docBlAwb),
    ]) {
      if (has(s, kind)) continue;
      exFlag.add((i, c));
      missing.add([label, s.shipNo]);
    }
  }

  final pu = <List<Object?>>[];
  final puFlag = <(int, int)>{};
  for (final (i, p) in purchases.indexed) {
    pu.add([_day(p.day), p.no ?? '', p.supplier ?? '', p.regNo ?? '', p.amount, p.orders ?? '', _day(p.paidOn), mark(p.hasFile)]);
    final where = [p.supplier ?? '', p.no ?? p.orders ?? ''].where((t) => t.isNotEmpty).join(' ');
    for (final (c, bad, label) in [
      (0, p.day == null, l.etNoDay),
      (3, (p.regNo ?? '').isEmpty, l.etNoRegNo),
      (4, p.amount == null, l.etNoAmount),
      (7, !p.hasFile, l.tbSupplierInvoice),
    ]) {
      if (!bad) continue;
      puFlag.add((i, c));
      missing.add([label, where]);
    }
  }

  List<List<Object?>> sums(Iterable<(String, double)> xs) {
    final by = <String, (int, double)>{};
    for (final (k, v) in xs) {
      final had = by[k] ?? (0, 0.0);
      by[k] = (had.$1 + 1, had.$2 + v);
    }
    final list = by.entries.toList()..sort((a, b) => b.value.$2.compareTo(a.value.$2));
    return [for (final e in list) [e.key, e.value.$1, e.value.$2]];
  }

  List<Object?> total(int n, String col, int before, double cached, int after) =>
      [l.etTotal, ...List.filled(before - 1, ''), XlsxFormula('SUM(${col}2:$col${n + 1})', cached: cached), ...List.filled(after, '')];

  return buildXlsxBook([
    XlsxSheet(
      name: l.etSheetExports,
      headers: [l.etShippedOn, l.etInvNo, l.etConsignee, l.etInvTotal, l.etPermitTotal, l.etOrders, l.pcDocInvoice, l.pcDocPackingList,
        l.docExportPermit, l.docBlAwb],
      rows: [...ex, if (ex.isNotEmpty) total(ex.length, 'D', 3, _sum([for (final s in out) shipmentAmount(s)]), 6)],
      flagged: exFlag,
      boldRows: {if (ex.isNotEmpty) ex.length},
      widths: const [12, 18, 34, 16, 18, 30, 12, 16, 18, 12],
      landscape: true,
    ),
    XlsxSheet(
      name: l.etSheetByCustomer,
      headers: [l.etConsignee, l.etColCount, l.etInvTotal],
      rows: sums([for (final s in out) (who(s), shipmentAmount(s))]),
      widths: const [40, 10, 18],
    ),
    XlsxSheet(
      name: l.etSheetPurchases,
      headers: [l.etColBillDay, l.etColBill, l.etColSupplier, l.etColRegNo, l.etColAmountTax, l.etOrders, l.etColPaidDay, l.etColFile],
      rows: [...pu, if (pu.isNotEmpty) total(pu.length, 'E', 4, _sum([for (final p in purchases) p.amount]), 3)],
      flagged: puFlag,
      boldRows: {if (pu.isNotEmpty) pu.length},
      widths: const [12, 20, 22, 20, 18, 30, 12, 14],
      landscape: true,
    ),
    XlsxSheet(
      name: l.etSheetPurchasesBy,
      headers: [l.etColSupplier, l.etColCount, l.etColAmountTax],
      rows: sums([for (final p in purchases) (p.supplier ?? '—', p.amount ?? 0)]),
      widths: const [30, 10, 18],
    ),
    XlsxSheet(
      name: l.tbSheetMissing,
      headers: [l.tbColDoc, l.tbColWhere],
      rows: missing,
      flagged: {for (var i = 0; i < missing.length; i++) (i, 0)},
      widths: const [40, 40],
    ),
    XlsxSheet(
      name: l.tbSheetAbout,
      headers: [l.etPeriod(_day(from), _day(to))],
      rows: [[l.etAbout3], [l.etAbout4], [l.etAbout5], [l.tbAbout2], [l.tbAbout4]],
      widths: const [120],
    ),
  ]);
}
