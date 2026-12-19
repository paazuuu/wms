import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../catalog/data/pdf_text.dart';
import '../domain/double_pay.dart';
import '../domain/procurement.dart';
import '../domain/transfer.dart';
import 'pc_file_read.dart';

/// What a transfer slip (振込受付書・振込控え) says was sent, and when — read
/// from the PDF's own text where it has one (a bank's slip does: no AI, and
/// the 振込金額 is not taken for the total with the fee), else by the AI.
/// Null when it could not be read at all. [fromText]: read from the text.
/// [marks]: where the AI saw each thing (0298; the text's own places are
/// found when the 資料 is made).
Future<({double? amount, DateTime? day, bool fromText, List<PcMark> marks})?> pcReadTransfer(
    BuildContext context, WidgetRef ref, String name, Uint8List bytes) async {
  if (name.toLowerCase().endsWith('.pdf')) {
    final got = await pcTransferFromPdf(bytes);
    if (got?.amount != null) return (amount: got!.amount, day: got.day, fromText: true, marks: const <PcMark>[]);
  }
  if (!context.mounted) return null;
  final read = await pcReadBytes(context, ref, PcStepKind.invoice, name, bytes);
  if (read == null) return null;
  return (amount: read.read.amount, day: read.read.docDate, fromText: false, marks: read.read.marks);
}

/// A PDF slip's text read (its first pages) into the amount and the day;
/// null where the PDF's text cannot be read here (no pdf.js) or it has none.
Future<({double? amount, DateTime? day})?> pcTransferFromPdf(Uint8List bytes, {PdfTextReader? reader}) async {
  final r = reader ?? pdfTextReader();
  if (r == null) return null;
  try {
    final pages = await r.open(bytes);
    final lines = <String>[];
    for (var n = 1; n <= pages && n <= 3; n++) {
      lines.addAll(pcTextLines(await r.page(n)));
    }
    if (lines.isEmpty) return null;
    return pcTransferFromText(lines.join('\n'));
  } catch (_) {
    return null;
  } finally {
    try {
      await r.close();
    } catch (_) {}
  }
}
