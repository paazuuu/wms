/// What a file's name says, as the papers are named here (0281):
///
///   20261009注文回答修正3_新東光.xlsx          day, what (注文回答 修正 3), who
///   20261106_1,287,194_新東光通商株式会社_仕入_振込受付書.pdf
///                                              day, amount, who, 仕入/売上, what
///   20261107_-2,297,295_…_20261106の返金_請求書.pdf    a refund of a day's payment
///   20261110、20261111、…納品明細_大阪玩具.xlsx  several days
///   20260318₋12,998,063₋輸出許可通知書.pdf       (₋ as well as _)
///
/// Papers of one deal share their name but its last word: 請求書 and
/// 振込受付書 by the amount and who; PL, INV, 請求書 and 輸出許可通知書 by
/// the amount; 注文, 注文回答, its 修正 and 納品明細 by the day and who.
library;

enum PcNameKind { order, answer, answerFix, delivery, bill, transfer, quote, pl, inv, exportPermit, bl }

class PcDocName {
  const PcDocName({
    required this.fileName,
    this.dates = const [],
    this.amount,
    this.partner,
    this.division,
    this.kinds = const {},
    this.version,
    this.refundOf,
    this.total = false,
    this.rest = false,
  });

  final String fileName;

  /// The days the name gives, in its order (a 納品明細 may give several).
  final List<DateTime> dates;

  /// The amount (minus for a refund).
  final double? amount;

  /// Who the paper is with: a supplier, a customer.
  final String? partner;

  /// 仕入, 売上, 売上高 …
  final String? division;
  final Set<PcNameKind> kinds;

  /// 修正3, 納品明細2 …
  final int? version;

  /// 20261106の返金: the day of the payment refunded.
  final DateTime? refundOf;

  /// 注文回答（合計）.
  final bool total;

  /// 仕入の残金: the rest of a bill, paid after a part.
  final bool rest;

  DateTime? get date => dates.isEmpty ? null : dates.first;
  bool get refund => (amount ?? 0) < 0 || refundOf != null;
  bool get isMoney => kinds.any((k) => const {PcNameKind.bill, PcNameKind.transfer, PcNameKind.pl, PcNameKind.inv, PcNameKind.exportPermit}.contains(k));

  /// Nothing could be read from it.
  bool get blank => dates.isEmpty && amount == null && partner == null && kinds.isEmpty;
}

DateTime? _ymd(String s) {
  if (s.length != 8) return null;
  final y = int.tryParse(s.substring(0, 4)), m = int.tryParse(s.substring(4, 6)), d = int.tryParse(s.substring(6, 8));
  if (y == null || m == null || d == null || y < 2000 || y > 2100 || m < 1 || m > 12 || d < 1 || d > 31) return null;
  final t = DateTime(y, m, d);
  return t.month == m ? t : null;
}

const _words = <(String, PcNameKind)>[
  ('注文回答修正', PcNameKind.answerFix),
  ('回答修正', PcNameKind.answerFix),
  ('注文回答', PcNameKind.answer),
  ('注文請書', PcNameKind.answer),
  ('納品明細', PcNameKind.delivery),
  ('納品書', PcNameKind.delivery),
  ('振込受付書', PcNameKind.transfer),
  ('振込', PcNameKind.transfer),
  ('請求書', PcNameKind.bill),
  ('見積書', PcNameKind.quote),
  ('見積', PcNameKind.quote),
  ('輸出許可通知書', PcNameKind.exportPermit),
  ('輸出許可書', PcNameKind.exportPermit),
  ('輸出許可', PcNameKind.exportPermit),
  ('BILL OF LADING', PcNameKind.bl),
  ('B/L', PcNameKind.bl),
  ('AWB', PcNameKind.bl),
  ('PACKING LIST', PcNameKind.pl),
  ('INVOICE', PcNameKind.inv),
  ('注文', PcNameKind.order),
];

final _division = RegExp(r'^(仕入|売上|売上高|仕入れ|仕入の残金|仕入れの残金)$');
/// An amount: with its commas, or plain — 002 and 12 are numbers of
/// something else.
final _amountRe = RegExp(r'^[-−]?\d{1,3}(,\d{3})+$|^[-−]?[1-9]\d{2,}$');
final _idRe = RegExp(r'^[A-Za-z]{1,12}(-[A-Za-z]{1,4})?(-\d+)+$');
/// The legal form only (新東光通商株式会社 → 新東光通商): kept apart from
/// the rest of a name, so テスト通商 and テスト玩具 stay two parties.
final _legal = RegExp(r'株式会社|有限会社|合同会社|\(株\)|（株）|有限公司');
final _company = RegExp(r'株式会社|有限会社|合同会社|\(株\)|（株）|有限公司|贸易|貿易|商事|通商');

