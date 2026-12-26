import 'package:equatable/equatable.dart';

import 'double_pay.dart';
import 'procurement.dart' show pcExtra;

// 入荷は仕入先ごと (0293): a supplier's delivery note (later its bill) for
// the goods of many orders at once — each of its lines allotted to the
// order lines it fills, and how sure that is.

int? _i(Object? v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}');
String? _s(Object? v) => v == null || '$v'.trim().isEmpty ? null : '$v'.trim();
DateTime? _day(Object? v) => v == null ? null : DateTime.tryParse('$v');
double? _d(Object? v) => v is num ? v.toDouble() : double.tryParse('${v ?? ''}');
List<String> _strs(Object? v) => [for (final e in (v is List ? v : const [])) '$e'];
List<Map<String, dynamic>> _list(Object? v) => [for (final e in (v is List ? v : const [])) if (e is Map) e.cast<String, dynamic>()];

/// Why a line went to the order it went to: 識別コード, 注文日, the only order
/// owed it (all sure); the one order owed exactly that many, the oldest
/// first (目星); a person's choice.
enum PcAllocBasis { classCode, orderDate, onlyOne, exactQty, fifo, manual }

PcAllocBasis pcAllocBasis(Object? v) => switch ('$v') {
      'class_code' => PcAllocBasis.classCode,
      'order_date' => PcAllocBasis.orderDate,
      'only_one' => PcAllocBasis.onlyOne,
      'exact_qty' => PcAllocBasis.exactQty,
      'fifo' => PcAllocBasis.fifo,
      _ => PcAllocBasis.manual,
    };

String pcAllocBasisName(PcAllocBasis b) => switch (b) {
      PcAllocBasis.classCode => 'class_code',
      PcAllocBasis.orderDate => 'order_date',
      PcAllocBasis.onlyOne => 'only_one',
      PcAllocBasis.exactQty => 'exact_qty',
      PcAllocBasis.fifo => 'fifo',
      PcAllocBasis.manual => 'manual',
    };

/// Part of a paper's line put on one order's line: the order, and that
/// line's numbers side by side (要望・返信・最終案・正式発注・届いた分).
class PcAlloc extends Equatable {
  const PcAlloc({
    this.id,
    required this.lineId,
    required this.caseId,
    this.caseNo,
    this.orderId,
    this.orderNo,
    this.orderedOn,
    this.classCode,
    this.owed,
    required this.qty,
    this.basis = PcAllocBasis.manual,
    this.sure = true,
    this.wished,
    this.available,
    this.reply,
    this.confirmed,
    this.delivered,
    this.cancelled,
    this.billed,
    this.linePrice,
    this.detail,
    this.back = false,
    this.promised,
    this.before,
    this.proof = false,
  });

  factory PcAlloc.fromJson(Map<String, dynamic> j, {bool back = false}) => PcAlloc(
        id: _i(j['id']),
        lineId: _i(j['line_id']) ?? 0,
        caseId: _i(j['case_id']) ?? 0,
        caseNo: _s(j['case_no']),
        orderId: _i(j['order_id']),
        orderNo: _s(j['order_no']),
        orderedOn: _day(j['ordered_on']),
        classCode: _s(j['class_code']),
        owed: _i(j['owed']),
        qty: _i(j['qty']) ?? 0,
        basis: pcAllocBasis(j['basis']),
        sure: j['sure'] == true,
        wished: _i(j['wished']),
        available: _i(j['available']),
        reply: _i(j['reply']),
        confirmed: _i(j['confirmed']),
        delivered: _i(j['delivered']),
        cancelled: _i(j['cancelled']),
        billed: _i(j['billed']),
        linePrice: _d(j['line_price']),
        detail: _s(j['detail']),
        back: back || j['back'] == true,
        promised: _i(j['promised']),
        before: _i(j['before']),
        proof: j['proof'] == true,
      );

