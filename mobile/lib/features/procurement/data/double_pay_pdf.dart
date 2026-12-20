import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../../l10n/app_localizations.dart';
import '../../catalog/data/pdf_text.dart';
import '../domain/double_pay.dart';
import '../presentation/pc_ui.dart';

// 二重払いの資料 (0298): what happened, the flow, the sums, and each paper
// (bill, transfer slip, the supplier's later papers) with boxes round what
// to look at — on the paper and in its file name — red what was paid
// twice, blue the second bill and its goods, yellow when and to whom.

/// A paper's first page as an image (PNG or JPEG bytes); null when it
/// cannot be made one.
typedef PcPageImage = Future<Uint8List?> Function(Uint8List bytes, String fileName);

/// A PDF's first page's text with where it is; null when it has none (a
/// scan) or it cannot be read here.
typedef PcPageText = Future<PdfTextPage?> Function(Uint8List bytes);

const _red = PdfColor.fromInt(0xFFD32F2F);
const _blue = PdfColor.fromInt(0xFF1565C0);
const _yellow = PdfColor.fromInt(0xFFFFA000);
const _grey = PdfColor.fromInt(0xFF5F6368);
const _line = PdfColor.fromInt(0xFFDADCE0);
const _redTint = PdfColor.fromInt(0xFFFBE9E9);
const _blueTint = PdfColor.fromInt(0xFFE8F0FA);
const _yellowTint = PdfColor.fromInt(0xFFFFF3E0);

PdfColor _ink(PcInk i) => switch (i) { PcInk.red => _red, PcInk.blue => _blue, PcInk.yellow => _yellow };
PdfColor _tint(PcInk i) => switch (i) { PcInk.red => _redTint, PcInk.blue => _blueTint, PcInk.yellow => _yellowTint };

/// The first page of a PDF (by pdf.js where there is one), or an image as it is.
Future<Uint8List?> pcFirstPageImage(Uint8List bytes, String fileName) async {
  final n = fileName.toLowerCase();
  if (n.endsWith('.png') || n.endsWith('.jpg') || n.endsWith('.jpeg')) return bytes;
  if (!n.endsWith('.pdf')) return null;
  try {
    await for (final page in Printing.raster(bytes, pages: const [0], dpi: 150)) {
      return await page.toPng();
    }
  } catch (_) {}
  return null;
}

/// The first page's text of a PDF, read by pdf.js where there is one.
Future<PdfTextPage?> pcFirstPageText(Uint8List bytes) async {
  final r = pdfTextReader();
  if (r == null) return null;
  try {
    if (await r.open(bytes) < 1) return null;
    return await r.boxes(1);
  } catch (_) {
    return null;
  } finally {
    try {
      await r.close();
    } catch (_) {}
  }
}

/// An image's size from its header (PNG, JPEG); null when not known.
(int, int)? pcImageSize(Uint8List b) {
  if (b.length > 24 && b[0] == 0x89 && b[1] == 0x50 && b[2] == 0x4E && b[3] == 0x47) {
    int be(int o) => (b[o] << 24) | (b[o + 1] << 16) | (b[o + 2] << 8) | b[o + 3];
    return (be(16), be(20));
  }
  if (b.length > 4 && b[0] == 0xFF && b[1] == 0xD8) {
    var i = 2;
    while (i + 9 < b.length) {
      if (b[i] != 0xFF) return null;
      final m = b[i + 1];
      final len = (b[i + 2] << 8) | b[i + 3];
      if (m >= 0xC0 && m <= 0xCF && m != 0xC4 && m != 0xC8 && m != 0xCC) {
        return ((b[i + 7] << 8) | b[i + 8], (b[i + 5] << 8) | b[i + 6]);
      }
      i += 2 + len;
    }
  }
  return null;
}