/// Reads a file's name (see the top of this file).
PcDocName parseDocName(String fileName) {
  var base = fileName.trim();
  // The extension, and one written again before it (請求書pdf.pdf).
  base = base.replaceFirst(RegExp(r'\.[A-Za-z0-9]{1,5}$'), '');
  base = base.replaceFirst(RegExp(r'(?<=[^\x00-\x7F])(pdf|xlsx|xls|csv)$', caseSensitive: false), '');
  // A step mark put before the name when files were sorted (⑥_20261023…).
  base = base.replaceFirst(RegExp(r'^[①-⑳]+[_₋＿\-\s]*'), '');
  final upper = base.toUpperCase();
  final kinds = <PcNameKind>{};
  var rest = upper;
  for (final (w, k) in _words) {
    if (rest.contains(w)) {
      kinds.add(k);
      rest = rest.replaceAll(w, ' ');
    }
  }
  // PL, INV, IV as words of their own (PL+INV, IV+PL, _PL, _INV).
  for (final t in upper.split(RegExp(r'[_₋＿\-+＋\s、]+'))) {
    if (t == 'PL') kinds.add(PcNameKind.pl);
    if (t == 'INV' || t == 'IV') kinds.add(PcNameKind.inv);
  }
  if (kinds.contains(PcNameKind.answerFix)) kinds.remove(PcNameKind.answer);
  if (kinds.contains(PcNameKind.answer) || kinds.contains(PcNameKind.answerFix)) kinds.remove(PcNameKind.order);
  if (kinds.contains(PcNameKind.transfer)) kinds.remove(PcNameKind.bill);

  // The refunded day, then the days.
  DateTime? refundOf;
  final refundRe = RegExp(r'(\d{8})の返金');
  final m = refundRe.firstMatch(base);
  if (m != null) refundOf = _ymd(m.group(1)!);
  final scan = base.replaceAll(refundRe, ' ');
  final dates = <DateTime>[
    for (final d in RegExp(r'(?<!\d)(\d{8})(?!\d)').allMatches(scan))
      if (_ymd(d.group(1)!) case final t?) t,
  ];

  // Versions: 修正3, 納品明細2.
  int? version;
  final v = RegExp(r'(?:修正|明細|版)(\d{1,2})(?!\d)').firstMatch(base);
  if (v != null) version = int.tryParse(v.group(1)!);
  if (version == null && kinds.contains(PcNameKind.answerFix)) version = 1;

  // The words between the separators.
  // A number of ours or theirs (TEST-002, OD-000060-012) is no amount, and
  // no one's name.
  final tokens = [
    for (final t in base.split(RegExp(r'[_₋＿]+')))
      if (!_idRe.hasMatch(t.trim()))
      for (final u in (_amountRe.hasMatch(t.trim()) ? [t] : t.split(RegExp(r'(?<=[^\d,])-|-(?=[^\d])'))))
        if (u.trim().isNotEmpty) u.trim(),
  ];
  double? amount;
  String? division;
  String? partner;
  for (final t in tokens) {
    if (amount == null && _amountRe.hasMatch(t) && !(t.replaceAll(RegExp(r'[-−]'), '').length == 8 && _ymd(t) != null)) {
      amount = double.tryParse(t.replaceAll(',', '').replaceAll('−', '-'));
      continue;
    }
    if (_division.hasMatch(t)) {
      division ??= t;
      continue;
    }
    // What is left once the days, the kind words and the refund are taken off.
    var w = t.replaceAll(refundRe, ' ').replaceAll(RegExp(r'\d{8}'), ' ');
    for (final (word, _) in _words) {
      w = w.replaceAll(RegExp(RegExp.escape(word), caseSensitive: false), ' ');
    }
    w = w
        .replaceAll(RegExp(r'(?:修正|明細)\d{0,2}'), ' ')
        // A note in brackets (（合計）, （再発行）), but not the （株） of a name.
        .replaceAll(RegExp(r'[（(](?![株有])[^）)]*[)）]'), ' ')
        .replaceAll(RegExp(r'^(?:pl|inv|iv)(?:\s*[+＋]\s*(?:pl|inv|iv))*$', caseSensitive: false), ' ')
        .replaceAll(RegExp(r'(?<=[^\x00-\x7F])(?:xlsx|xls|pdf)$', caseSensitive: false), ' ')
        .replaceAll(RegExp(r'[、と\s]+'), ' ')
        .trim();
    if (w.isEmpty || RegExp(r'^[\d,.\s-]+$').hasMatch(w) || RegExp(r'^及び').hasMatch(w) || RegExp(r'^(書|通知書|受付書|の残金)$').hasMatch(w)) continue;
    if (partner == null || (!_company.hasMatch(partner) && _company.hasMatch(w))) partner = w;
  }
  return PcDocName(
    fileName: fileName,
    dates: dates,
    amount: amount,
    partner: partner,
    division: division,
    kinds: kinds,
    version: version,
    refundOf: refundOf,
    total: RegExp(r'[（(]合計[)）]').hasMatch(base),
    rest: base.contains('残金'),
  );
}