  /// Kept (0293): null while only planned.
  final int? id;
  final int lineId;
  final int caseId;
  final String? caseNo;
  final int? orderId;
  final String? orderNo;

  /// The order's 注文日 (its first wish).
  final DateTime? orderedOn;
  final String? classCode;

  /// Still owed when planned.
  final int? owed;
  final int qty;
  final PcAllocBasis basis;

  /// False: a guess (目星).
  final bool sure;
  final int? wished, available, reply, confirmed, delivered, cancelled;

  /// Of the order line: billed on all bills (0294), and its unit price.
  final int? billed;
  final double? linePrice;

  /// What exactly matched (0296): order_code (注番), near_date (a 注文日 a
  /// few days off).
  final String? detail;

  /// 返品 (0328): [qty] pieces taken off what came (or was billed).
  final bool back;

  /// Kept (0330): what the order line was to bring, and what had come, when
  /// this was recorded; later corrections do not touch them.
  final int? promised, before;

  /// For goods already counted (0331): proves them, adds nothing.
  final bool proof;

  /// What it adds to the order line: below nothing for a return.
  int get signed => back ? -qty : qty;

  PcAlloc withQty(int q) => PcAlloc(
      id: id, lineId: lineId, caseId: caseId, caseNo: caseNo, orderId: orderId, orderNo: orderNo, orderedOn: orderedOn,
      classCode: classCode, owed: owed, qty: q, basis: basis, sure: sure, wished: wished, available: available, reply: reply,
      confirmed: confirmed, delivered: delivered, cancelled: cancelled, billed: billed, linePrice: linePrice, detail: detail, back: back,
      promised: promised, before: before, proof: proof);

  Map<String, dynamic> toJson() =>
      {'line_id': lineId, 'qty': qty, 'basis': pcAllocBasisName(basis), 'sure': sure, if (detail != null) 'detail': detail, if (proof) 'proof': true};

  @override
  List<Object?> get props => [id, lineId, caseId, orderNo, orderedOn, classCode, owed, qty, basis, sure, delivered, billed, linePrice, detail, back, promised, before, proof];
}

/// ok: all of it went to orders; extra (過剰): more than was owed;
/// unknown (注文外): no order is owed it; same (0330): the same slip came on
/// an earlier paper, so it is kept and not counted.
enum PcReceiptState { ok, extra, unknown, same }

/// How a paper's line can differ from what was planned (0330), the gravest
/// first; as the server names them.
enum PcFlag {
  sameSlip('same_slip'),
  noOrder('no_order'),
  extra('extra'),
  jan('jan'),
  code('code'),
  amount('amount'),
  wasNone('was_none'),
  overPromise('over_promise'),
  closed('closed'),
  cancelled('cancelled'),
  early('early'),
  price('price'),
  returned('return', look: false),
  free('free', look: false),
  zero('zero', look: false),
  edited('edited', look: false);

  const PcFlag(this.key, {this.look = true});

  final String key;

  /// To be looked at by a person; the others only say what the line is.
  final bool look;

  /// Goods may be counted wrong or on the wrong product (red); the others
  /// are facts that part from the plan (amber).
  bool get grave => index <= PcFlag.jan.index;
}

List<PcFlag> pcFlags(Object? v) {
  final have = _strs(v).toSet();
  return [for (final f in PcFlag.values) if (have.contains(f.key)) f];
}

/// The plan for one line of a paper (pc_receipt_plan).
class PcReceiptPlan extends Equatable {
  const PcReceiptPlan({required this.key, this.allocs = const [], this.over = 0, this.state = PcReceiptState.ok, this.notes = const [], this.flags = const [], this.sameAs});

  factory PcReceiptPlan.fromJson(Map<String, dynamic> j) => PcReceiptPlan(
        key: _i(j['key']) ?? 0,
        allocs: [for (final a in _list(j['allocs'])) PcAlloc.fromJson(a)],
        over: _i(j['over']) ?? 0,
        state: switch ('${j['state']}') { 'extra' => PcReceiptState.extra, 'unknown' => PcReceiptState.unknown, 'same' => PcReceiptState.same, _ => PcReceiptState.ok },
        notes: _strs(j['notes']),
        flags: pcFlags(j['flags']),
        sameAs: _s(j['same_as']),
      );

