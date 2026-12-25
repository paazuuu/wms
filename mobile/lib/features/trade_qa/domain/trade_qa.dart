// 輸出入のQ&A: what JETRO's and the customs' pages say about exporting and
// importing, in points of our own words, each with its page and the day it
// was read (assets/data/trade_qa.json).

/// The headings, in the order an export goes.
const tradeGroups = ['papers', 'packing', 'rules', 'china', 'origin', 'terms', 'money', 'import'];

class TradeQa {
  const TradeQa({
    required this.id,
    required this.group,
    required this.q,
    required this.a,
    required this.org,
    required this.url,
    required this.checked,
    required this.ask,
    this.updated,
    this.words = '',
    this.ours,
  });

  factory TradeQa.fromJson(Map<String, dynamic> j) => TradeQa(
        id: j['id'] as String,
        group: j['group'] as String,
        q: j['q'] as String,
        a: [for (final x in j['a'] as List) x as String],
        org: j['org'] as String,
        url: j['url'] as String,
        updated: j['updated'] as String?,
        checked: DateTime.parse(j['checked'] as String),
        ask: j['ask'] as String,
        words: j['words'] as String? ?? '',
        ours: j['ours'] as String?,
      );

  final String id, group, q, org, url, ask, words;
  final List<String> a;

  /// When its page was last put right ("2026-06"), when the page says.
  final String? updated;

  /// When we read it.
  final DateTime checked;

  /// How this app does it, when it has to do with it.
  final String? ours;

  /// Read half a year ago or more: to be looked at again.
  bool old(DateTime now) => now.difference(checked).inDays > 182;
}

/// What the AI answered, from the list only.
class TradeAnswer {
  const TradeAnswer({this.points = const [], this.missing, this.ai = true, this.aiError});

  factory TradeAnswer.fromJson(Map<String, dynamic> j) => TradeAnswer(
        points: [
          for (final p in (j['points'] as List?) ?? const [])
            (text: (p as Map)['text'] as String, ids: [for (final i in (p['ids'] as List?) ?? const []) '$i']),
        ],
        missing: j['missing'] as String?,
        ai: j['ai'] == true,
        aiError: j['ai_error'] as String?,
      );

  final List<({String text, List<String> ids})> points;

  /// What the pages do not say.
  final String? missing;
  final bool ai;
  final String? aiError;
}

String _fold(String s) => String.fromCharCodes([
      for (final c in s.toLowerCase().runes) c >= 0xFF01 && c <= 0xFF5E ? c - 0xFEE0 : c,
    ]).toLowerCase();

final _sep = RegExp(r'[\s　、。・,.?!()（）「」/\-]+');
final _kana = RegExp(r'^[ぁ-ん]+$');

/// The questions [text] is about, the likeliest first: by its words, else
/// by the pairs of letters they share (a question asked as it is spoken).
List<TradeQa> tradeFind(List<TradeQa> all, String text) {
  final words = [for (final w in _fold(text).split(_sep)) if (w.isNotEmpty) w];
  if (words.isEmpty) return all;
  final hay = {for (final x in all) x.id: (_fold('${x.q} ${x.words}'), _fold('${x.a.join(' ')} ${x.ours ?? ''}'))};
  bool has(TradeQa x, String w) => hay[x.id]!.$1.contains(w) || hay[x.id]!.$2.contains(w);
  final hits = [for (final x in all) if (words.every((w) => has(x, w))) x];
  int inHead(TradeQa x) => words.where((w) => hay[x.id]!.$1.contains(w)).length;
  if (hits.isNotEmpty) {
    final at = {for (final (i, x) in all.indexed) x.id: i};
    return hits..sort((a, b) => switch (inHead(b) - inHead(a)) { 0 => at[a.id]! - at[b.id]!, final d => d });
  }
  final pairs = {
    for (final w in words)
      for (var i = 0; i + 2 <= w.length; i++)
        if (!_kana.hasMatch(w.substring(i, i + 2))) w.substring(i, i + 2),
  };
  final score = {
    for (final x in all)
      x.id: pairs.fold<int>(0, (a, p) => a + (hay[x.id]!.$1.contains(p) ? 3 : 0) + (hay[x.id]!.$2.contains(p) ? 1 : 0)),
  };
  final best = score.values.fold<int>(0, (a, v) => v > a ? v : a);
  if (best == 0) return const [];
  return ([for (final x in all) if (score[x.id]! * 2 >= best) x]..sort((a, b) => score[b.id]! - score[a.id]!)).take(8).toList();
}