/// The parts of a file's name to box: its 8-digit day (yellow) and its
/// amount (the paper's colour).
List<(String, PcInk?)> pcNameParts(String name, PcInk amountInk) {
  final re = RegExp(r'(?<!\d)(20\d{6})(?!\d)|(-?\d{1,3}(?:,\d{3})+|-?\d{4,})');
  final out = <(String, PcInk?)>[];
  var at = 0;
  var dayDone = false, amountDone = false;
  for (final m in re.allMatches(name)) {
    final isDay = m[1] != null;
    if (isDay ? dayDone : amountDone) continue;
    if (m.start > at) out.add((name.substring(at, m.start), null));
    out.add((m[0]!, isDay ? PcInk.yellow : amountInk));
    if (isDay) {
      dayDone = true;
    } else {
      amountDone = true;
    }
    at = m.end;
  }
  if (at < name.length) out.add((name.substring(at), null));
  return out;
}

/// The 資料 of a bill paid twice, as a PDF (A4 landscape). [files]: each
/// paper's bytes by its stored path.
Future<Uint8List> buildDoublePayPdf(
  AppLocalizations l,
  PcDoublePay d, {
  required Map<String, Uint8List> files,
  PcPageImage pageImage = pcFirstPageImage,
  PcPageText pageText = pcFirstPageText,
}) async {
  final font = pw.Font.ttf(await rootBundle.load('assets/fonts/pdf/ipag.ttf'));
  final doc = pw.Document(theme: pw.ThemeData.withFont(base: font, bold: font), title: l.dblTitle);
  String y(double? v) => '¥${fmtMoney(v)}';
  final supplier = d.supplierName ?? d.first.supplierName ?? '';
  final papers = d.papers;
  int? evNo(PcPaperRole role, [int? billId]) {
    final i = papers.indexWhere((p) => p.role == role && (billId == null || p.bill.id == billId));
    return i < 0 ? null : i + 1;
  }

  pw.Widget t(String s, {double size = 10, PdfColor? color, bool bold = false}) =>
      pw.Text(s, style: pw.TextStyle(fontSize: size, color: color, fontWeight: bold ? pw.FontWeight.bold : null));
  pw.Widget panel(PcInk ink, pw.Widget child, {double? height}) => pw.Container(
        height: height,
        padding: const pw.EdgeInsets.all(10),
        decoration: pw.BoxDecoration(color: _tint(ink), border: pw.Border.all(color: _ink(ink), width: 1.6), borderRadius: pw.BorderRadius.circular(6)),
        child: child,
      );
  pw.Widget footer(pw.Context c) => pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
        t(l.dblFooter(supplier, y(d.amount)), size: 8, color: _grey),
        t('${c.pageNumber} / ${c.pagesCount}', size: 8, color: _grey),
      ]);
  const format = PdfPageFormat(842, 595, marginAll: 30);

  final first = d.first, second = d.second;
  final paidTotal = (first.paidAmount ?? 0) + (second.paidAmount ?? 0);
  final billedTotal = (first.amount ?? 0) + (second.goods ?? 0);
  final refundPaper = d.refund;
  final overPaper = d.after.where((a) => a.role != 'refund').firstOrNull;
  final notes = d.notes;
  final warn = d.state == PcDoublePayState.warn;
  final kind = d.kind;

  // What page 1 says, by the kind of finding and whether it is paid yet (0303).
  final subtitle = switch (kind) {
    PcPayCheckKind.carry => warn
        ? l.pckSubCarryWarn(supplier, fmtDay(first.day), y(d.amount))
        : l.dblSubtitle(supplier, fmtDay(first.day), y(d.amount)),
    PcPayCheckKind.sameBill => l.pckSubSame(supplier, fmtDay(first.day), y(second.amount)),
    PcPayCheckKind.overPaid => l.pckSubOver(supplier, fmtDay(first.day), y(d.amount)),
    PcPayCheckKind.supplierSays => l.pckSubSupplier(supplier, fmtDay(first.day), y(d.amount)),
  };
  String sameHow() {
    if (first.docNo != null && first.docNo == second.docNo) return l.pckHowNo(first.docNo!);
    if (first.fileName != null && first.fileName == second.fileName) return l.pckHowFile;
    return l.pckHowDayAmount;
  }

  final whats = <String>[
    ...switch (kind) {
      PcPayCheckKind.carry => [
          l.dblWhat1(fmtDay(first.day), y(first.amount), fmtDay(first.paidOn)),
          l.dblWhat2(fmtDay(second.day), y(second.carryOver), y(second.amount)),
          if (second.paidOn != null) l.dblWhat3(fmtDay(second.paidOn), y(second.paidAmount), y(d.amount), y(second.goods)),
          if (warn) l.pckWhatCarryWarn(y(d.toPay)),
        ],
      PcPayCheckKind.sameBill => [
          first.paidOn == null
              ? l.pckWhatSame1(fmtDay(first.day), y(first.amount))
              : l.dblWhat1(fmtDay(first.day), y(first.amount), fmtDay(first.paidOn)),
          l.pckWhatSame2(sameHow()),
          if (second.paidOn != null) l.pckWhatSamePaid(fmtDay(second.paidOn), y(second.paidAmount)) else l.pckWhatSameWarn,
        ],
      PcPayCheckKind.overPaid => [
          l.pckWhatOver1(fmtDay(first.day), y(first.amount), y(d.toPay)),
          l.pckWhatOver2(fmtDay(first.paidOn), y(first.paidAmount), y(d.amount)),
        ],
      PcPayCheckKind.supplierSays => [l.pckWhatSupplier(fmtDay(first.day), y(d.amount)), l.pckWhatSupplierAsk],
    },
    if (overPaper != null && kind != PcPayCheckKind.supplierSays) l.dblWhat4(fmtDay(overPaper.day), y(overPaper.amount)),
    if (notes.isNotEmpty)
      (notes.any((n) => n.payment == 1) && notes.any((n) => n.payment == 2) ? l.dblWhatNotesBoth : l.dblWhatNotes)(
          fmtDay(notes.first.paper.day), notes.map((n) => n.amount == null ? '「${n.note}」' : '「${n.note}」${y(n.amount)}').join('・')),
    if (refundPaper != null) l.dblWhat5(fmtDay(refundPaper.day), y(d.refunded)),
  ];
  final backRows = [
    (l.dblCalcRefund, refundPaper == null ? '—' : fmtDay(refundPaper.day), y(d.refunded == 0 ? 0 : -d.refunded), PcInk.red),
    (l.dblCalcLeft, '${y(d.amount)} − ${y(d.refunded)}', y(d.amount - d.refunded), PcInk.blue),
  ];
  final calc = <(String, String, String, PcInk)>[
    ...switch (kind) {
      PcPayCheckKind.carry when warn => [
          (l.pckCalcBill, fmtDay(second.day), y(second.amount), PcInk.blue),
          (l.pckCalcAlready, fmtDay(first.paidOn), y(-d.amount), PcInk.red),
          (l.pckCalcToPay, '${y(second.amount)} − ${y(d.amount)}', y(d.toPay), PcInk.blue),
        ],
      PcPayCheckKind.carry => [
          (l.dblCalcPaid, '${y(first.paidAmount)} ＋ ${y(second.paidAmount)}', y(paidTotal), PcInk.blue),
          (l.dblCalcBilled, '${y(first.amount)} ＋ ${y(second.goods)}', y(billedTotal), PcInk.blue),
          (l.dblCalcOver, '${y(paidTotal)} − ${y(billedTotal)}', y(d.amount), PcInk.red),
        ],
      PcPayCheckKind.sameBill => [
          (l.pckCalcFirst, fmtDay(first.day), y(first.amount), PcInk.blue),
          (l.pckCalcSecond, fmtDay(second.day), y(second.amount), PcInk.red),
          (l.pckCalcOnce, '', y(first.amount), PcInk.blue),
          (warn ? l.pckAtRisk : l.dblCalcOver, warn ? '' : '${y(first.paidAmount)} ＋ ${y(second.paidAmount)} − ${y(first.amount)}', y(d.amount), PcInk.red),
        ],
      PcPayCheckKind.overPaid => [
          (l.pckCalcToPay, fmtDay(first.day), y(d.toPay), PcInk.blue),
          (l.dblCalcPaid, fmtDay(first.paidOn), y(first.paidAmount), PcInk.blue),
          (l.dblCalcOver, '${y(first.paidAmount)} − ${y(d.toPay)}', y(d.amount), PcInk.red),
        ],
      PcPayCheckKind.supplierSays => [(l.dblCalcOver, fmtDay(first.day), y(d.amount), PcInk.red)],
    },
    if (!warn) ...backRows,
  ];

  // 1: まとめ
  doc.addPage(pw.Page(
    pageFormat: format,
    build: (c) => pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
      t(l.dblTitle, size: 22),
      pw.SizedBox(height: 4),
      t(subtitle, size: 12),
      pw.SizedBox(height: 14),
      pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.Expanded(
            child: panel(
                PcInk.red,
                height: 84,
                pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
                  t(warn ? l.pckAtRisk : l.dblTwiceAmount, size: 9, color: _grey),
                  pw.SizedBox(height: 4),
                  t(y(d.amount), size: 24, color: _red),
                ]))),
        pw.SizedBox(width: 14),
        pw.Expanded(
            child: panel(
                d.state == PcDoublePayState.refunded ? PcInk.blue : PcInk.red,
                height: 84,
                pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
                  t(l.dblNow, size: 9, color: _grey),
                  pw.SizedBox(height: 6),
                  t(
                      switch (d.state) {
                        PcDoublePayState.refunded => l.dblStateRefunded(fmtDay(refundPaper?.day)),
                        PcDoublePayState.warn => kind == PcPayCheckKind.sameBill ? l.pckStateWarnSame : l.pckStateWarn(y(d.toPay)),
                        PcDoublePayState.twice => l.dblStateTwice(y(d.refunded), y(d.amount)),
                      },
                      size: 13,
                      color: d.state == PcDoublePayState.refunded ? _blue : _red),
                  if (refundPaper != null && evNo(PcPaperRole.refund, refundPaper.id) != null) pw.SizedBox(height: 4),
                  if (refundPaper != null && evNo(PcPaperRole.refund, refundPaper.id) != null)
                    t(l.dblSeeEvidence('${evNo(PcPaperRole.refund, refundPaper.id)}'), size: 8, color: _grey),
                ]))),
      ]),
      pw.SizedBox(height: 16),
      pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.Expanded(
          flex: 3,
          child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            t(l.dblWhat, size: 13),
            pw.SizedBox(height: 6),
            for (final s in whats)
              pw.Padding(padding: const pw.EdgeInsets.only(bottom: 4, left: 6), child: t('・$s')),
            pw.SizedBox(height: 10),
            t(l.dblCalc, size: 13),
            pw.SizedBox(height: 6),
            pw.Table(columnWidths: const {
              0: pw.FixedColumnWidth(110),
              1: pw.FlexColumnWidth(),
              2: pw.FixedColumnWidth(90),
            }, children: [
              for (final (k, how, v, ink) in calc)
                pw.TableRow(children: [
                  pw.Padding(padding: const pw.EdgeInsets.symmetric(vertical: 2), child: t(k)),
                  pw.Padding(padding: const pw.EdgeInsets.symmetric(vertical: 2), child: t(how, color: _grey)),
                  pw.Padding(
                      padding: const pw.EdgeInsets.symmetric(vertical: 2),
                      child: pw.Align(alignment: pw.Alignment.centerRight, child: t(v, size: 11, color: _ink(ink)))),
                ]),
            ]),
          ]),
        ),
        pw.SizedBox(width: 24),
        pw.Expanded(
          flex: 2,
          child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            t(l.dblLegend, size: 13),
            pw.SizedBox(height: 6),
            for (final (ink, s) in [(PcInk.red, l.dblLegendRed), (PcInk.blue, l.dblLegendBlue), (PcInk.yellow, l.dblLegendYellow)])
              pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 5),
                child: pw.Row(children: [
                  pw.Container(
                      width: 22,
                      height: 12,
                      decoration: pw.BoxDecoration(color: _tint(ink), border: pw.Border.all(color: _ink(ink), width: 1.6))),
                  pw.SizedBox(width: 6),
                  pw.Expanded(child: t(s, size: 9)),
                ]),
              ),
            t(l.dblLegendName, size: 8, color: _grey),
          ]),
        ),
      ]),
      pw.Spacer(),
      footer(c),
    ]),
  ));

  // 2: 流れ
  final steps = kind != PcPayCheckKind.carry
      ? <(String, String, String, PcInk, int?)>[
          for (final (i, p) in papers.indexed)
            (
              fmtDay(p.day),
              y(p.role == PcPaperRole.refund ? (p.bill.received ?? p.bill.prevAmount) : p.amount),
              switch (p.role) {
                PcPaperRole.firstBill => l.dblFlowBill1,
                PcPaperRole.firstPayment => kind == PcPayCheckKind.overPaid ? l.pckFlowPayOver(y(d.amount)) : l.dblFlowPay1,
                PcPaperRole.secondBill => l.pckFlowSameAgain,
                PcPaperRole.secondPayment => l.pckFlowPayAgain,
                PcPaperRole.over => kind == PcPayCheckKind.supplierSays ? l.pckFlowSupplier : l.dblFlowOver,
                PcPaperRole.refund => l.dblFlowRefund,
              },
              p.role == PcPaperRole.firstBill && kind == PcPayCheckKind.overPaid ? PcInk.blue : PcInk.red,
              i + 1,
            ),
        ]
      : <(String, String, String, PcInk, int?)>[
    (fmtDay(first.day), y(first.amount), l.dblFlowBill1, PcInk.red, evNo(PcPaperRole.firstBill)),
    if (first.paidOn != null) (fmtDay(first.paidOn), y(first.paidAmount), l.dblFlowPay1, PcInk.red, evNo(PcPaperRole.firstPayment)),
    (fmtDay(second.day), y(second.amount), l.dblFlowBill2(y(second.carryOver), y(second.goods)), PcInk.blue, evNo(PcPaperRole.secondBill)),
    if (second.paidOn != null)
      (fmtDay(second.paidOn), y(second.paidAmount), l.dblFlowPay2(y(d.amount)), PcInk.blue, evNo(PcPaperRole.secondPayment)),
    for (final a in d.after)
      a.role == 'refund'
          ? (fmtDay(a.day), y(a.received ?? a.prevAmount), l.dblFlowRefund, PcInk.red, evNo(PcPaperRole.refund, a.id))
          : (fmtDay(a.day), y(a.amount), l.dblFlowOver, PcInk.red, evNo(PcPaperRole.over, a.id)),
  ];
  final secondNo = evNo(PcPaperRole.secondBill);
  doc.addPage(pw.Page(
    pageFormat: format,
    build: (c) => pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
      pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
        t(l.dblFlow, size: 20),
        pw.SizedBox(width: 12),
        t(l.dblFlowHelp, size: 9, color: _grey),
      ]),
      pw.SizedBox(height: 24),
      pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        for (final (i, (day, amount, what, ink, no)) in steps.indexed) ...[
          if (i > 0)
            pw.Container(width: 18, height: 150, alignment: pw.Alignment.center, child: t('→', size: 14, color: _grey)),
          pw.Expanded(
            child: panel(
              ink,
              height: 150,
              pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
                t(day, size: 11, color: _ink(ink)),
                if (no != null) t(l.dblEvidence('$no'), size: 7, color: _grey),
                pw.SizedBox(height: 8),
                t(amount, size: 12),
                pw.SizedBox(height: 8),
                t(what, size: 9),
              ]),
            ),
          ),
        ],
      ]),
      pw.SizedBox(height: 24),
      panel(
          PcInk.red,
          pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            t(l.dblWhere, size: 12, color: _red),
            pw.SizedBox(height: 6),
            ...switch (kind) {
              PcPayCheckKind.carry => [
                  t(l.dblWhere1(secondNo == null ? '' : l.dblEvidence('$secondNo'))),
                  pw.SizedBox(height: 3),
                  t(l.dblWhere2(fmtDay(second.day), y(second.goods))),
                ],
              PcPayCheckKind.sameBill => [t(l.pckWhereSame(sameHow()))],
              PcPayCheckKind.overPaid => [t(l.pckWhereOver(y(d.toPay), y(first.paidAmount)))],
              PcPayCheckKind.supplierSays => [t(l.pckWhereSupplier)],
            },
          ])),
      pw.Spacer(),
      footer(c),
    ]),
  ));

  // The papers.
  for (final (i, p) in papers.indexed) {
    final no = i + 1;
    final name = p.fileName ?? '';
    final bytes = p.path == null ? null : files[p.path!];
    final image = bytes == null ? null : await pageImage(bytes, name);
    var marks = p.marks;
    if (marks.isEmpty && bytes != null && name.toLowerCase().endsWith('.pdf')) {
      final text = await pageText(bytes);
      if (text != null) marks = pcMarksFromText(text, labels: p.isPayment ? pcSlipLabels : const {}, values: p.values);
    }
    final shown = [
      for (final m in marks)
        if (p.inkOf(m.field, d, value: m.value, day: m.noteDay(p.day)) case final ink?) (m, ink),
    ];
    final size = image == null ? null : pcImageSize(image);
    final paperInk = switch (p.role) {
      PcPaperRole.secondBill || PcPaperRole.secondPayment => PcInk.blue,
      _ => PcInk.red,
    };
    final title = switch (p.role) {
      PcPaperRole.firstBill => l.dblEvBill(fmtDay(p.day), y(p.amount)),
      PcPaperRole.secondBill => l.dblEvBillCarry(fmtDay(p.day), y(p.amount)),
      PcPaperRole.firstPayment => l.dblEvPay1(fmtDay(p.day), y(p.amount)),
      PcPaperRole.secondPayment => l.dblEvPay2(fmtDay(p.day), y(p.amount)),
      PcPaperRole.over => l.dblEvOver(fmtDay(p.day), y(p.amount)),
      PcPaperRole.refund => l.dblEvRefund(fmtDay(p.day)),
    };
    String label(PcMark m) => _label(l, p, m, d, y, evNo(PcPaperRole.firstPayment), evNo(PcPaperRole.secondPayment));
    doc.addPage(pw.Page(
      pageFormat: format,
      build: (c) {
        const areaW = 560.0, areaH = 420.0;
        double? w, h;
        if (size != null) {
          final s = [areaW / size.$1, areaH / size.$2].reduce((a, b) => a < b ? a : b);
          w = size.$1 * s;
          h = size.$2 * s;
        }
        final onPage = [for (final (k, (m, ink)) in shown.indexed) if (m.page == 1) (k + 1, m, ink)];
        // Each box's number tag: over its top left corner, else (another
        // tag there) at its right end.
        final tags = <(double, double)>[];
        if (w != null && h != null) {
          for (final (_, m, _) in onPage) {
            var at = (w * m.box[0] / 1000 - 1, (h * m.box[1] / 1000 - 10).clamp(0, h).toDouble());
            bool hits((double, double) p) => tags.any((q) => (q.$1 - p.$1).abs() < 12 && (q.$2 - p.$2).abs() < 11);
            if (hits(at)) {
              at = ((w * m.box[2] / 1000 + 1).clamp(0, w - 11).toDouble(), (h * (m.box[1] + m.box[3]) / 2000 - 5).clamp(0, h).toDouble());
            }
            tags.add(at);
          }
        }
        return pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
            t(l.dblEvidence('$no'), size: 18),
            pw.SizedBox(width: 12),
            pw.Expanded(child: t(title, size: 13)),
          ]),
          pw.SizedBox(height: 8),
          pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.center, children: [
            t(l.dblFileName, size: 8, color: _grey),
            pw.SizedBox(width: 8),
            pw.Expanded(
              child: pw.Wrap(crossAxisAlignment: pw.WrapCrossAlignment.center, children: [
                for (final (part, ink) in pcNameParts(name.isEmpty ? l.dblNoFile : name, paperInk))
                  ink == null
                      ? t(part, size: 10)
                      : pw.Container(
                          padding: const pw.EdgeInsets.symmetric(horizontal: 2, vertical: 1),
                          decoration: pw.BoxDecoration(color: _tint(ink), border: pw.Border.all(color: _ink(ink), width: 1.6)),
                          child: t(part, size: 10)),
              ]),
            ),
          ]),
          pw.SizedBox(height: 10),
          pw.Expanded(
            child: pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
              if (image != null && w != null && h != null)
                pw.SizedBox(
                  width: w,
                  height: h,
                  child: pw.Stack(children: [
                    pw.Positioned.fill(
                        child: pw.Container(
                            decoration: pw.BoxDecoration(border: pw.Border.all(color: _line, width: 0.5)),
                            child: pw.Image(pw.MemoryImage(image), fit: pw.BoxFit.fill))),
                    for (final (j, (k, m, ink)) in onPage.indexed) ...[
                      pw.Positioned(
                        left: w * m.box[0] / 1000,
                        top: h * m.box[1] / 1000,
                        child: pw.SizedBox(
                          width: w * (m.box[2] - m.box[0]) / 1000,
                          height: h * (m.box[3] - m.box[1]) / 1000,
                          child: pw.Stack(children: [
                            pw.Positioned.fill(child: pw.Opacity(opacity: 0.12, child: pw.Container(color: _ink(ink)))),
                            pw.Positioned.fill(
                                child: pw.Container(decoration: pw.BoxDecoration(border: pw.Border.all(color: _ink(ink), width: 1.8)))),
                          ]),
                        ),
                      ),
                      pw.Positioned(
                        left: tags[j].$1,
                        top: tags[j].$2,
                        child: pw.Container(
                          width: 11,
                          height: 10,
                          color: _ink(ink),
                          alignment: pw.Alignment.center,
                          child: pw.Text('$k', style: const pw.TextStyle(fontSize: 7, color: PdfColors.white)),
                        ),
                      ),
                    ],
                  ]),
                )
              else
                pw.Container(
                  width: areaW,
                  height: 120,
                  alignment: pw.Alignment.center,
                  decoration: pw.BoxDecoration(border: pw.Border.all(color: _line)),
                  child: t(bytes == null ? l.dblNoFile : l.dblNoImage, color: _grey),
                ),
              pw.SizedBox(width: 18),
              pw.Expanded(
                child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
                  t(l.dblLook, size: 12),
                  pw.SizedBox(height: 8),
                  for (final (k, (m, ink)) in shown.indexed)
                    pw.Padding(
                      padding: const pw.EdgeInsets.only(bottom: 7),
                      child: pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
                        pw.Container(
                          width: 13,
                          height: 13,
                          color: _ink(ink),
                          alignment: pw.Alignment.center,
                          child: pw.Text('${k + 1}', style: const pw.TextStyle(fontSize: 8, color: PdfColors.white)),
                        ),
                        pw.SizedBox(width: 6),
                        pw.Expanded(child: t(m.page == 1 ? label(m) : '${label(m)} ${l.dblOnPage('${m.page}')}', size: 9.5)),
                      ]),
                    ),
                  if (shown.isEmpty) ...[
                    t(l.dblNoBoxes, size: 9, color: _grey),
                    pw.SizedBox(height: 6),
                    for (final f in p.values.keys)
                      t(
                          _label(l, p, PcMark(field: f, box: const [0, 0, 1, 1], value: p.values[f]), d, y, evNo(PcPaperRole.firstPayment),
                              evNo(PcPaperRole.secondPayment)),
                          size: 9.5),
                  ],
                ]),
              ),
            ]),
          ),
          footer(c),
        ]);
      },
    ));
  }
  return doc.save();
}