  final int key;
  final List<PcAlloc> allocs;
  final int over;
  final PcReceiptState state;

  /// class_code_unmatched / order_date_unmatched: what the paper said that
  /// no order owed it matched.
  final List<String> notes;

  /// How it differs from the plan (0330), and the paper that has the same slip.
  final List<PcFlag> flags;
  final String? sameAs;

  @override
  List<Object?> get props => [key, allocs, over, state, notes, flags, sameAs];
}

/// A line of a paper: what it says, and where it went.
class PcReceiptLine extends Equatable {
  const PcReceiptLine({
    this.id,
    this.rowNo,
    this.productCode,
    this.janCode,
    this.name,
    this.maker,
    required this.qty,
    this.orderDate,
    this.classCode,
    this.unitPrice,
    this.orderCode,
    this.allocs = const [],
    this.over = 0,
    this.back = false,
    this.note,
    this.extra = const {},
    this.flags = const [],
    this.look = false,
    this.leftOut = false,
    this.seenAt,
    this.seenName,
    this.seenNote,
    this.slipNo,
    this.readQty,
  });

  factory PcReceiptLine.fromJson(Map<String, dynamic> j) => PcReceiptLine(
        id: _i(j['id']),
        rowNo: _i(j['row_no']),
        productCode: _s(j['product_code']),
        janCode: _s(j['jan_code']),
        name: _s(j['name']),
        maker: _s(j['maker']),
        qty: _i(j['qty']) ?? 0,
        orderDate: _day(j['order_date']),
        classCode: _s(j['class_code']),
        unitPrice: _d(j['unit_price']),
        orderCode: _s(j['order_code']),
        allocs: [for (final a in _list(j['allocs'])) PcAlloc.fromJson(a, back: j['back'] == true)],
        over: _i(j['over']) ?? 0,
        back: j['back'] == true,
        note: _s(j['note']),
        extra: pcExtra(j['extra']),
        flags: pcFlags(j['flags']),
        look: j['look'] == true,
        leftOut: j['left_out'] == true,
        seenAt: DateTime.tryParse('${j['seen_at'] ?? ''}')?.toLocal(),
        seenName: _s(j['seen_name']),
        seenNote: _s(j['seen_note']),
        slipNo: _s(j['slip_no']),
        readQty: switch (j['raw']) { final Map m => _i(m['delivered_qty'] ?? m['confirmed_qty'] ?? m['wished_qty']), _ => null },
      );

  final int? id;
  final int? rowNo;
  final String? productCode, janCode, name, maker;
  final int qty;
  final DateTime? orderDate;
  final String? classCode;

  /// On a bill: its unit price.
  final double? unitPrice;

  /// The supplier's 注番 written on it (0296).
  final String? orderCode;
  final List<PcAlloc> allocs;

  /// Not put on any order (過剰・注文外).
  final int over;

  /// 返品 (0328): [qty] pieces sent back.
  final bool back;
  int get signed => back ? -qty : qty;

  /// Its 備考, and the paper's other columns by heading (0329).
  final String? note;
  final Map<String, String> extra;

  /// How it differed from the plan when recorded (0330); [look]: no one has
  /// looked at it yet; [leftOut]: kept but not counted (the slip came before).
  final List<PcFlag> flags;
  final bool look, leftOut;
  final DateTime? seenAt;
  final String? seenName, seenNote;

  /// Its own 伝票番号, and the count as read from the file.
  final String? slipNo;
  final int? readQty;

  String get label => [productCode ?? janCode ?? '—', if ((name ?? '').isNotEmpty) name!].join('  ');

