import 'dart:math' as math;

import 'package:equatable/equatable.dart';

import 'bill_match.dart';

import '../../ai_harness/domain/ai_harness.dart';
import 'double_pay.dart';

/// The steps of a 仕入れ案件 (0235), in their order.
enum PcStepKind { inquiry, answer, reply, confirm, invoice, delivery, shipment, note }

PcStepKind pcStepKindFrom(String? s) =>
    PcStepKind.values.firstWhere((k) => k.name == s, orElse: () => PcStepKind.note);

/// Where a case stands.
enum PcStatus { inquiry, answered, replied, confirmed, delivered, closed }

PcStatus pcStatusFrom(String? s) =>
    PcStatus.values.firstWhere((k) => k.name == s, orElse: () => PcStatus.inquiry);

int? _i(Object? v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}');
double? _d(Object? v) => v is num ? v.toDouble() : double.tryParse('${v ?? ''}');
String? _s(Object? v) => v == null || '$v'.trim().isEmpty ? null : '$v'.trim();
DateTime? _day(Object? v) => v == null ? null : DateTime.tryParse('$v');
DateTime? _at(Object? v) => v == null ? null : DateTime.tryParse('$v')?.toLocal();

/// One product of a case, with what each step said of it.
class PcLine extends Equatable {
  const PcLine({
    this.id,
    this.lineNo = 0,
    this.janCode,
    this.maker,
    this.productCode,
    this.name,
    this.nameEn,
    this.classCode,
    this.wished,
    this.available,
    this.availableQty,
    this.reply,
    this.confirmed,
    this.delivered,
    this.shipped = 0,
    this.planned = 0,
    this.cancelled,
    this.unitPrice,
    this.addedAtStep,
    this.note,
    this.janFound,
    this.janFoundSource,
    this.janFoundUrl,
    this.codeFound,
    this.codeFoundSource,
    this.codeFoundUrl,
    this.unitWeightG,
    this.weightSource,
    this.extra = const {},
    this.fix,
    this.priceInfo = const {},
    this.checkState,
    this.contentNotes = const [],
    this.unsure = 0,
    this.amount,
    this.packQty,
    this.orderDay,
    this.fileExtra = const {},
  });

  /// As a file's row has them (read only): its 金額, the pieces a case holds
  /// (入数), and the 注文日 it is of.
  final double? amount;
  final int? packQty;
  final DateTime? orderDay;

  /// What the step's own file said of it ([others], 0329): sent with the
  /// step, and kept there.
  final Map<String, String> fileExtra;

  /// その他の項目 (0329): everything a file's row has beside what a step
  /// needs, by heading.
  Map<String, String> get others => {
        ...paperOthers,
        if (orderDay != null && !extra.keys.any((k) => k.contains('注文日')))
          '注文日': '${orderDay!.year}-${'${orderDay!.month}'.padLeft(2, '0')}-${'${orderDay!.day}'.padLeft(2, '0')}',
        if ((note ?? '').trim().isNotEmpty) '備考': note!.trim(),
      };

  /// The same for a delivery note's or bill's line, which has its 注文日 and
  /// 備考 on it.
  Map<String, String> get paperOthers => {
        ...extra,
        if (amount != null && !extra.containsKey('金額')) '金額': amount! == amount!.roundToDouble() ? amount!.toStringAsFixed(0) : '$amount',
        if (packQty != null && !extra.containsKey('入数')) '入数': '$packQty',
      };

  /// Of what came, how much counts for this order only as a guess (目星,
  /// 0293): a delivery note with no 注文日 put on the oldest order first.
  final int unsure;

  /// What judging the file's own values found wrong with it (中身の判定,
  /// 0279): a JAN that cannot be one, a JAN on two 品番 … — read only.
  final List<String> contentNotes;

  /// 'unconfirmed': saved before its 品番 or JAN showed it right (未処理, 0276).
  final String? checkState;

  /// What the supplier asks for it as its sheet said (定価 list_price, 掛率
  /// rate, 単位 unit; 0275) — read, kept as the supplier's prices on saving.
  final Map<String, String> priceInfo;

  /// How a person settled its JAN or 品番 after the check (0272), if they did.
  final PcLineFix? fix;

  /// The columns its file had that no step needs (色, 入数 …), by their
  /// heading (0263): kept behind, not shown on the sheets each step writes.
  final Map<String, String> extra;

  /// What did not come and was cancelled (0266): taken off [confirmed].
  final int? cancelled;

  final int? id;
  final int lineNo;
  final String? janCode;

  /// One piece's weight (0247): from the knowledge, our products or the
  /// catalogs, and which.
  final double? unitWeightG;
  final String? weightSource;

  /// The JAN its 品番 has (our products, supplier codes, catalogs, the web),
  /// set beside the JAN the file gave (0238).
  final String? janFound;
  final String? janFoundSource;
  final String? janFoundUrl;

  /// The 品番 its JAN belongs to (0257): the knowledge, the web before,
  /// suppliers' codes, past orders, a catalog, or the web — beside the file's.
  final String? codeFound;
  final String? codeFoundSource;
  final String? codeFoundUrl;

  /// The file's JAN is not the one its 品番 has.
  bool get janMismatch => janCode != null && janFound != null && janCode != janFound;
  final String? maker;
  final String? productCode;
  final String? name;

  /// 英語の一般名称 (for the invoice that goes with a shipment).
  final String? nameEn;
  final String? classCode;

  /// 希望 (inquiry), 有無 and 提供可能数 (answer), 返答, 確定, 納品, 出庫.
  final int? wished;
  final String? available; // yes / no / partial
  final int? availableQty;
  final int? reply;
  final int? confirmed;
  final int? delivered;
  final int shipped;

  /// On packing lists not shipped yet.
  final int planned;
  final double? unitPrice;

  /// The step that added it (answer: the supplier offered it unasked).
  final String? addedAtStep;
  final String? note;

  /// This order's own stock: what came in less what left.
  int get stock => (delivered ?? 0) - shipped;

  /// Free to put on a packing list.
  int get free => stock - planned;

  /// What the supplier can give against the wish (提供可能 − 希望).
  int? get offerGap => availableQty == null || wished == null ? null : availableQty! - wished!;

  /// What came in against what was settled (納品 − 確定).
  int? get deliveryGap => confirmed == null ? null : (delivered ?? 0) - confirmed!;

  /// A name to show: the name, else maker and 品番, else the JAN.
  String get label => [
        if ((name ?? '').isNotEmpty) name!,
        if ((name ?? '').isEmpty && (productCode ?? '').isNotEmpty) [maker, productCode].whereType<String>().join(' '),
        if ((name ?? '').isEmpty && (productCode ?? '').isEmpty) janCode ?? '—',
      ].join();

  factory PcLine.fromJson(Map<String, dynamic> j) => PcLine(
        id: _i(j['id']),
        lineNo: _i(j['line_no']) ?? 0,
        janCode: _s(j['jan_code']),
        maker: _s(j['maker']),
        productCode: _s(j['product_code']),
        name: _s(j['name']) ?? _s(j['product_name']),
        nameEn: _s(j['name_en']),
        classCode: _s(j['class_code']),
        wished: _i(j['wished_qty']),
        available: _s(j['available']),
        availableQty: _i(j['available_qty']),
        reply: _i(j['reply_qty']),
        confirmed: _i(j['confirmed_qty']),
        delivered: _i(j['delivered_qty']),
        shipped: _i(j['shipped_qty']) ?? 0,
        planned: _i(j['planned_qty']) ?? 0,
        cancelled: _i(j['cancelled_qty']),
        unitPrice: _d(j['unit_price']),
        addedAtStep: _s(j['added_at_step']),
        note: _s(j['note']),
        janFound: _s(j['jan_found']),
        janFoundSource: _s(j['jan_found_source']),
        janFoundUrl: _s(j['jan_found_url']),
        codeFound: _s(j['code_found']),
        codeFoundSource: _s(j['code_found_source']),
        codeFoundUrl: _s(j['code_found_url']),
        unitWeightG: _d((j['unit_weight'] is Map ? j['unit_weight'] as Map : const {})['g']),
        weightSource: _s((j['unit_weight'] is Map ? j['unit_weight'] as Map : const {})['source']),
        extra: pcExtra(j['extra']),
        fix: PcLineFix.fromJson(j['fix']),
        priceInfo: pcExtra(j['price_info']),
        checkState: _s(j['check_state']),
        contentNotes: [for (final v in (j['content'] is List ? j['content'] as List : const [])) if ('$v'.trim().isNotEmpty) '$v'],
        unsure: _i(j['unsure_qty']) ?? 0,
        amount: _d(j['amount']),
        packQty: _i(j['pack_qty']),
        orderDay: _day(j['order_date']),
      );

  /// As the new-order table keeps it (一時保存, 0276): what identifies it, its
  /// count, and what its file gave besides.
  Map<String, dynamic> toWipJson() => {
        'jan_code': janCode, 'maker': maker, 'product_code': productCode, 'name': name, 'name_en': nameEn,
        'class_code': classCode, 'wished_qty': wished, 'available': available, 'available_qty': availableQty,
        'unit_price': unitPrice, 'note': note,
        if (extra.isNotEmpty) 'extra': extra,
        if (priceInfo.isNotEmpty) 'price_info': priceInfo,
        if (contentNotes.isNotEmpty) 'content': contentNotes,
        if (amount != null) 'amount': amount,
        if (packQty != null) 'pack_qty': packQty,
      };

  /// The row as it was read from a file, to be kept beside what a person
  /// made of it (0330).
  Map<String, dynamic> toRawJson() => {
        ...toWipJson(),
        'delivered_qty': delivered,
        'confirmed_qty': confirmed,
        'order_code': orderCode,
      }..removeWhere((_, v) => v == null);

