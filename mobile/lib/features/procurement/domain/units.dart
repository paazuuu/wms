// The units goods are counted in, one English short form for each on the PL
// and the INV: the suppliers' papers have ﾎﾝ, ｺ, ｻﾂ, P … for one piece, D for
// a dozen.

import 'procurement.dart';

const _short = {
  'PCS': ['PCS', 'PC', 'PIECE', 'PIECES', 'P', 'EA', 'EACH', 'NO', 'NOS', '本', 'ﾎﾝ', 'ホン', '個', '个', 'ケ', 'ヶ', 'ｹ', 'ｺ', 'コ', '冊', 'ｻﾂ', 'サツ',
    '枚', 'ﾏｲ', 'マイ', '台', 'ﾀﾞｲ', 'ダイ', '支', '点', '丁', '挺'],
  'DOZ': ['D', 'DZ', 'DZN', 'DOZ', 'DOZEN', 'DOZENS', 'ダース', 'ﾀﾞｰｽ', '打'],
  'GRS': ['GS', 'GR', 'GRS', 'GROSS', 'グロス', 'ｸﾞﾛｽ'],
  'SET': ['SET', 'SETS', 'セット', 'ｾｯﾄ', '組', 'ｸﾐ', 'クミ', '套', '式'],
  'PRS': ['PR', 'PRS', 'PAIR', 'PAIRS', '足', '双', '対', '膳'],
  'BOX': ['BOX', 'BOXES', 'BX', '箱', 'ﾊｺ', 'ハコ', '盒'],
  'PK': ['PK', 'PKS', 'PKG', 'PACK', 'PACKS', 'パック', 'ﾊﾟｯｸ', '袋', '包', 'ﾌｸﾛ', 'フクロ'],
  'ROL': ['ROL', 'ROLL', 'ROLLS', '巻', 'ﾏｷ', 'マキ', 'ロール', 'ﾛｰﾙ'],
  'CTN': ['CTN', 'CTNS', 'CT', 'CS', 'CASE', 'CARTON', 'CARTONS', 'ケース', 'ｹｰｽ', 'カートン', 'ｶｰﾄﾝ'],
};

final _byWord = {for (final e in _short.entries) for (final w in e.value) w: e.key};

/// [unit] in its English short form: PCS, DOZ, GRS, SET, PRS, BOX, PK, ROL,
/// CTN. One not known stays as written (see [unitKnown]).
String unitWord(String unit) {
  final t = String.fromCharCodes([for (final c in unit.runes) c >= 0xFF01 && c <= 0xFF5E ? c - 0xFEE0 : c]).trim();
  return _byWord[t.toUpperCase().replaceAll('.', '')] ?? t;
}

/// It can go on a paper in English.
bool unitKnown(String word) => RegExp(r'^[\x20-\x7E]+$').hasMatch(word);

const unitKeys = ['単位', 'Unit', 'UOM'];

/// What [x] is counted in: as its own paper has it, else [other] (the unit
/// set for the invoice), else pieces.
String lineUnit(PcPackLine x, [String? other]) {
  for (final k in unitKeys) {
    for (final e in x.extra.entries) {
      if (e.key.trim().toLowerCase() == k.toLowerCase() && e.value.trim().isNotEmpty) return unitWord(e.value);
    }
  }
  return unitWord((other ?? '').trim().isEmpty ? 'PCS' : other!);
}

/// How many of each unit, pieces first, then the most: 49,000 of PCS and
/// 2,620 of DOZ are no 51,620.
Map<String, int> qtyByUnit(Iterable<(PcPackLine, int)> items, [String? other]) {
  final by = <String, int>{};
  for (final (x, n) in items) {
    by.update(lineUnit(x, other), (v) => v + n, ifAbsent: () => n);
  }
  return Map.fromEntries(by.entries.toList()
    ..sort((a, b) => a.key == 'PCS' ? -1 : b.key == 'PCS' ? 1 : b.value.compareTo(a.value)));
}
