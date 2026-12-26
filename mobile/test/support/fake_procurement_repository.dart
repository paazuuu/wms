import 'dart:typed_data';

import 'package:wms_mobile/core/api/api_result.dart';
import 'package:wms_mobile/features/procurement/data/export_tax.dart' show PcTaxPurchase;
import 'package:wms_mobile/features/procurement/data/procurement_repository.dart';
import 'package:wms_mobile/features/procurement/domain/carton.dart';
import 'package:wms_mobile/features/procurement/domain/double_pay.dart';
import 'package:wms_mobile/features/procurement/domain/order.dart';
import 'package:wms_mobile/features/procurement/domain/order_ask.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/procurement/domain/supplier_admin.dart';
import 'package:wms_mobile/features/procurement/domain/money_flow.dart';
import 'package:wms_mobile/features/procurement/domain/needs.dart';
import 'package:wms_mobile/features/procurement/domain/receipt.dart';

/// 仕入れ案件 in memory: what is given back, and what was asked.
class FakeProcurementRepository implements ProcurementRepository {
  FakeProcurementRepository({
    this.cases = const [],
    this.alertList = const [],
    this.stockLines = const [],
    this.shipmentList = const [],
    this.dash = const PcDashboard(),
    this.readResult = const PcRead(),
    this.orderRows = const [],
    this.orderList = const [],
  });

  List<PcOrderRow> orderRows;
  List<PcOrder> orderList;
  final createdOrders = <PcOrderDraft>[];
  final addedSuppliers = <(int, int?, String, List<int>?)>[];
  final orderReorders = <int>[];
  final docs = <(PcDocOwner, String, String)>[];

  List<PcCase> cases;
  List<PcAlert> alertList;
  List<PcStockLine> stockLines;
  List<PcShipment> shipmentList;
  PcDashboard dash;
  PcRead readResult;

  final steps = <(int, PcStepKind, List<PcLine>, DateTime?)>[];
  final created = <PcDraft>[];
  final savedShipments = <Map<String, dynamic>>[];
  final shipped = <(int, DateTime?)>[];
  final reordered = <int>[];
  final listed = <PcFilter>[];
  final savedLines = <(PcLine, bool, String?)>[];
  final invoices = <Map<String, dynamic>>[];
  final invoiceFiles = <(int, String, String)>[];
  final askedEnglish = <String>[];
  final namesEn = <int, String?>{};

  /// 品番 → what is found for it.
  Map<String, PcFoundJan> found = {};

  /// How many items each findJans round answers (the rest come back pending).
  int perRound = 1000;
  final findRounds = <List<String>>[];

  /// The file's JANs each findJans round was given (0261).
  final fileJans = <Map<int, String>>[];
  final takenJans = <int>[];

  @override
  Future<ApiResult<PcDashboard>> dashboard() async => ApiSuccess(dash);

  @override
  Future<ApiResult<List<PcAlert>>> alerts({int days = 35}) async => ApiSuccess(alertList);

  @override
  Future<ApiResult<List<PcCase>>> list(PcFilter filter) async {
    listed.add(filter);
    return ApiSuccess(cases);
  }

  @override
  Future<ApiResult<PcCase>> get(int id) async {
    final c = cases.where((c) => c.id == id).firstOrNull;
    return c == null ? const ApiFailure(message: 'not found') : ApiSuccess(c);
  }

  @override
  Future<ApiResult<int>> create(PcDraft draft) async {
    created.add(draft);
    return const ApiSuccess(99);
  }

  @override
  Future<ApiResult<bool>> update(int id, PcDraft header) async => const ApiSuccess(true);

  @override
  Future<ApiResult<int>> recordStep(int caseId, PcStepKind kind, List<PcLine> lines,
      {DateTime? at, String? note, String? fileName}) async {
    steps.add((caseId, kind, lines, at));
    return ApiSuccess(steps.length);
  }

  @override
  Future<ApiResult<bool>> attachFile(int caseId, int stepId, String fileName, Uint8List bytes) async {
    attached.add((caseId, stepId, fileName));
    return const ApiSuccess(true);
  }

  /// Files attached to a step (case, step, file name).
  final attached = <(int, int, String)>[];

  @override
  Future<ApiResult<Uint8List>> fileBytes(String path) async {
    bytesAsked.add(path);
    return ApiSuccess(files[path] ?? Uint8List.fromList([1, 2, 3]));
  }

  /// Files kept, by path (others read as three bytes).
  final files = <String, Uint8List>{};

  /// The stored files asked for.
  final bytesAsked = <String>[];

  /// 案件の通し番号: the labels of stored files.
  Map<String, String> labels = {};

  @override
  Future<ApiResult<Map<String, String>>> fileLabels(List<String> paths) async =>
      ApiSuccess({for (final p in paths) if (labels[p] != null) p: labels[p]!});

  @override
  Future<ApiResult<int>> saveLine(int caseId, PcLine line, {bool removed = false, String? changeNote}) async {
    savedLines.add((line, removed, changeNote));
    return ApiSuccess(line.id ?? 1);
  }