  /// As a step sends it: what identifies it, and the count of [kind].
  Map<String, dynamic> toStepJson(PcStepKind kind) => {
        if (id != null) 'line_id': id,
        'jan_code': janCode,
        'maker': maker,
        'product_code': productCode,
        'name': name,
        if (nameEn != null) 'name_en': nameEn,
        if (janFound != null) ...{'jan_found': janFound, 'jan_found_source': janFoundSource, 'jan_found_url': janFoundUrl},
        if (codeFound != null) ...{'code_found': codeFound, 'code_found_source': codeFoundSource, 'code_found_url': codeFoundUrl},
        if (extra.isNotEmpty) 'extra': extra,
        if (fileExtra.isNotEmpty) 'file_extra': fileExtra,
        if (fix != null) 'fix': fix!.toJson(),
        if (checkState != null) 'check': checkState,
        'class_code': classCode,
        'note': note,
        if (unitPrice != null) 'unit_price': unitPrice,
        ...switch (kind) {
          PcStepKind.inquiry => {'wished_qty': wished},
          PcStepKind.answer => {'available': available, 'available_qty': availableQty},
          PcStepKind.reply => {'reply_qty': reply},
          PcStepKind.confirm => {'confirmed_qty': confirmed},
          PcStepKind.delivery => {'delivered_qty': delivered},
          _ => <String, dynamic>{},
        },
      };

  /// The count a step of [kind] speaks of.
  int? countOf(PcStepKind kind) => switch (kind) {
        PcStepKind.inquiry => wished,
        PcStepKind.answer => availableQty,
        PcStepKind.reply => reply,
        PcStepKind.confirm => confirmed,
        PcStepKind.invoice => null,
        PcStepKind.delivery => delivered,
        PcStepKind.shipment => shipped,
        PcStepKind.note => null,
      };

  /// A supplier's 行備考 of 識別コード and its order's number (「BL        10E」:
  /// BL, and 10E — the order it named 【10E】１０月１６日注文書): the 識別コード
  /// set when the line had none, the order's number kept behind as 注番.
  static final _codeAndOrder = RegExp(r'^([A-Za-z]{2})[\s　]+(\d{1,2}[A-Za-z])$');

  /// The supplier's order number (10E) the line names, if it does.
  String? get orderCode =>
      extra['注番'] ??
      _codeAndOrder.firstMatch((note ?? '').trim())?.group(2)?.toUpperCase() ??
      // The reader's 「注番 10E」 (0295).
      RegExp(r'注番[\s　:：]*(\d{1,2}[A-Za-z])').firstMatch(note ?? '')?.group(1)?.toUpperCase();

  PcLine withNoteCodes() {
    final m = _codeAndOrder.firstMatch((note ?? '').trim());
    if (m == null || extra.containsKey('注番')) return this;
    return PcLine(
      id: id, lineNo: lineNo, janCode: janCode, maker: maker, productCode: productCode, name: name, nameEn: nameEn,
      classCode: classCode ?? m.group(1)!.toUpperCase(), wished: wished, available: available, availableQty: availableQty,
      reply: reply, confirmed: confirmed, delivered: delivered, shipped: shipped, planned: planned, cancelled: cancelled,
      unitPrice: unitPrice, addedAtStep: addedAtStep, note: note, janFound: janFound, janFoundSource: janFoundSource,
      janFoundUrl: janFoundUrl, codeFound: codeFound, codeFoundSource: codeFoundSource, codeFoundUrl: codeFoundUrl,
      unitWeightG: unitWeightG, weightSource: weightSource, extra: {...extra, '注番': m.group(2)!.toUpperCase()}, fix: fix,
      priceInfo: priceInfo, checkState: checkState, contentNotes: contentNotes, amount: amount, packQty: packQty, orderDay: orderDay,
    );
  }

  PcLine withCount(PcStepKind kind, int? v) => PcLine(
        id: id, lineNo: lineNo, janCode: janCode, maker: maker, productCode: productCode, name: name,
        nameEn: nameEn, classCode: classCode, unitPrice: unitPrice, addedAtStep: addedAtStep, note: note, shipped: shipped,
        planned: planned, janFound: janFound, janFoundSource: janFoundSource, janFoundUrl: janFoundUrl,
        codeFound: codeFound, codeFoundSource: codeFoundSource, codeFoundUrl: codeFoundUrl, extra: extra, fix: fix,
        checkState: checkState, fileExtra: fileExtra,
        wished: kind == PcStepKind.inquiry ? v : wished,
        availableQty: kind == PcStepKind.answer ? v : availableQty,
        available: kind == PcStepKind.answer && v != null
            ? (v <= 0 ? 'no' : (wished == null || v >= wished! ? 'yes' : 'partial'))
            : available,
        reply: kind == PcStepKind.reply ? v : reply,
        confirmed: kind == PcStepKind.confirm ? v : confirmed,
        delivered: kind == PcStepKind.delivery ? v : delivered,
      );

  @override
  List<Object?> get props => [id, lineNo, janCode, maker, productCode, name, nameEn, classCode, wished, available, cancelled, unsure,
        availableQty, reply, confirmed, delivered, shipped, planned, unitPrice, addedAtStep, note, janFound, janFoundSource,
        janFoundUrl, codeFound, codeFoundSource, codeFoundUrl, unitWeightG, weightSource, extra, fix, contentNotes, amount, packQty, orderDay, fileExtra];
}

/// What one supplier asks for one product (0275): the newest first, then
/// the changes before it (前回・前々回 …).
class PcSupplierPrice extends Equatable {
  const PcSupplierPrice({this.supplierName, this.jan, this.code, this.maker, this.name, this.history = const [], this.total = 0});

  final String? supplierName;
  final String? jan;
  final String? code;
  final String? maker;
  final String? name;

  /// Newest first.
  final List<PcPricePoint> history;

  /// How many changes are kept in all.
  final int total;

  factory PcSupplierPrice.fromJson(Map<String, dynamic> j) => PcSupplierPrice(
        supplierName: _s(j['supplier_name']),
        jan: _s(j['jan']),
        code: _s(j['code']),
        maker: _s(j['maker']),
        name: _s(j['name']),
        history: [
          for (final e in (j['history'] is List ? j['history'] as List : const []))
            if (e is Map) PcPricePoint.fromJson(e.cast<String, dynamic>()),
        ],
        total: _i(j['total']) ?? 0,
      );

  @override
  List<Object?> get props => [supplierName, jan, code, maker, name, history, total];
}

/// One price a supplier gave, from the day it was read.
class PcPricePoint extends Equatable {
  const PcPricePoint({this.on, this.unitPrice, this.listPrice, this.rate, this.unit, this.source, this.fileName});

  final DateTime? on;
  final double? unitPrice;
  final double? listPrice;

  /// 0.49 for 49%.
  final double? rate;
  final String? unit;
  final String? source;
  final String? fileName;

  factory PcPricePoint.fromJson(Map<String, dynamic> j) => PcPricePoint(
        on: DateTime.tryParse('${j['on'] ?? ''}'),
        unitPrice: _d(j['unit_price']),
        listPrice: _d(j['list_price']),
        rate: _d(j['rate']),
        unit: _s(j['unit']),
        source: _s(j['source']),
        fileName: _s(j['file_name']),
      );

  @override
  List<Object?> get props => [on, unitPrice, listPrice, rate, unit, source, fileName];
}

/// How a person settled a line's JAN or 品番 after the check (0272).
enum PcFixKind {
  /// 品番を優先: the JAN found for its 品番 taken in place of the file's.
  code,

  /// JANを優先: the 品番 found for its JAN taken in place of the file's.
  jan,

  /// Typed and confirmed by hand.
  manual,
}

/// The mark a line keeps when a person settled it (0272): how, and what the
/// file said before — kept with the order's line and each case's line to
/// the end of the case.
class PcLineFix extends Equatable {
  const PcLineFix(this.kind, {this.fileJan, this.fileCode, this.fileName, this.at});

  final PcFixKind kind;
  final String? fileJan;
  final String? fileCode;
  final String? fileName;
  final DateTime? at;

  static PcLineFix? fromJson(Object? v) {
    if (v is! Map) return null;
    final kind = PcFixKind.values.where((k) => k.name == v['kind']).firstOrNull;
    if (kind == null) return null;
    String? s(Object? x) => x == null || '$x'.trim().isEmpty ? null : '$x';
    return PcLineFix(kind,
        fileJan: s(v['file_jan']), fileCode: s(v['file_code']), fileName: s(v['file_name']), at: DateTime.tryParse('${v['at'] ?? ''}')?.toLocal());
  }

  Map<String, dynamic> toJson() => {
        'kind': kind.name,
        if (fileJan != null) 'file_jan': fileJan,
        if (fileCode != null) 'file_code': fileCode,
        if (fileName != null) 'file_name': fileName,
        if (at != null) 'at': at!.toUtc().toIso8601String(),
      };

  @override
  List<Object?> get props => [kind, fileJan, fileCode, fileName, at];
}

/// The columns a line's file had beyond a step's own, by heading (0263).
Map<String, String> pcExtra(Object? v) => {
      for (final e in (v is Map ? v : const {}).entries)
        if (e.value != null && '${e.value}'.trim().isNotEmpty) '${e.key}': '${e.value}',
    };

/// One step on a case's timeline.
class PcStep extends Equatable {
  const PcStep(
      {required this.id, required this.kind, required this.at, this.fileName, this.storagePath, this.note, this.by, this.lines = 0,
      this.skipped = false, this.extras = const {}});

  /// その他の項目 (0329): for each line, what this step's file said of it
  /// beside the step's own columns (more than one when it was in parts).
  final Map<int, List<Map<String, String>>> extras;

  final int id;
  final PcStepKind kind;
  final DateTime at;
  final String? fileName;
  final String? storagePath;
  final String? note;
  final String? by;

  /// How many lines it spoke of.
  final int lines;

  /// Passed without a file (0245): recorded with the counts carried on.
  final bool skipped;

  factory PcStep.fromJson(Map<String, dynamic> j) => PcStep(
        id: _i(j['id']) ?? 0,
        kind: pcStepKindFrom(j['kind'] as String?),
        at: _at(j['happened_at']) ?? DateTime.fromMillisecondsSinceEpoch(0),
        fileName: _s(j['file_name']),
        storagePath: _s(j['storage_path']),
        note: _s(j['note']),
        by: _s(j['by']),
        lines: (j['snapshot'] is List) ? (j['snapshot'] as List).length : 0,
        skipped: j['skipped'] == true,
        extras: _extrasOf(j['snapshot']),
      );

