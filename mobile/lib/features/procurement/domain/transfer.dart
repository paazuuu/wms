// 振込受付書・振込控え (0295): the amount sent and the day, read from the
// slip's own text — no AI. A bank's slip writes 振込金額 beside the fee
// (振込手数料) and the total taken from the account (合計出金額): the payment
// is the 振込金額, not the total.

/// The text runs of a PDF page ([x, y down the page, width, text], as
/// pdf.js gives them) put back into lines, top to bottom, left to right.
List<String> pcTextLines(List<List<Object>> runs, {double tolerance = 3}) {
  final rs = [
    for (final r in runs)
      if (r.length >= 4 && r[0] is num && r[1] is num) ((r[0] as num).toDouble(), (r[1] as num).toDouble(), '${r[3]}'),
  ]..sort((a, b) => a.$2 != b.$2 ? a.$2.compareTo(b.$2) : a.$1.compareTo(b.$1));
  final lines = <List<(double, double, String)>>[];
  for (final r in rs) {
    if (lines.isNotEmpty && (r.$2 - lines.last.first.$2).abs() <= tolerance) {
      lines.last.add(r);
    } else {
      lines.add([r]);
    }
  }
  return [
    for (final l in lines) (l..sort((a, b) => a.$1.compareTo(b.$1))).map((r) => r.$3.trim()).where((t) => t.isNotEmpty).join(' '),
  ];
}

double? _yen(String s) {
  final m = RegExp(r'[¥￥]?\s*([0-9０-９][0-9０-９,，]*)\s*円?').firstMatch(s);
  if (m == null) return null;
  const wide = '０１２３４５６７８９';
  final d = m[1]!.split('').map((c) => wide.contains(c) ? '${wide.indexOf(c)}' : c).join().replaceAll(RegExp(r'[,，]'), '');
  return double.tryParse(d);
}

DateTime? _day(String s) {
  final m = RegExp(r'(\d{4})\s*[/\-.年]\s*(\d{1,2})\s*[/\-.月]\s*(\d{1,2})').firstMatch(s);
  if (m == null) return null;
  final y = int.parse(m[1]!), mo = int.parse(m[2]!), d = int.parse(m[3]!);
  final t = DateTime(y, mo, d);
  return t.month == mo && t.day == d ? t : null;
}

/// What a transfer slip's text says: the amount sent (振込金額・お振込金額・
/// 振込額 — not the fee nor the total taken) and its day (指定日・振込日・
/// 取引日, else the day it was taken in). Nulls where the text does not say.
({double? amount, DateTime? day}) pcTransferFromText(String text) {
  final lines = text.split(RegExp(r'\r?\n')).map((l) => l.replaceAll('　', ' ').trim()).where((l) => l.isNotEmpty).toList();
  // The value of a label: on its line after it, else on the next line.
  String? after(RegExp label, {RegExp? not}) {
    for (var i = 0; i < lines.length; i++) {
      final l = lines[i];
      final m = label.firstMatch(l);
      if (m == null || (not != null && not.hasMatch(l))) continue;
      final rest = l.substring(m.end).replaceFirst(RegExp(r'^[\s:：]+'), '');
      if (rest.isNotEmpty) return rest;
      if (i + 1 < lines.length) return lines[i + 1];
    }
    return null;
  }

  final amountText = after(RegExp(r'(お?振込金額|振込額|お振込額|送金金額)'), not: RegExp(r'手数料|合計出金'));
  final dayText = after(RegExp(r'(振込指定日|指定日|振込日|お振込日|取引日|お取引日|送金日)')) ??
      after(RegExp(r'(受付日時|受付日)'));
  return (amount: amountText == null ? null : _yen(amountText), day: dayText == null ? null : _day(dayText));
}
