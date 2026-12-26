import 'package:equatable/equatable.dart';

// 不足の書類 (0331): what a record has no paper for, worked out from the
// records themselves; and what a person did about it.

int? _i(Object? v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}');
String? _s(Object? v) => v == null || '$v'.trim().isEmpty ? null : '$v'.trim();
DateTime? _day(Object? v) => v == null ? null : DateTime.tryParse('$v')?.toLocal();
double? _d(Object? v) => v is num ? v.toDouble() : double.tryParse('${v ?? ''}');

/// The paper missing. [ask]: whoever sends it can be asked for it; a
/// 振込控え is our own to look for.
enum PcNeedKind {
  slip('slip'),
  bill('bill'),
  billFile('bill_file'),
  invoiceFile('invoice_file'),
  payProof('pay_proof', ask: false),
  invoicePay('invoice_pay', ask: false),
  permit('permit'),
  bl('bl');

  const PcNeedKind(this.key, {this.ask = true});

  final String key;
  final bool ask;

  static PcNeedKind? of(Object? v) => PcNeedKind.values.where((k) => k.key == '$v').firstOrNull;
}

/// open: nothing done; asked; late: asked, and our own day to ask again has
/// come; accepted: agreed to go without.
enum PcNeedState { late, open, asked, accepted }

class PcNeed extends Equatable {
  const PcNeed({
    required this.need,
    required this.kind,
    this.state = PcNeedState.open,
    this.caseId,
    this.caseNo,
    this.orderId,
    this.orderNo,
    this.orderedOn,
    this.receiptId,
    this.invoiceId,
    this.shipmentId,
    this.supplierId,
    this.supplierName,
    this.paperNo,
    this.lines = 0,
    this.qty = 0,
    this.total = 0,
    this.amount,
    this.since,
    this.asked = 0,
    this.actAt,
    this.until,
    this.note,
    this.by,
  });

  factory PcNeed.fromJson(Map<String, dynamic> j) => PcNeed(
        need: '${j['need']}',
        kind: PcNeedKind.of(j['kind']) ?? PcNeedKind.slip,
        state: PcNeedState.values.asNameMap()['${j['state']}'] ?? PcNeedState.open,
        caseId: _i(j['case_id']),
        caseNo: _s(j['case_no']),
        orderId: _i(j['order_id']),
        orderNo: _s(j['order_no']),
        orderedOn: _day(j['ordered_on']),
        receiptId: _i(j['receipt_id']),
        invoiceId: _i(j['invoice_id']),
        shipmentId: _i(j['shipment_id']),
        supplierId: _i(j['supplier_id']),
        supplierName: _s(j['supplier_name']),
        paperNo: _s(j['paper_no']),
        lines: _i(j['lines']) ?? 0,
        qty: _i(j['qty']) ?? 0,
        total: _i(j['total']) ?? 0,
        amount: _d(j['amount']),
        since: _day(j['since']),
        asked: _i(j['asked']) ?? 0,
        actAt: _day(j['act_at']),
        until: _day(j['until']),
        note: _s(j['note']),
        by: _s(j['by']),
      );

  /// Its name for the server: kind and record.
  final String need;
  final PcNeedKind kind;
  final PcNeedState state;
  final int? caseId, orderId, receiptId, invoiceId, shipmentId, supplierId;
  final String? caseNo, orderNo, supplierName, paperNo;
  final DateTime? orderedOn;

  /// 納品明細・請求書: products, and how many of [total] have no paper.
  final int lines, qty, total;
  final double? amount;

  /// Since when it is so (the goods came, the bill was paid, it was shipped).
  final DateTime? since;

  /// How many times asked for; the last thing done, by whom, with what note.
  final int asked;
  final DateTime? actAt, until;
  final String? note, by;

  /// Still to be got.
  bool get waits => state != PcNeedState.accepted;

  /// 輸出の書類 come from the forwarder, not a supplier.
  bool get export => shipmentId != null;

  @override
  List<Object?> get props => [need, state, qty, total, lines, until, asked, note];
}

/// A product a missing 納品明細 or 請求書 is for.
class PcNeedLine extends Equatable {
  const PcNeedLine({required this.need, this.productCode, this.janCode, this.name, this.maker, this.classCode, this.came = 0, this.has = 0, this.qty = 0});

  factory PcNeedLine.fromJson(Map<String, dynamic> j) => PcNeedLine(
        need: '${j['need']}',
        productCode: _s(j['product_code']),
        janCode: _s(j['jan_code']),
        name: _s(j['name']),
        maker: _s(j['maker']),
        classCode: _s(j['class_code']),
        came: _i(j['came']) ?? 0,
        has: _i(j['has']) ?? 0,
        qty: _i(j['qty']) ?? 0,
      );

  final String need;
  final String? productCode, janCode, name, maker, classCode;

  /// Came; of them on a paper; of them on none.
  final int came, has, qty;

  @override
  List<Object?> get props => [need, productCode, janCode, came, has, qty];
}

/// The needs of one supplier (null: the export papers).
class PcNeedGroup {
  PcNeedGroup(this.supplierId, this.supplierName, this.export, this.needs);

  final int? supplierId;
  final String? supplierName;
  final bool export;
  final List<PcNeed> needs;

  /// The gravest first: asked and the day has come, nothing done, asked.
  PcNeedState get state => PcNeedState.values.firstWhere((s) => needs.any((n) => n.state == s), orElse: () => PcNeedState.accepted);
}

List<PcNeedGroup> pcNeedGroups(Iterable<PcNeed> needs) {
  final by = <String, PcNeedGroup>{};
  for (final n in needs) {
    by.putIfAbsent(n.export ? 'export' : 's${n.supplierId ?? n.supplierName ?? ''}',
        () => PcNeedGroup(n.supplierId, n.supplierName, n.export, [])).needs.add(n);
  }
  for (final g in by.values) {
    g.needs.sort((a, b) => a.state != b.state ? a.state.index - b.state.index : (a.since ?? DateTime(9999)).compareTo(b.since ?? DateTime(9999)));
  }
  return by.values.toList()..sort((a, b) => a.state.index - b.state.index);
}