  static Map<int, List<Map<String, String>>> _extrasOf(Object? snapshot) {
    final out = <int, List<Map<String, String>>>{};
    for (final e in (snapshot is List ? snapshot : const []).whereType<Map>()) {
      final id = _i(e['line_id']);
      final x = pcExtra(e['extra']);
      if (id != null && x.isNotEmpty) (out[id] ??= []).add(x);
    }
    return out;
  }

  @override
  List<Object?> get props => [id, kind, at, fileName, storagePath, note, by, lines, skipped, extras];
}

/// A 仕入れ案件: to whom, for where, under which 識別コード, since when.
class PcCase extends Equatable {
  const PcCase({
    required this.id,
    required this.caseNo,
    required this.status,
    this.supplierId,
    this.supplierName,
    this.warehouseId,
    this.warehouseName,
    this.classCode,
    this.orderCode,
    this.wishDate,
    this.title,
    this.note,
    this.sourceCaseNo,
    this.sourceCaseId,
    this.lines = const [],
    this.steps = const [],
    this.lineCount = 0,
    this.wishedTotal,
    this.availableTotal,
    this.confirmedTotal,
    this.deliveredTotal,
    this.shippedTotal,
    this.deliveredOn,
    this.days,
    this.invoices = const [],
    this.changes = const [],
    this.invoiced = false,
    this.paid = false,
    this.orderId,
    this.orderNo,
    this.docs = const [],
  });

  final int id;
  final String caseNo;
  final PcStatus status;
  final int? supplierId;
  final String? supplierName;
  final int? warehouseId;
  final String? warehouseName;
  final String? classCode;

  /// The supplier's 注番 for this order (10E): set on it, or found in its
  /// answer's 件名 (0296).
  final String? orderCode;

  /// The first wish's day (from the inquiry file's name).
  final DateTime? wishDate;
  final String? title;
  final String? note;
  final String? sourceCaseNo;
  final int? sourceCaseId;
  final List<PcLine> lines;
  final List<PcStep> steps;

  /// The list's sums.
  final int lineCount;
  final int? wishedTotal;
  final int? availableTotal;
  final int? confirmedTotal;
  final int? deliveredTotal;
  final int? shippedTotal;

  /// The last 納品's day.
  final DateTime? deliveredOn;

  /// Days since the first wish.
  final int? days;

  /// 請求書・支払.
  final List<PcInvoice> invoices;

  /// Lines corrected by hand.
  final List<PcChange> changes;

  /// The list's word on the invoice: come, and paid.
  final bool invoiced;
  final bool paid;

  /// The order it was sent for.
  final int? orderId;
  final String? orderNo;

  /// Documents made for it (発注書, 比較表).
  final List<PcDoc> docs;

  bool get isInvoiced => invoiced || invoices.any((i) => i.invoicedAt != null);
  bool get isPaid => paid || invoices.any((i) => i.paidAt != null);

  factory PcCase.fromJson(Map<String, dynamic> j) => PcCase(
        id: _i(j['id']) ?? 0,
        caseNo: _s(j['case_no']) ?? '',
        status: pcStatusFrom(j['status'] as String?),
        supplierId: _i(j['supplier_id']),
        supplierName: _s(j['supplier_name']),
        warehouseId: _i(j['warehouse_id']),
        warehouseName: _s(j['warehouse_name']),
        classCode: _s(j['class_code']),
        orderCode: _s(j['order_code_found']) ?? _s(j['order_code']),
        wishDate: _day(j['wish_date']),
        title: _s(j['title']),
        note: _s(j['note']),
        sourceCaseNo: _s(j['source_case_no']),
        sourceCaseId: _i(j['source_case_id']),
        lines: [for (final e in (j['lines'] is List ? j['lines'] as List : const []).whereType<Map>()) PcLine.fromJson(e.cast())],
        steps: [for (final e in (j['steps'] is List ? j['steps'] as List : const []).whereType<Map>()) PcStep.fromJson(e.cast())],
        lineCount: j['lines'] is num ? (j['lines'] as num).toInt() : (j['lines'] is List ? (j['lines'] as List).length : 0),
        wishedTotal: _i(j['wished']),
        availableTotal: _i(j['available']),
        confirmedTotal: _i(j['confirmed']),
        deliveredTotal: _i(j['delivered']),
        shippedTotal: _i(j['shipped']),
        deliveredOn: _day(j['delivered_on']),
        days: _i(j['days']),
        invoices: [for (final e in (j['invoices'] is List ? j['invoices'] as List : const []).whereType<Map>()) PcInvoice.fromJson(e.cast())],
        changes: [for (final e in (j['changes'] is List ? j['changes'] as List : const []).whereType<Map>()) PcChange.fromJson(e.cast())],
        invoiced: j['invoiced'] == true,
        paid: j['paid'] == true,
        orderId: _i(j['order_id']),
        orderNo: _s(j['order_no']),
        docs: [for (final e in (j['docs'] is List ? j['docs'] as List : const []).whereType<Map>()) PcDoc.fromJson(e.cast())],
      );

  @override
  List<Object?> get props => [id, caseNo, status, invoices, changes, invoiced, paid, orderId, orderNo, docs, supplierId, supplierName, warehouseId, warehouseName, classCode, orderCode,
        wishDate, title, note, sourceCaseNo, lines, steps, lineCount, wishedTotal, availableTotal, confirmedTotal,
        deliveredTotal, shippedTotal, deliveredOn, days];
}

/// A line 35 days or more past the first wish and not yet all out.
class PcAlert extends Equatable {
  const PcAlert({
    required this.caseId,
    required this.caseNo,
    required this.days,
    required this.label,
    required this.target,
    required this.shipped,
    this.supplierName,
    this.classCode,
    this.wishDate,
    this.delivered = 0,
    this.orderId,
    this.orderNo,
    this.lineId,
    this.kind = 'unshipped',
    this.remaining = 0,
    this.ownerName,
    this.lastAction,
  });

  final int caseId;
  final int? orderId;
  final String? orderNo;
  final String caseNo;
  final int days;
  final String label;
  final int? lineId;

  /// not_delivered (nothing came), short (part came), unshipped (came, not
  /// sent on) — 0253.
  final String kind;

  /// How many are still to come (or still to send on).
  final int remaining;

  /// Who made the order (the one to ask first).
  final String? ownerName;

  /// The last thing a person did about it.
  final PcAlertAction? lastAction;
  final int target;
  final int shipped;
  final int delivered;
  final String? supplierName;
  final String? classCode;
  final DateTime? wishDate;

  factory PcAlert.fromJson(Map<String, dynamic> j) {
    final line = PcLine.fromJson(j);
    return PcAlert(
      caseId: _i(j['case_id']) ?? 0,
      caseNo: _s(j['case_no']) ?? '',
      days: _i(j['days']) ?? 0,
      label: line.label,
      target: _i(j['target']) ?? 0,
      shipped: _i(j['shipped']) ?? 0,
      delivered: _i(j['delivered']) ?? 0,
      supplierName: _s(j['supplier_name']),
      classCode: _s(j['class_code']),
      wishDate: _day(j['wish_date']),
      orderId: _i(j['order_id']),
      orderNo: _s(j['order_no']),
      lineId: _i(j['line_id']),
      kind: _s(j['kind']) ?? 'unshipped',
      remaining: _i(j['remaining']) ?? 0,
      ownerName: _s(j['owner_name']),
      lastAction: j['last_action'] is Map ? PcAlertAction.fromJson((j['last_action'] as Map).cast()) : null,
    );
  }

  @override
  List<Object?> get props => [caseId, orderId, orderNo, caseNo, days, label, target, shipped, delivered, supplierName, classCode,
        wishDate, lineId, kind, remaining, ownerName, lastAction];
}

/// What a person did about an alert (0253): reminded the supplier (put off
/// a week), waits until a day, cancelled the rest, ordered it again,
/// accepted it as it is, or wrote a note.
class PcAlertAction extends Equatable {
  const PcAlertAction({required this.action, this.until, this.note, this.at, this.by, this.lineId, this.kind});

  final String action;
  final DateTime? until;
  final String? note;
  final DateTime? at;
  final String? by;
  final int? lineId;
  final String? kind;

  factory PcAlertAction.fromJson(Map<String, dynamic> j) => PcAlertAction(
        action: _s(j['action']) ?? 'note',
        until: _day(j['until']),
        note: _s(j['note']),
        at: _at(j['at']),
        by: _s(j['by']),
        lineId: _i(j['line_id']),
        kind: _s(j['kind']),
      );

  @override
  List<Object?> get props => [action, until, note, at, by, lineId, kind];
}

/// One line as the stock and the differences see it (pc_overview, 0253):
/// ordered (the count its step asks for), delivered, shipped, put on a
/// planned shipment; [extra] a product the delivery brought unordered.
class PcOverviewLine extends Equatable {
  const PcOverviewLine({
    required this.id,
    required this.caseId,
    required this.caseNo,
    this.supplierName,
    this.status = 'inquiry',
    this.orderId,
    this.orderNo,
    this.wishDate,
    this.days,
    this.warehouseId,
    this.classCode,
    this.lineNo,
    this.janCode,
    this.productCode,
    this.maker,
    this.name,
    this.ordered = 0,
    this.delivered = 0,
    this.shipped = 0,
    this.planned = 0,
    this.extra = false,
  });

  final int id;
  final int caseId;
  final String caseNo;
  final String? supplierName;
  final String status;
  final int? orderId;
  final String? orderNo;
  final DateTime? wishDate;
  final int? days;
  final int? warehouseId;
  final String? classCode;
  final int? lineNo;
  final String? janCode;
  final String? productCode;
  final String? maker;
  final String? name;
  final int ordered;
  final int delivered;
  final int shipped;
  final int planned;
  final bool extra;

  /// In the warehouse now, and of that not yet on a shipment.
  int get inStock => delivered - shipped;
  int get free => inStock - planned;

  /// Still to come from the supplier (none for an unordered product).
  int get awaiting => extra ? 0 : (ordered - delivered).clamp(0, 1 << 30);

  /// More came than was ordered.
  int get over => extra ? delivered : (delivered - ordered).clamp(0, 1 << 30);

  /// The same product across cases: its JAN, else its 品番, else its name.
  String get productKey => janCode ?? pcCodeKey(productCode) ?? (name ?? '#$id');

  String get label => [productCode, name].whereType<String>().join(' ');

