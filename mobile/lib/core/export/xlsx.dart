import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:xml/xml.dart';

/// A one-sheet .xlsx workbook: a bold header row that stays on screen while
/// scrolling, and [flagged] cells (row, column; 0-based over [rows]) filled
/// yellow so a person sees at once what needs looking at. Text stays text —
/// a JAN keeps its leading zero and is not turned into 4.9E+12.
///
/// [top] rows come above the header — a document's heading: who it is for,
/// who sends it — with their first cell in bold; [bottom] rows come under the
/// lines (a total), in bold.
/// One sheet of a workbook: its name, heading row, rows, cells to fill
/// yellow (row, column) and column widths; rows above the heading ([top])
/// and below the rows ([bottom]) in bold.
class XlsxSheet {
  const XlsxSheet({
    required this.name,
    required this.headers,
    required this.rows,
    this.flagged = const {},
    this.widths,
    this.top = const [],
    this.bottom = const [],
    this.lists = const [],
    this.landscape = false,
    this.struck = const {},
    this.boldRows = const {},
    this.red = const {},
  });

  final String name;

  /// Cells (row, column over [rows]) in red: what must be put right, set
  /// apart from the yellow ones only to be looked at.
  final Set<(int, int)> red;

  /// Rows (0-based over [rows]) drawn struck through and grey: what is
  /// cancelled, kept in sight.
  final Set<int> struck;

  /// Rows (0-based over [rows]) in bold: a total or a section's heading
  /// among the rows.
  final Set<int> boldRows;

  /// Printed on A4 landscape, fitted to the page's width.
  final bool landscape;

  /// Cells that offer a list to choose from: (range such as B2:B20, the
  /// list as a formula such as BOX_TYPES!\$A\$2:\$A\$9).
  final List<(String, String)> lists;
  final List<String> headers;
  final List<List<Object?>> rows;
  final Set<(int, int)> flagged;
  final List<double>? widths;
  final List<List<Object?>> top;
  final List<List<Object?>> bottom;
}

Uint8List buildXlsx({
  required String sheetName,
  required List<String> headers,
  required List<List<Object?>> rows,
  Set<(int, int)> flagged = const {},
  List<double>? widths,
  List<List<Object?>> top = const [],
  List<List<Object?>> bottom = const [],
  bool landscape = false,
}) =>
    buildXlsxBook([
      XlsxSheet(
          name: sheetName,
          headers: headers,
          rows: rows,
          flagged: flagged,
          widths: widths,
          top: top,
          bottom: bottom,
          landscape: landscape),
    ]);

/// A cell worked out by Excel when the file is opened: [formula] without
/// the leading "=" (H2*K2). [cached] is shown by readers that do not work
/// it out.
class XlsxFormula {
  const XlsxFormula(this.formula, {this.cached});

  final String formula;

  /// A number, or text (a formula that gives text).
  final Object? cached;
}

