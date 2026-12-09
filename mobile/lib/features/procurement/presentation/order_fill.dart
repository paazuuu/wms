import 'dart:typed_data';

import '../../../core/api/api_result.dart';
import '../../../core/export/xlsx.dart';
import '../../../l10n/app_localizations.dart';
import '../data/procurement_repository.dart';
import '../domain/procurement.dart';
import 'lines_editor.dart';
import 'pc_ui.dart';

/// Where a hit came from, in words: 商品ライブラリ, カタログ（name p.12）, Web.
String pcHitSource(AppLocalizations l, PcCodeHit h) => [
      pcJanSourceLabel(l, h.source),
      if (h.catalog != null) h.catalog!,
      if (h.page != null) 'p.${h.page}',
    ].where((s) => s.isNotEmpty).join(' ');

String _key(String? s) => (s ?? '').toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');

/// [r]'s empty fields given what is known; never one already there. Which
/// were filled.
Set<String> pcFillRow(PcEditRow r, {String? jan, String? maker, String? name, required String from}) {
  if (r.fixed) return const {};
  final got = <String>{};
  void put(String field, dynamic c, String? v) {
    if (v == null || v.trim().isEmpty || c.text.trim().isNotEmpty) return;
    c.text = v.trim();
    r.filled[field] = from;
    got.add(field);
  }

  put('jan', r.jan, jan);
  put('maker', r.maker, maker);
  put('name', r.name, name);
  return got;
}

/// How many of each were filled.
typedef PcFillCount = ({int jan, int maker, int name, int rows});

/// What a wish list leaves out, filled in: the JAN found for each 品番
/// (row.found: library, catalogs, the web), then the maker and name known
/// for its 品番 or JAN (pc_code_fill), then the name the web page gave.
/// Only empty fields; each filled one remembers where from.
Future<PcFillCount> pcFillMissing(ProcurementRepository repo, List<PcEditRow> rows, AppLocalizations l) async {
  final touched = <int, Set<String>>{};
  void add(int i, Set<String> f) => (touched[i] ??= {}).addAll(f);
  for (final (i, r) in rows.indexed) {
    final f = r.found;
    if (f?.jan != null) add(i, pcFillRow(r, jan: f!.jan, from: pcJanSourceLabel(l, f.source)));
    if (f?.maker != null) add(i, pcFillRow(r, maker: f!.maker, from: pcJanSourceLabel(l, f.sources['jan'] ?? f.source)));
  }
  final ask = [
    for (final (i, r) in rows.indexed)
      if (!r.fixed &&
          [r.jan, r.maker, r.name].any((c) => c.text.trim().isEmpty) &&
          (r.code.text.trim().isNotEmpty || r.jan.text.trim().isNotEmpty))
        (i, _t(r.code.text), _t(r.maker.text), _t(r.jan.text)),
  ];
  if (ask.isNotEmpty) {
    final res = await repo.codeFill(ask);
    if (res case ApiSuccess(:final data)) {
      for (final e in data.entries) {
        if (e.key < 0 || e.key >= rows.length) continue;
        final h = e.value;
        add(e.key, pcFillRow(rows[e.key], jan: h.jan, maker: h.maker, name: h.name, from: pcHitSource(l, h)));
      }
    }
  }
  for (final (i, r) in rows.indexed) {
    final f = r.found;
    if (f?.name != null && f?.jan != null && f!.jan == _t(r.jan.text)) {
      add(i, pcFillRow(r, name: f.name, from: pcJanSourceLabel(l, f.source)));
    }
  }
  var jan = 0, maker = 0, name = 0;
  for (final f in touched.values) {
    if (f.contains('jan')) jan++;
    if (f.contains('maker')) maker++;
    if (f.contains('name')) name++;
  }
  return (jan: jan, maker: maker, name: name, rows: touched.values.where((f) => f.isNotEmpty).length);
}

String? _t(String s) => s.trim().isEmpty ? null : s.trim();

/// The columns of a wish list: the heading row and where its 品番, JAN,
/// メーカー and 品名 are (null: not there).
typedef PcWishColumns = ({int header, int? code, int? jan, int? maker, int? name});

PcWishColumns pcWishColumns(List<List<String>> rows) {
  final codeWord = RegExp(r'品番|型番|品目コード|商品コード|製品コード|品目番号|code|model|item\s*no', caseSensitive: false);
  final janWord = RegExp(r'JAN|ＪＡＮ|バーコード|EAN', caseSensitive: false);
  final makerWord = RegExp(r'メーカー|ﾒｰｶｰ|maker|brand|ブランド', caseSensitive: false);
  final nameWord = RegExp(r'品名|商品名|製品名|名称|品目名|name', caseSensitive: false);
  for (var r = 0; r < rows.length && r < 30; r++) {
    int? code, jan, maker, name;
    for (final (c, v) in rows[r].indexed) {
      if (v.isEmpty || v.length > 30) continue;
      if (janWord.hasMatch(v)) {
        jan ??= c;
      } else if (codeWord.hasMatch(v)) {
        code ??= c;
      } else if (makerWord.hasMatch(v)) {
        maker ??= c;
      } else if (nameWord.hasMatch(v) && !v.contains('英')) {
        name ??= c;
      }
    }
    if (code != null || jan != null) return (header: r, code: code, jan: jan, maker: maker, name: name);
  }
  return (header: -1, code: null, jan: null, maker: null, name: null);
}

