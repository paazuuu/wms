import 'dart:convert';
import 'dart:typed_data';

import '../../../core/export/xlsx.dart' show XlsxSheetRows, readXlsxSheets, xlsxActiveSheet;

/// What a sheet is wanted for: a list of goods (an order, an answer, a
/// delivery note, a bill), a packing list, or an invoice.
enum SheetWant { goods, packing, invoice }

/// A workbook's sheets that hold something to read, and the one to read
/// first (0328): never the first by its place, for that is often 使い方, the
/// 原本, or the PL when the INV is wanted.
typedef PcBook = ({List<XlsxSheetRows> sheets, int pick});

final _countHead = RegExp(r"数量|個数|(注文|発注|納品|出荷|売上|確定|回答|希望|ct|pcs)数|q'?ty|quantity|pcs", caseSensitive: false);
final _itemHead = RegExp(
    r'品番|型番|型号|货号|jan|ジャンコード|ジャパンコード|バーコード|商品|品名|項目|description|箱番|箱号|carton|model|item',
    caseSensitive: false);
final _priceHead = RegExp(r'単価|金額|单价|总价|unitprice|amount', caseSensitive: false);
final _boxHead = RegExp(r'箱番|箱号|箱號|carton|ctnno|c/no', caseSensitive: false);

String _h(String v) => v.replaceAll(RegExp(r'[\s　]'), '').toLowerCase();

/// The row of a sheet that names its columns (a count and a product, or a
/// carton), in its top 80 rows; null when it has none.
List<String>? sheetHeads(List<List<String>> rows) {
  for (final r in rows.take(80)) {
    final cells = [for (final c in r) _h(c)].where((c) => c.isNotEmpty && c.length <= 40).toList();
    if (cells.length >= 2 && cells.any(_countHead.hasMatch) && cells.any((c) => _itemHead.hasMatch(c) && !_countHead.hasMatch(c))) {
      return cells;
    }
  }
  return null;
}

/// Which sheet of [sheets] is the one wanted; -1 when all are empty.
int pickSheet(List<XlsxSheetRows> sheets, {SheetWant want = SheetWant.goods, int active = 0}) {
  var best = -1, top = -1 << 30;
  for (final (i, s) in sheets.indexed) {
    if (!s.rows.any((r) => r.any((c) => c.trim().isNotEmpty))) continue;
    final name = _h(s.name);
    var p = i == active ? 3 : 0;
    final heads = sheetHeads(s.rows);
    if (heads != null) {
      p += 20;
      final priced = heads.any(_priceHead.hasMatch), boxed = heads.any(_boxHead.hasMatch);
      if (want == SheetWant.packing) p += (boxed ? 10 : 0) - (priced && !boxed ? 10 : 0);
      if (want == SheetWant.invoice) p += (priced ? 10 : 0) - (boxed ? 10 : 0);
    }
    if (RegExp(r'使い方|説明|readme|記入例|見本').hasMatch(name)) p -= 40;
    // Our own sheet sent out and back, and the supplier's working sheet:
    // what they hand in is 提出用.
    if (RegExp(r'提出|送付|最終').hasMatch(name)) p += 8;
    if (RegExp(r'原本|控|旧|元データ').hasMatch(name)) p -= 5;
    if (RegExp(r'入力用|作業').hasMatch(name)) p -= 2;
    if (want == SheetWant.packing && RegExp(r'pl|packing|梱包|装箱').hasMatch(name)) p += 6;
    if (want == SheetWant.packing && RegExp(r'^(inv|iv|invoice)').hasMatch(name)) p -= 10;
    if (want == SheetWant.invoice && RegExp(r'^(inv|iv|invoice)').hasMatch(name)) p += 6;
    if (p > top) (best, top) = (i, p);
  }
  return best;
}

