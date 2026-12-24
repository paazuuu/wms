import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:xml/xml.dart';

import 'xlsx.dart';

/// A picture on a row of a sheet: the row's cells and the picture's file.
typedef XlsxRowPicture = ({List<String> cells, String media, Uint8List bytes});

final _dispImg = RegExp(r'DISPIMG\(\s*"([^"]+)"');

/// The pictures of an .xlsx that sit on one row — WPS's picture in a cell
/// (=DISPIMG("ID_…"), the pictures in xl/cellimages.xml) and Excel's picture
/// laid over the sheet, when at least 60% of its height is on that row — so
/// a logo or a stamp across several rows is no row's. Nothing for a file
/// that is not a workbook.
List<XlsxRowPicture> readXlsxRowPictures(Uint8List bytes) {
  final Archive zip;
  final List<XlsxSheetRows> sheets;
  try {
    zip = ZipDecoder().decodeBytes(bytes);
    // Most files hold no picture: their rows are not read again.
    if (!zip.files.any((f) => f.name.startsWith('xl/media/') && f.isFile)) return const [];
    sheets = readXlsxSheets(bytes);
  } catch (_) {
    return const [];
  }
  XmlDocument? doc(String name) {
    final b = zip.findFile(name)?.readBytes();
    if (b == null) return null;
    try {
      return XmlDocument.parse(utf8.decode(b, allowMalformed: true));
    } catch (_) {
      return null;
    }
  }

  // A part's relationships, each target as its path in the zip.
  Map<String, String> rels(String part) {
    final cut = part.lastIndexOf('/');
    final dir = part.substring(0, cut);
    final out = <String, String>{};
    for (final r in doc('$dir/_rels/${part.substring(cut + 1)}.rels')?.findAllElements('Relationship') ?? const <XmlElement>[]) {
      final id = r.getAttribute('Id'), target = r.getAttribute('Target');
      if (id == null || target == null) continue;
      out[id] = target.startsWith('/') ? target.substring(1) : Uri.parse('$dir/').resolve(target).path;
    }
    return out;
  }

  String? embed(XmlElement pic) => pic.descendantElements
      .where((e) => e.name.local == 'blip')
      .expand((e) => e.attributes)
      .where((a) => a.name.local == 'embed')
      .firstOrNull
      ?.value;

  final out = <XlsxRowPicture>[];
  void put(List<String> cells, String? media) {
    if (media == null) return;
    final b = zip.findFile(media)?.readBytes();
    if (b != null && b.isNotEmpty) out.add((cells: cells, media: media, bytes: b));
  }

  // WPS: the picture's name → its file.
  final inCells = <String, String>{};
  const cellPart = 'xl/cellimages.xml';
  final cellRels = rels(cellPart);
  for (final pic in doc(cellPart)?.descendantElements.where((e) => e.name.local == 'pic') ?? const <XmlElement>[]) {
    final name = pic.descendantElements.where((e) => e.name.local == 'cNvPr').firstOrNull?.getAttribute('name');
    final media = cellRels[embed(pic)];
    if (name != null && media != null) inCells[name] = media;
  }

  final paths = {for (final (name, path) in xlsxSheetPaths(zip)) name: path};
  for (final sheet in sheets) {
    for (final cells in sheet.rows) {
      for (final c in cells) {
        final id = _dispImg.firstMatch(c)?.group(1);
        if (id != null) put(cells, inCells[id]);
      }
    }
    final path = paths[sheet.name];
    if (path == null) continue;
    final drawings = [for (final t in rels(path).values) if (t.startsWith('xl/drawings/') && t.endsWith('.xml')) t];
    if (drawings.isEmpty) continue;
    final heights = _rowHeights(doc(path));
    for (final d in drawings) {
      final dr = rels(d);
      for (final a in doc(d)?.descendantElements.where((e) => e.name.local.endsWith('CellAnchor')) ?? const <XmlElement>[]) {
        final row = _rowOf(a, heights);
        if (row == null || row >= sheet.rows.length) continue;
        put(sheet.rows[row], dr[embed(a)]);
      }
    }
  }
  return out;
}

const _emuPerPoint = 12700;

/// Each row's height (0-based) in EMU, as the sheet sets it.
double Function(int row) _rowHeights(XmlDocument? sheet) {
  double? pt(String? v) => v == null ? null : double.tryParse(v);
  final usual = pt(sheet?.findAllElements('sheetFormatPr').firstOrNull?.getAttribute('defaultRowHeight')) ?? 15;
  final own = <int, double>{
    for (final r in sheet?.findAllElements('row') ?? const <XmlElement>[])
      if ((int.tryParse(r.getAttribute('r') ?? ''), pt(r.getAttribute('ht'))) case (final n?, final h?)) n - 1: h,
  };
  return (row) => (own[row] ?? usual) * _emuPerPoint;
}

/// The row an anchored picture is on (0-based); null when it is on several.
int? _rowOf(XmlElement anchor, double Function(int) height) {
  (int, double)? mark(String name) {
    final m = anchor.childElements.where((e) => e.name.local == name).firstOrNull;
    if (m == null) return null;
    String? v(String n) => m.childElements.where((e) => e.name.local == n).firstOrNull?.innerText;
    final row = int.tryParse(v('row') ?? '');
    return row == null ? null : (row, double.tryParse(v('rowOff') ?? '') ?? 0);
  }

  final from = mark('from');
  if (from == null) return null;
  final shares = <int, double>{};
  final to = mark('to');
  if (to != null) {
    if (to.$1 - from.$1 > 20) return null;
    for (var r = from.$1; r <= to.$1; r++) {
      final top = r == from.$1 ? from.$2 : 0.0;
      shares[r] = (r == to.$1 ? to.$2 : height(r)) - top;
    }
  } else {
    // oneCellAnchor: where it starts, and how tall it is.
    var left = double.tryParse(
            anchor.childElements.where((e) => e.name.local == 'ext').firstOrNull?.getAttribute('cy') ?? '') ??
        0;
    var top = from.$2;
    for (var r = from.$1; left > 0 && r <= from.$1 + 20; r++) {
      final part = (height(r) - top).clamp(0, left).toDouble();
      shares[r] = part;
      left -= part;
      top = 0;
    }
  }
  final whole = shares.values.where((s) => s > 0).fold(0.0, (a, b) => a + b);
  if (whole <= 0) return null;
  for (final e in shares.entries) {
    if (e.value / whole >= 0.6) return e.key;
  }
  return null;
}
