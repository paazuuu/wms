import 'package:equatable/equatable.dart';

import 'receipt.dart';

// お金の流れ (0314): each bank transfer, the bills it paid (each with its
// part), and the orders each bill is of — and what does not fit.

int? _i(Object? v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}');
double? _d(Object? v) => v is num ? v.toDouble() : double.tryParse('${v ?? ''}');
String? _s(Object? v) => v == null || '$v'.trim().isEmpty ? null : '$v'.trim();
DateTime? _day(Object? v) => v == null ? null : DateTime.tryParse('$v');
List<Map<String, dynamic>> _list(Object? v) => [for (final e in (v is List ? v : const [])) if (e is Map) e.cast<String, dynamic>()];

/// An order's part of a bill; [short]: pieces billed that have not come.
class PcFlowOrder extends Equatable {
  const PcFlowOrder({required this.caseId, this.caseNo, this.orderId, this.orderNo, this.orderedOn, this.amount, this.short = 0});

  factory PcFlowOrder.fromJson(Map<String, dynamic> j) => PcFlowOrder(
      caseId: _i(j['case_id']) ?? 0, caseNo: _s(j['case_no']), orderId: _i(j['order_id']), orderNo: _s(j['order_no']),
      orderedOn: _day(j['ordered_on']), amount: _d(j['amount']), short: _i(j['short']) ?? 0);

  final int caseId;
  final String? caseNo;
  final int? orderId;
  final String? orderNo;
  final DateTime? orderedOn;
  final double? amount;
  final int short;

  String get label => orderNo ?? caseNo ?? '#$caseId';

  @override
  List<Object?> get props => [caseId, orderNo, orderedOn, amount, short];
}

/// A bill: a supplier's (of many orders), or one kept on an order's case.
class PcFlowBill extends Equatable {
  const PcFlowBill({
    required this.id,
    this.onCase = false,
    this.no,
    this.docNo,
    this.supplierId,
    this.supplierName,
    this.day,
    this.dueOn,
    this.amount,
    this.freight,
    this.carryOver,
    this.carryPaid = 0,
    this.paidOn,
    this.paidAmount,
    this.paymentFileName,
    this.value,
    this.unpriced = 0,
    this.unsure = 0,
    this.over = 0,
    this.orders = const [],
  });

  factory PcFlowBill.fromJson(Map<String, dynamic> j, {bool onCase = false}) => PcFlowBill(
        id: _i(j['id']) ?? 0,
        onCase: onCase,
        no: _s(j['no']),
        docNo: _s(j['doc_no']),
        supplierId: _i(j['supplier_id']),
        supplierName: _s(j['supplier_name']),
        day: _day(j['day']),
        dueOn: _day(j['due_on']),
        amount: _d(j['amount']),
        freight: _d(j['freight']),
        carryOver: _d(j['carry_over']),
        carryPaid: _d(j['carry_paid']) ?? 0,
        paidOn: _day(j['paid_on']),
        paidAmount: _d(j['paid_amount']),
        paymentFileName: _s(j['payment_file_name']),
        value: _d(j['value']),
        unpriced: _i(j['unpriced']) ?? 0,
        unsure: _i(j['unsure']) ?? 0,
        over: _i(j['over']) ?? 0,
        orders: [for (final e in _list(j['orders'])) PcFlowOrder.fromJson(e)],
      );

  final int id;

  /// Kept on one order's case (請求・支払), not a supplier's bill of many.
  final bool onCase;
  final String? no, docNo, supplierName, paymentFileName;
  final int? supplierId;
  final DateTime? day, dueOn, paidOn;
  final double? amount, freight, carryOver, paidAmount;

  /// Of [carryOver], paid already on the bill before (0298).
  final double carryPaid;

  /// What its lines come to, without tax; how many have no price.
  final double? value;
  final int unpriced;

  /// Pieces put on an order as a guess (目星); pieces on no order.
  final int unsure, over;
  final List<PcFlowOrder> orders;

  String get key => '${onCase ? 'i' : 'b'}$id';
  String get label => docNo ?? no ?? '#$id';