String _esc(String s) =>
    const HtmlEscape(HtmlEscapeMode.element).convert(s.replaceAll(RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F]'), ''));

String _sheetXml(XlsxSheet x) {
  String cell(int r, int c, Object? v, int style) {
    final ref = '${columnLetters(c)}${r + 1}';
    final s = style == 0 ? '' : ' s="$style"';
    if (v == null || (v is String && v.isEmpty)) return style == 0 ? '' : '<c r="$ref"$s/>';
    if (v is XlsxFormula) {
      final f = v.formula.startsWith('=') ? v.formula.substring(1) : v.formula;
      final cached = v.cached;
      if (cached is String) return '<c r="$ref"$s t="str"><f>${_esc(f)}</f><v>${_esc(cached)}</v></c>';
      return '<c r="$ref"$s><f>${_esc(f)}</f>${cached is num && cached.isFinite ? '<v>$cached</v>' : ''}</c>';
    }
    if (v is num && v.isFinite) return '<c r="$ref"$s><v>$v</v></c>';
    return '<c r="$ref"$s t="inlineStr"><is><t xml:space="preserve">${_esc('$v')}</t></is></c>';
  }

  final head = x.top.length;
  final sheet = StringBuffer()
    ..write('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>')
    ..write('<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">')
    ..write(x.landscape ? '<sheetPr><pageSetUpPr fitToPage="1"/></sheetPr>' : '')
    ..write('<sheetViews><sheetView workbookViewId="0"><pane ySplit="${head + 1}" topLeftCell="A${head + 2}" '
        'activePane="bottomLeft" state="frozen"/></sheetView></sheetViews>');
  final widths = x.widths;
  if (widths != null && widths.isNotEmpty) {
    sheet.write('<cols>');
    for (final (i, w) in widths.indexed) {
      sheet.write('<col min="${i + 1}" max="${i + 1}" width="$w" customWidth="1"/>');
    }
    sheet.write('</cols>');
  }
  sheet.write('<sheetData>');
  for (final (r, row) in x.top.indexed) {
    sheet.write('<row r="${r + 1}">');
    for (final (c, v) in row.indexed) {
      sheet.write(cell(r, c, v, c == 0 ? 3 : 0));
    }
    sheet.write('</row>');
  }
  sheet.write('<row r="${head + 1}">');
  for (final (c, h) in x.headers.indexed) {
    sheet.write(cell(head, c, h, 1));
  }
  sheet.write('</row>');
  for (final (r, row) in x.rows.indexed) {
    sheet.write('<row r="${head + r + 2}">');
    for (var c = 0; c < x.headers.length; c++) {
      final style = x.struck.contains(r)
          ? 4
          : (x.boldRows.contains(r) ? 3 : (x.red.contains((r, c)) ? 5 : (x.flagged.contains((r, c)) ? 2 : 0)));
      sheet.write(cell(head + r + 1, c, c < row.length ? row[c] : null, style));
    }
    sheet.write('</row>');
  }
  for (final (r, row) in x.bottom.indexed) {
    final at = head + x.rows.length + r + 1;
    sheet.write('<row r="${at + 1}">');
    for (final (c, v) in row.indexed) {
      sheet.write(cell(at, c, v, 3));
    }
    sheet.write('</row>');
  }
  sheet.write('</sheetData>');
  if (x.lists.isNotEmpty) {
    sheet.write('<dataValidations count="${x.lists.length}">');
    for (final (range, formula) in x.lists) {
      sheet.write('<dataValidation type="list" allowBlank="1" showErrorMessage="1" sqref="${_esc(range)}">'
          '<formula1>${_esc(formula.startsWith('=') ? formula.substring(1) : formula)}</formula1></dataValidation>');
    }
    sheet.write('</dataValidations>');
  }
  if (x.landscape) {
    sheet.write('<pageMargins left="0.4" right="0.4" top="0.5" bottom="0.5" header="0.3" footer="0.3"/>'
        '<pageSetup paperSize="9" orientation="landscape" fitToWidth="1" fitToHeight="0"/>');
  }
  sheet.write('</worksheet>');
  return sheet.toString();
}

/// A workbook of [sheets], in order (sheet names made valid and unique).
Uint8List buildXlsxBook(List<XlsxSheet> sheets) {
  const styles = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">'
      '<fonts count="3"><font><sz val="11"/><name val="Calibri"/></font><font><b/><sz val="11"/><name val="Calibri"/></font>'
      '<font><strike/><sz val="11"/><color rgb="FF808080"/><name val="Calibri"/></font></fonts>'
      '<fills count="5"><fill><patternFill patternType="none"/></fill><fill><patternFill patternType="gray125"/></fill>'
      '<fill><patternFill patternType="solid"><fgColor rgb="FFE7EEF7"/><bgColor indexed="64"/></patternFill></fill>'
      '<fill><patternFill patternType="solid"><fgColor rgb="FFFFF2A8"/><bgColor indexed="64"/></patternFill></fill>'
      '<fill><patternFill patternType="solid"><fgColor rgb="FFFFC7CE"/><bgColor indexed="64"/></patternFill></fill></fills>'
      '<borders count="1"><border><left/><right/><top/><bottom/><diagonal/></border></borders>'
      '<cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs>'
      '<cellXfs count="6"><xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/>'
      '<xf numFmtId="0" fontId="1" fillId="2" borderId="0" xfId="0" applyFont="1" applyFill="1"/>'
      '<xf numFmtId="0" fontId="0" fillId="3" borderId="0" xfId="0" applyFill="1"/>'
      '<xf numFmtId="0" fontId="1" fillId="0" borderId="0" xfId="0" applyFont="1"/>'
      '<xf numFmtId="0" fontId="2" fillId="0" borderId="0" xfId="0" applyFont="1"/>'
      '<xf numFmtId="0" fontId="0" fillId="4" borderId="0" xfId="0" applyFill="1"/></cellXfs>'
      '</styleSheet>';
  return xlsxPackage([for (final x in sheets) x.name], [for (final x in sheets) _sheetXml(x)], styles);
}

/// Sheet names made valid for Excel (none of \\ / ? * [ ] :, at most 31
/// characters) and unique.
List<String> xlsxSheetNames(List<String> wanted) {
  final names = <String>[];
  for (final w in wanted) {
    var n = (w.isEmpty ? 'Sheet${names.length + 1}' : w).replaceAll(RegExp(r'[\\/?*\[\]:]'), ' ');
    if (n.length > 31) n = n.substring(0, 31);
    var unique = n;
    for (var i = 2; names.contains(unique); i++) {
      unique = '${n.length > 28 ? n.substring(0, 28) : n}($i)';
    }
    names.add(unique);
  }
  return names;
}

/// The .xlsx file around [sheetXmls] (one worksheet each, in order) and
/// [styles] (xl/styles.xml).
Uint8List xlsxPackage(List<String> wantedNames, List<String> sheetXmls, String styles) {
  final names = xlsxSheetNames(wantedNames);
  final overrides = StringBuffer();
  final rels = StringBuffer();
  final entries = StringBuffer();
  for (var i = 0; i < names.length; i++) {
    overrides.write('<Override PartName="/xl/worksheets/sheet${i + 1}.xml" '
        'ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>');
    rels.write('<Relationship Id="rId${i + 1}" '
        'Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet${i + 1}.xml"/>');
    entries.write('<sheet name="${_esc(names[i])}" sheetId="${i + 1}" r:id="rId${i + 1}"/>');
  }
  final archive = Archive()
    ..add(ArchiveFile.string(
        '[Content_Types].xml',
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
            '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
            '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
            '<Default Extension="xml" ContentType="application/xml"/>'
            '<Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>'
            '$overrides'
            '<Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>'
            '</Types>'))
    ..add(ArchiveFile.string(
        '_rels/.rels',
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
            '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
            '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>'
            '</Relationships>'))
    ..add(ArchiveFile.string(
        'xl/workbook.xml',
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
            '<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" '
            'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">'
            '<sheets>$entries</sheets><calcPr calcId="0" fullCalcOnLoad="1"/></workbook>'))
    ..add(ArchiveFile.string(
        'xl/_rels/workbook.xml.rels',
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
            '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
            '$rels'
            '<Relationship Id="rId${names.length + 1}" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>'
            '</Relationships>'))
    ..add(ArchiveFile.string('xl/styles.xml', styles));
  for (var i = 0; i < names.length; i++) {
    archive.add(ArchiveFile.string('xl/worksheets/sheet${i + 1}.xml', sheetXmls[i]));
  }
  return ZipEncoder().encodeBytes(archive);
}

/// A, B, … Z, AA, AB … for a 0-based column.
String columnLetters(int c) {
  var n = c + 1;
  var out = '';
  while (n > 0) {
    final m = (n - 1) % 26;
    out = String.fromCharCode(65 + m) + out;
    n = (n - 1) ~/ 26;
  }
  return out;
}

String _shared(List<String> shared, String v) {
  final i = int.tryParse(v);
  return i != null && i >= 0 && i < shared.length ? shared[i] : '';
}

int _columnIndex(String ref) {
  var n = 0;
  for (final ch in ref.toUpperCase().codeUnits) {
    if (ch < 65 || ch > 90) break;
    n = n * 26 + (ch - 64);
  }
  return n - 1;
}

/// One sheet of a workbook as read: its name and its rows of text.
typedef XlsxSheetRows = ({String name, List<List<String>> rows});

/// The first sheet of an .xlsx as rows of text, the way the cells read:
/// shared and inline strings, numbers (a whole number without ".0"), and
/// empty cells as ''. Throws [FormatException] when the bytes are not a
/// workbook.
List<List<String>> readXlsx(Uint8List bytes) {
  final sheets = readXlsxSheets(bytes, keepRowNumbers: false, firstOnly: true);
  return sheets.isEmpty ? const [] : sheets.first.rows;
}

/// The sheet a workbook opens on (0: the first), as it was last saved.
int xlsxActiveSheet(Uint8List bytes) {
  try {
    final b = ZipDecoder().decodeBytes(bytes).findFile('xl/workbook.xml')?.readBytes();
    if (b == null) return 0;
    final m = RegExp(r'activeTab="(\d+)"').firstMatch(utf8.decode(b, allowMalformed: true));
    return int.tryParse(m?.group(1) ?? '') ?? 0;
  } catch (_) {
    return 0;
  }
}

/// Which file each sheet is (name, path in the zip): workbook.xml → its
/// relationship.
List<(String, String)> _sheetTargets(String? Function(String) text, {bool firstOnly = false}) {
  final targets = <(String, String)>[];
  final wb = text('xl/workbook.xml');
  final rels = text('xl/_rels/workbook.xml.rels');
  if (wb != null && rels != null) {
    final relDoc = XmlDocument.parse(rels);
    for (final sh in XmlDocument.parse(wb).findAllElements('sheet')) {
      final rid = sh.attributes.where((a) => a.name.local == 'id').firstOrNull?.value;
      final target = relDoc
          .findAllElements('Relationship')
          .where((r) => r.getAttribute('Id') == rid)
          .firstOrNull
          ?.getAttribute('Target');
      if (target == null) continue;
      final path = target.startsWith('/') ? target.substring(1) : 'xl/${target.replaceFirst(RegExp(r'^\./'), '')}';
      targets.add((sh.getAttribute('name') ?? 'Sheet${targets.length + 1}', path));
      if (firstOnly) break;
    }
  }
  if (targets.isEmpty) targets.add(('Sheet1', 'xl/worksheets/sheet1.xml'));
  return targets;
}

/// The sheets of an unzipped workbook: each one's name and path in the zip.
List<(String, String)> xlsxSheetPaths(Archive zip) => _sheetTargets((name) {
      final b = zip.findFile(name)?.readBytes();
      return b == null ? null : utf8.decode(b, allowMalformed: true);
    });

/// The workbook as it came, its first sheet's rows in [marks] (0-based, in
/// the order the sheet holds its rows — as [readXlsx] reads them) filled
/// light red with a red frame, and why each was not taken written in a new
/// column at the right ([noteHeading] above it, on row [headerRow] if
/// given). Everything else — values, formulas, other sheets, styles — is
/// kept. Throws [FormatException] when the bytes are not a workbook.
Uint8List markXlsxRows(Uint8List bytes, Map<int, String> marks, {int? headerRow, String noteHeading = ''}) {
  final Archive zip;
  try {
    zip = ZipDecoder().decodeBytes(bytes);
  } catch (_) {
    throw const FormatException('not an xlsx workbook');
  }
  String? text(String name) {
    final b = zip.findFile(name)?.readBytes();
    return b == null ? null : utf8.decode(b, allowMalformed: true);
  }

  final sheetPath = _sheetTargets(text, firstOnly: true).first.$2;
  final sheetText = text(sheetPath);
  final stylesText = text('xl/styles.xml');
  if (sheetText == null || stylesText == null) throw const FormatException('the workbook has no sheet or styles');

  // The styles: one more fill and border, and each cell format used in a
  // marked row copied with them.
  final styles = XmlDocument.parse(stylesText);
  XmlElement part(String name) {
    final found = styles.rootElement.getElement(name);
    if (found != null) return found;
    styles.rootElement.children.add(_xmlElement('<$name/>'));
    return styles.rootElement.getElement(name)!;
  }

  void recount(XmlElement e) {
    if (e.getAttribute('count') != null) e.setAttribute('count', '${e.childElements.length}');
  }

  final fills = part('fills');
  final fillId = fills.childElements.length;
  fills.children.add(
      _xmlElement('<fill><patternFill patternType="solid"><fgColor rgb="FFFFC7CE"/><bgColor indexed="64"/></patternFill></fill>'));
  recount(fills);
  final borders = part('borders');
  final borderId = borders.childElements.length;
  const side = 'style="thin"><color rgb="FFE00000"/>';
  borders.children
      .add(_xmlElement('<border><left $side</left><right $side</right><top $side</top><bottom $side</bottom><diagonal/></border>'));
  recount(borders);
  final xfs = part('cellXfs');
  final xfList = xfs.childElements.toList();
  if (xfList.isEmpty) {
    xfs.children.add(_xmlElement('<xf numFmtId="0" fontId="0" fillId="0" borderId="0"/>'));
    xfList.add(xfs.childElements.first);
  }
  final marked = <int, int>{};
  int markedXf(int old) => marked.putIfAbsent(old, () {
        final copy = xfList[old < xfList.length ? old : 0].copy();
        copy
          ..setAttribute('fillId', '$fillId')
          ..setAttribute('borderId', '$borderId')
          ..setAttribute('applyFill', '1')
          ..setAttribute('applyBorder', '1');
        xfs.children.add(copy);
        return xfs.childElements.length - 1;
      });

  // The sheet: the rows filled and framed, the reason at the right.
  final sheet = XmlDocument.parse(sheetText);
  final rows = sheet.findAllElements('row').toList();
  var lastCol = 0;
  for (final row in rows) {
    var next = 0;
    for (final c in row.findElements('c')) {
      final ref = c.getAttribute('r');
      final col = ref == null ? next : _columnIndex(ref);
      next = col + 1;
      if (col > lastCol) lastCol = col;
    }
  }
  final noteCol = lastCol + 1;
  void addNote(XmlElement row, int index, String note, int style) {
    final at = row.getAttribute('r') ?? '${index + 1}';
    row.children.add(_xmlElement('<c r="${columnLetters(noteCol)}$at" t="inlineStr"${style > 0 ? ' s="$style"' : ''}>'
        '<is><t xml:space="preserve">${_esc(note)}</t></is></c>'));
    row.removeAttribute('spans');
  }

  for (final e in marks.entries) {
    if (e.key < 0 || e.key >= rows.length) continue;
    final row = rows[e.key];
    for (final c in row.findElements('c')) {
      c.setAttribute('s', '${markedXf(int.tryParse(c.getAttribute('s') ?? '') ?? 0)}');
    }
    final plain = markedXf(int.tryParse(row.getAttribute('s') ?? '') ?? 0);
    row
      ..setAttribute('s', '$plain')
      ..setAttribute('customFormat', '1');
    addNote(row, e.key, e.value, plain);
  }
  final head = headerRow;
  if (head != null && head >= 0 && head < rows.length && noteHeading.isNotEmpty && marks.isNotEmpty) {
    addNote(rows[head], head, noteHeading, 0);
  }
  recount(xfs);
  // The used range now reaches the new column.
  final dim = sheet.findAllElements('dimension').firstOrNull;
  final ref = dim?.getAttribute('ref');
  if (dim != null && ref != null && ref.contains(':')) {
    final end = ref.split(':').last;
    final endRow = RegExp(r'\d+$').stringMatch(end) ?? '${rows.length}';
    dim.setAttribute('ref', '${ref.split(':').first}:${columnLetters(noteCol)}$endRow');
  }

  final out = Archive();
  for (final f in zip.files) {
    if (!f.isFile) continue;
    if (f.name == sheetPath) {
      out.add(ArchiveFile.string(f.name, sheet.toXmlString()));
    } else if (f.name == 'xl/styles.xml') {
      out.add(ArchiveFile.string(f.name, styles.toXmlString()));
    } else {
      final b = f.readBytes() ?? Uint8List(0);
      out.add(ArchiveFile(f.name, b.length, b));
    }
  }
  return ZipEncoder().encodeBytes(out);
}

/// The workbook as it came, with [values] written into its first sheet:
/// (row, column) → text, rows 0-based in the order the sheet holds them (as
/// [readXlsx] reads them), columns 0-based. A cell already there takes the
/// text; a new one is made in its place in the row. Each cell written is
/// filled light yellow (what was added, to be seen). Everything else —
/// values, formulas, other sheets, styles — is kept. Throws
/// [FormatException] when the bytes are not a workbook.
Uint8List fillXlsxCells(Uint8List bytes, Map<(int, int), String> values) {
  final Archive zip;
  try {
    zip = ZipDecoder().decodeBytes(bytes);
  } catch (_) {
    throw const FormatException('not an xlsx workbook');
  }
  String? text(String name) {
    final b = zip.findFile(name)?.readBytes();
    return b == null ? null : utf8.decode(b, allowMalformed: true);
  }

  final sheetPath = _sheetTargets(text, firstOnly: true).first.$2;
  final sheetText = text(sheetPath);
  final stylesText = text('xl/styles.xml');
  if (sheetText == null || stylesText == null) throw const FormatException('the workbook has no sheet or styles');

  final styles = XmlDocument.parse(stylesText);
  XmlElement part(String name) {
    final found = styles.rootElement.getElement(name);
    if (found != null) return found;
    styles.rootElement.children.add(_xmlElement('<$name/>'));
    return styles.rootElement.getElement(name)!;
  }

  void recount(XmlElement e) {
    if (e.getAttribute('count') != null) e.setAttribute('count', '${e.childElements.length}');
  }

  final fills = part('fills');
  final fillId = fills.childElements.length;
  fills.children.add(
      _xmlElement('<fill><patternFill patternType="solid"><fgColor rgb="FFFFF2CC"/><bgColor indexed="64"/></patternFill></fill>'));
  recount(fills);
  final xfs = part('cellXfs');
  final xfList = xfs.childElements.toList();
  if (xfList.isEmpty) {
    xfs.children.add(_xmlElement('<xf numFmtId="0" fontId="0" fillId="0" borderId="0"/>'));
    xfList.add(xfs.childElements.first);
  }
  final filled = <int, int>{};
  int filledXf(int old) => filled.putIfAbsent(old, () {
        // Text as text: a JAN stays 13 digits, not a number.
        final copy = xfList[old < xfList.length ? old : 0].copy()
          ..setAttribute('fillId', '$fillId')
          ..setAttribute('applyFill', '1')
          ..setAttribute('numFmtId', '49')
          ..setAttribute('applyNumberFormat', '1');
        xfs.children.add(copy);
        return xfs.childElements.length - 1;
      });

  final sheet = XmlDocument.parse(sheetText);
  final rows = sheet.findAllElements('row').toList();
  var lastCol = 0;
  for (final row in rows) {
    final at = row.getAttribute('r');
    var next = 0;
    for (final c in row.findElements('c')) {
      final ref = c.getAttribute('r');
      final col = ref == null ? next : _columnIndex(ref);
      // Every cell named, so a new one can be put in its place.
      if (ref == null && at != null) c.setAttribute('r', '${columnLetters(col)}$at');
      next = col + 1;
      if (col > lastCol) lastCol = col;
    }
  }
  for (final e in values.entries) {
    final (r, col) = e.key;
    if (r < 0 || r >= rows.length || col < 0) continue;
    final row = rows[r];
    final at = row.getAttribute('r') ?? '${r + 1}';
    if (col > lastCol) lastCol = col;
    final content = '<is><t xml:space="preserve">${_esc(e.value)}</t></is>';
    XmlElement? same;
    XmlElement? after;
    for (final c in row.findElements('c')) {
      final cc = _columnIndex(c.getAttribute('r') ?? 'A1');
      if (cc == col) same = c;
      if (cc > col) {
        after = c;
        break;
      }
    }
    final style = filledXf(int.tryParse((same ?? row).getAttribute('s') ?? '') ?? 0);
    final cell = _xmlElement('<c r="${columnLetters(col)}$at" t="inlineStr" s="$style">$content</c>');
    if (same != null) {
      same.replace(cell);
    } else if (after != null) {
      row.children.insert(row.children.indexOf(after), cell);
    } else {
      row.children.add(cell);
    }
    row.removeAttribute('spans');
  }
  recount(xfs);
  final dim = sheet.findAllElements('dimension').firstOrNull;
  final ref = dim?.getAttribute('ref');
  if (dim != null && ref != null && ref.contains(':')) {
    final end = ref.split(':').last;
    final endRow = RegExp(r'\d+$').stringMatch(end) ?? '${rows.length}';
    final endCol = _columnIndex('${end.replaceAll(RegExp(r'\d'), '')}1');
    if (lastCol > endCol) dim.setAttribute('ref', '${ref.split(':').first}:${columnLetters(lastCol)}$endRow');
  }

  final out = Archive();
  for (final f in zip.files) {
    if (!f.isFile) continue;
    if (f.name == sheetPath) {
      out.add(ArchiveFile.string(f.name, sheet.toXmlString()));
    } else if (f.name == 'xl/styles.xml') {
      out.add(ArchiveFile.string(f.name, styles.toXmlString()));
    } else {
      final b = f.readBytes() ?? Uint8List(0);
      out.add(ArchiveFile(f.name, b.length, b));
    }
  }
  return ZipEncoder().encodeBytes(out);
}

/// One element from its text, ready to be added to a document.
XmlElement _xmlElement(String xml) => XmlDocumentFragment.parse(xml).firstElementChild!.copy();

/// Every sheet of an .xlsx, in the workbook's order. With [keepRowNumbers]
/// a row Excel left out (empty) is an empty row here, so rows[i] is the
/// sheet's row i + 1. A formula reads as the value Excel saved for it.
List<XlsxSheetRows> readXlsxSheets(Uint8List bytes, {bool keepRowNumbers = true, bool firstOnly = false}) {
  final Archive zip;
  try {
    zip = ZipDecoder().decodeBytes(bytes);
  } catch (_) {
    throw const FormatException('not an xlsx workbook');
  }
  String? text(String name) {
    final f = zip.findFile(name);
    final b = f?.readBytes();
    return b == null ? null : utf8.decode(b, allowMalformed: true);
  }

  final targets = _sheetTargets(text, firstOnly: firstOnly);

  final shared = <String>[];
  final sst = text('xl/sharedStrings.xml');
  if (sst != null) {
    for (final si in XmlDocument.parse(sst).findAllElements('si')) {
      // Phonetic runs (rPh) are readings, not the text.
      shared.add(si.findAllElements('t').where((t) => t.parentElement?.name.local != 'rPh').map((t) => t.innerText).join());
    }
  }

  // The cell formats that show a number as a day (Excel's built-in date
  // formats, a Japanese 10月16日, or a format of y, m, d): such a cell reads
  // as the day it shows (2026/10/16), not as the number it holds (46311).
  final dayStyle = <bool>[];
  final styles = text('xl/styles.xml');
  if (styles != null) {
    final doc = XmlDocument.parse(styles);
    final custom = <int, String>{
      for (final f in doc.findAllElements('numFmt'))
        if (int.tryParse(f.getAttribute('numFmtId') ?? '') case final id?) id: f.getAttribute('formatCode') ?? '',
    };
    final xfs = doc.findAllElements('cellXfs').firstOrNull;
    for (final xf in xfs?.findElements('xf') ?? const <XmlElement>[]) {
      final id = int.tryParse(xf.getAttribute('numFmtId') ?? '') ?? 0;
      dayStyle.add(xlsxDayFormat(id, custom[id]));
    }
  }

  bool isDay(XmlElement c) {
    final st = int.tryParse(c.getAttribute('s') ?? '');
    return st != null && st < dayStyle.length && dayStyle[st];
  }

  String number(String v) {
    final d = double.tryParse(v);
    if (d == null) return v;
    if (d == d.roundToDouble() && d.abs() < 1e15) return d.toInt().toString();
    // 50.00000000000001 (55/1.1) reads as 50; a price keeps its decimals.
    final r = double.parse(d.toStringAsFixed(6));
    if (r == r.roundToDouble() && r.abs() < 1e15) return r.toInt().toString();
    return r.toString();
  }

  final out = <XlsxSheetRows>[];
  for (final (name, path) in targets) {
    final sheet = text(path);
    if (sheet == null) {
      if (firstOnly) throw const FormatException('the workbook has no sheet');
      continue;
    }
    final rows = <List<String>>[];
    for (final row in XmlDocument.parse(sheet).findAllElements('row')) {
      if (keepRowNumbers) {
        final at = int.tryParse(row.getAttribute('r') ?? '');
        while (at != null && rows.length < at - 1) {
          rows.add(const []);
        }
      }
      final cells = <int, String>{};
      var next = 0;
      for (final c in row.findElements('c')) {
        final ref = c.getAttribute('r');
        final col = ref == null ? next : _columnIndex(ref);
        next = col + 1;
        final type = c.getAttribute('t');
        final v = c.getElement('v')?.innerText ?? '';
        final String value = switch (type) {
          's' => _shared(shared, v),
          'inlineStr' => c.findAllElements('t').map((t) => t.innerText).join(),
          'str' || 'e' => v,
          'b' => v == '1' ? 'TRUE' : 'FALSE',
          _ when isDay(c) => xlsxDayText(v) ?? number(v),
          _ => number(v),
        };
        cells[col] = value.trim();
      }
      final width = cells.isEmpty ? 0 : cells.keys.reduce((a, b) => a > b ? a : b) + 1;
      rows.add([for (var i = 0; i < width; i++) cells[i] ?? '']);
    }
    // Trailing empty rows say nothing.
    while (rows.isNotEmpty && rows.last.every((c) => c.isEmpty)) {
      rows.removeLast();
    }
    out.add((name: name, rows: rows));
  }
  if (out.isEmpty) throw const FormatException('the workbook has no sheet');
  return out;
}

/// Whether a number format shows a day: Excel's built-in date formats (14–17,
/// 22, 27–36, 50–58 in Japanese), or a format code with a year, a month
/// with a day, or 年月日 — not a time alone.
bool xlsxDayFormat(int id, [String? code]) {
  if ((id >= 14 && id <= 17) || id == 22 || (id >= 27 && id <= 36) || (id >= 50 && id <= 58)) return true;
  if (code == null || code.isEmpty) return false;
  // Quoted text and [colour, locale] left out; 年月日 kept apart as words.
  final bare = code.replaceAll(RegExp(r'"[^"]*"|\\.|\[[^\]]*\]'), '').toLowerCase();
  final quoted = RegExp(r'"([^"]*)"').allMatches(code).map((m) => m.group(1)!).join();
  if (RegExp(r'[年月日]').hasMatch(quoted) && RegExp(r'[ymd]').hasMatch(bare)) return true;
  return bare.contains('y') || bare.contains('d');
}

/// Excel's day number as the day it is: 46311 → 2026/10/16 (with the time
/// when it has one). Null when it is not a day number.
String? xlsxDayText(String v) {
  final d = double.tryParse(v);
  if (d == null || d < 1 || d >= 2958466) return null;
  final t = DateTime.utc(1899, 12, 30).add(Duration(milliseconds: (d * 86400000).round()));
  String two(int n) => n.toString().padLeft(2, '0');
  final day = '${t.year}/${two(t.month)}/${two(t.day)}';
  return t.hour == 0 && t.minute == 0 ? day : '$day ${two(t.hour)}:${two(t.minute)}';
}

/// When an .xlsx file was last saved (docProps/core.xml, dcterms:modified),
/// in local time; null when it does not say.
DateTime? xlsxModified(Uint8List bytes) => _xlsxCoreDay(bytes, 'modified');

/// When an .xlsx file was made (docProps/core.xml, dcterms:created), in
/// local time; null when it does not say.
DateTime? xlsxCreated(Uint8List bytes) => _xlsxCoreDay(bytes, 'created');

DateTime? _xlsxCoreDay(Uint8List bytes, String what) {
  try {
    final zip = ZipDecoder().decodeBytes(bytes);
    final core = zip.findFile('docProps/core.xml');
    if (core == null) return null;
    final text = utf8.decode(core.content as List<int>);
    final m = RegExp('<dcterms:$what[^>]*>([^<]+)</dcterms:$what>').firstMatch(text);
    return m == null ? null : DateTime.tryParse(m[1]!.trim())?.toLocal();
  } catch (_) {
    return null;
  }
}