/// The wish list as it came, completed: what was filled in here written
/// into its empty cells (into its JAN / メーカー / 品名 columns, or new
/// columns at the right when it has none), filled yellow, and where each
/// came from in a column 補充元. Rows are matched by their 品番 (else JAN).
Uint8List pcCompleteWishXlsx(AppLocalizations l, Uint8List original, List<PcEditRow> rows) {
  final sheet = readXlsx(original);
  final cols = pcWishColumns(sheet);
  final width = sheet.fold<int>(0, (a, r) => r.length > a ? r.length : a);
  var nextCol = width;
  final newCols = <String, int>{};
  int colFor(String field, int? own, List<String> line) {
    if (own != null && (own >= line.length || line[own].trim().isEmpty)) return own;
    return newCols.putIfAbsent(field, () => nextCol++);
  }

  final values = <(int, int), String>{};
  final used = <int>{};
  final labels = {'jan': l.pcColJan, 'maker': l.pcColMaker, 'name': l.pcColName};
  for (final r in rows) {
    if (r.filled.isEmpty && r.found?.weightG == null && r.found?.size == null) continue;
    final code = _key(r.code.text);
    final jan = _key(r.read?.janCode);
    int? at;
    for (var i = cols.header + 1; i < sheet.length && at == null; i++) {
      if (used.contains(i)) continue;
      final line = sheet[i];
      final codeHere = cols.code != null && cols.code! < line.length
          ? _key(line[cols.code!]) == code
          : line.any((v) => _key(v) == code);
      if ((code.length >= 3 && codeHere) || (jan.length >= 8 && line.any((v) => _key(v) == jan))) at = i;
    }
    if (at == null) continue;
    used.add(at);
    final line = sheet[at];
    for (final (field, own, ctl) in [('jan', cols.jan, r.jan), ('maker', cols.maker, r.maker), ('name', cols.name, r.name)]) {
      if (!r.filled.containsKey(field)) continue;
      values[(at, colFor(field, own, line))] = ctl.text.trim();
    }
    // The weight and size the knowledge has (for packing and shipping later).
    final f = r.found;
    if (f?.weightG != null) values[(at, newCols.putIfAbsent('weight', () => nextCol++))] = _num(f!.weightG!);
    if (f?.size != null) values[(at, newCols.putIfAbsent('size', () => nextCol++))] = f!.size!;
    final from = [
      for (final e in r.filled.entries) '${labels[e.key]}: ${e.value}',
      if (f?.weightG != null) '${l.knWeight}: ${pcJanSourceLabel(l, f!.sources['weight'])}',
      if (f?.size != null) '${l.knSize}: ${pcJanSourceLabel(l, f!.sources['size'])}',
    ].join(' / ');
    values[(at, newCols.putIfAbsent('from', () => nextCol++))] = from;
  }
  if (cols.header >= 0) {
    for (final e in newCols.entries) {
      values[(cols.header, e.value)] = switch (e.key) {
        'from' => l.filledFromHeading,
        'weight' => l.filledHeading(l.knWeightG),
        'size' => l.filledHeading(l.knSizeMm),
        _ => l.filledHeading(labels[e.key]!),
      };
    }
  }
  return fillXlsxCells(original, values);
}

/// The wish list as a sheet of our own (for a CSV or PDF that came, or
/// rows typed): the lines with what was filled in yellow and where from.
Uint8List pcWishListXlsx(AppLocalizations l, List<PcEditRow> rows, {String? classCode}) {
  final flagged = <(int, int)>{};
  final out = <List<Object?>>[];
  for (final r in rows.where((r) => !r.isBlank)) {
    final i = out.length;
    for (final (field, col) in const [('jan', 1), ('maker', 2), ('name', 4)]) {
      if (r.filled.containsKey(field)) flagged.add((i, col));
    }
    out.add([
      i + 1,
      r.jan.text.trim(),
      r.maker.text.trim(),
      r.code.text.trim(),
      r.name.text.trim(),
      r.cls.text.trim().isEmpty ? (classCode ?? '') : r.cls.text.trim().toUpperCase(),
      r.count,
      r.found?.weightG,
      r.found?.size ?? '',
      {for (final e in r.filled.entries) e.value}.join(' / '),
    ]);
  }
  return buildXlsx(
    sheetName: l.pcStepInquiry,
    headers: [
      l.pcColNo, l.pcColJan, l.pcColMaker, l.pcColProductCode, l.pcColName, l.pcClassCode, l.pcColWished, l.knWeightG, l.knSizeMm,
      l.filledFromHeading,
    ],
    rows: out,
    flagged: flagged,
    widths: const [6, 16, 16, 18, 40, 12, 10, 10, 16, 30],
    landscape: true,
  );
}

String _num(double v) => v == v.roundToDouble() ? v.toInt().toString() : v.toString();