/// What a box shows: the thing, its number, and why it matters here.
String _label(AppLocalizations l, PcPaper p, PcMark m, PcDoublePay d, String Function(double?) y, int? firstPayNo, int? secondPayNo) {
  final b = p.bill;
  final v = m.value;
  double? pick(double? fallback) => v ?? fallback;
  String note(String base, String? why) => why == null ? base : '$base … $why';
  final role = p.role;
  // What a row's 備考 or a handwritten note says, and which payment it names.
  String? said() {
    if (m.note == null) return null;
    final which = d.paymentOf(value: v, day: m.noteDay(p.day));
    final ev = which == 1 ? firstPayNo : (which == 2 ? secondPayNo : null);
    final named = switch (which) {
      1 => l.dblNoteNamesPay1(fmtDay(d.first.paidOn), ev == null ? '' : l.dblEvidence('$ev')),
      2 => l.dblNoteNamesPay2(fmtDay(d.second.paidOn), ev == null ? '' : l.dblEvidence('$ev')),
      _ => null,
    };
    // A row's 備考 that has its own box (memo) is said there.
    final boxed = m.field == 'memo' || p.marks.any((o) => o.field == 'memo' && o.note == m.note);
    final words = boxed ? null : l.dblNoteWritten(m.note!);
    final parts = [if (words != null) words, if (named != null) named];
    return parts.isEmpty ? null : parts.join(' ');
  }

  return switch (m.field) {
    'doc_date' => p.isPayment ? l.dblFPayDay(fmtDay(p.day)) : l.dblFDocDate(fmtDay(p.day)),
    'payee' => l.dblFPayee,
    'status' => l.dblFStatus,
    'amount' when p.isPayment => note(l.dblFSent(y(pick(p.amount))),
        role == PcPaperRole.firstPayment ? l.dblNoteOnce : l.dblNoteTwice(y(d.amount), fmtDay(d.first.paidOn))),
    'amount' => note(
        l.dblFAmount(y(pick(b.amount))),
        switch (role) {
          PcPaperRole.firstBill => l.dblNoteFirstPaid(fmtDay(b.paidOn), firstPayNo == null ? '' : l.dblEvidence('$firstPayNo')),
          PcPaperRole.secondBill => l.dblNoteCarryPlus(y(b.carryOver), y(b.goods)),
          PcPaperRole.over => l.dblNoteOver,
          PcPaperRole.refund => l.dblNoteLeft,
          _ => null,
        }),
    'prev_amount' => note(l.dblFPrev(y(pick(b.prevAmount))), role == PcPaperRole.secondBill ? l.dblNoteBillOf(fmtDay(d.first.day)) : null),
    'received' => note(
        l.dblFReceived(y(pick(b.received))),
        switch (role) {
          PcPaperRole.secondBill => l.dblNoteNotIn,
          PcPaperRole.over => l.dblNoteSum,
          PcPaperRole.refund => l.dblNoteRefund,
          _ => null,
        }),
    'carry_over' => note(
        l.dblFCarry(y(pick(b.carryOver))), role == PcPaperRole.secondBill ? l.dblNoteStillCarried : (role == PcPaperRole.over ? l.dblNoteOver : null)),
    'purchase' => l.dblFPurchase(y(v)),
    'tax' => l.dblFTax(y(v)),
    'payment' => note(l.dblFPayment(y(v)), said() ?? (role == PcPaperRole.refund ? l.dblNoteRefund : null)),
    'memo' => note(v == null ? l.dblFMemo(m.note ?? '') : l.dblFMemoBeside(m.note ?? '', y(v)), said()),
    _ => m.field,
  };
}
