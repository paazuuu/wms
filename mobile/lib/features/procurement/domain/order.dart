import 'package:equatable/equatable.dart';

import 'procurement.dart';

int? _i(Object? v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}');
String? _s(Object? v) => v == null || '$v'.trim().isEmpty ? null : '$v'.trim();
DateTime? _day(Object? v) => v == null ? null : DateTime.tryParse('$v');
DateTime? _at(Object? v) => v == null ? null : DateTime.tryParse('$v')?.toLocal();
List<Map<String, dynamic>> _list(Object? v) =>
    [for (final e in (v is List ? v : const []).whereType<Map>()) e.cast<String, dynamic>()];

/// The steps of an order, from 発注 to the invoice that goes with the goods.
/// The bill and its payment come with the goods or after them (0315).
enum PcStage { order, answer, reply, confirm, delivery, invoice, packing, shipment, shipmentInvoice }

enum PcStageState { none, partial, done }

/// Where an order stands at one stage: not begun, under way (some
/// suppliers, some of the goods), or done — and when it happened.
class PcStageInfo extends Equatable {
  const PcStageInfo(this.stage, this.state, {this.first, this.last, this.skipped = false});

  final PcStage stage;
  final PcStageState state;
  final DateTime? first;
  final DateTime? last;

  /// Passed without a file (0245) wherever it was passed.
  final bool skipped;

  @override
  List<Object?> get props => [stage, state, first, last, skipped];
}

/// What one supplier said of one of the order's lines.
class PcOrderPer extends Equatable {
  const PcOrderPer({required this.caseId, required this.lineId, this.supplierName, this.status, this.available,
      this.availableQty, this.reply, this.confirmed, this.delivered, this.shipped = 0, this.unitPrice});

  final int caseId;
  final int lineId;
  final String? supplierName;
  final PcStatus? status;
  final String? available;
  final int? availableQty;
  final int? reply;
  final int? confirmed;
  final int? delivered;
  final int shipped;
  final double? unitPrice;

  factory PcOrderPer.fromJson(Map<String, dynamic> j) => PcOrderPer(
        caseId: _i(j['case_id']) ?? 0,
        lineId: _i(j['line_id']) ?? 0,
        supplierName: _s(j['supplier_name']),
        status: j['status'] == null ? null : pcStatusFrom(j['status'] as String?),
        available: _s(j['available']),
        availableQty: _i(j['available_qty']),
        reply: _i(j['reply_qty']),
        confirmed: _i(j['confirmed_qty']),
        delivered: _i(j['delivered_qty']),
        shipped: _i(j['shipped_qty']) ?? 0,
        unitPrice: j['unit_price'] is num ? (j['unit_price'] as num).toDouble() : double.tryParse('${j['unit_price'] ?? ''}'),
      );

  @override
  List<Object?> get props => [caseId, lineId, supplierName, status, available, availableQty, reply, confirmed, delivered,
        shipped, unitPrice];
}

/// One line of what the order wished, with what all its suppliers said.
class PcOrderLine extends Equatable {
  const PcOrderLine({
    required this.id,
    required this.lineNo,
    this.janCode,
    this.maker,
    this.productCode,
    this.name,
    this.nameEn,
    this.classCode,
    this.wished,
    this.availableQty,
    this.confirmed,
    this.delivered = 0,
    this.shipped = 0,
    this.per = const [],
    this.janFound,
    this.janFoundSource,
    this.fix,
    this.checkState,
    this.note,
  });

  final int id;
  final int lineNo;
  final String? note;

  /// How a person settled its JAN or 品番 (0272), if they did.
  final PcLineFix? fix;

  /// 'unconfirmed': saved before its 品番 or JAN showed it right (未処理, 0276).
  final String? checkState;
  final String? janCode;

  /// The JAN its 品番 has (0238), beside the one the file gave.
  final String? janFound;
  final String? janFoundSource;

  bool get janMismatch => janCode != null && janFound != null && janCode != janFound;
  final String? maker;
  final String? productCode;
  final String? name;
  final String? nameEn;
  final String? classCode;
  final int? wished;