  @override
  List<Object?> get props => [id, rowNo, productCode, janCode, name, qty, orderDate, classCode, unitPrice, allocs, over, back, note, extra, flags, look, leftOut,
        seenAt, seenName, seenNote, slipNo, readQty];
}

/// A paper that came in: from whom, when, and how it was allotted.
class PcReceipt extends Equatable {
  const PcReceipt({
    required this.id,
    required this.receiptNo,
    this.supplierId,
    this.supplierName,
    this.receivedOn,
    this.docNo,
    this.fileName,
    this.lineCount = 0,
    this.qty = 0,
    this.back = 0,
    this.look = 0,
    this.leftOut = 0,
    this.unsure = 0,
    this.over = 0,
    this.cases = 0,
    this.lines = const [],
    this.kind = 'delivery',
    this.docDate,
    this.amount,
    this.taxAmount,
    this.dueOn,
    this.paidOn,
    this.paidAmount,
    this.paymentFileName,
    this.shares = const [],
    this.freight,
    this.carryOver,
    this.prevAmount,
    this.received,
    this.carryPaid = 0,
    this.marks = const [],
    this.paymentMarks = const [],
    this.paymentPath,
  });

  factory PcReceipt.fromJson(Map<String, dynamic> j) => PcReceipt(
        id: _i(j['id']) ?? 0,
        receiptNo: _s(j['receipt_no']) ?? '',
        supplierId: _i(j['supplier_id']),
        supplierName: _s(j['supplier_name']),
        receivedOn: _day(j['received_on']),
        docNo: _s(j['doc_no']),
        fileName: _s(j['file_name']),
        lineCount: j['lines'] is List ? (j['lines'] as List).length : _i(j['lines']) ?? 0,
        qty: _i(j['qty']) ?? 0,
        back: _i(j['back']) ?? 0,
        look: _i(j['look']) ?? 0,
        leftOut: _i(j['left_out']) ?? 0,
        unsure: _i(j['unsure']) ?? 0,
        over: _i(j['over']) ?? 0,
        cases: _i(j['cases']) ?? 0,
        lines: [for (final e in _list(j['lines'])) PcReceiptLine.fromJson(e)],
        kind: _s(j['kind']) ?? 'delivery',
        docDate: _day(j['doc_date']),
        amount: _d(j['amount']),
        taxAmount: _d(j['tax_amount']),
        dueOn: _day(j['due_on']),
        paidOn: _day(j['paid_on']),
        paidAmount: _d(j['paid_amount']),
        paymentFileName: _s(j['payment_file_name']),
        shares: [for (final e in _list(j['shares'])) PcBillShare.fromJson(e)],
        freight: _d(j['freight']),
        carryOver: _d(j['carry_over']),
        prevAmount: _d(j['prev_amount']),
        received: _d(j['received']),
        carryPaid: _d(j['carry_paid']) ?? 0,
        marks: PcMark.listOf(j['marks']),
        paymentMarks: PcMark.listOf(j['payment_marks']),
        paymentPath: _s(j['payment_path']),
      );

  final int id;
  final String receiptNo;
  final int? supplierId;
  final String? supplierName;
  final DateTime? receivedOn;
  final String? docNo;
  final String? fileName;
  final int lineCount;
  final int qty;

  /// Of its lines, the pieces sent back (返品, 0328); [qty] is without them.
  final int back;

  /// Of its lines (0330): to be looked at, and kept but not counted.
  final int look, leftOut;

  /// Pieces put on an order only as a guess (目星).
  final int unsure;

  /// Pieces on no order (過剰・注文外).
  final int over;

  /// The orders (cases) it filled.
  final int cases;
  final List<PcReceiptLine> lines;

  /// 'delivery' (納品書) or 'invoice' (請求書, 0294).
  final String kind;
  final DateTime? docDate;

  /// A bill's amount (税込) and its one payment.
  final double? amount, taxAmount;
  final DateTime? dueOn, paidOn;
  final double? paidAmount;
  final String? paymentFileName;

