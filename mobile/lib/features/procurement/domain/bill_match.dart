import 'package:equatable/equatable.dart';

import 'procurement.dart';

double? _d(Object? v) => v is num ? v.toDouble() : double.tryParse('${v ?? ''}');
int? _i(Object? v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}');
String? _s(Object? v) => v == null || '$v'.trim().isEmpty ? null : '$v'.trim();

/// One product on a bill as its paper has it: the count billed and its unit
/// price as written (never rounded). [lineId] null: on no line of the order.
/// [orderPrice]: what the order had before the bill, to see a changed price
/// after the bill's was taken over.
class PcBilled extends Equatable {
  const PcBilled({this.lineId, this.qty, this.price, this.orderPrice, this.code, this.jan, this.name});

  final int? lineId;
  final int? qty;
  final double? price, orderPrice;
  final String? code, jan, name;

  String get label => [name, code, jan].whereType<String>().take(2).join(' · ');

  factory PcBilled.fromJson(Map<String, dynamic> j) => PcBilled(
        lineId: _i(j['line_id']),
        qty: _i(j['qty']),
        price: _d(j['price']),
        orderPrice: _d(j['order_price']),
        code: _s(j['code']),
        jan: _s(j['jan']),
        name: _s(j['name']),
      );

  Map<String, dynamic> toJson() => {
        'line_id': lineId,
        'qty': qty,
        'price': price,
        if (orderPrice != null) 'order_price': orderPrice,
        if (code != null) 'code': code,
        if (jan != null) 'jan': jan,
        if (name != null) 'name': name,
      };

  @override
  List<Object?> get props => [lineId, qty, price, orderPrice, code, jan, name];
}

/// What a bill said, kept with the invoice (0315).
class PcBillReading extends Equatable {
  const PcBillReading({this.lines = const [], this.freight, this.carryOver});

  final List<PcBilled> lines;

  /// Carriage and what was owed before, in its amount: not goods.
  final double? freight, carryOver;

  static PcBillReading? fromJson(Object? j) => j is! Map
      ? null
      : PcBillReading(
          lines: [
            for (final e in (j['lines'] is List ? j['lines'] as List : const []).whereType<Map>()) PcBilled.fromJson(e.cast()),
          ],
          freight: _d(j['freight']),
          carryOver: _d(j['carry_over']),
        );

  Map<String, dynamic> toJson() => {
        'lines': [for (final x in lines) x.toJson()],
        if (freight != null) 'freight': freight,
        if (carryOver != null) 'carry_over': carryOver,
      };

  @override
  List<Object?> get props => [lines, freight, carryOver];
}

/// What setting a bill's product against the order and the delivery finds.
enum PcBillFlag {
  /// Billed, came and ordered the same.
  match,

  /// Billed more than came, of an order whose goods have begun to come.
  notCome,

  /// Billed while nothing has come yet: to be compared when it does.
  early,

  /// Billed more than ordered.
  over,

  /// Another unit price than the order's.
  price,

  /// Came, and billed less (or not at all): another bill may follow.
  less,

  /// On no line of the order; [free] when it costs nothing.
  stray,
  free;

  bool get isRed => this == notCome || this == over || this == price || this == stray;
  bool get isAmber => this == early || this == less || this == free;
}

class PcBillRow {
  const PcBillRow({this.line, this.billed, this.others = 0, this.by = 0, this.flags = const []});

  /// Null: on no line of the order.
  final PcLine? line;
  final PcBilled? billed;

  /// Billed of it on the case's other bills.
  final int others;

  /// By how many the first flag is off.
  final int by;
  final List<PcBillFlag> flags;

  bool get isRed => flags.any((f) => f.isRed);
  int get ordered => line == null ? 0 : pcOrderedQty(line!);
  int get delivered => line?.delivered ?? 0;
}

int pcOrderedQty(PcLine x) => x.confirmed ?? x.reply ?? 0;

/// Every product of [c] and every one [lines] bills, side by side. The bills
/// of the case kept before ([invoiceId]: the one in hand, left out) count
/// with this one.
List<PcBillRow> pcBillRows(PcCase c, List<PcBilled> lines, {int? invoiceId}) {
  final came = c.lines.any((x) => (x.delivered ?? 0) > 0);
  final others = <int, int>{};
  for (final i in c.invoices) {
    if (i.id == invoiceId || i.billId != null) continue;
    for (final b in i.reading?.lines ?? const <PcBilled>[]) {
      if (b.lineId != null) others[b.lineId!] = (others[b.lineId!] ?? 0) + (b.qty ?? 0);
    }
  }
  final by = {for (final b in lines) if (b.lineId != null) b.lineId!: b};
  return [
    for (final x in c.lines)
      (() {
        final b = by[x.id];
        final n = b?.qty ?? 0, rest = others[x.id] ?? 0;
        final all = n + rest;
        final ordered = pcOrderedQty(x), delivered = x.delivered ?? 0;
        var off = 0;
        final flags = <PcBillFlag>[];
        if (n > 0 && all > ordered) {
          flags.add(PcBillFlag.over);
          off = all - ordered;
        } else if (n > 0 && all > delivered) {
          flags.add(came ? PcBillFlag.notCome : PcBillFlag.early);
          off = all - delivered;
        } else if (delivered > all) {
          flags.add(PcBillFlag.less);
          off = delivered - all;
        }
        if (n > 0 && b?.price != null && b?.orderPrice != null && (b!.price! - b.orderPrice!).abs() >= 0.000001) {
          flags.add(PcBillFlag.price);
        }
        if (n > 0 && flags.isEmpty) flags.add(PcBillFlag.match);
        return PcBillRow(line: x, billed: b, others: rest, by: off, flags: flags);
      })(),
    for (final b in lines)
      if (b.lineId == null || !c.lines.any((x) => x.id == b.lineId))
        PcBillRow(billed: b, flags: [b.price == 0 ? PcBillFlag.free : PcBillFlag.stray]),
  ];
}

/// The products of [c] whose kept bills do not agree with what was ordered
/// and came (red only) — found again each time goods come.
int pcCaseBillIssues(PcCase c) {
  final wrong = <Object>{};
  for (final i in c.invoices) {
    final r = i.reading;
    if (r == null || i.billId != null || i.skipped) continue;
    for (final x in pcBillRows(c, r.lines, invoiceId: i.id)) {
      if (x.isRed) wrong.add(x.line?.id ?? x.billed!);
    }
  }
  return wrong.length;
}