  /// Summed over the suppliers (提供可能: those still asked or ordered).
  final int? availableQty;
  final int? confirmed;
  final int delivered;
  final int shipped;
  final List<PcOrderPer> per;

  int get stock => delivered - shipped;

  /// What can be had against the wish (提供可能 − 発注).
  int? get offerGap => availableQty == null || wished == null ? null : availableQty! - wished!;

  /// What was ordered against the wish (正式発注 − 発注).
  int? get orderGap => confirmed == null || wished == null ? null : confirmed! - wished!;

  String get label => (name ?? '').isNotEmpty
      ? name!
      : ((productCode ?? '').isNotEmpty ? [maker, productCode].whereType<String>().join(' ') : (janCode ?? '—'));

  factory PcOrderLine.fromJson(Map<String, dynamic> j) => PcOrderLine(
        id: _i(j['id']) ?? 0,
        lineNo: _i(j['line_no']) ?? 0,
        janCode: _s(j['jan_code']),
        maker: _s(j['maker']),
        productCode: _s(j['product_code']),
        name: _s(j['name']),
        nameEn: _s(j['name_en']),
        classCode: _s(j['class_code']),
        wished: _i(j['wished_qty']),
        availableQty: _i(j['available_qty']),
        confirmed: _i(j['confirmed_qty']),
        delivered: _i(j['delivered_qty']) ?? 0,
        shipped: _i(j['shipped_qty']) ?? 0,
        per: [for (final e in _list(j['per'])) PcOrderPer.fromJson(e)],
        janFound: _s(j['jan_found']),
        janFoundSource: _s(j['jan_found_source']),
        fix: PcLineFix.fromJson(j['fix']),
        checkState: _s(j['check_state']),
        note: _s(j['note']),
      );

  /// Goods came in or went out for it: it stays on the order (0277).
  bool get hasGoods => delivered > 0 || shipped > 0;

  @override
  List<Object?> get props => [id, lineNo, janCode, maker, productCode, name, nameEn, classCode, wished, availableQty,
        confirmed, delivered, shipped, per, janFound, janFoundSource, fix, checkState, note];
}

/// An order whole: its wish, the cases sent for it (one per supplier), the
/// shipments that hold its goods, and its documents.
class PcOrder extends Equatable {
  const PcOrder({
    required this.id,
    required this.orderNo,
    this.classCode,
    this.warehouseId,
    this.warehouseName,
    this.wishDate,
    this.title,
    this.note,
    this.fileName,
    this.sourceOrderNo,
    this.sourceOrderId,
    this.createdAt,
    this.closedAt,
    this.draft = false,
    this.lines = const [],
    this.extras = const [],
    this.cases = const [],
    this.shipments = const [],
    this.docs = const [],
    this.wip,
    this.removedAt,
    this.removedReason,
  });

  /// Taken back because it was no longer needed (取り下げ, 0277): out of the
  /// lists, closed, and can be put back.
  final DateTime? removedAt;
  final String? removedReason;
  bool get removed => removedAt != null;

  /// Goods came in or went out for it: it cannot be taken back.
  bool get hasGoods => lines.any((x) => x.hasGoods) || shipments.isNotEmpty;

  /// The new-order table kept with 一時保存 (0276), on an order not saved yet.
  final Map<String, dynamic>? wip;

  /// Lines saved while neither their 品番 nor their JAN showed them right
  /// (未処理, 0276): to fix.
  List<PcOrderLine> get unchecked => [for (final x in lines) if (x.checkState != null) x];

  final int id;
  final String orderNo;
  final String? classCode;
  final int? warehouseId;
  final String? warehouseName;
  final DateTime? wishDate;
  final String? title;
  final String? note;
  final String? fileName;
  final String? sourceOrderNo;
  final int? sourceOrderId;
  final DateTime? createdAt;
  final DateTime? closedAt;

  /// 作成中 (0265): the order made first, nothing in it yet; its 発注表 is
  /// made as its own document and read back.
  final bool draft;
  final List<PcOrderLine> lines;

