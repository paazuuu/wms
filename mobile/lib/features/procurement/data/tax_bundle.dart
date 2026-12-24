import 'dart:typed_data';

import 'package:archive/archive.dart';

import '../../../core/export/xlsx.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/order.dart';
import '../domain/procurement.dart';
import '../presentation/pc_ui.dart';
import 'doc_name.dart' show pcNumbered;

// 書類一式（輸出・税務）: one order's documents and records in one ZIP, for
// keeping (7 years) and for the consumption tax refund on exports — the
// supplier's invoices and payments, the export invoice and packing list, the
// export permit and B/L or AWB, the order's and the cases' own documents,
// what came from the suppliers, and every change. An index lists each file
// with its date, amount and counterparty (to find it by them), and what is
// still missing.

/// One file of the bundle: where it goes, what it is, and from where.
class PcBundleFile {
  const PcBundleFile(
      {required this.path, required this.storagePath, required this.group, required this.doc, this.date, this.party, this.amount, this.number});

  /// Its place in the ZIP.
  final String path;

  /// Where it is kept (procurement-files).
  final String storagePath;
  final String group;
  final String doc;
  final DateTime? date;
  final String? party;
  final double? amount;
  final String? number;
}

typedef PcBundlePlan = ({List<PcBundleFile> files, List<(String, String)> missing});

String _safe(String s) => s.replaceAll(RegExp(r'[\\/:*?"<>|\x00-\x1F]'), '_').trim();

String _day(DateTime? d) => d == null ? '' : fmtDay(d.toLocal()).replaceAll('/', '-');

/// The newest version of each sort of document (and slot).
List<PcDoc> _latest(List<PcDoc> docs) {
  final by = <String, PcDoc>{};
  for (final d in docs) {
    final k = d.kind;
    if (by[k] == null || d.version > by[k]!.version) by[k] = d;
  }
  return by.values.toList();
}

