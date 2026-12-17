// 注文AI (order-ask, 0281): a question about orders, what was looked for,
// the lines found, the answer and where to go to see it.

int? _i(Object? v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}');
double? _d(Object? v) => v is num ? v.toDouble() : double.tryParse('${v ?? ''}');
String? _s(Object? v) => v == null || '$v'.trim().isEmpty ? null : '$v'.trim();
DateTime? _day(Object? v) => v == null ? null : DateTime.tryParse('$v');
List<String> _strs(Object? v) => [for (final x in (v is List ? v : const [])) if (_s(x) != null) _s(x)!];
List<Map<String, dynamic>> _maps(Object? v) =>
    [for (final x in (v is List ? v : const [])) if (x is Map) x.cast<String, dynamic>()];

/// What the question was turned into.
class PcAskPlan {
  const PcAskPlan({
    this.codes = const [],
    this.words = const [],
    this.suppliers = const [],
    this.orders = const [],
    this.ships = const [],
    this.from,
    this.to,
    this.dateOf = 'any',
  });

  factory PcAskPlan.fromJson(Map<String, dynamic> j) => PcAskPlan(
        codes: _strs(j['codes']),
        words: _strs(j['words']),
        suppliers: _strs(j['suppliers']),
        orders: _strs(j['orders']),
        ships: _strs(j['ships']),
        from: _day(j['from']),
        to: _day(j['to']),
        dateOf: _s(j['date_of']) ?? 'any',
      );

  final List<String> codes;
  final List<String> words;
  final List<String> suppliers;
  final List<String> orders;
  final List<String> ships;
  final DateTime? from;
  final DateTime? to;

  /// order, answer, confirm, delivery, invoice, shipment or any.
  final String dateOf;

  bool get isEmpty =>
      codes.isEmpty && words.isEmpty && suppliers.isEmpty && orders.isEmpty && ships.isEmpty && from == null && to == null;
}

/// A shipment a line went out on (or is planned for).
class PcAskShip {
  const PcAskShip({required this.id, this.no, this.status, this.on, this.to, this.qty});

  factory PcAskShip.fromJson(Map<String, dynamic> j) => PcAskShip(
        id: _i(j['id']) ?? 0,
        no: _s(j['no']),
        status: _s(j['status']),
        on: _day(j['on']),
        to: _s(j['consignee']) ?? _s(j['to']),
        qty: _i(j['qty']),
      );

  final int id;
  final String? no;
  final String? status;
  final DateTime? on;
  final String? to;
  final int? qty;
}

/// A line found.
class PcAskLine {
  const PcAskLine({
    this.orderId,
    this.orderNo,
    this.orderDay,
    this.caseId,
    this.caseNo,
    this.supplier,
    this.status,
    this.code,
    this.jan,
    this.name,
    this.wished,
    this.confirmed,
    this.delivered,
    this.shipped,
    this.price,
    this.ships = const [],
  });

  factory PcAskLine.fromJson(Map<String, dynamic> j) => PcAskLine(
        orderId: _i(j['order_id']),
        orderNo: _s(j['order_no']),
        orderDay: _day(j['order_day']),
        caseId: _i(j['case_id']),
        caseNo: _s(j['case_no']),
        supplier: _s(j['supplier_name']),
        status: _s(j['status']),
        code: _s(j['product_code']),
        jan: _s(j['jan']),
        name: _s(j['name']),
        wished: _i(j['wished_qty']),
        confirmed: _i(j['confirmed_qty']),
        delivered: _i(j['delivered_qty']),
        shipped: _i(j['shipped_qty']),
        price: _d(j['unit_price']),
        ships: [for (final s in _maps(j['ships'])) PcAskShip.fromJson(s)],
      );

  final int? orderId;
  final String? orderNo;
  final DateTime? orderDay;
  final int? caseId;
  final String? caseNo;
  final String? supplier;
  final String? status;
  final String? code;
  final String? jan;
  final String? name;
  final int? wished;
  final int? confirmed;
  final int? delivered;
  final int? shipped;
  final double? price;
  final List<PcAskShip> ships;
}

/// A price a supplier gave before (pc_supplier_prices).
class PcAskPrice {
  const PcAskPrice({this.supplier, this.code, this.jan, this.name, this.unitPrice, this.on, this.file, this.orderId});

  factory PcAskPrice.fromJson(Map<String, dynamic> j) => PcAskPrice(
        supplier: _s(j['supplier_name']),
        code: _s(j['code']),
        jan: _s(j['jan']),
        name: _s(j['name']),
        unitPrice: _d(j['unit_price']),
        on: _day(j['observed_on']),
        file: _s(j['file_name']),
        orderId: _i(j['order_id']),
      );

  final String? supplier;
  final String? code;
  final String? jan;
  final String? name;
  final double? unitPrice;
  final DateTime? on;
  final String? file;
  final int? orderId;
}

enum PcAskKind { order, kase, shipment }

/// Where to go to see the answer.
class PcAskTarget {
  const PcAskTarget({required this.kind, required this.id, required this.label, this.why = ''});

  factory PcAskTarget.fromJson(Map<String, dynamic> j) => PcAskTarget(
        kind: switch (_s(j['kind'])) { 'case' => PcAskKind.kase, 'shipment' => PcAskKind.shipment, _ => PcAskKind.order },
        id: _i(j['id']) ?? 0,
        label: _s(j['label']) ?? '',
        why: _s(j['why']) ?? '',
      );

  final PcAskKind kind;
  final int id;
  final String label;
  final String why;
}

/// The whole answer.
class PcAsk {
  const PcAsk({
    this.answer,
    this.targets = const [],
    this.plan = const PcAskPlan(),
    this.widened = const [],
    this.total = 0,
    this.lines = const [],
    this.prices = const [],
    this.ai = false,
    this.aiError,
    this.filtered = false,
  });

  factory PcAsk.fromJson(Map<String, dynamic> j) => PcAsk(
        answer: _s(j['answer']),
        targets: [for (final t in _maps(j['targets'])) PcAskTarget.fromJson(t)].where((t) => t.id > 0).toList(),
        plan: j['plan'] is Map ? PcAskPlan.fromJson((j['plan'] as Map).cast<String, dynamic>()) : const PcAskPlan(),
        widened: _strs(j['widened']),
        total: _i(j['total']) ?? 0,
        lines: [for (final l in _maps(j['lines'])) PcAskLine.fromJson(l)],
        prices: [for (final p in _maps(j['prices'])) PcAskPrice.fromJson(p)],
        ai: j['ai'] == true,
        aiError: _s(j['ai_error']),
        filtered: j['filtered'] == true,
      );

  /// Narrowed by 品番・注文日 set by hand (0286): every line found is here.
  final bool filtered;

  /// The AI's answer (null: the AI was not used, or nothing was found).
  final String? answer;
  final List<PcAskTarget> targets;
  final PcAskPlan plan;

  /// What the search let go of to find anything: days, supplier, words_as_codes.
  final List<String> widened;
  final int total;
  final List<PcAskLine> lines;
  final List<PcAskPrice> prices;
  final bool ai;

  /// Why the AI could not answer: quota, no_key, auth, …
  final String? aiError;
}