  /// A bill: each order's share.
  final List<PcBillShare> shares;

  /// In [amount]: carriage, and what was owed before (0295).
  final double? freight, carryOver;

  /// The amount for the goods of this bill (without carriage and what was
  /// owed before): what its lines are set against.
  double? get goodsAmount => amount == null ? null : amount! - (freight ?? 0) - (carryOver ?? 0);

  /// 前月御請求額 and 御入金額 (minus: given back), as the bill says (0298).
  final double? prevAmount, received;

  /// Of [carryOver], what was already paid on the bill before (0298): not
  /// to be paid again.
  final double carryPaid;

  /// Where on the bill's paper, and on its payment's, each thing is written.
  final List<PcMark> marks, paymentMarks;
  final String? paymentPath;

  bool get isBill => kind == 'invoice';

  /// What is to be paid: the amount without what of the 繰越 was already
  /// paid (0298).
  double? get due => amount == null ? null : amount! - carryPaid;

  /// Not paid in full (a bill with something to pay: a bill of what was
  /// paid too much, or of nothing, is not).
  bool get unpaid => due != null && due! > 0.5 && (paidOn == null || (paidAmount ?? 0) < due! - 0.5);

  /// What the lines with a price come to (qty × unit price); null when none has one.
  double? get linesValue => pcLinesValue([for (final x in lines) (x.signed, x.unitPrice)]).value;

  /// Lines with no unit price (left out of [linesValue]).
  int get unpricedLines => pcLinesValue([for (final x in lines) (x.signed, x.unitPrice)]).unpriced;

  @override
  List<Object?> get props => [id, receiptNo, supplierId, supplierName, receivedOn, docNo, lineCount, qty, back, look, leftOut, unsure, over, cases, lines,
        kind, docDate, amount, taxAmount, dueOn, paidOn, paidAmount, paymentFileName, shares, freight, carryOver, prevAmount, received,
        carryPaid, marks, paymentMarks, paymentPath];
}

/// What lines (count, unit price) come to, the priced ones; and how many
/// have no price. A free line (price 0) counts as priced.
({double? value, int unpriced}) pcLinesValue(Iterable<(int, double?)> lines) {
  var v = 0.0;
  var priced = 0, unpriced = 0;
  for (final (q, p) in lines) {
    if (q == 0) continue;
    if (p == null) {
      unpriced++;
    } else {
      priced++;
      v += q * p;
    }
  }
  return (value: priced == 0 ? null : v, unpriced: unpriced);
}

/// An order's share of a bill (its case bill, 0294).
class PcBillShare extends Equatable {
  const PcBillShare({required this.caseId, this.caseNo, this.orderId, this.orderNo, this.amount, this.paidAmount});

  factory PcBillShare.fromJson(Map<String, dynamic> j) => PcBillShare(
        caseId: _i(j['case_id']) ?? 0,
        caseNo: _s(j['case_no']),
        orderId: _i(j['order_id']),
        orderNo: _s(j['order_no']),
        amount: _d(j['amount']),
        paidAmount: _d(j['paid_amount']),
      );

  final int caseId;
  final String? caseNo;
  final int? orderId;
  final String? orderNo;
  final double? amount, paidAmount;

  @override
  List<Object?> get props => [caseId, caseNo, orderId, orderNo, amount, paidAmount];
}

/// A line whose goods came and are not (all) billed yet (pc_unbilled).
class PcUnbilled extends Equatable {
  const PcUnbilled({
    required this.lineId,
    required this.caseId,
    this.caseNo,
    this.orderId,
    this.orderNo,
    this.orderedOn,
    this.productCode,
    this.janCode,
    this.name,
    this.confirmed,
    this.delivered = 0,
    this.billed = 0,
    this.unitPrice,
  });