/// What goes into the bundle of [o], and what is missing for it.
PcBundlePlan pcBundlePlan(AppLocalizations l, PcOrder o) {
  final files = <PcBundleFile>[];
  final missing = <(String, String)>[];
  final orderDir = '30_${l.tbGroupOrder}';
  for (final d in _latest(o.docs)) {
    files.add(PcBundleFile(
        path: '$orderDir/${_safe(pcDocLabel(l, d.kind))}_v${d.version}_${_safe(d.fileName)}',
        storagePath: d.path,
        group: l.tbGroupOrder,
        doc: '${pcDocLabel(l, d.kind)} v${d.version}',
        date: d.at,
        number: o.orderNo));
  }
  for (final c in o.cases) {
    final supplier = c.supplierName ?? c.caseNo;
    final dir = '10_${l.tbGroupPurchase}/${_safe('${c.caseNo}_$supplier')}';
    for (final d in _latest(c.docs)) {
      files.add(PcBundleFile(
          path: '$dir/${_safe(pcDocLabel(l, d.kind))}_v${d.version}_${_safe(d.fileName)}',
          storagePath: d.path,
          group: l.tbGroupPurchase,
          doc: '${pcDocLabel(l, d.kind)} v${d.version}',
          date: d.at,
          party: supplier,
          number: c.caseNo));
    }
    for (final s in c.steps) {
      final p = s.storagePath;
      if (p == null || p.isEmpty) continue;
      files.add(PcBundleFile(
          path: '$dir/${_safe(pcStepLabel(l, s.kind))}_${_day(s.at)}_${_safe(s.fileName ?? p.split('/').last)}',
          storagePath: p,
          group: l.tbGroupPurchase,
          doc: pcStepLabel(l, s.kind),
          date: s.at,
          party: supplier,
          number: c.caseNo));
    }
    var invoiced = false;
    for (final i in c.invoices) {
      if (i.invoicePath != null) {
        invoiced = true;
        files.add(PcBundleFile(
            path: '$dir/${_safe(l.tbSupplierInvoice)}_${_safe(i.invoiceNo ?? _day(i.invoicedAt))}_${_safe(i.invoiceFileName ?? i.invoicePath!.split('/').last)}',
            storagePath: i.invoicePath!,
            group: l.tbGroupPurchase,
            doc: l.tbSupplierInvoice,
            date: i.invoicedAt,
            party: supplier,
            amount: i.amount,
            number: i.invoiceNo));
      }
      if (i.skipped) invoiced = true;
      if (i.paymentPath != null) {
        files.add(PcBundleFile(
            path: '$dir/${_safe(l.tbPayment)}_${_day(i.paidAt)}_${_safe(i.paymentFileName ?? i.paymentPath!.split('/').last)}',
            storagePath: i.paymentPath!,
            group: l.tbGroupPurchase,
            doc: l.tbPayment,
            date: i.paidAt,
            party: supplier,
            amount: i.paidAmount,
            number: i.invoiceNo));
      }
    }
    final ordered = c.lines.any((x) => (x.confirmed ?? 0) > 0);
    if (ordered && !invoiced) missing.add((l.tbSupplierInvoice, '${c.caseNo} $supplier'));
  }
  for (final s in o.shipments) {
    final dir = '20_${l.tbGroupExport}/${_safe(s.shipNo)}';
    final latest = _latest(s.docs);
    double? total;
    for (final x in s.lines) {
      final price = s.invoicePriceOf(x);
      if (price != null) total = (total ?? 0) + price * x.qty;
    }
    for (final d in latest) {
      final isInvoice = d.kind == 'invoice';
      files.add(PcBundleFile(
          path: '$dir/${_safe(pcDocLabel(l, d.kind))}_v${d.version}_${_safe(d.fileName)}',
          storagePath: d.path,
          group: l.tbGroupExport,
          doc: '${pcDocLabel(l, d.kind)} v${d.version}',
          date: isInvoice ? (s.invoice.invoiceDate ?? s.shippedOn ?? d.at) : d.at,
          party: s.invoice.consigneeName ?? s.destination,
          amount: isInvoice ? total : null,
          number: isInvoice ? (s.invoice.invoiceNo ?? s.shipNo) : (d.title ?? s.shipNo)));
    }
    if (s.status != 'shipped') continue;
    for (final (kind, label) in [
      ('invoice', l.pcDocInvoice),
      ('packing_list', l.pcDocPackingList),
      ('other:export_permit', l.docExportPermit),
      ('other:bl_awb', l.docBlAwb),
    ]) {
      if (!latest.any((d) => d.kind == kind)) missing.add((label, s.shipNo));
    }
  }
  return (files: files, missing: missing);
}

String _cell(Object? v) => v == null ? '' : (v is Map || v is List ? '$v' : '$v');