  double? get due => amount == null ? null : amount! - carryPaid;
  double get paid => paidOn == null ? 0 : (paidAmount ?? 0);

  /// Still to be paid.
  double get rest => due == null ? 0 : (due! - paid).clamp(0, double.infinity).toDouble();
  bool get open => rest > 0.5;
  bool get overPaid => due != null && paid > due! + 0.5;
  int get short => orders.fold(0, (a, o) => a + o.short);

  /// Its amount against its lines (as it is, or with tax).
  PcTaxFit? get fit =>
      unpriced > 0 || amount == null ? null : pcTaxFit(amount! - (freight ?? 0) - (carryOver ?? 0), value);

  /// It with [part] of what was paid taken back.
  PcFlowBill less(double part) {
    final p = paid - part;
    return PcFlowBill(
        id: id, onCase: onCase, no: no, docNo: docNo, supplierId: supplierId, supplierName: supplierName, day: day, dueOn: dueOn,
        amount: amount, freight: freight, carryOver: carryOver, carryPaid: carryPaid, paidOn: p > 0.5 ? paidOn : null,
        paidAmount: p > 0.5 ? p : null, paymentFileName: paymentFileName, value: value, unpriced: unpriced, unsure: unsure,
        over: over, orders: orders);
  }

  Map<String, dynamic> toItem(double amount) => {onCase ? 'invoice_id' : 'bill_id': id, 'amount': amount};

  @override
  List<Object?> get props => [key, docNo, amount, carryPaid, paidOn, paidAmount, value, unsure, over, orders];
}

/// A bank transfer: one sum on one day, and what it paid (bill key, part).
class PcFlowTransfer extends Equatable {
  const PcFlowTransfer({
    required this.id,
    this.supplierId,
    this.supplierName,
    required this.paidOn,
    required this.amount,
    this.fileName,
    this.path,
    this.items = const [],
  });

  factory PcFlowTransfer.fromJson(Map<String, dynamic> j) => PcFlowTransfer(
        id: _i(j['id']) ?? 0,
        supplierId: _i(j['supplier_id']),
        supplierName: _s(j['supplier_name']),
        paidOn: _day(j['paid_on']) ?? DateTime(2000),
        amount: _d(j['amount']) ?? 0,
        fileName: _s(j['file_name']),
        path: _s(j['path']),
        items: [
          for (final e in _list(j['items']))
            (e['invoice_id'] != null ? 'i${_i(e['invoice_id'])}' : 'b${_i(e['bill_id'])}', _d(e['amount']) ?? 0),
        ],
      );

  final int id;
  final int? supplierId;
  final String? supplierName, fileName, path;
  final DateTime paidOn;
  final double amount;
  final List<(String, double)> items;

  /// Sent, and on no bill yet.
  double get left => amount - items.fold(0.0, (a, x) => a + x.$2);
  bool get unsettled => left > 1;

  @override
  List<Object?> get props => [id, supplierId, paidOn, amount, fileName, items];
}

enum PcFlowLevel { red, yellow, blue }

/// What a bill shows: what does not fit, or is still to come.
enum PcFlowNote { overPaid, late, taxOff, stray, noAmount, rest, short, unsure, noOrder, fine }

/// One line of the table: a transfer (none: not paid, or paid with no slip
/// kept) and the bills it is of, each with the part paid.
class PcFlowGroup {
  const PcFlowGroup({this.transfer, required this.bills, this.level = PcFlowLevel.blue});

  final PcFlowTransfer? transfer;
  final List<(PcFlowBill, double)> bills;
  final PcFlowLevel level;
}

class PcMoneyFlow {
  const PcMoneyFlow({this.transfers = const [], this.bills = const []});

  factory PcMoneyFlow.fromJson(Map<String, dynamic> j) => PcMoneyFlow(
        transfers: [for (final e in _list(j['transfers'])) PcFlowTransfer.fromJson(e)],
        bills: [
          for (final e in _list(j['bills'])) PcFlowBill.fromJson(e),
          for (final e in _list(j['invoices'])) PcFlowBill.fromJson(e, onCase: true),
        ],
      );

