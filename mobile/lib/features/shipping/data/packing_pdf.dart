import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../procurement/data/shipment_docs.dart' show cartonSizeText, cartonsText, invoiceDate;
import '../../procurement/domain/carton.dart' show PcPenInk;
import '../../procurement/domain/procurement.dart';
import '../../procurement/presentation/pc_ui.dart' show fmtQty;
import '../../procurement/domain/units.dart';
import '../domain/house_pl.dart';

/// The packing list as an A4 PDF to print: the same as the Excel one —
/// shipper, consignee and the ports, a row to each carton, the totals. A
/// figure not known is a "?"; one reckoned has a ~ before it. No pallets.
Future<Uint8List> buildPackingListPdf(PcShipment s, HousePl pl, {PcInvoiceTerms? terms, Map<String, PcPenInk> inks = const {}}) async {
  final t = terms ?? s.invoice;
  final font = pw.Font.ttf(await rootBundle.load('assets/fonts/pdf/ipag.ttf'));
  final doc = pw.Document(theme: pw.ThemeData.withFont(base: font, bold: font));
  PcPenInk inkOf(PcPackLine x) => inks[(x.productCode ?? '').trim()] ?? const PcPenInk();
  final ink = s.lines.any((x) => inkOf(x).need);
  pw.Widget cell(String v, {bool right = false, bool grey = false}) => pw.Container(
        color: grey ? PdfColors.grey200 : null,
        padding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 2.5),
        child: pw.Text(v, textAlign: right ? pw.TextAlign.right : pw.TextAlign.left, style: const pw.TextStyle(fontSize: 8.5)),
      );
  const right = {1, 4, 6, 7, 9};
  final units = qtyByUnit([for (final b in pl.boxes) for (final i in b.items) (i.line, i.qty)], t.unit);
  pw.TableRow row(List<String> v, {bool grey = false}) =>
      pw.TableRow(children: [for (final (i, x) in v.indexed) cell(x, right: right.contains(i), grey: grey)]);
  String kg(double? v) => v == null ? '?' : v.toStringAsFixed(2);
  final gw = pl.gw;
  pw.Widget block(String title, String? name, String? address, String? tel) => pw.Expanded(
        child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pw.Text(title, style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700)),
          pw.Text(name ?? '', style: const pw.TextStyle(fontSize: 10)),
          pw.Text([address, if ((tel ?? '').isNotEmpty) 'TEL: $tel'].whereType<String>().join('\n'), style: const pw.TextStyle(fontSize: 8.5)),
        ]),
      );
  doc.addPage(pw.MultiPage(
    // A row to each carton: a large shipment runs to many pages.
    maxPages: 1000,
    pageFormat: PdfPageFormat.a4,
    margin: const pw.EdgeInsets.all(24),
    footer: (ctx) => pw.Align(
      alignment: pw.Alignment.centerRight,
      child: pw.Text('${t.invoiceNo ?? s.shipNo}   ${ctx.pageNumber} / ${ctx.pagesCount}', style: const pw.TextStyle(fontSize: 8)),
    ),
    build: (_) => [
      pw.Center(child: pw.Text('PACKING LIST', style: const pw.TextStyle(fontSize: 18))),
      pw.SizedBox(height: 8),
      pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        block('SHIPPER / EXPORTER', t.shipperName, t.shipperAddress, t.shipperTel),
        pw.SizedBox(width: 12),
        block('CONSIGNEE', t.consigneeName, t.consigneeAddress, t.consigneeTel),
        pw.SizedBox(width: 12),
        pw.Expanded(
          child: pw.Text([
            'Invoice No.: ${t.invoiceNo ?? s.shipNo}',
            'Date: ${invoiceDate(t.invoiceDate ?? s.shippedOn ?? DateTime.now())}',
            'Mode of Transport: ${t.mode ?? ''}',
            'Vessel / Voy.: ${t.vessel ?? ''}',
            'Port of Loading: ${t.portLoading ?? ''}',
            'Port of Discharge: ${t.portDischarge ?? ''}',
          ].join('\n'), style: const pw.TextStyle(fontSize: 8.5)),
        ),
      ]),
      pw.SizedBox(height: 8),
      pw.Text(
        'Total Packages: ${cartonsText(pl)}   N.W.: ${pl.nw.toStringAsFixed(2)} KG${pl.noWeight.isEmpty ? '' : ' + ?'}   '
        'G.W.: ${gw.toStringAsFixed(2)} KG${pl.weighed ? '' : ' + ?'}   Measurement: ${pl.sized ? '' : '~'}${pl.m3.toStringAsFixed(3)} M3',
        style: const pw.TextStyle(fontSize: 10),
      ),
      pw.SizedBox(height: 6),
      pw.Table(
        border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
        columnWidths: {
          for (final (i, w) in [1.1, 0.9, 3.1, 2.5, 1.2, 0.8, 1.3, 1.3, 1.9, 1.3, if (ink) 2.0].indexed) i: pw.FlexColumnWidth(w),
        },
        children: [
          pw.TableRow(repeat: true, children: [
            for (final (i, h) in ['C/No.', 'Ctns', 'Description of Goods', 'Item No.', "Q'TY", 'Unit', 'N.W. kg', 'G.W. kg', 'Size cm', 'M3', if (ink) 'Ink'].indexed)
              cell(h, right: right.contains(i), grey: true),
          ]),
          for (final b in pl.boxes)
            for (final (i, x) in b.items.indexed)
              row([
                i > 0 ? '' : '${b.no ?? '?'}',
                i > 0 ? '' : (b.no == null ? '?' : '1'),
                (x.line.nameEn ?? '').trim().isEmpty ? x.line.label : x.line.nameEn!.trim(),
                x.line.productCode ?? x.line.janCode ?? '',
                fmtQty(x.qty),
                lineUnit(x.line, t.unit),
                kg(x.nw),
                i > 0 ? '' : kg(b.kg),
                i > 0 ? '' : (b.size == null ? '?' : cartonSizeText(b.size!)),
                i > 0 ? '' : '${b.size == null ? '~' : ''}${b.m3.toStringAsFixed(4)}',
                if (ink) inkOf(x.line).need ? inkOf(x.line).label ?? '?' : '',
              ]),
          row([
            'TOTAL', '${pl.cartons}', '', '', units.values.map(fmtQty).join('\n'), units.keys.join('\n'), pl.nw.toStringAsFixed(2), gw.toStringAsFixed(2), '', pl.m3.toStringAsFixed(3),
            if (ink) '',
          ], grey: true),
        ],
      ),
    ],
  ));
  return doc.save();
}