  /// Offered by a supplier, not asked for (each with its supplier).
  final List<(PcLine, String?)> extras;
  final List<PcCase> cases;
  final List<PcShipment> shipments;
  final List<PcDoc> docs;

  bool get closed => closedAt != null;

  factory PcOrder.fromJson(Map<String, dynamic> j) => PcOrder(
        id: _i(j['id']) ?? 0,
        orderNo: _s(j['order_no']) ?? '',
        classCode: _s(j['class_code']),
        warehouseId: _i(j['warehouse_id']),
        warehouseName: _s(j['warehouse_name']),
        wishDate: _day(j['wish_date']),
        title: _s(j['title']),
        note: _s(j['note']),
        fileName: _s(j['file_name']),
        sourceOrderNo: _s(j['source_order_no']),
        sourceOrderId: _i(j['source_order_id']),
        createdAt: _at(j['created_at']),
        closedAt: _at(j['closed_at']),
        draft: j['draft'] == true,
        lines: [for (final e in _list(j['lines'])) PcOrderLine.fromJson(e)],
        extras: [for (final e in _list(j['extras'])) (PcLine.fromJson(e), _s(e['supplier_name']))],
        cases: [for (final e in _list(j['cases'])) PcCase.fromJson(e)],
        shipments: [for (final e in _list(j['shipments'])) PcShipment.fromJson(e)],
        docs: [for (final e in _list(j['docs'])) PcDoc.fromJson(e)],
        wip: j['wip'] is Map ? (j['wip'] as Map).cast<String, dynamic>() : null,
        removedAt: _at(j['removed_at']),
        removedReason: _s(j['removed_reason']),
      );

  @override
  List<Object?> get props => [id, orderNo, classCode, warehouseId, warehouseName, wishDate, title, note, fileName,
        sourceOrderNo, sourceOrderId, createdAt, closedAt, draft, lines, extras, cases, shipments, docs, wip, removedAt,
        removedReason];
}

/// An order as the list shows it.
class PcOrderRow extends Equatable {
  const PcOrderRow({
    required this.id,
    required this.orderNo,
    this.classCode,
    this.warehouseName,
    this.wishDate,
    this.title,
    this.closed = false,
    this.draft = false,
    this.suppliers = const [],
    this.lineCount = 0,
    this.wished,
    this.confirmed,
    this.delivered,
    this.shipped,
    this.deliveredOn,
    this.lastAt,
    this.days,
    this.reached = const {},
    this.warehouseId,
    this.unpaid = const [],
    this.unrecorded = const [],
  });

  /// 未払い (0283): the suppliers with a bill not (fully) paid — supplier,
  /// the amount still owed (null when a bill has no amount), how many bills.
  final List<(String, double?, int)> unpaid;

  /// The suppliers goods have come from with no bill or payment recorded.
  final List<String> unrecorded;

  /// What is still owed in all (the bills with an amount).
  double get unpaidTotal => unpaid.fold(0.0, (a, x) => a + (x.$2 ?? 0));

  final int id;
  final String orderNo;
  final String? classCode;
  final int? warehouseId;
  final String? warehouseName;
  final DateTime? wishDate;
  final String? title;
  final bool closed;

  /// 作成中 (0265): continued on the new order's screen.
  final bool draft;

  /// (case id, supplier, where it stands, invoiced, paid).
  final List<(int, String, PcStatus, bool, bool)> suppliers;
  final int lineCount;
  final int? wished;
  final int? confirmed;
  final int? delivered;
  final int? shipped;
  final DateTime? deliveredOn;
  final DateTime? lastAt;
  final int? days;

  /// The stages it has reached at all.
  final Set<PcStage> reached;

  /// The furthest stage reached.
  PcStage get furthest => PcStage.values.lastWhere((s) => s == PcStage.order || reached.contains(s));

  static const _keys = {
    'answer': PcStage.answer,
    'reply': PcStage.reply,
    'confirm': PcStage.confirm,
    'invoice': PcStage.invoice,
    'delivery': PcStage.delivery,
    'packing': PcStage.packing,
    'shipment': PcStage.shipment,
    'shipment_invoice': PcStage.shipmentInvoice,
  };