  /// A case's line, as the overview would give it (the same target).
  factory PcOverviewLine.fromLine(PcCase c, PcLine x) => PcOverviewLine(
        id: x.id ?? 0,
        caseId: c.id,
        caseNo: c.caseNo,
        supplierName: c.supplierName,
        status: c.status.name,
        orderId: c.orderId,
        orderNo: c.orderNo,
        wishDate: c.wishDate,
        warehouseId: c.warehouseId,
        classCode: x.classCode ?? c.classCode,
        lineNo: x.lineNo,
        janCode: x.janCode,
        productCode: x.productCode,
        maker: x.maker,
        name: x.name,
        ordered: x.available == 'no'
            ? 0
            : (c.status.index >= PcStatus.confirmed.index
                    ? x.confirmed ?? x.reply ?? x.availableQty ?? x.wished
                    : x.reply ?? x.availableQty ?? x.wished) ??
                0,
        delivered: x.delivered ?? 0,
        shipped: x.shipped,
        planned: x.planned,
        extra: x.addedAtStep == 'delivery',
      );

  factory PcOverviewLine.fromJson(Map<String, dynamic> j) => PcOverviewLine(
        id: _i(j['id']) ?? 0,
        caseId: _i(j['case_id']) ?? 0,
        caseNo: _s(j['case_no']) ?? '',
        supplierName: _s(j['supplier_name']),
        status: _s(j['status']) ?? 'inquiry',
        orderId: _i(j['order_id']),
        orderNo: _s(j['order_no']),
        wishDate: _day(j['wish_date']),
        days: _i(j['days']),
        warehouseId: _i(j['warehouse_id']),
        classCode: _s(j['class_code']),
        lineNo: _i(j['line_no']),
        janCode: _s(j['jan_code']),
        productCode: _s(j['product_code']),
        maker: _s(j['maker']),
        name: _s(j['name']),
        ordered: _i(j['ordered']) ?? 0,
        delivered: _i(j['delivered']) ?? 0,
        shipped: _i(j['shipped']) ?? 0,
        planned: _i(j['planned']) ?? 0,
        extra: j['extra'] == true,
      );

  @override
  List<Object?> get props => [id, caseId, caseNo, supplierName, status, orderId, orderNo, wishDate, days, warehouseId, classCode,
        lineNo, janCode, productCode, maker, name, ordered, delivered, shipped, planned, extra];
}

/// How a line stands between order and delivery.
enum PcDeliveryState { waiting, partial, complete, over, extra }

PcDeliveryState pcDeliveryState({required int ordered, required int delivered, bool extra = false}) {
  if (extra) return PcDeliveryState.extra;
  if (delivered == 0) return ordered > 0 ? PcDeliveryState.waiting : PcDeliveryState.complete;
  if (delivered < ordered) return PcDeliveryState.partial;
  if (delivered > ordered) return PcDeliveryState.over;
  return PcDeliveryState.complete;
}

/// The 品番 a JAN belongs to, as looked up (0257): where from, and how the
/// file's 品番 stands against it (same, similar, different); [miss] why none.
class PcFoundCode extends Equatable {
  const PcFoundCode({this.code, this.name, this.maker, this.source, this.url, this.match, this.miss});

  final String? code;
  final String? name;
  final String? maker;
  final String? source;
  final String? url;
  final String? match;
  final String? miss;

  bool get confirms => code != null && (match == 'same' || match == 'similar');
  bool get differs => code != null && match == 'different';

  Map<String, dynamic> toJson() =>
      {'code': code, 'name': name, 'maker': maker, 'source': source, 'url': url, 'match': match, 'miss': miss};

  factory PcFoundCode.fromJson(Map<String, dynamic> j) => PcFoundCode(
        code: _s(j['code']),
        name: _s(j['name']),
        maker: _s(j['maker']),
        source: _s(j['source']),
        url: _s(j['url']),
        match: _s(j['match']),
        miss: _s(j['miss']),
      );

  @override
  List<Object?> get props => [code, name, maker, source, url, match, miss];
}

/// A step a reading reported (ai_progress, 0256): running, done, failed, info.
typedef PcProgressLine = ({DateTime at, String state, String text});

/// What the knowledge knows of an order's line (pc_order_prep, 0253).
typedef PcPrepLine = ({int lineNo, String? productCode, String? maker, String? name, bool hasJan, bool hasWeight, bool looked});

/// A notice for the person (pc_notices, 0254): the alerts past 35 days.
class PcNotice extends Equatable {
  const PcNotice({required this.id, required this.kind, this.params = const {}, this.link, this.at, this.readAt});

  final int id;
  final String kind;
  final Map<String, dynamic> params;
  final String? link;
  final DateTime? at;
  final DateTime? readAt;

  bool get unread => readAt == null;
  int p(String k) => _i(params[k]) ?? 0;

  factory PcNotice.fromJson(Map<String, dynamic> j) => PcNotice(
        id: _i(j['id']) ?? 0,
        kind: _s(j['kind']) ?? '',
        params: (j['params'] is Map ? j['params'] as Map : const {}).cast<String, dynamic>(),
        link: _s(j['link']),
        at: _at(j['at']),
        readAt: _at(j['read_at']),
      );

  @override
  List<Object?> get props => [id, kind, params, link, at, readAt];
}

/// The dashboard's numbers.
class PcDashboard extends Equatable {
  const PcDashboard({this.byStatus = const {}, this.alerts = 0, this.plannedShipments = 0, this.stockLines = 0, this.openOrders = 0});

  /// Orders not closed.
  final int openOrders;

  final Map<PcStatus, int> byStatus;
  final int alerts;
  final int plannedShipments;
  final int stockLines;

  factory PcDashboard.fromJson(Map<String, dynamic> j) => PcDashboard(
        byStatus: {
          for (final e in (j['by_status'] is Map ? (j['by_status'] as Map) : const {}).entries)
            pcStatusFrom('${e.key}'): _i(e.value) ?? 0,
        },
        alerts: _i(j['alerts']) ?? 0,
        plannedShipments: _i(j['planned_shipments']) ?? 0,
        stockLines: _i(j['stock_lines']) ?? 0,
        openOrders: _i(j['open_orders']) ?? 0,
      );

  @override
  List<Object?> get props => [byStatus, alerts, plannedShipments, stockLines, openOrders];
}

/// A line held in stock, to be put on a packing list.
class PcStockLine extends Equatable {
  const PcStockLine({required this.line, required this.caseNo, required this.free, this.classCode, this.supplierName, this.supplierId, this.warehouseId,
      this.orderId, this.orderNo, this.orderAt, this.orderWishDate});

  final int? orderId;
  final String? orderNo;

  /// When its order was made, and the order's wish date (0269): the same
  /// product is shipped from the oldest order first.
  final DateTime? orderAt;
  final DateTime? orderWishDate;

  final PcLine line;
  final String caseNo;
  final int free;
  final String? classCode;
  final String? supplierName;
  final int? supplierId;
  final int? warehouseId;

  factory PcStockLine.fromJson(Map<String, dynamic> j) => PcStockLine(
        line: PcLine.fromJson(j),
        caseNo: _s(j['case_no']) ?? '',
        free: _i(j['free_qty']) ?? 0,
        classCode: _s(j['class_code']) ?? _s(j['case_class_code']),
        supplierName: _s(j['supplier_name']),
        supplierId: _i(j['supplier_id']),
        warehouseId: _i(j['warehouse_id']),
        orderId: _i(j['order_id']),
        orderNo: _s(j['order_no']),
        orderAt: _at(j['order_at']),
        orderWishDate: _day(j['order_wish_date']),
      );

  @override
  List<Object?> get props => [line, caseNo, free, classCode, supplierName, supplierId, warehouseId, orderId, orderNo, orderAt, orderWishDate];
}

/// A pallet of a packing list.
class PcPallet extends Equatable {
  const PcPallet({required this.no, this.size, this.weightKg, this.note, this.tareKg, this.typed = false, this.tallOk = false});

  final int no;
  final String? size;

  /// All of it, with the pallet and its wrap.
  final double? weightKg;
  final String? note;

  /// Of that, the pallet and its wrap (0318): not paid for as freight.
  final double? tareKg;

  /// The weight put in by hand: not reckoned again as goods are moved.
  final bool typed;

  /// Higher than the limit, and looked at and allowed by someone (0325).
  final bool tallOk;

  /// Without the pallet and its wrap.
  double? get loadKg => weightKg == null ? null : math.max(0, weightKg! - (tareKg ?? 0));

  factory PcPallet.fromJson(Map<String, dynamic> j) => PcPallet(
      no: _i(j['pallet_no']) ?? 1,
      size: _s(j['size']),
      weightKg: _d(j['weight_kg']),
      note: _s(j['note']),
      tareKg: _d(j['tare_kg']),
      // Kept before 0318: a weight there was put in, or taken over.
      typed: j['kg_set'] is bool ? j['kg_set'] as bool : j['weight_kg'] != null,
      tallOk: j['tall_ok'] == true);

  Map<String, dynamic> toJson() =>
      {'pallet_no': no, 'size': size, 'weight_kg': weightKg, 'note': note, 'tare_kg': tareKg, 'kg_set': typed, if (tallOk) 'tall_ok': true};

  PcPallet withSize(String? v) => PcPallet(no: no, size: v, weightKg: weightKg, note: note, tareKg: tareKg, typed: typed, tallOk: tallOk);

  PcPallet withTall(bool v) => PcPallet(no: no, size: size, weightKg: weightKg, note: note, tareKg: tareKg, typed: typed, tallOk: v);

  /// A weight by hand (null: left blank), or [typed] false: reckoned.
  PcPallet withKg(double? kg, {double? tare, required bool typed}) =>
      PcPallet(no: no, size: size, weightKg: kg, note: note, tareKg: tare, typed: typed, tallOk: tallOk);

  PcPallet copyWith({String? size, double? weightKg, String? note}) =>
      PcPallet(no: no, size: size ?? this.size, weightKg: weightKg ?? this.weightKg, note: note ?? this.note, tareKg: tareKg, typed: typed, tallOk: tallOk);

  @override
  List<Object?> get props => [no, size, weightKg, note, tareKg, typed, tallOk];
}