  @override
  Future<ApiResult<int>> saveInvoice(int caseId, Map<String, dynamic> invoice) async {
    invoices.add(invoice);
    return const ApiSuccess(31);
  }

  @override
  Future<ApiResult<bool>> attachInvoiceFile(int caseId, int invoiceId, String role, String fileName, Uint8List bytes) async {
    invoiceFiles.add((invoiceId, role, fileName));
    return const ApiSuccess(true);
  }

  /// JAN → what is found for it (the 品番 it belongs to).
  Map<String, PcFoundCode> codes = {};
  final codeRounds = <List<String>>[];

  /// What the stronger model finds (0259): 品番 → JAN, JAN → 品番, and what
  /// it was asked.
  Map<String, PcFoundJan> strongFound = {};
  Map<String, PcFoundCode> strongCodes = {};
  final strongFindRounds = <List<String>>[];
  final strongCodeRounds = <List<String>>[];

  @override
  Future<ApiResult<(Map<int, PcFoundCode>, List<int>)>> codesByJan(List<(int, String, String?, String?)> items, {bool strong = false}) async {
    (strong ? strongCodeRounds : codeRounds).add([for (final i in items) i.$2]);
    final codes = strong ? strongCodes : this.codes;
    final now = items.take(perRound).toList();
    return ApiSuccess((
      {
        for (final (i, jan, code, _) in now)
          i: () {
            final f = codes[jan];
            if (f == null) return const PcFoundCode(miss: 'not_found');
            final same = f.code != null && pcCodeKey(f.code) == pcCodeKey(code);
            return PcFoundCode(code: f.code, name: f.name, source: f.source ?? 'web', match: f.code == null ? null : (same ? 'same' : 'different'), miss: f.miss);
          }(),
      },
      [for (final (i, _, _, _) in items.skip(perRound)) i],
    ));
  }

  @override
  Future<ApiResult<(Map<int, PcFoundJan>, List<int>)>> findJans(List<(int, String, String?, String?)> items,
      {bool strong = false, Map<int, String> fileJans = const {}}) async {
    this.fileJans.add(fileJans);
    (strong ? strongFindRounds : findRounds).add([for (final i in items) i.$2]);
    final found = strong ? strongFound : this.found;
    final now = items.take(perRound).toList();
    return ApiSuccess((
      {for (final (i, code, _, _) in now) i: found[code] ?? const PcFoundJan(miss: 'not_found')},
      [for (final (i, _, _, _) in items.skip(perRound)) i],
    ));
  }

  @override
  Future<ApiResult<int>> takeFoundJan(int lineId) async {
    takenJans.add(lineId);
    return ApiSuccess(lineId);
  }

  /// 一時保存 (0276): order id → table; and the order lines put right.
  final wips = <int, Map<String, dynamic>>{};
  final fixedOrderLines = <(int, PcLine)>[];

  @override
  Future<ApiResult<bool>> saveOrderWip(int orderId, Map<String, dynamic> wip) async {
    wips[orderId] = wip;
    return const ApiSuccess(true);
  }

  @override
  Future<ApiResult<int>> fixOrderLine(int orderLineId, PcLine line) async {
    fixedOrderLines.add((orderLineId, line));
    return const ApiSuccess(1);
  }

  /// 0280: products added to a case after its order (case, lines).
  final addedCaseLines = <(int, List<PcLine>)>[];

  @override
  Future<ApiResult<List<int>>> addCaseLines(int caseId, List<PcLine> lines) async {
    addedCaseLines.add((caseId, lines));
    return ApiSuccess([for (var i = 0; i < lines.length; i++) 900 + i]);
  }

  /// 0277: the order lines edited (order id, lines, taken off), the orders
  /// taken back (id, reason) and put back; [removeOrderError] refuses.
  final editedOrderLines = <(int, List<Map<String, dynamic>>, List<int>)>[];
  final removedOrders = <(int, String?)>[];
  final restoredOrders = <int>[];
  String? removeOrderError;

  @override
  Future<ApiResult<(int, int, int)>> editOrderLines(int orderId, List<Map<String, dynamic>> lines, List<int> removed) async {
    editedOrderLines.add((orderId, lines, removed));
    final added = lines.where((e) => e['order_line_id'] == null).length;
    return ApiSuccess((lines.length - added, added, removed.length));
  }

  @override
  Future<ApiResult<bool>> removeOrder(int id, {String? reason}) async {
    if (removeOrderError != null) return ApiFailure(message: removeOrderError!);
    removedOrders.add((id, reason));
    return const ApiSuccess(true);
  }

  @override
  Future<ApiResult<bool>> restoreOrder(int id) async {
    restoredOrders.add(id);
    return const ApiSuccess(true);
  }

  /// The prices kept (0275), and what a search gives.
  final recordedPrices = <Map<String, dynamic>>[];
  List<PcSupplierPrice> prices = [];
  final priceQueries = <(String, int)>[];

  @override
  Future<ApiResult<int>> recordPrices(Map<String, dynamic> p) async {
    recordedPrices.add(p);
    return ApiSuccess((p['lines'] as List).length);
  }