  final List<PcFlowTransfer> transfers;
  final List<PcFlowBill> bills;

  /// The unpaid bills whose rest the supplier put on its next bill (繰越):
  /// paid there, so not to be paid by themselves.
  Set<String> get carried {
    final out = <String>{};
    for (final b in bills) {
      if (b.onCase || b.supplierId == null || b.day == null || (b.carryOver ?? 0) - b.carryPaid <= 0.5) continue;
      bool earlier(PcFlowBill a, PcFlowBill z) => a.day!.isBefore(z.day!) || (a.day == z.day && a.id < z.id);
      PcFlowBill? prev;
      for (final p in bills) {
        if (p.onCase || p.supplierId != b.supplierId || p.day == null || p.id == b.id || !earlier(p, b)) continue;
        if (prev == null || earlier(prev, p)) prev = p;
      }
      if (prev != null && prev.open && b.carryOver! - b.carryPaid >= prev.rest - 1) out.add(prev.key);
    }
    return out;
  }

  /// The bills still to be paid.
  List<PcFlowBill> get open {
    final c = carried;
    return [for (final b in bills) if (b.open && !c.contains(b.key)) b];
  }

  double get openTotal => open.fold(0.0, (a, b) => a + b.rest);

  /// What to look at on a bill, the worst first.
  List<(PcFlowLevel, PcFlowNote)> notes(PcFlowBill b, {DateTime? today, Set<String>? carriedKeys}) {
    final open = b.open && !(carriedKeys ?? carried).contains(b.key);
    final t = today ?? DateTime.now();
    final out = [
      if (b.overPaid) (PcFlowLevel.red, PcFlowNote.overPaid),
      if (open && b.dueOn != null && b.dueOn!.isBefore(DateTime(t.year, t.month, t.day))) (PcFlowLevel.red, PcFlowNote.late),
      if (b.fit == PcTaxFit.off) (PcFlowLevel.red, PcFlowNote.taxOff),
      if (b.over > 0) (PcFlowLevel.red, PcFlowNote.stray),
      if (b.amount == null) (PcFlowLevel.yellow, PcFlowNote.noAmount),
      if (open) (PcFlowLevel.yellow, PcFlowNote.rest),
      if (b.short > 0) (PcFlowLevel.yellow, PcFlowNote.short),
      if (b.unsure > 0) (PcFlowLevel.yellow, PcFlowNote.unsure),
      if (b.orders.isEmpty && b.over == 0 && (b.amount ?? 0) > 0) (PcFlowLevel.yellow, PcFlowNote.noOrder),
    ];
    return out.isEmpty ? const [(PcFlowLevel.blue, PcFlowNote.fine)] : out;
  }

  /// The table: the transfers whose bills are not settled first, then the
  /// other transfers, the bills to pay, and those paid with no slip kept.
  List<PcFlowGroup> groups({DateTime? today}) {
    final by = {for (final b in bills) b.key: b};
    final c = carried;
    PcFlowLevel level(Iterable<PcFlowBill> bs, {bool red = false}) {
      var out = red ? PcFlowLevel.red : PcFlowLevel.blue;
      for (final b in bs) {
        for (final (l, _) in notes(b, today: today, carriedKeys: c)) {
          if (l.index < out.index) out = l;
        }
      }
      return out;
    }

    final linked = <String, double>{};
    final settled = <PcFlowGroup>[], not = <PcFlowGroup>[];
    for (final t in transfers) {
      final bs = [for (final (k, a) in t.items) if (by[k] != null) (by[k]!, a)];
      for (final (k, a) in t.items) {
        linked[k] = (linked[k] ?? 0) + a;
      }
      (t.unsettled ? not : settled).add(PcFlowGroup(transfer: t, bills: bs, level: level([for (final (b, _) in bs) b], red: t.unsettled)));
    }
    // Those with something wrong (期日を過ぎた …) first, then by the day.
    final unpaid = open
      ..sort((a, b) {
        final byLevel = level([a]).index.compareTo(level([b]).index);
        return byLevel != 0 ? byLevel : (a.dueOn ?? a.day ?? DateTime(2100)).compareTo(b.dueOn ?? b.day ?? DateTime(2100));
      });
    return [
      ...not,
      ...settled,
      for (final b in unpaid)
        if ((linked[b.key] ?? 0) == 0 && b.paid == 0) PcFlowGroup(bills: [(b, 0)], level: level([b])),
      for (final b in bills)
        if (b.paid - (linked[b.key] ?? 0) > 0.5) PcFlowGroup(bills: [(b, b.paid - (linked[b.key] ?? 0))], level: level([b])),
      // A bill with no amount: nothing to pay is known of it.
      for (final b in bills)
        if (b.amount == null && b.paid == 0 && !linked.containsKey(b.key)) PcFlowGroup(bills: [(b, 0)], level: level([b])),
    ];
  }