/// What goes on one pallet from one line.
class PcPackLine extends Equatable {
  const PcPackLine({required this.lineId, required this.pallet, required this.qty, this.caseNo = '', this.label = '',
      this.janCode, this.productCode, this.maker, this.classCode, this.nameEn, this.unitPrice, this.orderNo, this.unitWeightG,
      this.weightSource, this.extra = const {}, this.supplierId, this.supplierName});

  /// Whom it was bought from: its cartons are as that supplier sends them.
  final int? supplierId;
  final String? supplierName;

  /// The columns its file had beyond the steps' own (0263): 原産国, HS …
  final Map<String, String> extra;

  /// One piece's weight in grams (0247), and where it was found.
  final double? unitWeightG;
  final String? weightSource;

  /// The line's weight on this pallet, in kilograms (null: not known).
  double? get weightKg => unitWeightG == null ? null : unitWeightG! * qty / 1000;

  final String? orderNo;

  final int lineId;
  final int pallet;
  final int qty;
  final String caseNo;
  final String label;
  final String? janCode;
  final String? productCode;
  final String? maker;
  final String? classCode;
  final String? nameEn;
  final double? unitPrice;

  factory PcPackLine.fromJson(Map<String, dynamic> j) => PcPackLine(
        lineId: _i(j['line_id']) ?? 0,
        pallet: _i(j['pallet_no']) ?? 1,
        qty: _i(j['qty']) ?? 0,
        caseNo: _s(j['case_no']) ?? '',
        label: PcLine.fromJson(j).label,
        janCode: _s(j['jan_code']),
        productCode: _s(j['product_code']),
        maker: _s(j['maker']),
        classCode: _s(j['class_code']),
        nameEn: _s(j['name_en']),
        unitPrice: _d(j['unit_price']),
        orderNo: _s(j['order_no']),
        unitWeightG: _d((j['unit_weight'] is Map ? j['unit_weight'] as Map : const {})['g']),
        weightSource: _s((j['unit_weight'] is Map ? j['unit_weight'] as Map : const {})['source']),
        extra: pcExtra(j['extra']),
        supplierId: _i(j['supplier_id']),
        supplierName: _s(j['supplier_name']),
      );

  Map<String, dynamic> toJson() => {'line_id': lineId, 'pallet_no': pallet, 'qty': qty};

  PcPackLine copyWith({int? pallet, int? qty, String? nameEn, double? unitWeightG, String? weightSource}) => PcPackLine(
      lineId: lineId, pallet: pallet ?? this.pallet, qty: qty ?? this.qty, caseNo: caseNo, label: label,
      janCode: janCode, productCode: productCode, maker: maker, classCode: classCode, nameEn: nameEn ?? this.nameEn,
      unitPrice: unitPrice, orderNo: orderNo, unitWeightG: unitWeightG ?? this.unitWeightG, weightSource: weightSource ?? this.weightSource,
      extra: extra, supplierId: supplierId, supplierName: supplierName);

  @override
  List<Object?> get props =>
      [lineId, pallet, qty, caseNo, label, janCode, productCode, maker, classCode, nameEn, unitPrice, orderNo, unitWeightG, weightSource];
}

/// A packing list: planned, then shipped.
class PcShipment extends Equatable {
  const PcShipment({
    required this.id,
    required this.shipNo,
    required this.status,
    this.warehouseId,
    this.warehouseName,
    this.shippedOn,
    this.destination,
    this.classCode,
    this.note,
    this.pallets = const [],
    this.lines = const [],
    this.totalQty = 0,
    this.orders = const [],
    this.docs = const [],
    this.orderQty,
    this.createdAt,
    this.shippedAt,
    this.invoice = const PcInvoiceTerms(),
    this.invoicePrices = const {},
    this.cartonPallets = const {},
    this.cartonStack = const {},
    this.packingProposalId,
    this.withPallets = false,
  });

  /// Its total weight is with the pallets and their wrap (0323), as chosen.
  final bool withPallets;

  /// The AI's proposal it was packed by (0282).
  final int? packingProposalId;

  /// Which carton stands on which pallet (0321): the carton's key → pallet.
  final Map<String, int> cartonPallets;

  /// Where each carton stands on its pallet, as put in 3D (0324): the
  /// carton's key → pallet, x, y, z (cm) and turned (0/1).
  final Map<String, List<num>> cartonStack;

  /// The INV's unit prices set by hand, by line id (0313).
  final Map<int, double> invoicePrices;

  /// The unit price of [x] on the INV: as set by hand, else what it was
  /// bought at.
  double? invoicePriceOf(PcPackLine x) => invoicePrices[x.lineId] ?? x.unitPrice;

  /// The invoice's terms kept with it (0263): shipper, consignee, ports …
  final PcInvoiceTerms invoice;

  /// The orders whose goods it holds: (id, order no).
  final List<(int, String)> orders;
  final List<PcDoc> docs;

  /// How much of one order's goods it holds (in that order's view).
  final int? orderQty;
  final DateTime? createdAt;
  final DateTime? shippedAt;

  final int id;
  final String shipNo;
  final String status; // planned / shipped / cancelled
  final int? warehouseId;
  final String? warehouseName;
  final DateTime? shippedOn;
  final String? destination;
  final String? classCode;
  final String? note;
  final List<PcPallet> pallets;
  final List<PcPackLine> lines;

  /// The goods' weight on pallet [no] in kilograms, from the weights known
  /// (lines without one count as nothing: see [unweighed]).
  double palletGoodsKg(int no) => lines.where((e) => e.pallet == no).fold(0.0, (a, e) => a + (e.weightKg ?? 0));

  /// The goods' weight of the whole shipment in kilograms.
  double get goodsKg => lines.fold(0.0, (a, e) => a + (e.weightKg ?? 0));

  /// The lines whose weight is not known (once each, on however many
  /// pallets).
  int get unweighed => {for (final e in lines) if (e.unitWeightG == null) e.lineId}.length;

  /// The pallets' weights as entered (or, where none is, their goods'), in
  /// kilograms.
  double get palletsKg {
    final nos = {...pallets.map((p) => p.no), ...lines.map((e) => e.pallet)};
    return nos.fold(0.0, (a, no) => a + (pallets.where((p) => p.no == no).firstOrNull?.weightKg ?? palletGoodsKg(no)));
  }

  /// The weight freight is paid for: the pallets' without the pallets and
  /// their wrap (0318).
  double get freightKg {
    final nos = {...pallets.map((p) => p.no), ...lines.map((e) => e.pallet)};
    return nos.fold(0.0, (a, no) => a + (pallets.where((p) => p.no == no).firstOrNull?.loadKg ?? palletGoodsKg(no)));
  }

  /// The total weight, with the pallets or without, as chosen (0323).
  double get totalKg => withPallets ? palletsKg : freightKg;
  final int totalQty;

  bool get planned => status == 'planned';

  /// A pallet of a packing the AI made before 0318: its weight was the AI's
  /// own, never put in by hand, so while planned it is reckoned.
  static PcPallet _palletOf(Map<String, dynamic> j, Map<String, dynamic> e) {
    final p = PcPallet.fromJson(e);
    return e['kg_set'] == null && j['status'] == 'planned' && _i(j['packing_proposal_id']) != null
        ? p.withKg(p.weightKg, tare: p.tareKg, typed: false)
        : p;
  }

  factory PcShipment.fromJson(Map<String, dynamic> j) => PcShipment(
        id: _i(j['id']) ?? 0,
        shipNo: _s(j['ship_no']) ?? '',
        status: _s(j['status']) ?? 'planned',
        warehouseId: _i(j['warehouse_id']),
        warehouseName: _s(j['warehouse_name']),
        shippedOn: _day(j['shipped_on']),
        destination: _s(j['destination']),
        classCode: _s(j['class_code']),
        note: _s(j['note']),
        pallets: [for (final e in (j['pallets'] is List ? j['pallets'] as List : const []).whereType<Map>()) _palletOf(j, e.cast())],
        lines: [for (final e in (j['lines'] is List ? j['lines'] as List : const []).whereType<Map>()) PcPackLine.fromJson(e.cast())],
        cartonPallets: {
          for (final e in (j['carton_pallets'] is Map ? j['carton_pallets'] as Map : const {}).entries)
            if (_i(e.value) != null) '${e.key}': _i(e.value)!,
        },
        cartonStack: {
          for (final e in (j['carton_stack'] is Map ? j['carton_stack'] as Map : const {}).entries)
            if (e.value case final List v when v.length == 5 && v.every((x) => x is num)) '${e.key}': v.cast<num>(),
        },
        packingProposalId: _i(j['packing_proposal_id']),
        withPallets: j['weight_with_pallets'] == true,
        totalQty: _i(j['total_qty']) ?? 0,
        orders: [
          for (final e in (j['orders'] is List ? j['orders'] as List : const []).whereType<Map>())
            (_i(e['id']) ?? 0, _s(e['order_no']) ?? ''),
        ],
        docs: [for (final e in (j['docs'] is List ? j['docs'] as List : const []).whereType<Map>()) PcDoc.fromJson(e.cast())],
        orderQty: _i(j['order_qty']),
        createdAt: _at(j['created_at']),
        shippedAt: _at(j['shipped_at']),
        invoice: PcInvoiceTerms.fromJson(j['invoice']),
        invoicePrices: {
          if (j['invoice_prices'] is Map)
            for (final e in (j['invoice_prices'] as Map).entries)
              if (int.tryParse('${e.key}') != null && _d(e.value) != null) int.parse('${e.key}'): _d(e.value)!,
        },
      );

  @override
  List<Object?> get props => [id, shipNo, status, warehouseId, warehouseName, shippedOn, destination, classCode, note,
        pallets, lines, totalQty, orders, docs, orderQty, createdAt, shippedAt, invoice, invoicePrices, packingProposalId, withPallets, cartonPallets, cartonStack];
}

/// An invoice's terms (0263): who sends and who receives, how it goes, on
/// what terms, in what money — kept with a shipment; the usual ones kept as
/// the defaults a new shipment starts from.
class PcInvoiceTerms extends Equatable {
  const PcInvoiceTerms({
    this.invoiceNo,
    this.invoiceDate,
    this.shipperName,
    this.shipperAddress,
    this.shipperTel,
    this.consigneeName,
    this.consigneeAddress,
    this.consigneeTel,
    this.portLoading,
    this.portDischarge,
    this.vessel,
    this.mode,
    this.terms,
    this.payment,
    this.currency,
    this.origin,
    this.unit,
    this.remarks,
  });