  factory PcUnbilled.fromJson(Map<String, dynamic> j) => PcUnbilled(
        lineId: _i(j['line_id']) ?? 0,
        caseId: _i(j['case_id']) ?? 0,
        caseNo: _s(j['case_no']),
        orderId: _i(j['order_id']),
        orderNo: _s(j['order_no']),
        orderedOn: _day(j['ordered_on']),
        productCode: _s(j['product_code']),
        janCode: _s(j['jan_code']),
        name: _s(j['name']),
        confirmed: _i(j['confirmed']),
        delivered: _i(j['delivered']) ?? 0,
        billed: _i(j['billed']) ?? 0,
        unitPrice: _d(j['unit_price']),
      );

  final int lineId, caseId;
  final String? caseNo;
  final int? orderId;
  final String? orderNo;
  final DateTime? orderedOn;
  final String? productCode, janCode, name;
  final int? confirmed;
  final int delivered, billed;
  final double? unitPrice;

  int get rest => delivered - billed;

  @override
  List<Object?> get props => [lineId, caseId, orderNo, orderedOn, productCode, delivered, billed, unitPrice];
}

/// How a bill's amount stands against what its lines come to: as it is,
/// with 10% or 8% tax, or neither (to look at). Null when there is nothing
/// to set it against.
enum PcTaxFit { exact, tax10, tax8, off }

PcTaxFit? pcTaxFit(double? amount, double? value) {
  if (amount == null || value == null || value <= 0) return null;
  bool near(double v) => (amount - v).abs() <= (v * 0.005).clamp(2, double.infinity);
  if (near(value)) return PcTaxFit.exact;
  if (near(value * 1.1)) return PcTaxFit.tax10;
  if (near(value * 1.08)) return PcTaxFit.tax8;
  return PcTaxFit.off;
}

/// What a bill's line billed to one order says against that order: billed
/// more than came so far (届いていない分の請求, amber — the bill may come
/// first), billed more than ordered (red), another unit price than the
/// order's (red). [billed] is all billed on the order line, this bill
/// included (planned: what was billed before plus this; kept: the line's);
/// [less]: of what is only planned, billed back by the same bill (返品).
/// A return bills nothing, so it is never too much.
({int ordered, int delivered, int billed, bool beforeGoods, bool overOrdered, bool priceDiffers}) pcBillAllocCheck(
    PcAlloc a, double? billPrice, {int less = 0}) {
  final ordered = a.confirmed ?? a.reply ?? 0;
  final delivered = a.delivered ?? 0;
  final billed = a.id == null ? (a.billed ?? 0) + a.signed - (a.back ? 0 : less) : (a.billed ?? a.signed);
  return (
    ordered: ordered,
    delivered: delivered,
    billed: billed,
    beforeGoods: !a.back && billed > delivered,
    // Answered 0 and yet it came (欠品のあと, 0330): billed as far as it came.
    overOrdered: !a.back && billed > (ordered == 0 ? delivered : ordered),
    priceDiffers: billPrice != null && a.linePrice != null && (billPrice - a.linePrice!).abs() >= 0.005,
  );
}

/// What the returns of a bill take off each order line (line id → pieces),
/// while the bill is only planned.
Map<int, int> pcBilledBack(Iterable<PcAlloc> allocs) {
  final m = <int, int>{};
  for (final a in allocs) {
    if (a.back && a.id == null) m[a.lineId] = (m[a.lineId] ?? 0) + a.qty;
  }
  return m;
}

/// 納品と請求の照合: a bill's lines set against what came. Billed and not
/// come (未納の品の請求: amber, a supplier paid first may bill first), more
/// than ordered, another unit price, or on no order (red); a free extra
/// (price 0, on no order) is no mistake.
class PcBillVsDelivery {
  const PcBillVsDelivery({
    this.lines = 0,
    this.undeliveredLines = 0,
    this.undeliveredQty = 0,
    this.undeliveredValue = 0,
    this.overLines = 0,
    this.priceLines = 0,
    this.strayLines = 0,
    this.strayQty = 0,
    this.deliveredValue = 0,
  });