  factory PcOrderRow.fromJson(Map<String, dynamic> j) {
    final r = j['reached'] is Map ? (j['reached'] as Map).cast<String, dynamic>() : const <String, dynamic>{};
    return PcOrderRow(
      id: _i(j['id']) ?? 0,
      orderNo: _s(j['order_no']) ?? '',
      classCode: _s(j['class_code']),
      warehouseName: _s(j['warehouse_name']),
      wishDate: _day(j['wish_date']),
      title: _s(j['title']),
      closed: j['closed_at'] != null,
      draft: j['draft'] == true,
      suppliers: [
        for (final e in _list(j['suppliers']))
          (_i(e['case_id']) ?? 0, _s(e['supplier_name']) ?? '—', pcStatusFrom(e['status'] as String?), e['invoiced'] == true,
            e['paid'] == true),
      ],
      lineCount: _i(j['lines']) ?? 0,
      wished: _i(j['wished']),
      confirmed: _i(j['confirmed']),
      delivered: _i(j['delivered']),
      shipped: _i(j['shipped']),
      deliveredOn: _day(j['delivered_on']),
      lastAt: _at(j['last_at']),
      days: _i(j['days']),
      reached: {for (final e in _keys.entries) if (r[e.key] == true) e.value},
      warehouseId: _i(j['warehouse_id']),
      unpaid: [
        for (final e in _list(j['suppliers']))
          if (e['removed'] != true && (_i(e['unpaid_bills']) ?? 0) > 0)
            (_s(e['supplier_name']) ?? '—', (e['unpaid'] as num?)?.toDouble(), _i(e['unpaid_bills']) ?? 0),
      ],
      unrecorded: [
        for (final e in _list(j['suppliers']))
          if (e['removed'] != true && e['delivered'] == true && e['pay_recorded'] == false) _s(e['supplier_name']) ?? '—',
      ],
    );
  }

  @override
  List<Object?> get props => [id, orderNo, classCode, warehouseName, wishDate, title, closed, draft, suppliers, lineCount, wished,
        confirmed, delivered, shipped, deliveredOn, lastAt, days, reached, warehouseId, unpaid, unrecorded];

  /// Waiting at [step]: answer (no supplier has answered), confirm (answered,
  /// not ordered yet), pay (ordered from a supplier not yet paid), delivery
  /// (ordered from a supplier nothing has come from yet).
  bool waitingAt(String step) {
    if (closed) return false;
    final ordered = suppliers.where((s) => s.$3 == PcStatus.confirmed || s.$3 == PcStatus.delivered);
    return switch (step) {
      'answer' => !reached.contains(PcStage.answer),
      // 最終案待ち: answered, no 最終案 (= the order, 0293) yet.
      'confirm' => reached.contains(PcStage.answer) && !reached.contains(PcStage.reply) && !reached.contains(PcStage.confirm),
      'pay' => ordered.any((s) => !s.$5),
      'delivery' => suppliers.any((s) => s.$3 == PcStatus.confirmed),
      _ => true,
    };
  }
}

DateTime? _min(Iterable<DateTime> xs) => xs.isEmpty ? null : xs.reduce((a, b) => a.isBefore(b) ? a : b);
DateTime? _max(Iterable<DateTime> xs) => xs.isEmpty ? null : xs.reduce((a, b) => a.isAfter(b) ? a : b);