  final String? invoiceNo;
  final DateTime? invoiceDate;
  final String? shipperName;
  final String? shipperAddress;
  final String? shipperTel;
  final String? consigneeName;
  final String? consigneeAddress;
  final String? consigneeTel;
  final String? portLoading;
  final String? portDischarge;
  final String? vessel;

  /// How it goes: By Air, By Sea, Courier …
  final String? mode;

  /// FOB, CIF, EXW …
  final String? terms;
  final String? payment;
  final String? currency;
  final String? origin;
  final String? unit;
  final String? remarks;

  static const keys = [
    'invoice_no', 'invoice_date', 'shipper_name', 'shipper_address', 'shipper_tel', 'consignee_name', 'consignee_address',
    'consignee_tel', 'port_loading', 'port_discharge', 'vessel', 'mode', 'terms', 'payment', 'currency', 'origin', 'unit', 'remarks',
  ];

  factory PcInvoiceTerms.fromJson(Object? v) {
    final j = v is Map ? v.cast<String, dynamic>() : const <String, dynamic>{};
    return PcInvoiceTerms(
      invoiceNo: _s(j['invoice_no']),
      invoiceDate: _day(j['invoice_date']),
      shipperName: _s(j['shipper_name']),
      shipperAddress: _s(j['shipper_address']),
      shipperTel: _s(j['shipper_tel']),
      consigneeName: _s(j['consignee_name']),
      consigneeAddress: _s(j['consignee_address']),
      consigneeTel: _s(j['consignee_tel']),
      portLoading: _s(j['port_loading']),
      portDischarge: _s(j['port_discharge']),
      vessel: _s(j['vessel']),
      mode: _s(j['mode']),
      terms: _s(j['terms']),
      payment: _s(j['payment']),
      currency: _s(j['currency']),
      origin: _s(j['origin']),
      unit: _s(j['unit']),
      remarks: _s(j['remarks']),
    );
  }

  Map<String, dynamic> toJson() => {
        for (final (k, v) in [
          ('invoice_no', invoiceNo), ('invoice_date', invoiceDate == null ? null : _isoDay(invoiceDate!)),
          ('shipper_name', shipperName), ('shipper_address', shipperAddress), ('shipper_tel', shipperTel),
          ('consignee_name', consigneeName), ('consignee_address', consigneeAddress), ('consignee_tel', consigneeTel),
          ('port_loading', portLoading), ('port_discharge', portDischarge), ('vessel', vessel), ('mode', mode), ('terms', terms),
          ('payment', payment), ('currency', currency), ('origin', origin), ('unit', unit), ('remarks', remarks),
        ])
          if (v != null && v.trim().isNotEmpty) k: v.trim(),
      };

  /// What is not set here taken from [d] (the defaults); the invoice's own
  /// number and date are never taken.
  PcInvoiceTerms over(PcInvoiceTerms d) => PcInvoiceTerms(
        invoiceNo: invoiceNo,
        invoiceDate: invoiceDate,
        shipperName: shipperName ?? d.shipperName,
        shipperAddress: shipperAddress ?? d.shipperAddress,
        shipperTel: shipperTel ?? d.shipperTel,
        consigneeName: consigneeName ?? d.consigneeName,
        consigneeAddress: consigneeAddress ?? d.consigneeAddress,
        consigneeTel: consigneeTel ?? d.consigneeTel,
        portLoading: portLoading ?? d.portLoading,
        portDischarge: portDischarge ?? d.portDischarge,
        vessel: vessel ?? d.vessel,
        mode: mode ?? d.mode,
        terms: terms ?? d.terms,
        payment: payment ?? d.payment,
        currency: currency ?? d.currency,
        origin: origin ?? d.origin,
        unit: unit ?? d.unit,
        remarks: remarks ?? d.remarks,
      );

  bool get isEmpty => toJson().isEmpty;

  @override
  List<Object?> get props => [invoiceNo, invoiceDate, shipperName, shipperAddress, shipperTel, consigneeName, consigneeAddress,
        consigneeTel, portLoading, portDischarge, vessel, mode, terms, payment, currency, origin, unit, remarks];
}

String _isoDay(DateTime d) => '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// What a document of a step was read into (procurement-read).
class PcRead {
  const PcRead({this.lines = const [], this.supplier, this.docDate, this.classCode, this.title, this.wishDate, this.aiFailure,
      this.invoiceNo, this.amount, this.harness, this.matchNos = const [], this.rowNos = const [], this.unreadRows = const [],
      this.source, this.mail, this.orderDates = const [], this.freight, this.carryOver, this.packs = const [],
      this.prevAmount, this.received, this.marks = const []});

  /// A bill: carriage and what was owed before, in its amount (0295).
  final double? freight;
  final double? carryOver;

  /// A bill: 前月御請求額 and 御入金額; where on the paper each thing is (0298).
  final double? prevAmount, received;
  final List<PcMark> marks;

  /// For each line, how many pieces a case holds (入数), when the paper says.
  final List<int?> packs;
  int? packOf(int i) => i < packs.length ? packs[i] : null;

  /// For each line, the 注文日 the delivery note or bill gives it (0293).
  final List<DateTime?> orderDates;
  DateTime? orderDateOf(int i) => i < orderDates.length ? orderDates[i] : null;

  final List<PcLine> lines;
  final String? supplier;
  final DateTime? docDate;
  final String? classCode;
  final String? title;

  /// From the file's name (its 8 digits).
  final DateTime? wishDate;
  final String? aiFailure;

  /// An invoice's number and amount.
  final String? invoiceNo;
  final double? amount;

  /// The reading's checks and, when one failed, what harness² tried (0252).
  final AiHarnessInfo? harness;

  /// For each line, the case's line (its line_no) the AI matched it to —
  /// null for one not ordered (0253). As long as [lines] when given.
  final List<int?> matchNos;

  int? matchOf(int i) => i < matchNos.length ? matchNos[i] : null;

  /// For each line, the sheet row it came from, as Excel numbers it (0257).
  final List<int?> rowNos;
  int? rowOf(int i) => i < rowNos.length ? rowNos[i] : null;

  /// Sheet rows with a 品番 or a JAN that no line came from: what the
  /// reading left out, as Excel numbers them.
  final List<int> unreadRows;

  /// table: read by the sheet's headings, without the AI; ai: by the AI;
  /// mail: a mail's instructions applied to the case's lines.
  final String? source;

  /// The mail read (.eml), to check the lines against.
  final PcMail? mail;

  factory PcRead.fromJson(Map<String, dynamic> j) {
    final h = (j['header'] is Map ? j['header'] as Map : const {}).cast<String, dynamic>();
    final f = j['ai_failure'];
    return PcRead(
      // 「BL 10E」 in a 行備考: the 識別コード and the order's number.
      lines: [
        for (final e in (j['lines'] is List ? j['lines'] as List : const []).whereType<Map>()) PcLine.fromJson(e.cast()).withNoteCodes(),
      ],
      supplier: _s(h['supplier']),
      docDate: _day(h['doc_date']),
      classCode: _s(h['class_code']),
      title: _s(h['title']),
      wishDate: _day(j['wish_date']),
      aiFailure: f is Map ? _s(f['message']) ?? _s(f['kind']) : null,
      invoiceNo: _s(h['invoice_no']),
      amount: _d(h['amount']),
      freight: _d(h['freight']),
      carryOver: _d(h['carry_over']),
      prevAmount: _d(h['prev_amount']),
      received: _d(h['received']),
      marks: PcMark.listOf(h['marks']),
      packs: [for (final e in (j['lines'] is List ? j['lines'] as List : const []).whereType<Map>()) _i(e['pack_qty'])],
      harness: AiHarnessInfo.fromJson(j['harness']),
      matchNos: [for (final e in (j['lines'] is List ? j['lines'] as List : const []).whereType<Map>()) _i(e['match_no'])],
      rowNos: [for (final e in (j['lines'] is List ? j['lines'] as List : const []).whereType<Map>()) _i(e['row_no'])],
      orderDates: [for (final e in (j['lines'] is List ? j['lines'] as List : const []).whereType<Map>()) _day(e['order_date'])],
      unreadRows: [for (final v in (j['unread_rows'] is List ? j['unread_rows'] as List : const [])) if (_i(v) != null) _i(v)!],
      source: _s(j['source']),
      mail: PcMail.fromJson(j['mail']),
    );
  }
}

/// A mail read for the 正式発注: what was written, what the AI took it to
/// say, and what it could not set against a line.
class PcMail {
  const PcMail({this.subject, this.from, this.date, this.body, this.summary, this.unmatched = const [], this.changed = 0,
      this.unreadAttachments = const []});

  final String? subject;
  final String? from;
  final DateTime? date;
  final String? body;
  final String? summary;
  final List<String> unmatched;

  /// Lines the mail spoke of.
  final int changed;
  final List<String> unreadAttachments;

  static PcMail? fromJson(Object? j) {
    if (j is! Map) return null;
    List<String> list(Object? v) => [for (final e in (v is List ? v : const [])) '$e'];
    return PcMail(
      subject: _s(j['subject']),
      from: _s(j['from']),
      date: _day(j['date'])?.toLocal(),
      body: _s(j['body']),
      summary: _s(j['summary']),
      unmatched: list(j['unmatched']),
      changed: _i(j['changed']) ?? 0,
      unreadAttachments: list(j['attachments_unread']),
    );
  }
}

/// The first wish's day from a file name: its first 8 digits that make a
/// date (20261113_… → 2026-11-13), else a day written with marks
/// (2026-11-13, 2026.11.13, 2026_11_13, 2026年11月13日).
DateTime? wishDateFromFileName(String name) {
  DateTime? day(int y, int mo, int d) {
    final dt = DateTime(y, mo, d);
    return y >= 2000 && y <= 2100 && dt.month == mo && dt.day == d ? dt : null;
  }

  for (final m in RegExp(r'(?<!\d)(\d{8})(?!\d)').allMatches(name)) {
    final t = m.group(1)!;
    final dt = day(int.parse(t.substring(0, 4)), int.parse(t.substring(4, 6)), int.parse(t.substring(6, 8)));
    if (dt != null) return dt;
  }
  for (final m in RegExp(r'(?<!\d)(\d{4})(?:[-_./]|年)(\d{1,2})(?:[-_./]|月)(\d{1,2})(?!\d)').allMatches(name)) {
    final dt = day(int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!));
    if (dt != null) return dt;
  }
  return null;
}