  /// The same sum sent on the same day, kept already.
  PcFlowTransfer? same(double amount, DateTime day, {String? fileName, int? supplierId, int? except}) => transfers
      .where((t) =>
          t.id != except &&
          (t.amount - amount).abs() < 0.5 &&
          t.paidOn == DateTime(day.year, day.month, day.day) &&
          (t.supplierId == supplierId || supplierId == null || t.supplierId == null || (fileName != null && t.fileName == fileName)))
      .firstOrNull;
}

/// Every way some of [values] come to [target] (within a yen), the fewest
/// first; of the first [most] values. Few bills are ever unpaid at once.
List<List<int>> pcSumsTo(double target, List<double> values, {int most = 14}) {
  final n = values.length < most ? values.length : most;
  final out = <List<int>>[];
  for (var mask = 1; mask < (1 << n); mask++) {
    var sum = 0.0;
    for (var i = 0; i < n; i++) {
      if (mask & (1 << i) != 0) sum += values[i];
    }
    if ((sum - target).abs() <= 1) out.add([for (var i = 0; i < n; i++) if (mask & (1 << i) != 0) i]);
  }
  return out..sort((a, b) => a.length.compareTo(b.length));
}

/// Every set of unpaid bills of one supplier that comes to a transfer of
/// [amount]: the fewest bills first, then those nearest its [day]. All of
/// them — which one it was is for a person to say when there are several.
List<List<PcFlowBill>> pcTransferFits(double amount, List<PcFlowBill> open, {int? supplierId, DateTime? day}) {
  int off(PcFlowBill b) => day == null || b.day == null ? 0 : b.day!.difference(day).inDays.abs();
  final by = <String, List<PcFlowBill>>{};
  for (final b in open) {
    if (supplierId != null && b.supplierId != supplierId) continue;
    (by['${b.supplierId ?? b.supplierName}'] ??= []).add(b);
  }
  final out = <List<PcFlowBill>>[];
  for (final bs in by.values) {
    bs.sort((a, b) => off(a).compareTo(off(b)));
    for (final set in pcSumsTo(amount, [for (final b in bs) b.rest])) {
      out.add([for (final i in set) bs[i]]);
    }
  }
  int far(List<PcFlowBill> s) => s.fold(0, (a, b) => a + off(b));
  return out..sort((a, b) => a.length != b.length ? a.length.compareTo(b.length) : far(a).compareTo(far(b)));
}

/// [amount] put on [bills], the oldest first, each up to what is left to pay:
/// (bill, part). What is over stays on no bill.
List<(PcFlowBill, double)> pcSpread(double amount, Iterable<PcFlowBill> bills) {
  var left = amount;
  final out = <(PcFlowBill, double)>[];
  for (final b in [...bills]..sort((a, b) => (a.day ?? DateTime(2100)).compareTo(b.day ?? DateTime(2100)))) {
    if (left <= 0) break;
    final part = b.rest < left || (b.rest - left).abs() <= 1 ? b.rest : left;
    if (part > 0) out.add((b, part));
    left -= part;
  }
  return out;
}