/// Each stage of [o]: done, under way or not begun, and when.
///
/// * 発注: always done (when the inquiries went).
/// * 返信 / 最終案（＝正式発注: ④ is merged into ③, 0293）: per supplier still in play (not closed, or
///   closed after it was ordered from); a supplier further on counts as past
///   the earlier steps.
/// * 納品, 請求・支払: over the suppliers ordered from — paid; all that was
///   ordered come in.
/// * 在庫整理 (packing lists), 出庫, インボイス: over the goods that came in —
///   all of them on a packing list, all shipped, and an invoice made for
///   every shipment.
List<PcStageInfo> pcOrderStages(PcOrder o) {
  final cases = o.cases;
  final rank = {
    for (final c in cases)
      c.id: c.steps.fold<int>(0, (a, s) => switch (s.kind) {
            PcStepKind.answer => a < 1 ? 1 : a,
            // ③ 最終案 is the order (0293: ④ merged into it).
            PcStepKind.reply || PcStepKind.confirm || PcStepKind.delivery => a < 3 ? 3 : a,
            _ => a,
          }),
  };
  // A supplier let go before it was ordered from no longer holds a step back.
  final inPlay = [for (final c in cases) if (c.status != PcStatus.closed || rank[c.id]! >= 3) c];
  List<DateTime> at(PcStepKind k) => [for (final c in cases) for (final s in c.steps) if (s.kind == k) s.at];

  bool allSkipped(PcStepKind k) {
    final xs = [for (final c in cases) for (final s in c.steps) if (s.kind == k) s];
    return xs.isNotEmpty && xs.every((s) => s.skipped);
  }

  PcStageInfo upTo(PcStage stage, PcStepKind kind, int need) {
    final times = at(kind);
    final done = inPlay.isNotEmpty && inPlay.every((c) => rank[c.id]! >= need);
    final some = inPlay.any((c) => rank[c.id]! >= need) || times.isNotEmpty;
    return PcStageInfo(stage, done ? PcStageState.done : (some ? PcStageState.partial : PcStageState.none),
        first: _min(times), last: _max(times), skipped: allSkipped(kind));
  }

  final ordered = [for (final c in cases) if (rank[c.id]! >= 3) c];
  final invTimes = [for (final c in cases) for (final i in c.invoices) ...[if (i.invoicedAt != null) i.invoicedAt!, if (i.paidAt != null) i.paidAt!]];
  final invoice = PcStageInfo(
    PcStage.invoice,
    ordered.isNotEmpty && ordered.every((c) => c.isPaid)
        ? PcStageState.done
        : (invTimes.isNotEmpty ? PcStageState.partial : PcStageState.none),
    first: _min(invTimes),
    last: _max(invTimes),
    skipped: [for (final c in ordered) ...c.invoices].isNotEmpty && [for (final c in ordered) ...c.invoices].every((i) => i.skipped),
  );

  final deliveredSum = [for (final c in cases) for (final l in c.lines) l.delivered ?? 0].fold<int>(0, (a, b) => a + b);
  final shippedSum = [for (final c in cases) for (final l in c.lines) l.shipped].fold<int>(0, (a, b) => a + b);
  final delTimes = at(PcStepKind.delivery);
  final deliveryDone = ordered.isNotEmpty &&
      ordered.every((c) => c.lines.every((l) => (l.delivered ?? 0) >= (l.confirmed ?? 0)));
  final delivery = PcStageInfo(
      PcStage.delivery, deliveryDone && deliveredSum > 0 ? PcStageState.done : (delTimes.isNotEmpty ? PcStageState.partial : PcStageState.none),
      first: _min(delTimes), last: _max(delTimes), skipped: allSkipped(PcStepKind.delivery));

  final ships = o.shipments.where((s) => s.status != 'cancelled').toList();
  final packedQty = ships.fold<int>(0, (a, s) => a + (s.orderQty ?? 0));
  final packTimes = [for (final s in ships) if (s.createdAt != null) s.createdAt!];
  final packing = PcStageInfo(
      PcStage.packing,
      ships.isEmpty
          ? PcStageState.none
          : (deliveryDone && packedQty >= deliveredSum && deliveredSum > 0 ? PcStageState.done : PcStageState.partial),
      first: _min(packTimes), last: _max(packTimes));

  final shipped = ships.where((s) => s.status == 'shipped').toList();
  final shipTimes = [for (final s in shipped) s.shippedAt ?? s.shippedOn].whereType<DateTime>().toList();
  final shipment = PcStageInfo(
      PcStage.shipment,
      shipped.isEmpty
          ? PcStageState.none
          : (deliveryDone && shippedSum >= deliveredSum && deliveredSum > 0 ? PcStageState.done : PcStageState.partial),
      first: _min(shipTimes), last: _max(shipTimes));

  final invDocs = [for (final s in ships) for (final d in s.docs) if (d.kind == 'invoice') d];
  final withInvoice = ships.where((s) => s.docs.any((d) => d.kind == 'invoice')).length;
  final shipmentInvoice = PcStageInfo(
      PcStage.shipmentInvoice,
      invDocs.isEmpty
          ? PcStageState.none
          : (shipment.state == PcStageState.done && withInvoice == ships.length ? PcStageState.done : PcStageState.partial),
      first: _min([for (final d in invDocs) d.at]), last: _max([for (final d in invDocs) d.at]));

  final sent = at(PcStepKind.inquiry);
  return [
    PcStageInfo(PcStage.order, PcStageState.done, first: _min(sent) ?? o.createdAt, last: _max(sent) ?? o.createdAt),
    upTo(PcStage.answer, PcStepKind.answer, 1),
    upTo(PcStage.reply, PcStepKind.reply, 3),
    delivery,
    invoice,
    packing,
    shipment,
    shipmentInvoice,
  ];
}