/// 品番 as compared (pc_code_key): no spaces, hyphens, dots; upper case.
String? pcCodeKey(String? s) {
  final k = (s ?? '').replaceAll(RegExp(r'[\s\-‐－_.・]'), '').toUpperCase();
  return k.isEmpty ? null : k;
}

/// How a read line found its line: by 品番 (and maker), or by JAN.
enum PcMatchBy { code, jan }

/// A read line's line, and how it was found. [janDiffers]: found by 品番,
/// but the file's JAN is not the line's — a maker's (or a reading's)
/// mistake to look at before it is used.
class PcMatch {
  const PcMatch(this.line, this.by, {this.fileJan});

  final PcLine line;
  final PcMatchBy by;
  final String? fileJan;

  bool get janDiffers =>
      by == PcMatchBy.code && fileJan != null && line.janCode != null && fileJan != line.janCode;
}

/// The line of [lines] a read line speaks of (as pc_line_for): the same
/// 品番 first (and maker, when both have one), else the same JAN.
PcMatch? pcMatch(List<PcLine> lines, PcLine read) {
  final key = pcCodeKey(read.productCode);
  final jan = read.janCode?.trim();
  if (key != null) {
    String? mk(String? m) => m?.replaceAll(' ', '').trim();
    for (final l in lines) {
      if (pcCodeKey(l.productCode) == key &&
          ((read.maker ?? '').trim().isEmpty || l.maker == null || mk(l.maker) == mk(read.maker))) {
        return PcMatch(l, PcMatchBy.code, fileJan: jan == null || jan.isEmpty ? null : jan);
      }
    }
  }
  if (jan != null && jan.isNotEmpty) {
    for (final l in lines) {
      if (l.janCode == jan) return PcMatch(l, PcMatchBy.jan, fileJan: jan);
    }
  }
  return null;
}

/// Where a file's row goes among a case's lines ([pcPlaceRows]).
enum PcPlaceHow {
  /// The line's own row.
  own,

  /// One more row of the same product, fitting in what is asked: added to it.
  added,

  /// One more row of the same product, and too many with it: not put in, to
  /// be looked at (another order's, often).
  held,
}

typedef PcPlace = ({int lineId, PcPlaceHow how});

/// Every row of a file on its line of the case. A product ordered on two
/// lines (two 識別コード, or ordered again) has two rows in the answer: each
/// goes to its own line — by 識別コード, by the count asked, else in the
/// file's order — so none is written over another. Null: not in the case.
///
/// [counts]: each row's count; [asked]: what a line waits for; [known]: the
/// line a row was said to be (the AI), taken while it is free.
List<PcPlace?> pcPlaceRows(List<PcLine> lines, List<PcLine> rows,
    {required List<int?> counts, required int? Function(PcLine line) asked, List<int?> known = const []}) {
  final out = List<PcPlace?>.filled(rows.length, null);
  final used = <int>{};
  final filled = <int, int>{};
  String? cls(PcLine x) => (x.classCode ?? '').trim().isEmpty ? null : x.classCode!.trim().toUpperCase();
  void put(int i, PcLine l) {
    out[i] = (lineId: l.id!, how: PcPlaceHow.own);
    used.add(l.id!);
    filled[l.id!] = counts[i] ?? 0;
  }

  final groups = <int, List<int>>{}, candidates = <int, List<PcLine>>{};
  for (var i = 0; i < rows.length; i++) {
    final k = i < known.length ? known[i] : null;
    final hit = lines.where((l) => k != null && l.id == k).firstOrNull ?? pcMatch(lines, rows[i])?.line;
    if (hit?.id == null) continue;
    // The lines of the same product as the one found.
    final key = pcCodeKey(hit!.productCode), jan = hit.janCode;
    final same = [
      for (final l in lines)
        if (l.id != null &&
            (l.id == hit.id ||
                (key != null && pcCodeKey(l.productCode) == key && (l.maker == null || hit.maker == null || l.maker == hit.maker)) ||
                (key == null && jan != null && l.janCode == jan)))
          l,
    ];
    final g = same.first.id!;
    (groups[g] ??= []).add(i);
    candidates[g] = same;
    if (k == hit.id && !used.contains(k)) put(i, hit);
  }
  for (final e in groups.entries) {
    final same = candidates[e.key]!;
    List<int> open() => [for (final i in e.value) if (out[i] == null) i];
    List<PcLine> free() => [for (final l in same) if (!used.contains(l.id)) l];
    bool sameCls(int i, PcLine l) => cls(rows[i]) != null && cls(rows[i]) == cls(l);
    bool clash(int i, PcLine l) => cls(rows[i]) != null && cls(l) != null && cls(rows[i]) != cls(l);
    bool exact(int i, PcLine l) => counts[i] != null && counts[i] == asked(l);
    // As many rows as lines, each fitting its line in the file's order.
    final o = open(), f = free();
    if (o.length == f.length &&
        [for (var n = 0; n < o.length; n++) n]
            .every((n) => !clash(o[n], f[n]) && (counts[o[n]] == null || asked(f[n]) == null || counts[o[n]]! <= asked(f[n])!))) {
      for (var n = 0; n < o.length; n++) {
        put(o[n], f[n]);
      }
      continue;
    }
    for (final fits in <bool Function(int, PcLine)>[
      (i, l) => sameCls(i, l) && exact(i, l),
      (i, l) => !clash(i, l) && exact(i, l),
      sameCls,
      (i, l) => !clash(i, l),
      (i, l) => true,
    ]) {
      for (final i in open()) {
        final l = free().where((l) => fits(i, l)).firstOrNull;
        if (l != null) put(i, l);
      }
    }
    // More rows than lines.
    for (final i in open()) {
      final n = counts[i] ?? 0;
      final on = same.where((l) => !clash(i, l) && asked(l) != null && filled[l.id]! + n <= asked(l)!).firstOrNull;
      out[i] = (lineId: (on ?? same.first).id!, how: on == null ? PcPlaceHow.held : PcPlaceHow.added);
      if (on != null) filled[on.id!] = filled[on.id]! + n;
    }
  }
  return out;
}

PcLine? pcMatchLine(List<PcLine> lines, PcLine read) => pcMatch(lines, read)?.line;

/// 請求書・支払: the supplier's invoice and our payment, each with its day
/// and its file.
class PcInvoice extends Equatable {
  const PcInvoice({
    required this.id,
    this.invoiceNo,
    this.invoicedAt,
    this.amount,
    this.invoiceFileName,
    this.invoicePath,
    this.paidAt,
    this.paidAmount,
    this.paymentFileName,
    this.paymentPath,
    this.note,
    this.by,
    this.skipped = false,
    this.billId,
    this.reading,
  });

  final int id;

  /// 請求・支払 passed without an invoice (0245).
  final bool skipped;
  final String? invoiceNo;
  final DateTime? invoicedAt;
  final double? amount;
  final String? invoiceFileName;
  final String? invoicePath;
  final DateTime? paidAt;
  final double? paidAmount;
  final String? paymentFileName;
  final String? paymentPath;
  final String? note;
  final String? by;

  factory PcInvoice.fromJson(Map<String, dynamic> j) => PcInvoice(
        id: _i(j['id']) ?? 0,
        invoiceNo: _s(j['invoice_no']),
        invoicedAt: _at(j['invoiced_at']),
        amount: _d(j['amount']),
        invoiceFileName: _s(j['invoice_file_name']),
        invoicePath: _s(j['invoice_path']),
        paidAt: _at(j['paid_at']),
        paidAmount: _d(j['paid_amount']),
        paymentFileName: _s(j['payment_file_name']),
        paymentPath: _s(j['payment_path']),
        note: _s(j['note']),
        by: _s(j['by']),
        skipped: j['skipped'] == true,
        billId: (j['bill_id'] as num?)?.toInt(),
        reading: PcBillReading.fromJson(j['reading']),
      );

  /// What the bill said line by line (0315), to compare it at any time.
  final PcBillReading? reading;

  /// Set from a supplier's bill (0294): its share of that bill.
  final int? billId;

  @override
  List<Object?> get props => [id, invoiceNo, invoicedAt, amount, invoiceFileName, invoicePath, paidAt, paidAmount,
        paymentFileName, paymentPath, note, by, skipped, billId, reading];
}

/// A line corrected by hand: what changed (field: before → after).
class PcChange extends Equatable {
  const PcChange({required this.id, required this.lineId, required this.at, this.by, this.note, this.fields = const {}});

  final int id;
  final int lineId;
  final DateTime at;
  final String? by;
  final String? note;

  /// Field → (before, after), only those that changed.
  final Map<String, (String?, String?)> fields;

  static const _shown = ['jan_code', 'maker', 'product_code', 'name', 'name_en', 'class_code', 'wished_qty', 'available',
    'available_qty', 'reply_qty', 'confirmed_qty', 'delivered_qty', 'cancelled_qty', 'unit_price', 'note', 'removed'];

  factory PcChange.fromJson(Map<String, dynamic> j) {
    final b = (j['before'] is Map ? j['before'] as Map : const {}).cast<String, dynamic>();
    final a = (j['after'] is Map ? j['after'] as Map : const {}).cast<String, dynamic>();
    return PcChange(
      id: _i(j['id']) ?? 0,
      lineId: _i(j['line_id']) ?? 0,
      at: _at(j['at']) ?? DateTime.fromMillisecondsSinceEpoch(0),
      by: _s(j['by']),
      note: _s(j['note']),
      fields: {
        for (final k in _shown)
          if ('${b[k] ?? ''}' != '${a[k] ?? ''}') k: (_s(b[k]), _s(a[k])),
      },
    );
  }

  @override
  List<Object?> get props => [id, lineId, at, by, note, fields];
}

/// What was found for one 品番: its JAN and where from, or why none.
class PcFoundJan extends Equatable {
  const PcFoundJan(
      {this.jan,
      this.source,
      this.url,
      this.note,
      this.miss,
      this.name,
      this.maker,
      this.weightG,
      this.widthMm,
      this.depthMm,
      this.heightMm,
      this.sizeText,
      this.catalog,
      this.page,
      this.sources = const {}});