  @override
  Future<ApiResult<List<PcSupplierPrice>>> findPrices(String q, {int history = 2}) async {
    priceQueries.add((q, history));
    return ApiSuccess([
      for (final x in prices) PcSupplierPrice(supplierName: x.supplierName, jan: x.jan, code: x.code, maker: x.maker, name: x.name,
          history: x.history.take(history + 1).toList(), total: x.total),
    ]);
  }

  /// What a person settled, kept in the knowledge: (品番, JAN).
  final confirmedKnowledge = <(String, String)>[];

  @override
  Future<ApiResult<int>> knowledgeConfirm(String code, String jan, {String? maker, String? name}) async {
    confirmedKnowledge.add((code, jan));
    return ApiSuccess(confirmedKnowledge.length);
  }

  @override
  Future<ApiResult<List<String?>>> englishNames(List<String> names) async {
    askedEnglish.addAll(names);
    return ApiSuccess([for (final n in names) 'EN $n']);
  }

  @override
  Future<ApiResult<int>> setNamesEn(Map<int, String?> names) async {
    namesEn.addAll(names);
    return ApiSuccess(names.length);
  }

  @override
  Future<ApiResult<bool>> setClosed(int id, bool closed) async => const ApiSuccess(true);

  @override
  Future<ApiResult<int>> reorder(int id, {DateTime? wishDate}) async {
    reordered.add(id);
    return const ApiSuccess(100);
  }

  @override
  Future<ApiResult<PcRead>> read(PcStepKind kind, String fileName, Uint8List bytes,
      {List<PcLine> expect = const [], String? job, String? sheet}) async {
    expected.add(expect);
    jobs.add(job);
    readNames.add(fileName);
    if (readDelay != null) await readDelay!;
    return ApiSuccess(readResult);
  }

  /// The case's lines each reading was given to match to.
  final expected = <List<PcLine>>[];
  final jobs = <String?>[];

  /// The name of each file read.
  final readNames = <String>[];

  /// Held until completed, to see the reading window while it waits.
  Future<void>? readDelay;
  List<PcProgressLine> progressLines = const [];

  @override
  Future<ApiResult<List<PcProgressLine>>> progress(String job) async => ApiSuccess(progressLines);

  List<PcOverviewLine> overviewLines = const [];
  final overviewAsked = <int?>[];

  @override
  Future<ApiResult<List<PcOverviewLine>>> overview({int? orderId, int? caseId, int? warehouseId, String? classCode}) async {
    overviewAsked.add(orderId);
    return ApiSuccess([for (final x in overviewLines) if (orderId == null || x.orderId == orderId) x]);
  }

  final alertActs = <(List<PcAlert>, String, DateTime?, String?)>[];

  @override
  Future<ApiResult<int>> alertAct(List<PcAlert> items, String action, {DateTime? until, String? note}) async {
    alertActs.add((items, action, until, note));
    return ApiSuccess(items.length);
  }

  List<PcAlertAction> actionList = const [];

  @override
  Future<ApiResult<List<PcAlertAction>>> alertActions(int caseId) async => ApiSuccess(actionList);

  List<PcPrepLine> prep = const [];

  @override
  Future<ApiResult<List<PcPrepLine>>> orderPrep(int orderId) async => ApiSuccess(prep);

  List<PcNotice> noticeList = const [];
  final noticesRead = <int>[];

  @override
  Future<ApiResult<List<PcNotice>>> notices() async => ApiSuccess(noticeList);

  @override
  Future<ApiResult<bool>> noticeRead(int id) async {
    noticesRead.add(id);
    return const ApiSuccess(true);
  }

  @override
  Future<ApiResult<List<PcStockLine>>> stock({int? warehouseId, String? classCode, int? except}) async =>
      ApiSuccess(stockLines);

  @override
  Future<ApiResult<List<PcShipment>>> shipments() async => ApiSuccess(shipmentList);

  List<PcTaxPurchase> taxRows = const [];
  (DateTime, DateTime)? taxAsked;

  @override
  Future<ApiResult<List<PcTaxPurchase>>> taxPurchases(DateTime from, DateTime to) async {
    taxAsked = (from, to);
    return ApiSuccess(taxRows);
  }


  @override
  Future<ApiResult<PcShipment>> shipment(int id) async {
    final s = shipmentList.where((s) => s.id == id).firstOrNull;
    return s == null ? const ApiFailure(message: 'not found') : ApiSuccess(s);
  }

  @override
  Future<ApiResult<int>> saveShipment(Map<String, dynamic> shipment) async {
    savedShipments.add(shipment);
    // 7 for the first new one, then 8, 9 …
    return ApiSuccess((shipment['id'] as int?) ?? 6 + savedShipments.where((x) => x['id'] == null).length);
  }

  final invoicePricesSet = <(int, Map<int, double?>)>[];

  @override
  Future<ApiResult<bool>> setInvoicePrices(int shipmentId, Map<int, double?> prices) async {
    invoicePricesSet.add((shipmentId, prices));
    return const ApiSuccess(true);
  }

  @override
  Future<ApiResult<bool>> ship(int id, {DateTime? day}) async {
    shipped.add((id, day));
    return const ApiSuccess(true);
  }

  @override
  Future<ApiResult<bool>> cancelShipment(int id) async => const ApiSuccess(true);