/// A name of who a paper is with, for setting beside another: no company
/// words, no spaces, upper case.
String partyKey(String? v) => (v ?? '')
    .replaceAll(_legal, '')
    .replaceAll(RegExp(r'[\s　・.,()（）]'), '')
    .toUpperCase();

bool _latin(String s) => RegExp(r'^[A-Z0-9&\-]+$').hasMatch(s);

/// Whether two names are of the same party: one holds the other (新東光 and
/// 新東光通商株式会社). Null when it cannot be told — one is missing, or one is
/// written in Latin letters and the other not (echomind, エコーマインド).
bool? sameParty(String? a, String? b) {
  final x = partyKey(a), y = partyKey(b);
  if (x.isEmpty || y.isEmpty) return null;
  if (x.contains(y) || y.contains(x)) return true;
  if (_latin(x) != _latin(y)) return null;
  return false;
}

/// Whether two papers are of one deal: by the amount (and who, and days
/// near each other) when both give one; else by who and a day they share.
bool sameDeal(PcDocName a, PcDocName b, {int days = 10}) {
  final party = sameParty(a.partner, b.partner);
  if (party == false) return false;
  if (a.amount != null && b.amount != null) {
    if ((a.amount!.abs() - b.amount!.abs()).abs() >= 0.5) return false;
    if (a.date == null || b.date == null) return true;
    return a.date!.difference(b.date!).inDays.abs() <= days;
  }
  if (party != true) return false;
  return a.dates.any((d) => b.dates.contains(d));
}

/// A bill and what paid it: one transfer for one bill or for several bills
/// of the same party (5,140,380 + 3,417,073 = 8,557,453), the rest of a bill
/// (残金), and refunds.
class PcPayMatch {
  const PcPayMatch(this.transfer, this.bills, {this.rest = false});

  final PcDocName transfer;
  final List<PcDocName> bills;

  /// The transfer pays what was left of the bill (残金).
  final bool rest;

  double get billed => bills.fold<double>(0, (a, b) => a + (b.amount ?? 0));
}

class PcPayCheck {
  const PcPayCheck({required this.matches, required this.unpaidBills, required this.unmatchedTransfers, required this.refunds});

  final List<PcPayMatch> matches;
  final List<PcDocName> unpaidBills;
  final List<PcDocName> unmatchedTransfers;

  /// Refunds, and whether another file is the same refund again.
  final List<(PcDocName, bool)> refunds;
}