  final String? jan;

  /// library / supplier / history / catalog / web.
  final String? source;
  final String? url;
  final String? note;

  /// not_found / recent_miss / no_code / error.
  final String? miss;

  /// The product's name, as the web page gave it.
  final String? name;

  /// What the knowledge (0246) has of it besides: maker, weight, size, the
  /// catalog it came from, and where each was found (jan / name / weight /
  /// size → knowledge, manual, library, catalog, web, order).
  final String? maker;
  final double? weightG;
  final double? widthMm;
  final double? depthMm;
  final double? heightMm;
  final String? sizeText;
  final String? catalog;
  final String? page;
  final Map<String, String> sources;

  /// Its size in words: 47×18×174mm.
  String? get size => sizeText ??
      (widthMm != null && depthMm != null && heightMm != null ? '${fmtNum(widthMm!)}×${fmtNum(depthMm!)}×${fmtNum(heightMm!)}mm' : null);

  static String fmtNum(double v) => v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  Map<String, dynamic> toJson() => {
        'jan': jan, 'source': source, 'url': url, 'note': note, 'miss': miss, 'name': name, 'maker': maker,
        'weight_g': weightG, 'width_mm': widthMm, 'depth_mm': depthMm, 'height_mm': heightMm, 'size_text': sizeText,
        'catalog': catalog, 'page': page, 'sources': sources,
      };

  factory PcFoundJan.fromJson(Map<String, dynamic> j) {
    final src = (j['sources'] is Map ? j['sources'] as Map : const {}).map((k, v) => MapEntry('$k', '$v'));
    return PcFoundJan(
      jan: _s(j['jan']),
      source: _s(j['source']) ?? src['jan'],
      url: _s(j['url']) ?? _s(j['source_url']),
      note: _s(j['note']),
      miss: _s(j['miss']),
      name: _s(j['name']),
      maker: _s(j['maker']),
      weightG: _d(j['weight_g']),
      widthMm: _d(j['width_mm']),
      depthMm: _d(j['depth_mm']),
      heightMm: _d(j['height_mm']),
      sizeText: _s(j['size_text']),
      catalog: _s(j['catalog']),
      page: _s(j['page']),
      sources: src,
    );
  }

  @override
  List<Object?> get props =>
      [jan, source, url, note, miss, name, maker, weightG, widthMm, depthMm, heightMm, sizeText, catalog, page, sources];
}

/// A product a 品番 may be (0243): what is known of it and where from —
/// our products (library), a supplier's code, an earlier order (history),
/// the web, or a maker's catalog (its name and page, and a bit of the line
/// to judge by).
class PcCodeHit extends Equatable {
  const PcCodeHit(
      {this.code, this.jan, this.maker, this.name, this.nameEn, this.source, this.catalog, this.page, this.snippet, this.url, this.score = 0});

  final String? code;
  final String? jan;
  final String? maker;
  final String? name;
  final String? nameEn;

  /// library / supplier / history / web / catalog.
  final String? source;
  final String? catalog;
  final String? page;
  final String? snippet;
  final String? url;
  final int score;

  factory PcCodeHit.fromJson(Map<String, dynamic> j) => PcCodeHit(
        code: _s(j['code']),
        jan: _s(j['jan']),
        maker: _s(j['maker']),
        name: _s(j['name']),
        nameEn: _s(j['name_en']),
        source: _s(j['source']),
        catalog: _s(j['catalog']),
        page: _s(j['page']),
        snippet: _s(j['snippet']),
        url: _s(j['url']),
        score: _i(j['score']) ?? 0,
      );

  @override
  List<Object?> get props => [code, jan, maker, name, nameEn, source, catalog, page, snippet, url, score];
}

/// A document made along the way (発注書, 比較表, パッキングリスト,
/// インボイス), with its version.
class PcDoc extends Equatable {
  const PcDoc({required this.id, required this.kind, required this.version, required this.fileName, required this.path,
      required this.at, this.title, this.by, this.orderId, this.caseId, this.shipmentId});

  final int id;
  final String kind; // order_sheet / comparison / packing_list / invoice / other
  final int version;
  final String fileName;
  final String path;
  final DateTime at;
  final String? title;
  final String? by;
  final int? orderId;
  final int? caseId;
  final int? shipmentId;

  factory PcDoc.fromJson(Map<String, dynamic> j) => PcDoc(
        id: _i(j['id']) ?? 0,
        // An "other" document of a known sort (0267): other:cancel_notice …
        kind: _s(j['sub']) == null ? _s(j['kind']) ?? 'other' : '${_s(j['kind']) ?? 'other'}:${_s(j['sub'])}',
        version: _i(j['version']) ?? 1,
        fileName: _s(j['file_name']) ?? '',
        path: _s(j['storage_path']) ?? '',
        at: _at(j['created_at']) ?? DateTime.fromMillisecondsSinceEpoch(0),
        title: _s(j['title']),
        by: _s(j['by']),
        orderId: _i(j['order_id']),
        caseId: _i(j['case_id']),
        shipmentId: _i(j['shipment_id']),
      );

  @override
  List<Object?> get props => [id, kind, version, fileName, path, at, title, by, orderId, caseId, shipmentId];
}

/// A document in the 書類 list, with what it belongs to by name and how many
/// versions it has.
class PcDocRow extends Equatable {
  const PcDocRow(this.doc,
      {this.orderNo, this.caseNo, this.supplierName, this.shipNo, this.versions = 1, this.received = false, this.sub});

  final PcDoc doc;
  final String? orderNo;
  final String? caseNo;
  final String? supplierName;
  final String? shipNo;
  final int versions;

  /// A file that came from the supplier (返信, 納品書, 請求書, 振込控え), kept
  /// with its step or invoice: read only, without versions.
  final bool received;

  /// For one received: the step it came with (answer, delivery, …) or
  /// invoice_file / payment_file.
  final String? sub;

  factory PcDocRow.fromJson(Map<String, dynamic> j) => PcDocRow(
        PcDoc.fromJson(j),
        orderNo: _s(j['order_no']),
        caseNo: _s(j['case_no']),
        supplierName: _s(j['supplier_name']),
        shipNo: _s(j['ship_no']),
        versions: _i(j['versions']) ?? 1,
        received: j['received'] == true,
        sub: _s(j['sub']),
      );

  @override
  List<Object?> get props => [doc, orderNo, caseNo, supplierName, shipNo, versions, received, sub];
}

/// A product ordered (確定) and not all delivered (0269), across the open
/// orders: its due date (the case's wish date, else the order's), and the
/// last time someone asked the supplier about it.
class PcUndeliveredLine extends Equatable {
  const PcUndeliveredLine(
      {required this.line, required this.caseId, required this.caseNo, this.supplierName, this.orderId, this.orderNo, this.classCode,
      this.due, this.orderedOn, this.madeOn, this.orderedAt, this.asked, this.state = PcCameState.open, this.deliveries = const []});

  final PcLine line;
  final int caseId;
  final String caseNo;
  final String? supplierName;
  final int? orderId;
  final String? orderNo;
  final String? classCode;
  /// The day to ask the supplier by: 注文日 + 35 days (0270). Our own day,
  /// not when it comes: that is not known.
  final DateTime? due;

  /// 発注日: the day of the 正式発注 (0271); null before it.
  final DateTime? orderedOn;

  /// 作成日: the order sheet's day (the case's, else the order's).
  final DateTime? madeOn;
  final DateTime? orderedAt;
  final PcAlertAction? asked;

  /// What came of it, and each delivery that brought some (0316).
  final PcCameState state;
  final List<({DateTime? at, int qty})> deliveries;

  int get rest => (line.confirmed ?? 0) - (line.delivered ?? 0);

  factory PcUndeliveredLine.fromJson(Map<String, dynamic> j) => PcUndeliveredLine(
        line: PcLine.fromJson(j),
        caseId: _i(j['case_id']) ?? 0,
        caseNo: _s(j['case_no']) ?? '',
        supplierName: _s(j['supplier_name']),
        orderId: _i(j['order_id']),
        orderNo: _s(j['order_no']),
        classCode: _s(j['class_code']) ?? _s(j['case_class_code']),
        due: _day(j['due']),
        orderedOn: _day(j['ordered_on']),
        madeOn: _day(j['made_on']),
        orderedAt: _at(j['ordered_at']),
        asked: j['asked'] is Map ? PcAlertAction.fromJson((j['asked'] as Map).cast()) : null,
        state: PcCameState.values.asNameMap()[_s(j['state'])] ?? PcCameState.open,
        deliveries: [
          for (final e in j['deliveries'] is List ? j['deliveries'] as List : const [])
            if (e is Map) (at: _at(e['at']), qty: _i(e['qty']) ?? 0),
        ],
      );

  @override
  List<Object?> get props =>
      [line, caseId, caseNo, supplierName, orderId, orderNo, classCode, due, orderedOn, madeOn, orderedAt, asked, state, deliveries];
}

/// What came of a product ordered: fewer than ordered yet; short at the
/// first delivery and all here since; all here at once; cancelled whole; or
/// the order closed without it.
enum PcCameState { open, later, done, cancelled, stopped }

/// Which of the products ordered to show (納品の確認, 0316).
enum PcDeliveryFilter { open, past, later, cancelled, all }

/// The products found, and how many each filter would show.
class PcDeliverySearch extends Equatable {
  const PcDeliverySearch({this.rows = const [], this.counts = const {}});

  final List<PcUndeliveredLine> rows;
  final Map<PcDeliveryFilter, int> counts;

  int count(PcDeliveryFilter f) => counts[f] ?? 0;

  factory PcDeliverySearch.fromJson(Map<String, dynamic> j) {
    final c = j['counts'] is Map ? j['counts'] as Map : const {};
    return PcDeliverySearch(
      rows: [
        for (final e in j['rows'] is List ? j['rows'] as List : const [])
          if (e is Map) PcUndeliveredLine.fromJson(e.cast()),
      ],
      counts: {for (final f in PcDeliveryFilter.values) f: _i(c[f.name]) ?? 0},
    );
  }

  @override
  List<Object?> get props => [rows, counts];
}
