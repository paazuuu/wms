import 'dart:convert';
import 'dart:typed_data';

import 'xlsx.dart';

/// How a cell of a formal document looks: boxed or not, bold, filled, its
/// number format. Each can also be flagged — filled yellow, to be seen to.
enum XStyle {
  /// Nothing: no box, the default font.
  none,

  /// The document's name: large, bold, centred.
  title,

  /// A section's heading over the table: bold, a little larger.
  subtitle,

  /// Bold, no box.
  bold,

  /// Plain text that wraps, no box (remarks, a block of address).
  plain,

  /// A small grey line (under a signature, a note).
  note,

  /// A boxed label of a header block: bold on light grey.
  label,

  /// A boxed value of a header block, wrapping.
  value,

  /// A boxed value in bold (a name).
  valueBold,

  /// A table's column heading: bold, centred, on light blue.
  head,

  /// A table's text cell, boxed, wrapping.
  text,

  /// A table's text cell, centred.
  center,

  /// A whole number: 1,234.
  int0,

  /// Two decimals: 1,234.50.
  num2,

  /// Three decimals: 0.125 (kg, m³).
  num3,

  /// A total's label: bold on grey, a double line under it.
  totalLabel,
  totalInt0,
  totalNum2,
  totalNum3,

  /// The line a signature goes on.
  signLine,

  /// A unit price as it is: two decimals at least, every further one shown
  /// (12.345 stays 12.345), never rounded.
  price,
}

/// A cell: its value (text, a number, an [XlsxFormula]), how it looks, how
/// many columns and rows it covers (merged) and whether it is flagged.
class XC {
  const XC(this.value, [this.style = XStyle.none, this.cols = 1, this.rows = 1, this.flag = false]);

  /// An empty cell drawn as [style] (a box with nothing in it).
  const XC.blank([this.style = XStyle.text, this.cols = 1, this.rows = 1, this.flag = false]) : value = null;

  final Object? value;
  final XStyle style;
  final int cols;
  final int rows;
  final bool flag;

  XC flagged([bool on = true]) => XC(value, style, cols, rows, on);
}

/// A sheet laid out cell by cell: [rows] of cells by column (null where
/// nothing is, or where a merged cell above or to the left covers it).
class XStyledSheet {
  const XStyledSheet({
    required this.name,
    required this.widths,
    required this.rows,
    this.heights = const {},
    this.landscape = false,
    this.freezeRows = 0,
    this.gridLines = false,
  });

  final String name;
  final List<double> widths;
  final List<List<XC?>> rows;

  /// Row (0-based) → its height in points.
  final Map<int, double> heights;
  final bool landscape;

  /// The rows kept on screen while scrolling (a table's heading).
  final int freezeRows;
  final bool gridLines;
}