  PcInvoiceTerms invoiceDefaultsStored = const PcInvoiceTerms();

  @override
  Future<ApiResult<PcInvoiceTerms>> invoiceDefaults() async => ApiSuccess(invoiceDefaultsStored);

  @override
  Future<ApiResult<bool>> saveInvoiceDefaults(PcInvoiceTerms terms) async {
    invoiceDefaultsStored = terms;
    return const ApiSuccess(true);
  }

  @override
  Future<ApiResult<List<PcOrderRow>>> orders(PcFilter filter) async {
    listed.add(filter);
    return ApiSuccess(orderRows);
  }

  @override
  Future<ApiResult<PcOrder>> order(int id) async {
    final o = orderList.where((o) => o.id == id).firstOrNull;
    return o == null ? const ApiFailure(message: 'not found') : ApiSuccess(o);
  }

  /// Orders started (作成中, 0265): title; and those put away.
  final startedOrders = <String?>[];
  final closedDrafts = <int>[];

  @override
  Future<ApiResult<(int, String)>> startOrder({String? title, String? classCode, int? warehouseId, DateTime? wishDate}) async {
    startedOrders.add(title);
    return const ApiSuccess((88, 'OD-000088'));
  }

  /// The settings (0271), and those saved.
  (int, int) settingsStored = (35, 7);

  @override
  Future<ApiResult<(int, int)>> settings() async => ApiSuccess(settingsStored);

  @override
  Future<ApiResult<bool>> saveSettings({int? dueDays, int? warnDays}) async {
    settingsStored = (dueDays ?? settingsStored.$1, warnDays ?? settingsStored.$2);
    return const ApiSuccess(true);
  }

  /// What undelivered gives (0269).
  List<PcUndeliveredLine> undeliveredLines = const [];

  @override
  Future<ApiResult<List<PcUndeliveredLine>>> undelivered() async => ApiSuccess(undeliveredLines);

  /// What deliverySearch was asked for (0316); it looks through
  /// [undeliveredLines] as the database does.
  final deliverySearches = <(String, PcDeliveryFilter)>[];

  @override
  Future<ApiResult<PcDeliverySearch>> deliverySearch({String q = '', PcDeliveryFilter filter = PcDeliveryFilter.open}) async {
    deliverySearches.add((q, filter));
    final found = [
      for (final x in undeliveredLines)
        if (q.split(' ').every((w) => [x.line.productCode, x.line.name, x.supplierName, x.orderNo].join(' ').contains(w))) x,
    ];
    bool has(PcUndeliveredLine x, PcDeliveryFilter f) => switch (f) {
          PcDeliveryFilter.open => x.state == PcCameState.open,
          PcDeliveryFilter.past => x.state == PcCameState.open && x.due != null && !DateTime.now().isBefore(x.due!),
          PcDeliveryFilter.later => x.state == PcCameState.later,
          PcDeliveryFilter.cancelled => (x.line.cancelled ?? 0) > 0,
          PcDeliveryFilter.all => true,
        };
    return ApiSuccess(PcDeliverySearch(
      rows: [for (final x in found) if (has(x, filter)) x],
      counts: {for (final f in PcDeliveryFilter.values) f: found.where((x) => has(x, f)).length},
    ));
  }

  /// 入荷 (0293): the plan given for each line asked (by its key), what was
  /// asked, the papers kept and the guesses set right.
  Map<int, PcReceiptPlan> receiptPlans = {};

  /// A plan by what is asked (the line, the kind), before [receiptPlans].
  PcReceiptPlan? Function(Map<String, dynamic> line, String kind)? planBy;
  final plannedReceipts = <(int?, List<Map<String, dynamic>>)>[];
  final plannedKinds = <String>[];

  /// 不足の書類 (0331): what is missing; what was asked, agreed, put in.
  final plannedCounts = <(DateTime?, String)>[];
  List<PcNeed> needRows = [];
  List<PcNeedLine> needLineRows = [];
  final needActs = <(List<String>, String, DateTime?, String?)>[];
  final receiptFiles = <(int, String)>[];
  final receiptProofs = <(int, bool)>[];

  @override
  Future<ApiResult<List<PcNeed>>> needs() async => ApiSuccess(needRows);

  @override
  Future<ApiResult<List<PcNeedLine>>> needLines(List<String> needs) async =>
      ApiSuccess([for (final x in needLineRows) if (needs.contains(x.need)) x]);

  @override
  Future<ApiResult<int>> needAct(List<String> needs, String action, {DateTime? until, String? note}) async {
    needActs.add((needs, action, until, note));
    return ApiSuccess(needs.length);
  }

  @override
  Future<ApiResult<bool>> receiptFile(int receiptId, String fileName, Uint8List bytes) async {
    receiptFiles.add((receiptId, fileName));
    return const ApiSuccess(true);
  }

  @override
  Future<ApiResult<bool>> receiptProof(int allocId, bool proof) async {
    receiptProofs.add((allocId, proof));
    return const ApiSuccess(true);
  }
  final savedReceipts = <Map<String, dynamic>>[];
  final receiptMoves = <Map<String, dynamic>>[];
  List<PcReceipt> receiptRows = [];
  PcReceipt? receiptDetail;