/// One supplier's way, as stages: 発注 → 返信 → 最終案（＝正式発注） →
/// 納品 → 請求・支払 — each done, under way, skipped or not begun, and when.
List<PcStageInfo> pcCaseStages(PcCase c) {
  List<PcStep> of(PcStepKind k) => [for (final s in c.steps) if (s.kind == k) s];
  final rank = c.steps.fold<int>(0, (a, s) => switch (s.kind) {
        PcStepKind.answer => a < 1 ? 1 : a,
        PcStepKind.reply || PcStepKind.confirm || PcStepKind.delivery => a < 3 ? 3 : a,
        _ => a,
      });
  PcStageInfo upTo(PcStage stage, PcStepKind kind, int need) {
    final xs = of(kind);
    final times = [for (final s in xs) s.at];
    return PcStageInfo(stage, rank >= need ? PcStageState.done : PcStageState.none,
        first: _min(times), last: _max(times), skipped: xs.isNotEmpty && xs.every((s) => s.skipped));
  }

  final sent = [for (final s in of(PcStepKind.inquiry)) s.at];
  final invTimes = [for (final i in c.invoices) ...[if (i.invoicedAt != null) i.invoicedAt!, if (i.paidAt != null) i.paidAt!]];
  final del = of(PcStepKind.delivery);
  final delTimes = [for (final s in del) s.at];
  final allCame = c.lines.any((l) => (l.delivered ?? 0) > 0) &&
      c.lines.every((l) => (l.delivered ?? 0) >= (l.confirmed ?? l.reply ?? l.availableQty ?? 0));
  return [
    PcStageInfo(PcStage.order, PcStageState.done, first: _min(sent), last: _max(sent)),
    upTo(PcStage.answer, PcStepKind.answer, 1),
    upTo(PcStage.reply, PcStepKind.reply, 3),
    PcStageInfo(PcStage.delivery, allCame ? PcStageState.done : (del.isNotEmpty ? PcStageState.partial : PcStageState.none),
        first: _min(delTimes), last: _max(delTimes), skipped: del.isNotEmpty && del.every((s) => s.skipped)),
    PcStageInfo(PcStage.invoice,
        c.isPaid ? PcStageState.done : (invTimes.isNotEmpty ? PcStageState.partial : PcStageState.none),
        first: _min(invTimes), last: _max(invTimes),
        skipped: c.invoices.isNotEmpty && c.invoices.every((i) => i.skipped)),
  ];
}

/// The stage a step of a case belongs to.
PcStage pcStageOfStep(PcStepKind k) => switch (k) {
      PcStepKind.answer => PcStage.answer,
      PcStepKind.reply => PcStage.reply,
      PcStepKind.confirm => PcStage.confirm,
      PcStepKind.invoice => PcStage.invoice,
      PcStepKind.delivery => PcStage.delivery,
      _ => PcStage.order,
    };