String _esc(String s) =>
    const HtmlEscape(HtmlEscapeMode.element).convert(s.replaceAll(RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F]'), ''));

// fonts: 0 regular, 1 bold, 2 title, 3 small grey, 4 subtitle
// fills: 0 none, 1 gray125 (required), 2 heading, 3 flagged, 4 total, 5 label
// borders: 0 none, 1 thin box, 2 total (thin, double under), 3 a line under
// formats: 164 #,##0 · 165 #,##0.00 · 166 #,##0.000
const _spec = <XStyle, (int font, int fill, int border, int fmt, String h, bool wrap)>{
  XStyle.none: (0, 0, 0, 0, '', false),
  XStyle.title: (2, 0, 0, 0, 'center', false),
  XStyle.subtitle: (4, 0, 0, 0, 'left', false),
  XStyle.bold: (1, 0, 0, 0, 'left', false),
  XStyle.plain: (0, 0, 0, 0, 'left', true),
  XStyle.note: (3, 0, 0, 0, 'center', true),
  XStyle.label: (1, 5, 1, 0, 'left', true),
  XStyle.value: (0, 0, 1, 0, 'left', true),
  XStyle.valueBold: (1, 0, 1, 0, 'left', true),
  XStyle.head: (1, 2, 1, 0, 'center', true),
  XStyle.text: (0, 0, 1, 0, 'left', true),
  XStyle.center: (0, 0, 1, 0, 'center', true),
  XStyle.int0: (0, 0, 1, 164, 'right', false),
  XStyle.num2: (0, 0, 1, 165, 'right', false),
  XStyle.num3: (0, 0, 1, 166, 'right', false),
  XStyle.totalLabel: (1, 4, 2, 0, 'center', false),
  XStyle.totalInt0: (1, 4, 2, 164, 'right', false),
  XStyle.totalNum2: (1, 4, 2, 165, 'right', false),
  XStyle.totalNum3: (1, 4, 2, 166, 'right', false),
  XStyle.signLine: (0, 0, 3, 0, 'center', false),
  XStyle.price: (0, 0, 1, 167, 'right', false),
};

/// How many decimals [d] is written with (58.8 → 1, 12.345 → 3).
int _decimals(double d) {
  final m = RegExp(r'\.(\d+)$').firstMatch(d.abs().toString());
  return m == null ? 0 : m.group(1)!.length;
}

int _xf(XStyle s, bool flag) => s.index * 2 + (flag ? 1 : 0);

String _styles() {
  final xfs = StringBuffer();
  for (final s in XStyle.values) {
    final (font, fill, border, fmt, h, wrap) = _spec[s]!;
    for (final flag in [false, true]) {
      final f = flag ? 3 : fill;
      final indent = h == 'left' && border > 0 ? ' indent="1"' : '';
      final align = '<alignment vertical="center"${h.isEmpty ? '' : ' horizontal="$h"'}$indent${wrap ? ' wrapText="1"' : ''}/>';
      xfs.write('<xf numFmtId="$fmt" fontId="$font" fillId="$f" borderId="$border" xfId="0" applyNumberFormat="1" '
          'applyFont="1" applyFill="1" applyBorder="1" applyAlignment="1">$align</xf>');
    }
  }
  const thin = 'style="thin"><color rgb="FF7F7F7F"/>';
  String fill(String rgb) => '<fill><patternFill patternType="solid"><fgColor rgb="$rgb"/><bgColor indexed="64"/></patternFill></fill>';
  return '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">'
      '<numFmts count="4"><numFmt numFmtId="164" formatCode="#,##0"/><numFmt numFmtId="165" formatCode="#,##0.00"/>'
      '<numFmt numFmtId="166" formatCode="#,##0.000"/><numFmt numFmtId="167" formatCode="#,##0.00##########"/></numFmts>'
      '<fonts count="5">'
      '<font><sz val="10"/><name val="Arial"/></font>'
      '<font><b/><sz val="10"/><name val="Arial"/></font>'
      '<font><b/><sz val="20"/><name val="Arial"/></font>'
      '<font><sz val="8"/><color rgb="FF595959"/><name val="Arial"/></font>'
      '<font><b/><sz val="12"/><name val="Arial"/></font>'
      '</fonts>'
      '<fills count="6"><fill><patternFill patternType="none"/></fill><fill><patternFill patternType="gray125"/></fill>'
      '${fill('FFDDE6F2')}${fill('FFFFF2A8')}${fill('FFEDEDED')}${fill('FFF5F5F5')}</fills>'
      '<borders count="4"><border><left/><right/><top/><bottom/><diagonal/></border>'
      '<border><left $thin</left><right $thin</right><top $thin</top><bottom $thin</bottom><diagonal/></border>'
      '<border><left $thin</left><right $thin</right><top $thin</top><bottom style="double"><color rgb="FF000000"/></bottom><diagonal/></border>'
      '<border><left/><right/><top/><bottom style="thin"><color rgb="FF000000"/></bottom><diagonal/></border></borders>'
      '<cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs>'
      '<cellXfs count="${XStyle.values.length * 2}">$xfs</cellXfs>'
      '</styleSheet>';
}

String _cell(int r, int c, Object? v, int style) {
  final ref = '${columnLetters(c)}${r + 1}';
  final s = ' s="$style"';
  if (v == null || (v is String && v.isEmpty)) return '<c r="$ref"$s/>';
  if (v is XlsxFormula) {
    final f = v.formula.startsWith('=') ? v.formula.substring(1) : v.formula;
    final cached = v.cached;
    if (cached is String) return '<c r="$ref"$s t="str"><f>${_esc(f)}</f><v>${_esc(cached)}</v></c>';
    return '<c r="$ref"$s><f>${_esc(f)}</f>${cached is num && cached.isFinite ? '<v>$cached</v>' : ''}</c>';
  }
  if (v is num && v.isFinite) return '<c r="$ref"$s><v>$v</v></c>';
  return '<c r="$ref"$s t="inlineStr"><is><t xml:space="preserve">${_esc('$v')}</t></is></c>';
}

String _sheetXml(XStyledSheet x) {
  // Where a merged cell reaches: the cells it covers drawn in its style, so
  // its box is whole.
  final cover = <(int, int), int>{};
  final merges = <String>[];
  var lastCol = x.widths.length - 1;
  for (final (r, row) in x.rows.indexed) {
    for (final (c, cell) in row.indexed) {
      if (cell == null) continue;
      final xf = _xf(cell.style, cell.flag);
      final c2 = c + cell.cols - 1, r2 = r + cell.rows - 1;
      if (c2 > lastCol) lastCol = c2;
      if (c2 > c || r2 > r) {
        merges.add('${columnLetters(c)}${r + 1}:${columnLetters(c2)}${r2 + 1}');
        for (var rr = r; rr <= r2; rr++) {
          for (var cc = c; cc <= c2; cc++) {
            if (rr != r || cc != c) cover[(rr, cc)] = xf;
          }
        }
      }
    }
  }
  var lastRow = x.rows.length - 1;
  for (final (r, _) in cover.keys) {
    if (r > lastRow) lastRow = r;
  }
  final out = StringBuffer()
    ..write('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>')
    ..write('<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">')
    ..write('<sheetPr><pageSetUpPr fitToPage="1"/></sheetPr>')
    ..write('<sheetViews><sheetView workbookViewId="0"${x.gridLines ? '' : ' showGridLines="0"'}>');
  if (x.freezeRows > 0) {
    out.write('<pane ySplit="${x.freezeRows}" topLeftCell="A${x.freezeRows + 1}" activePane="bottomLeft" state="frozen"/>');
  }
  out.write('</sheetView></sheetViews><cols>');
  for (final (i, w) in x.widths.indexed) {
    out.write('<col min="${i + 1}" max="${i + 1}" width="$w" customWidth="1"/>');
  }
  out.write('</cols><sheetData>');
  for (var r = 0; r <= lastRow; r++) {
    final row = r < x.rows.length ? x.rows[r] : const <XC?>[];
    final h = x.heights[r];
    out.write('<row r="${r + 1}"${h == null ? '' : ' ht="$h" customHeight="1"'}>');
    for (var c = 0; c <= lastCol; c++) {
      final cell = c < row.length ? row[c] : null;
      if (cell != null) {
        out.write(_cell(r, c, cell.value, _xf(cell.style, cell.flag)));
      } else if (cover[(r, c)] case final xf?) {
        out.write(_cell(r, c, null, xf));
      }
    }
    out.write('</row>');
  }
  out.write('</sheetData>');
  if (merges.isNotEmpty) {
    out.write('<mergeCells count="${merges.length}">');
    for (final m in merges) {
      out.write('<mergeCell ref="$m"/>');
    }
    out.write('</mergeCells>');
  }
  out
    ..write('<printOptions horizontalCentered="1"/>')
    ..write('<pageMargins left="0.4" right="0.4" top="0.5" bottom="0.5" header="0.3" footer="0.3"/>')
    ..write('<pageSetup paperSize="9" orientation="${x.landscape ? 'landscape' : 'portrait'}" fitToWidth="1" fitToHeight="0"/>')
    ..write('</worksheet>');
  return out.toString();
}

/// A workbook of formal sheets: boxes, merged cells, number formats, the
/// page set for A4 and fitted to its width.
Uint8List buildStyledXlsx(List<XStyledSheet> sheets) =>
    xlsxPackage([for (final x in sheets) x.name], [for (final x in sheets) _sheetXml(x)], _styles());

/// A plain table as a styled sheet: the heading row kept on screen, text
/// boxed, numbers formatted, [flagged] cells (row, column over [rows])
/// yellow.
XStyledSheet styledTable({
  required String name,
  required List<String> headers,
  required List<List<Object?>> rows,
  required List<double> widths,
  Set<(int, int)> flagged = const {},
  List<Object?>? total,
  bool landscape = true,
}) {
  XC cell(Object? v, bool flag, {bool isTotal = false}) {
    final style = switch (v) {
      int() => isTotal ? XStyle.totalInt0 : XStyle.int0,
      double d when d == d.roundToDouble() => isTotal ? XStyle.totalInt0 : XStyle.int0,
      // More decimals than a format would show (a 単価 such as 12.345 or
      // 0.1234): every one shown, none rounded (0297).
      double d when !isTotal && _decimals(d) > (d.abs() < 1 ? 3 : 2) => XStyle.price,
      double d when d.abs() < 1 => isTotal ? XStyle.totalNum3 : XStyle.num3,
      double() => isTotal ? XStyle.totalNum2 : XStyle.num2,
      _ => isTotal ? XStyle.totalLabel : XStyle.text,
    };
    return XC(v, style, 1, 1, flag);
  }

  return XStyledSheet(
    name: name,
    widths: widths,
    landscape: landscape,
    freezeRows: 1,
    gridLines: true,
    heights: const {0: 30},
    rows: [
      [for (final h in headers) XC(h, XStyle.head)],
      for (final (r, row) in rows.indexed)
        [for (var c = 0; c < headers.length; c++) cell(c < row.length ? row[c] : null, flagged.contains((r, c)))],
      if (total != null) [for (var c = 0; c < headers.length; c++) cell(c < total.length ? total[c] : null, false, isTotal: true)],
    ],
  );
}