  @override
  Future<ApiResult<List<PcReceiptPlan>>> receiptPlan(int? supplierId, List<Map<String, dynamic>> lines,
      {String kind = 'delivery', DateTime? docDate, String count = 'auto'}) async {
    plannedCounts.add((docDate, count));
    plannedReceipts.add((supplierId, lines));
    plannedKinds.add(kind);
    return ApiSuccess([
      for (final l in lines)
        planBy?.call(l, kind) ??
        receiptPlans[l['key'] as int] ??
            PcReceiptPlan(key: l['key'] as int, over: (l['qty'] as int?) ?? 0, state: PcReceiptState.unknown),
    ]);
  }

  @override
  Future<ApiResult<int>> receiptSave(Map<String, dynamic> p, {String? fileName, Uint8List? bytes}) async {
    savedReceipts.add({...p, 'file_name': fileName});
    return const ApiSuccess(7);
  }

  @override
  Future<ApiResult<bool>> receiptMove(Map<String, dynamic> p) async {
    receiptMoves.add(p);
    return const ApiSuccess(true);
  }

  PcReceiptTargets targets = const PcReceiptTargets();
  final receiptSeens = <Map<String, dynamic>>[];
  PcIrregular irregularNow = const PcIrregular();
  PcIntegrity integrityNow = const PcIntegrity();

  @override
  Future<ApiResult<PcReceiptTargets>> receiptTargets(int lineId) async => ApiSuccess(targets);

  @override
  Future<ApiResult<int>> receiptSeen(Map<String, dynamic> p) async {
    receiptSeens.add(p);
    return const ApiSuccess(1);
  }

  @override
  Future<ApiResult<PcIrregular>> irregular() async => ApiSuccess(irregularNow);

  @override
  Future<ApiResult<PcIntegrity>> integrity() async => ApiSuccess(integrityNow);

  @override
  Future<ApiResult<List<PcReceipt>>> receipts({int? supplierId}) async => ApiSuccess(receiptRows);

  @override
  Future<ApiResult<PcReceipt>> receipt(int id) async =>
      receiptDetail == null ? const ApiFailure(message: 'not found') : ApiSuccess(receiptDetail!);

  /// 請求書 (0294): the bills kept, heads set, lines moved, the list, what
  /// is not billed yet.
  final savedBills = <Map<String, dynamic>>[];
  final billUpdates = <Map<String, dynamic>>[];
  final billMoves = <Map<String, dynamic>>[];
  List<PcReceipt> billRows = [];
  List<PcUnbilled> unbilledLines = [];

  @override
  Future<ApiResult<int>> billSave(Map<String, dynamic> p, {String? fileName, Uint8List? bytes}) async {
    savedBills.add({...p, 'file_name': fileName});
    return const ApiSuccess(9);
  }

  @override
  Future<ApiResult<bool>> billUpdate(Map<String, dynamic> p, {String? paymentName, Uint8List? paymentBytes}) async {
    billUpdates.add({...p, if (paymentName != null) 'payment_file_name': paymentName});
    return const ApiSuccess(true);
  }

  /// お金の流れ (0314): what pc_money_flow gives; what was kept, set, called off.
  PcMoneyFlow flow = const PcMoneyFlow();
  final savedTransfers = <Map<String, dynamic>>[];
  final transferItemsSet = <(int, List<Map<String, dynamic>>)>[];
  final voidedTransfers = <int>[];

  @override
  Future<ApiResult<PcMoneyFlow>> moneyFlow({int? supplierId}) async => ApiSuccess(flow);

  @override
  Future<ApiResult<int>> transferSave(Map<String, dynamic> p, {String? fileName, Uint8List? bytes}) async {
    savedTransfers.add({...p, if (fileName != null) 'file_name': fileName});
    return ApiSuccess(savedTransfers.length);
  }

  @override
  Future<ApiResult<bool>> transferItems(int id, List<Map<String, dynamic>> items) async {
    transferItemsSet.add((id, items));
    return const ApiSuccess(true);
  }

  @override
  Future<ApiResult<bool>> transferVoid(int id) async {
    voidedTransfers.add(id);
    return const ApiSuccess(true);
  }

  @override
  Future<ApiResult<bool>> billMove(Map<String, dynamic> p) async {
    billMoves.add(p);
    return const ApiSuccess(true);
  }

  @override
  Future<ApiResult<List<PcReceipt>>> bills({int? supplierId}) async => ApiSuccess(billRows);

  /// 二重払い (0298): what pc_double_pays gives.
  List<PcDoublePay> doublePayList = [];

  @override
  Future<ApiResult<List<PcDoublePay>>> doublePays({int? supplierId, int? billId, bool withOk = false}) async {
    checksAsked.add(billId);
    return ApiSuccess([
      for (final d in doublePayList)
        if ((supplierId == null || d.supplierId == supplierId) && (billId == null || d.involves(billId)) && (withOk || !setAside.contains(d)))
          d,
    ]);
  }

  /// The bills the check was asked about (null: all) (0303).
  final checksAsked = <int?>[];

