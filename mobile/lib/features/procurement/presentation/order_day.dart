import 'dart:convert';
import 'dart:typed_data';

import '../../../core/export/xlsx.dart' show xlsxCreated, xlsxModified;
import '../../../l10n/app_localizations.dart';
import '../domain/procurement.dart';

/// Where an order's 注文日 came from.
enum PcOrderDayFrom {
  /// The file's name (20261009注文_….xlsx).
  fileName,

  /// Written in the file: our 発注表's 発注日, a date the reading found.
  inFile,

  /// When the file was made (Excel's or a PDF's own record).
  made,

  /// The day the file was put in.
  uploaded,
}

/// An order's 注文日 from the file it was made from: its name first, else
/// what is written in it ([sheetDay], then the reading's [read] dates),
/// else when the file was made, else the day it was put in ([uploaded]).
({DateTime day, PcOrderDayFrom from}) pcOrderDay({
  required String name,
  required Uint8List bytes,
  DateTime? sheetDay,
  PcRead? read,
  required DateTime uploaded,
}) {
  DateTime d(DateTime t) => DateTime(t.year, t.month, t.day);
  final byName = wishDateFromFileName(name);
  if (byName != null) return (day: byName, from: PcOrderDayFrom.fileName);
  final written = sheetDay ?? read?.wishDate ?? read?.docDate;
  if (written != null) return (day: d(written), from: PcOrderDayFrom.inFile);
  final made = pcFileMade(name, bytes);
  if (made != null && !made.isAfter(uploaded)) return (day: d(made), from: PcOrderDayFrom.made);
  return (day: d(uploaded), from: PcOrderDayFrom.uploaded);
}

/// When a file was made, from its own record: an Excel's 作成日 (its last
/// save when the 作成日 is more than 30 days older — a copied template keeps
/// the template's), a PDF's CreationDate. Null for other files.
DateTime? pcFileMade(String name, Uint8List bytes) {
  final lower = name.toLowerCase();
  if (RegExp(r'\.xls[xm]$').hasMatch(lower)) {
    final made = xlsxCreated(bytes), saved = xlsxModified(bytes);
    if (made == null) return saved;
    if (saved != null && saved.difference(made).inDays > 30) return saved;
    return made;
  }
  if (lower.endsWith('.pdf')) return pdfCreated(bytes);
  return null;
}

/// A PDF's CreationDate (/CreationDate (D:20261009…)); null when it has none.
DateTime? pdfCreated(Uint8List bytes) {
  final text = latin1.decode(bytes, allowInvalid: true);
  final m = RegExp(r'/CreationDate\s*\(D:(\d{4})(\d{2})(\d{2})').firstMatch(text);
  if (m == null) return null;
  final y = int.parse(m[1]!), mo = int.parse(m[2]!), dd = int.parse(m[3]!);
  final t = DateTime(y, mo, dd);
  return y >= 2000 && y <= 2100 && t.month == mo && t.day == dd ? t : null;
}

/// Where an order's 注文日 came from, in words.
String pcOrderDayFromName(AppLocalizations l, PcOrderDayFrom f) => switch (f) {
      PcOrderDayFrom.fileName => l.odayFromName,
      PcOrderDayFrom.inFile => l.odayFromFile,
      PcOrderDayFrom.made => l.odayFromMade,
      PcOrderDayFrom.uploaded => l.odayFromUpload,
    };