/// Matches the transfers (振込受付書) of [names] to the bills (請求書) of the
/// same party: first one for one by the amount (the transfer from 7 days
/// before to 30 after), then one transfer for two or three bills that add up
/// to it, then 残金 (a transfer less than one bill, named so).
PcPayCheck matchPayments(List<PcDocName> names) {
  // Bills to us (仕入): a 請求書 of ours to a customer (売上) is paid otherwise.
  bool ours(PcDocName n) => !(n.division ?? '').startsWith('売上');
  final bills = [for (final n in names) if (n.kinds.contains(PcNameKind.bill) && !n.refund && n.amount != null && ours(n)) n];
  final transfers = [for (final n in names) if (n.kinds.contains(PcNameKind.transfer) && !n.refund && n.amount != null) n];
  final refundsIn = [for (final n in names) if (n.refund) n];
  final open = [...bills];
  final matches = <PcPayMatch>[];
  final left = <PcDocName>[];
  bool near(PcDocName t, PcDocName b) {
    if (sameParty(t.partner, b.partner) == false) return false;
    if (t.date == null || b.date == null) return true;
    final d = t.date!.difference(b.date!).inDays;
    return d >= -7 && d <= 30;
  }

  for (final t in transfers) {
    final one = open.where((b) => near(t, b) && (b.amount! - t.amount!).abs() < 0.5).firstOrNull;
    if (one != null) {
      open.remove(one);
      matches.add(PcPayMatch(t, [one]));
    } else {
      left.add(t);
    }
  }
  final still = <PcDocName>[];
  for (final t in left) {
    final cands = [for (final b in open) if (near(t, b)) b];
    List<PcDocName>? found;
    for (var i = 0; i < cands.length && found == null; i++) {
      for (var j = i + 1; j < cands.length && found == null; j++) {
        if ((cands[i].amount! + cands[j].amount! - t.amount!).abs() < 0.5) found = [cands[i], cands[j]];
        for (var k = j + 1; k < cands.length && found == null; k++) {
          if ((cands[i].amount! + cands[j].amount! + cands[k].amount! - t.amount!).abs() < 0.5) found = [cands[i], cands[j], cands[k]];
        }
      }
    }
    if (found != null) {
      open.removeWhere(found.contains);
      matches.add(PcPayMatch(t, found));
    } else if (t.rest) {
      final b = cands.where((b) => b.amount! > t.amount!).firstOrNull;
      if (b != null) {
        open.remove(b);
        matches.add(PcPayMatch(t, [b], rest: true));
      } else {
        still.add(t);
      }
    } else {
      still.add(t);
    }
  }
  final refunds = <(PcDocName, bool)>[];
  for (final (i, r) in refundsIn.indexed) {
    final again = refundsIn.take(i).any((o) =>
        sameParty(o.partner, r.partner) != false && (o.amount ?? 0) == (r.amount ?? 0) && o.refundOf == r.refundOf);
    refunds.add((r, again));
  }
  return PcPayCheck(matches: matches, unpaidBills: open, unmatchedTransfers: still, refunds: refunds);
}

/// A day as a sheet's cell gives it: 20261016, 2026/10/16, 2026-10-16, or
/// Excel's serial number (46311 = 2026/10/16).
DateTime? cellDate(String? v) {
  final t = (v ?? '').trim();
  if (t.isEmpty) return null;
  final ymd = RegExp(r'^(\d{4})[/\-.年](\d{1,2})[/\-.月](\d{1,2})').firstMatch(t);
  if (ymd != null) {
    final d = DateTime(int.parse(ymd.group(1)!), int.parse(ymd.group(2)!), int.parse(ymd.group(3)!));
    return d.year >= 2000 && d.year <= 2100 ? d : null;
  }
  if (RegExp(r'^\d{8}$').hasMatch(t)) return _ymd(t);
  final serial = double.tryParse(t);
  // Excel days from 1899-12-30: 36526 is 2000/01/01, 73050 is 2100/01/01.
  if (serial != null && serial >= 36526 && serial < 73050) {
    final d = DateTime(1899, 12, 30).add(Duration(days: serial.floor()));
    return DateTime(d.year, d.month, d.day);
  }
  return null;
}

/// The 注文日 a line's columns kept behind give (a delivery note names the
/// order each line is of).
DateTime? orderDayOf(Map<String, String> extra) {
  for (final e in extra.entries) {
    if (RegExp(r'注文日|発注日|受注日|order\s*date', caseSensitive: false).hasMatch(e.key)) {
      final d = cellDate(e.value);
      if (d != null) return d;
    }
  }
  return null;
}

/// A file of an order as it is downloaded (0284): its number in the order
/// before its name — 「OD-000037-012_納品明細.xlsx」 — so one deal's papers
/// sort together, whatever each was called. As it is with no number, or
/// when it is already named so.
String pcNumbered(String? label, String fileName) {
  if (label == null || label.isEmpty || fileName.startsWith(label)) return fileName;
  final slash = fileName.lastIndexOf('/');
  return slash < 0 ? '${label}_$fileName' : '${fileName.substring(0, slash + 1)}${label}_${fileName.substring(slash + 1)}';
}