  /// The findings set aside as right.
  final setAside = <PcDoublePay>[];

  @override
  Future<ApiResult<bool>> payCheckOk(PcDoublePay d, {bool ok = true, String? note}) async {
    ok ? setAside.add(d) : setAside.remove(d);
    return const ApiSuccess(true);
  }

  /// Each finding's 資料 (0304): its report by the finding's tag; null: none.
  final payReportsOf = <String, PcPayReport>{};

  /// The 資料 claimed, and those said made (tag, file name, bytes) or not.
  final reportClaims = <String>[];
  final reportsDone = <(int, String?, Uint8List?, String?)>[];

  /// The ids claims give; none: not to be made now.
  bool claimGives = true;

  String _tag(PcDoublePay d) => '${d.kindName}-${d.first.id}-${d.second.id}';

  @override
  Future<ApiResult<List<PcPayReportRow>>> payReports() async => ApiSuccess([
        for (final d in doublePayList)
          if (!setAside.contains(d)) PcPayReportRow(finding: d, report: payReportsOf[_tag(d)]),
      ]);

  @override
  Future<ApiResult<({int id, String folder})?>> payReportClaim(PcDoublePay d, {bool again = false}) async {
    reportClaims.add('${_tag(d)}${again ? ' again' : ''}');
    // As the server: not one made, being made, or failed (unless asked again).
    final had = payReportsOf[_tag(d)];
    if (!claimGives ||
        (had != null && had.current && !had.stale && (had.state != PcPayReportState.failed || !again))) {
      return const ApiSuccess(null);
    }
    final id = 100 + reportClaims.length;
    payReportsOf[_tag(d)] = PcPayReport(id: id, state: PcPayReportState.making);
    _claimed[id] = _tag(d);
    return ApiSuccess((id: id, folder: 'w$id'));
  }

  final _claimed = <int, String>{};

  @override
  Future<ApiResult<bool>> payReportDone(int id, {String? folder, String? fileName, Uint8List? bytes, String? error}) async {
    reportsDone.add((id, fileName, bytes, error));
    final tag = _claimed[id];
    if (tag != null) {
      payReportsOf[tag] = bytes == null
          ? PcPayReport(id: id, state: PcPayReportState.failed, error: error)
          : PcPayReport(id: id, state: PcPayReportState.ready, path: '$folder/dbl.pdf', fileName: fileName, size: bytes.length,
              finishedAt: DateTime(2026, 11, 20, 9, 30));
      if (bytes != null) files['$folder/dbl.pdf'] = bytes;
    }
    return const ApiSuccess(true);
  }

  @override
  Future<ApiResult<List<PcUnbilled>>> unbilled(int supplierId) async => ApiSuccess(unbilledLines);

  final orderCodesSet = <(int, String)>[];

  @override
  Future<ApiResult<bool>> setCaseOrderCode(int caseId, String code) async {
    orderCodesSet.add((caseId, code));
    return const ApiSuccess(true);
  }

  /// What orderChanges gives (0268).
  List<Map<String, dynamic>> changes = const [];

  @override
  Future<ApiResult<List<Map<String, dynamic>>>> orderChanges(int id) async => ApiSuccess(changes);

  /// Cancellations (0266): case, (line, count), note.
  final cancelled = <(int, List<(int, int)>, String?)>[];

  @override
  Future<ApiResult<int>> cancelLines(int caseId, List<(int, int)> lines, {String? note}) async {
    cancelled.add((caseId, lines, note));
    return ApiSuccess(lines.length);
  }

  @override
  Future<ApiResult<bool>> closeDraftOrder(int id) async {
    closedDrafts.add(id);
    return const ApiSuccess(true);
  }

  @override
  Future<ApiResult<int>> createOrder(PcOrderDraft draft) async {
    createdOrders.add(draft);
    return const ApiSuccess(77);
  }

  @override
  Future<ApiResult<int>> addSupplier(int orderId, int? supplierId, String supplierName, {List<int>? orderLineIds, DateTime? at}) async {
    addedSuppliers.add((orderId, supplierId, supplierName, orderLineIds));
    return const ApiSuccess(55);
  }

  @override
  Future<ApiResult<bool>> updateOrder(int id, PcDraft header) async => const ApiSuccess(true);

  @override
  Future<ApiResult<bool>> setOrderClosed(int id, bool closed) async => const ApiSuccess(true);

  @override
  Future<ApiResult<int>> reorderOrder(int id, {DateTime? wishDate}) async {
    orderReorders.add(id);
    return const ApiSuccess(78);
  }

  /// The slot each kept document was given (null: the first).
  final docSlots = <int?>[];

  @override
  Future<ApiResult<PcDocAdded>> addDoc(PcDocOwner owner, String kind, String fileName, Uint8List bytes, {String? title, int? slot}) async {
    docs.add((owner, kind, fileName));
    docSlots.add(slot);
    return ApiSuccess((id: 900 + docs.length, version: docs.length, label: 'OD-000001-${docs.length.toString().padLeft(3, '0')}'));
  }

  /// The 作業用の書類 made (0261): file name, kind.
  final workDocs = <(String, String)>[];