/// The workbook in [bytes], its empty sheets left out; null when the file is
/// no workbook by its name.
PcBook? readBook(String fileName, Uint8List bytes, {SheetWant want = SheetWant.goods}) {
  final lower = fileName.toLowerCase();
  if (!lower.endsWith('.xlsx') && !lower.endsWith('.xlsm')) return null;
  final all = readXlsxSheets(bytes);
  final at = pickSheet(all, want: want, active: xlsxActiveSheet(bytes));
  if (at < 0) return (sheets: const [], pick: 0);
  final kept = [for (final (i, s) in all.indexed) if (i == at || s.rows.any((r) => r.any((c) => c.trim().isNotEmpty))) (i, s)];
  return (
    sheets: [for (final (_, s) in kept) (name: s.name, rows: _trimmed(s.rows))],
    pick: kept.indexWhere((e) => e.$1 == at),
  );
}

/// Rows without the empty cells at their right (some sheets carry 250 of
/// them); the rows keep their numbers.
List<List<String>> _trimmed(List<List<String>> rows) {
  final out = [
    for (final r in rows)
      () {
        var n = r.length;
        while (n > 0 && r[n - 1].trim().isEmpty) {
          n--;
        }
        return n == r.length ? r : r.sublist(0, n);
      }()
  ];
  while (out.isNotEmpty && out.last.isEmpty) {
    out.removeLast();
  }
  return out;
}

/// A spreadsheet's rows, read here (Excel .xlsx, CSV, TSV) — of the sheet
/// named [sheet], else the one that holds what is wanted; null for a file
/// the AI is to read as it is (a PDF, a picture).
List<List<String>>? readSheetRows(String fileName, Uint8List bytes, {SheetWant want = SheetWant.goods, String? sheet}) {
  final lower = fileName.toLowerCase();
  if (readBook(fileName, bytes, want: want) case final b?) {
    if (b.sheets.isEmpty) return const [];
    return b.sheets.where((s) => s.name == sheet).firstOrNull?.rows ?? b.sheets[b.pick].rows;
  }
  if (lower.endsWith('.csv') || lower.endsWith('.txt') || lower.endsWith('.tsv')) {
    final text = utf8.decode(bytes, allowMalformed: true).replaceFirst('\u{FEFF}', '');
    return parseCsv(text, separator: lower.endsWith('.tsv') ? '\t' : ',');
  }
  return null;
}

/// What a file is, for the AI: a PDF or a picture; null for what it cannot read.
String? documentMime(String fileName) {
  final lower = fileName.toLowerCase();
  if (lower.endsWith('.pdf')) return 'application/pdf';
  if (lower.endsWith('.png')) return 'image/png';
  if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) return 'image/jpeg';
  if (lower.endsWith('.webp')) return 'image/webp';
  if (lower.endsWith('.heic')) return 'image/heic';
  // A mail downloaded from Gmail: read for the 正式発注 only.
  if (lower.endsWith('.eml')) return 'message/rfc822';
  return null;
}

/// CSV rows: quoted cells may hold commas, newlines and doubled quotes.
List<List<String>> parseCsv(String text, {String separator = ','}) {
  final rows = <List<String>>[];
  var row = <String>[];
  final cell = StringBuffer();
  var quoted = false;
  for (var i = 0; i < text.length; i++) {
    final ch = text[i];
    if (quoted) {
      if (ch == '"') {
        if (i + 1 < text.length && text[i + 1] == '"') {
          cell.write('"');
          i++;
        } else {
          quoted = false;
        }
      } else {
        cell.write(ch);
      }
    } else if (ch == '"') {
      quoted = true;
    } else if (ch == separator) {
      row.add(cell.toString());
      cell.clear();
    } else if (ch == '\n' || ch == '\r') {
      if (ch == '\r' && i + 1 < text.length && text[i + 1] == '\n') i++;
      row.add(cell.toString());
      cell.clear();
      rows.add(row);
      row = <String>[];
    } else {
      cell.write(ch);
    }
  }
  if (cell.isNotEmpty || row.isNotEmpty) {
    row.add(cell.toString());
    rows.add(row);
  }
  return rows;
}
