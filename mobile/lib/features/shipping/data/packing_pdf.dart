import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../l10n/app_localizations.dart';
import '../../procurement/domain/procurement.dart';
import '../../procurement/presentation/pc_ui.dart';

/// The packing list as an A4 landscape PDF to print: per pallet a block
/// with what is on it (品名, 品番, JAN, 数量, 識別コード) and its total.
Future<Uint8List> buildPackingListPdf(AppLocalizations l, PcShipment s) async {
  final font = pw.Font.ttf(await rootBundle.load('assets/fonts/pdf/ipag.ttf'));
  final theme = pw.ThemeData.withFont(base: font, bold: font);
  final pallets = {for (final p in s.pallets) p.no: p};
  final nos = {...pallets.keys, ...s.lines.map((e) => e.pallet)}.toList()..sort();
  final doc = pw.Document(theme: theme);
  pw.Widget cell(String t, {bool right = false, bool bold = false}) => pw.Padding(
        padding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 3),
        child: pw.Text(t,
            textAlign: right ? pw.TextAlign.right : pw.TextAlign.left,
            style: pw.TextStyle(fontSize: 9, fontWeight: bold ? pw.FontWeight.bold : null)),
      );
  final head = [
    l.pcColName, l.pcColNameEn, l.pcColMaker, l.pcColProductCode, l.pcColJan, l.pcColQty, l.pcClassCode, l.pcCaseNo, l.pkLineKg,
  ];
  String kg(double v) => v.toStringAsFixed(v >= 100 ? 1 : 2);
  doc.addPage(pw.MultiPage(
    pageFormat: PdfPageFormat.a4.landscape,
    margin: const pw.EdgeInsets.all(24),
    header: (_) => pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
      pw.Text(l.pcPackingList, style: const pw.TextStyle(fontSize: 18)),
      pw.SizedBox(height: 4),
      pw.Text([
        '${l.pcShipNo}: ${s.shipNo}',
        '${l.pcShipDate}: ${fmtDay(s.shippedOn)}',
        '${l.pcDestination}: ${s.destination ?? ''}',
        '${l.pcWarehouse}: ${s.warehouseName ?? ''}',
        if (s.classCode != null) '${l.pcClassCode}: ${s.classCode}',
        '${l.pcPalletCount}: ${nos.length}',
        '${l.pcTotal}: ${fmtQty(s.lines.fold<int>(0, (a, x) => a + x.qty))}',
        '${l.pkGoodsKg}: ${kg(s.goodsKg)} kg',
        '${l.pkPalletsKg}: ${kg(s.palletsKg)} kg',
        if (s.unweighed > 0) '${l.pkUnweighed}: ${s.unweighed}',
      ].join('   '), style: const pw.TextStyle(fontSize: 9)),
      pw.SizedBox(height: 8),
    ]),
    footer: (ctx) => pw.Align(
      alignment: pw.Alignment.centerRight,
      child: pw.Text('${ctx.pageNumber} / ${ctx.pagesCount}', style: const pw.TextStyle(fontSize: 8)),
    ),
    build: (_) => [
      for (final no in nos) ...[
        pw.Container(
          color: PdfColors.grey200,
          padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          child: pw.Text(
            [
              l.pcPalletNo(no),
              if (pallets[no]?.size != null) pallets[no]!.size!,
              if (pallets[no]?.weightKg != null) '${pallets[no]!.weightKg} kg',
              '${l.pkGoods} ${kg(s.palletGoodsKg(no))} kg',
              if (pallets[no]?.note != null) pallets[no]!.note!,
            ].join('   '),
            style: const pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold),
          ),
        ),
        pw.Table(
          border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
          columnWidths: const {
            0: pw.FlexColumnWidth(4.4),
            1: pw.FlexColumnWidth(2.6),
            2: pw.FlexColumnWidth(1.8),
            3: pw.FlexColumnWidth(2),
            4: pw.FlexColumnWidth(2.2),
            5: pw.FlexColumnWidth(1.1),
            6: pw.FlexColumnWidth(1.4),
            7: pw.FlexColumnWidth(1.6),
            8: pw.FlexColumnWidth(1.3),
          },
          children: [
            pw.TableRow(children: [for (final (i, h) in head.indexed) cell(h, bold: true, right: i == 5 || i == 8)]),
            for (final x in s.lines.where((e) => e.pallet == no))
              pw.TableRow(children: [
                cell(x.label),
                cell(x.nameEn ?? ''),
                cell(x.maker ?? ''),
                cell(x.productCode ?? ''),
                cell(x.janCode ?? ''),
                cell(fmtQty(x.qty), right: true),
                cell(x.classCode ?? ''),
                cell(x.caseNo),
                cell(x.weightKg == null ? '?' : kg(x.weightKg!), right: true),
              ]),
            pw.TableRow(children: [
              cell(l.pcPalletTotal(no), bold: true),
              cell(''),
              cell(''),
              cell(''),
              cell(''),
              cell(fmtQty(s.lines.where((e) => e.pallet == no).fold<int>(0, (a, x) => a + x.qty)), right: true, bold: true),
              cell(''),
              cell(''),
              cell(kg(s.palletGoodsKg(no)), right: true, bold: true),
            ]),
          ],
        ),
        pw.SizedBox(height: 10),
      ],
    ],
  ));
  return doc.save();
}