  @override
  Future<ApiResult<PcDoc>> addWorkDoc(String fileName, Uint8List bytes, {String kind = 'order_sheet', String? title}) async {
    workDocs.add((fileName, kind));
    final doc = PcDoc(id: 950 + workDocs.length, kind: kind, version: 1, fileName: fileName, path: 'w${workDocs.length}/$fileName',
        at: DateTime(2026, 12, 10), title: title);
    docRows = [...docRows, PcDocRow(doc)];
    return ApiSuccess(doc);
  }

  /// What officeStatus answers.
  PcOfficeStatus officeState = (configured: true, server: 'https://office.example.test', ok: true);

  /// Shipments linked to the packing proposal they were made from.
  final packingLinks = <(int, int)>[];

  @override
  Future<ApiResult<bool>> linkShipmentPacking(int shipmentId, int proposalId) async {
    packingLinks.add((shipmentId, proposalId));
    return const ApiSuccess(true);
  }

  /// 注文AI: the questions asked, and the answer given.
  final askQuestions = <String>[];
  PcAsk askReply = const PcAsk();

  /// Cartons known (0289), those put in by hand, the pallet settings.
  Map<String, PcCarton> cartons = {};
  final cartonsLearnt = <Map<String, dynamic>>[];
  PcPalletSettings pallet = const PcPalletSettings();

  @override
  Future<ApiResult<Map<String, PcCarton>>> cartonFacts(List<String> codes) async =>
      ApiSuccess({for (final c in codes) if (cartons[c] != null) c: cartons[c]!});

  Map<String, PcPenInk> inkOf = const {};
  final inksSet = <Map<String, String>>[];

  @override
  Future<ApiResult<Map<String, PcPenInk>>> inks(List<({String code, String? name, String? nameEn})> items) async => ApiSuccess(inkOf);

  @override
  Future<ApiResult<int>> setInks(Map<String, String> inks) async {
    inksSet.add(inks);
    inkOf = {
      ...inkOf,
      for (final e in inks.entries) e.key: PcPenInk(applies: true, need: inkOf[e.key]?.need ?? true, ink: e.value, how: 'hand'),
    };
    return ApiSuccess(inks.length);
  }

  final cartonsRecorded = <(String, List<Map<String, dynamic>>)>[];

  @override
  Future<ApiResult<int>> cartonRecord(String ref, List<Map<String, dynamic>> items) async {
    cartonsRecorded.add((ref, items));
    return ApiSuccess(items.length);
  }

  @override
  Future<ApiResult<int>> cartonLearn(List<Map<String, dynamic>> items) async {
    cartonsLearnt.addAll(items);
    return ApiSuccess(items.length);
  }

  /// What the AI was asked to look for, and what it then knows.
  final cartonsAsked = <String>[];
  Map<String, PcCarton> cartonsFound = {};
  Map<String, PcCarton> cartonsEstimated = {};

  @override
  Future<ApiResult<PcCartonLookup>> cartonLookup(List<({String code, String? maker, String? name})> items) async {
    cartonsAsked.addAll(items.map((i) => i.code));
    cartons = {...cartons, ...cartonsFound, ...cartonsEstimated};
    return ApiSuccess((found: cartonsFound.length, estimated: cartonsEstimated.length));
  }

  @override
  Future<ApiResult<PcPalletSettings>> palletSettings() async => ApiSuccess(pallet);

  @override
  Future<ApiResult<PcPalletSettings>> savePalletSettings(PcPalletSettings s) async {
    pallet = s;
    return ApiSuccess(s);
  }

  /// 0317: the kinds of carton registered; those saved (and if still used).
  List<PcCartonType> cartonKinds = [];
  final cartonKindsSaved = <(PcCartonType, bool)>[];

  @override
  Future<ApiResult<List<PcCartonType>>> cartonTypes() async => ApiSuccess(cartonKinds);

  @override
  Future<ApiResult<bool>> saveCartonType(PcCartonType t, {bool active = true}) async {
    cartonKindsSaved.add((t, active));
    return const ApiSuccess(true);
  }

  /// The 品番・注文日 set by hand with each question (0286).
  final askFilters = <(List<String>, DateTime?, DateTime?)>[];
  final askStates = <String?>[];

  @override
  Future<ApiResult<PcAsk>> askOrders(String question,
      {List<String> codes = const [], DateTime? from, DateTime? to, String? state}) async {
    askQuestions.add(question);
    askStates.add(state);
    askFilters.add((codes, from, to));
    return ApiSuccess(askReply);
  }

  @override
  Future<ApiResult<PcOfficeStatus>> officeStatus() async => ApiSuccess(officeState);

  /// What supplierGuess answers; what was asked, added, learnt.
  PcSupplierGuess guess = const PcSupplierGuess();
  final guessed = <(String?, String?)>[];
  final addedSuppliers2 = <(String, String?)>[];
  final learnt = <(int, String)>[];

  @override
  Future<ApiResult<PcSupplierGuess>> supplierGuess(String? fileName, String? supplierText,
      {List<String> codes = const [], List<String> jans = const []}) async {
    guessed.add((fileName, supplierText));
    guessedCodes.add(codes);
    return ApiSuccess(guess);
  }