/// The index workbook: 目録 (each file, findable by date, amount and
/// counterparty), 要約, 足りない書類, 変更記録 and 保存について.
Uint8List pcBundleIndexXlsx(AppLocalizations l, PcOrder o, PcBundlePlan plan, List<Map<String, dynamic>> changes) {
  final summary = <List<Object?>>[
    [l.tbGroupOrder, o.orderNo, o.title ?? '', _day(o.wishDate), '', ''],
    for (final c in o.cases)
      for (final i in c.invoices)
        [l.tbSupplierInvoice, c.supplierName ?? c.caseNo, i.invoiceNo ?? '', _day(i.invoicedAt), i.amount, _day(i.paidAt)],
    for (final s in o.shipments) ...[
      [l.pcDocInvoice, s.invoice.consigneeName ?? s.destination ?? '', s.invoice.invoiceNo ?? s.shipNo, _day(s.shippedOn), s.status, ''],
      // One export of several orders: its amount is not this order's alone.
      if (s.orders.any((x) => x.$1 != o.id))
        ['', l.etAlsoOrders, [for (final x in s.orders) if (x.$1 != o.id) x.$2].join('・'), '', '', ''],
    ],
  ];
  final changeRows = <List<Object?>>[];
  for (final ch in changes) {
    final before = ch['before'] is Map ? (ch['before'] as Map).cast<String, dynamic>() : const <String, dynamic>{};
    final after = ch['after'] is Map ? (ch['after'] as Map).cast<String, dynamic>() : const <String, dynamic>{};
    final keys = {...before.keys, ...after.keys};
    final when = DateTime.tryParse('${ch['at'] ?? ''}');
    for (final k in keys.isEmpty ? [''] : keys) {
      changeRows.add([
        when == null ? '' : fmtAt(when.toLocal()),
        ch['by'] ?? '',
        '${ch['what'] ?? ''} #${ch['row_id'] ?? ''}${ch['op'] == 'insert' ? ' (+)' : ''}',
        k,
        _cell(before[k]),
        _cell(after[k]),
        ch['note'] ?? '',
      ]);
    }
  }
  return buildXlsxBook([
    XlsxSheet(
      name: l.tbSheetIndex,
      headers: [l.tbColGroup, l.tbColDoc, l.tbColDate, l.tbColParty, l.tbColAmount, l.tbColNumber, l.tbColFile],
      rows: [for (final f in plan.files) [f.group, f.doc, _day(f.date), f.party ?? '', f.amount, f.number ?? '', f.path]],
      widths: const [10, 26, 12, 26, 14, 18, 70],
      landscape: true,
    ),
    XlsxSheet(
      name: l.tbSheetSummary,
      headers: [l.tbColGroup, l.tbColParty, l.tbColNumber, l.tbColDate, l.tbColAmount, l.tbPayment],
      rows: summary,
      widths: const [16, 28, 20, 12, 14, 12],
    ),
    XlsxSheet(
      name: l.tbSheetMissing,
      headers: [l.tbColDoc, l.tbColWhere],
      rows: [for (final (what, where) in plan.missing) [what, where]],
      flagged: {for (var i = 0; i < plan.missing.length; i++) (i, 0)},
      widths: const [30, 40],
    ),
    XlsxSheet(
      name: l.tbSheetChanges,
      headers: [l.tbColWhen, l.tbColWho, l.tbColWhat, l.tbColField, l.tbColBefore, l.tbColAfter, l.tbColNote],
      rows: changeRows,
      widths: const [17, 14, 24, 18, 30, 30, 30],
      landscape: true,
    ),
    XlsxSheet(
      name: l.tbSheetAbout,
      headers: [l.tbSheetAbout],
      rows: [[l.tbAbout1], [l.tbAbout2], [l.tbAbout3], [l.tbAbout4]],
      widths: const [120],
    ),
  ]);
}

/// The ZIP: the index first, then each file as [fetch] gives it (one it
/// cannot give is left out and listed as missing).
Future<(Uint8List, int, int)> pcBundleZip(AppLocalizations l, PcOrder o, Future<Uint8List?> Function(String path) fetch,
    List<Map<String, dynamic>> changes, {Map<String, String> labels = const {}}) async {
  final plan = pcBundlePlan(l, o);
  final got = <(PcBundleFile, Uint8List)>[];
  final missing = [...plan.missing];
  final used = <String>{};
  for (final f in plan.files) {
    final b = await fetch(f.storagePath);
    if (b == null) {
      missing.add((f.doc, f.path));
      continue;
    }
    // Under its number in the order (0284); two of one name in one folder:
    // the second numbered.
    final named = pcNumbered(labels[f.storagePath], f.path);
    var path = named;
    for (var n = 2; used.contains(path); n++) {
      path = named.replaceFirstMapped(RegExp(r'(\.[^./]+)?$'), (m) => '($n)${m[1] ?? ''}');
    }
    used.add(path);
    got.add((
      PcBundleFile(path: path, storagePath: f.storagePath, group: f.group, doc: f.doc, date: f.date, party: f.party, amount: f.amount,
          number: f.number),
      b
    ));
  }
  final finalPlan = (files: [for (final (f, _) in got) f], missing: missing);
  final archive = Archive();
  final index = pcBundleIndexXlsx(l, o, finalPlan, changes);
  archive.add(ArchiveFile('00_${l.tbSheetIndex}_${_safe(o.orderNo)}.xlsx', index.length, index));
  for (final (f, b) in got) {
    archive.add(ArchiveFile(f.path, b.length, b));
  }
  return (Uint8List.fromList(ZipEncoder().encode(archive)), got.length, missing.length);
}