  final int lines, undeliveredLines, undeliveredQty, overLines, priceLines, strayLines, strayQty;

  /// What the billed and not come comes to, and what the billed and come
  /// comes to (without tax; the lines with a price).
  final double undeliveredValue, deliveredValue;

  bool get clear => undeliveredQty == 0 && overLines == 0 && priceLines == 0 && strayQty == 0;
}

PcBillVsDelivery pcBillVsDelivery(Iterable<({List<PcAlloc> allocs, double? price, int over})> lines) {
  var n = 0, uLines = 0, uQty = 0, oLines = 0, pLines = 0, sLines = 0, sQty = 0;
  double uValue = 0, dValue = 0;
  final all = lines.toList(), back = pcBilledBack([for (final x in all) ...x.allocs]);
  for (final x in all) {
    n++;
    var short = 0;
    var over = false, price = false;
    for (final a in x.allocs) {
      final c = pcBillAllocCheck(a, x.price, less: back[a.lineId] ?? 0);
      price |= c.priceDiffers;
      if (a.back) {
        if (x.price != null) dValue -= a.qty * x.price!;
        continue;
      }
      final s = (c.billed - c.delivered).clamp(0, a.qty);
      short += s;
      over |= c.overOrdered;
      if (x.price != null) dValue += (a.qty - s) * x.price!;
    }
    if (short > 0) {
      uLines++;
      uQty += short;
      if (x.price != null) uValue += short * x.price!;
    }
    if (over) oLines++;
    if (price) pLines++;
    if (x.over > 0 && !(x.allocs.isEmpty && x.price == 0)) {
      sLines++;
      sQty += x.over;
    }
  }
  return PcBillVsDelivery(
    lines: n,
    undeliveredLines: uLines,
    undeliveredQty: uQty,
    undeliveredValue: uValue,
    overLines: oLines,
    priceLines: pLines,
    strayLines: sLines,
    strayQty: sQty,
    deliveredValue: dValue,
  );
}

/// Where a paper's line can go (pc_receipt_targets, 0330): each line of the
/// product — waiting for it, out of stock when asked, or of a closed order —
/// and the supplier's orders it can be added to.
class PcReceiptTargets {
  const PcReceiptTargets({this.lines = const [], this.cases = const []});

  factory PcReceiptTargets.fromJson(Map<String, dynamic> j) => PcReceiptTargets(
        lines: [for (final e in _list(j['lines'])) (at: PcAlloc.fromJson(e), closed: e['closed'] == true)],
        cases: [for (final e in _list(j['cases'])) (at: PcAlloc.fromJson(e), closed: e['closed'] == true)],
      );

  final List<({PcAlloc at, bool closed})> lines, cases;
}

/// What waits for a person among the deliveries (pc_irregular, 0330).
class PcIrregular extends Equatable {
  const PcIrregular({this.rows = 0, this.papers = 0, this.bad = 0});

  factory PcIrregular.fromJson(Map<String, dynamic> j) =>
      PcIrregular(rows: _i(j['rows']) ?? 0, papers: _i(j['papers']) ?? 0, bad: _i(j['bad']) ?? 0);

  final int rows, papers;

  /// Counts that do not agree with their records.
  final int bad;

  @override
  List<Object?> get props => [rows, papers, bad];
}

/// データの照合 (pc_integrity, 0330): the lines checked, and what does not agree.
class PcIntegrity {
  const PcIntegrity({this.checked = 0, this.bad = const []});

  factory PcIntegrity.fromJson(Map<String, dynamic> j) => PcIntegrity(checked: _i(j['checked']) ?? 0, bad: [
        for (final e in _list(j['bad']))
          (what: '${e['what']}', no: _s(e['case_no']), orderId: _i(e['order_id']), label: _s(e['label']), have: _i(e['have']) ?? 0, want: _i(e['want']) ?? 0),
      ]);

  final int checked;
  final List<({String what, String? no, int? orderId, String? label, int have, int want})> bad;
}