  /// The 品番 each guess was given.
  final guessedCodes = <List<String>>[];

  /// Suppliers registered by themselves (name, short name, file).
  final autoAdded = <(String, String?, String?)>[];

  @override
  Future<ApiResult<int>> supplierAdd(String name, {String? alias, bool auto = false, String? fileName}) async {
    addedSuppliers2.add((name, alias));
    if (auto) autoAdded.add((name, alias, fileName));
    return const ApiSuccess(44);
  }

  /// The suppliers' screen (0306): what it shows, and what was asked of it.
  List<PcSupplierRow> supplierRows = const [];
  List<PcSupplierChange> supplierChanges = const [];
  List<PcSupplierOrder> supplierOrderRows = const [];
  final merges = <(int, int)>[];
  final splits = <(int, String?, List<int>, List<String>)>[];
  final undone = <int>[];

  @override
  Future<ApiResult<List<PcSupplierRow>>> supplierOverview() async => ApiSuccess(supplierRows);

  @override
  Future<ApiResult<List<PcSupplierChange>>> supplierHistory({int? supplierId}) async => ApiSuccess(supplierChanges);

  @override
  Future<ApiResult<List<PcSupplierOrder>>> supplierOrders(int supplierId) async => ApiSuccess(supplierOrderRows);

  @override
  Future<ApiResult<int>> supplierMerge(int fromId, int intoId, {String? note}) async {
    merges.add((fromId, intoId));
    return const ApiSuccess(1);
  }

  @override
  Future<ApiResult<int>> supplierSplit(int supplierId,
      {String? name, int? intoId, List<int> orderIds = const [], List<int> caseIds = const [], List<String> aliases = const [], String? note}) async {
    splits.add((supplierId, name, orderIds, aliases));
    return const ApiSuccess(77);
  }

  @override
  Future<ApiResult<int>> supplierUndo(int changeId) async {
    undone.add(changeId);
    return const ApiSuccess(3);
  }

  final regNos = <(int, String?)>[];

  @override
  Future<ApiResult<bool>> supplierRegNo(int supplierId, String? no) async {
    regNos.add((supplierId, no));
    return const ApiSuccess(true);
  }

  @override
  Future<ApiResult<bool>> supplierLearn(int supplierId, String alias) async {
    learnt.add((supplierId, alias));
    return const ApiSuccess(true);
  }

  /// Steps skipped (case, kind, note); [afterSkip] gives the case as it is
  /// after (to answer get with).
  final skipped = <(int, PcStepKind, String?)>[];
  PcCase Function(PcCase c, PcStepKind k)? afterSkip;

  @override
  Future<ApiResult<int>> skipStep(int caseId, PcStepKind kind, {DateTime? at, String? note}) async {
    skipped.add((caseId, kind, note));
    if (afterSkip != null) cases = [for (final c in cases) c.id == caseId ? afterSkip!(c, kind) : c];
    return ApiSuccess(skipped.length);
  }

  /// What a 品番 search gives back (all of it, narrowed by the word), and
  /// what is known by exact 品番 or JAN.
  List<PcCodeHit> codeHits = const [];
  Map<String, PcCodeHit> codeKnown = const {};
  final codeAsked = <String>[];

  @override
  Future<ApiResult<List<PcCodeHit>>> photoGallery({String? maker, int limit = 60}) async => ApiSuccess(gallery);

  /// The products with a picture kept.
  List<PcCodeHit> gallery = const [];

  @override
  Future<ApiResult<List<PcCodeHit>>> codeSearch(String q, {String? maker, int limit = 30}) async {
    codeAsked.add(q);
    String key(String? s) => (s ?? '').toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
    return ApiSuccess([for (final h in codeHits) if (key(h.code).contains(key(q))) h]);
  }

  @override
  Future<ApiResult<Map<int, PcCodeHit>>> codeFill(List<(int, String?, String?, String?)> items) async => ApiSuccess({
        for (final (i, code, _, jan) in items)
          if (codeKnown[jan ?? ''] ?? codeKnown[code ?? ''] case final h?) i: h,
      });

  /// What the 書類 list gives back, and what it was asked.
  List<PcDocRow> docRows = const [];
  final docsAsked = <(String?, String?, bool)>[];

  @override
  Future<ApiResult<List<PcDocRow>>> docsList({String? kind, String? q, bool latest = true}) async {
    docsAsked.add((kind, q, latest));
    return ApiSuccess([
      for (final r in docRows)
        if ((kind == null || r.doc.kind == kind) &&
            (q == null || '${r.doc.fileName} ${r.orderNo} ${r.supplierName}'.toLowerCase().contains(q.toLowerCase())))
          r
    ]);
  }

  /// What office-editor gives back (null: not set up).
  (String, Map<String, dynamic>)? office;
  final officeAsked = <int>[];

  @override
  Future<ApiResult<(String, Map<String, dynamic>)>> officeConfig(int docId, {String lang = 'ja'}) async {
    officeAsked.add(docId);
    return office == null ? const ApiFailure(message: 'office_not_configured', statusCode: 503) : ApiSuccess(office!);
  }
}
