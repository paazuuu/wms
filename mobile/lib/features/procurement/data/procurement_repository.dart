import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_error_mapper.dart';
import '../../../core/api/api_result.dart';
import '../../../core/api/clients.dart';
import 'export_tax.dart' show PcTaxPurchase;
import '../domain/carton.dart';
import '../domain/money_flow.dart';
import '../domain/needs.dart';
import '../domain/receipt.dart';
import '../domain/order.dart';
import '../domain/order_ask.dart';
import '../domain/double_pay.dart';
import '../domain/procurement.dart';
import '../domain/supplier_admin.dart';
import 'file_rows.dart';

/// Which cases to list.
class PcFilter {
  const PcFilter({this.status = 'open', this.classCode, this.deliveredFrom, this.deliveredTo, this.q, this.supplierId});

  /// 'open' (all but closed), a status name, or null for all.
  final String? status;
  final String? classCode;
  final DateTime? deliveredFrom;
  final DateTime? deliveredTo;
  final String? q;
  final int? supplierId;

  Map<String, dynamic> toJson() => {
        'status': status,
        'class_code': classCode,
        'delivered_from': deliveredFrom == null ? null : _day(deliveredFrom!),
        'delivered_to': deliveredTo == null ? null : _day(deliveredTo!),
        'q': q,
        'supplier_id': supplierId,
      };

  @override
  bool operator ==(Object other) => other is PcFilter && jsonEncode(other.toJson()) == jsonEncode(toJson());

  @override
  int get hashCode => jsonEncode(toJson()).hashCode;
}

String _day(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// A new inquiry: to whom, for where, its 識別コード and first wish's day.
class PcDraft {
  const PcDraft({
    required this.lines,
    this.supplierId,
    this.supplierName,
    this.warehouseId,
    this.classCode,
    this.wishDate,
    this.title,
    this.note,
    this.fileName,
    this.at,
  });

  final List<PcLine> lines;

  /// When the inquiry went out (now when not given).
  final DateTime? at;
  final int? supplierId;
  final String? supplierName;
  final int? warehouseId;
  final String? classCode;
  final DateTime? wishDate;
  final String? title;
  final String? note;
  final String? fileName;

  Map<String, dynamic> toJson() => {
        'supplier_id': supplierId,
        'supplier_name': supplierName,
        'warehouse_id': warehouseId,
        'class_code': classCode,
        'wish_date': wishDate == null ? null : _day(wishDate!),
        'title': title,
        'note': note,
        'file_name': fileName,
        if (at != null) 'happened_at': at!.toUtc().toIso8601String(),
        'lines': [for (final l in lines) l.toStepJson(PcStepKind.inquiry)],
      };
}

/// A new order: what is wished, and the suppliers to ask (each for all the
/// lines, or for the line numbers given).
class PcOrderDraft {
  const PcOrderDraft({required this.lines, required this.suppliers, this.warehouseId, this.classCode, this.wishDate,
      this.title, this.note, this.fileName, this.at, this.supplierDetect, this.orderId});

  /// The order started before (作成中, 0265) that these lines fill; null: a
  /// new order.
  final int? orderId;

  final List<PcLine> lines;
  final List<(int?, String, List<int>?)> suppliers;
  final int? warehouseId;
  final String? classCode;
  final DateTime? wishDate;
  final String? title;
  final String? note;
  final String? fileName;
  final DateTime? at;

  /// How the suppliers were decided (found in the file, chosen or changed by
  /// a person), kept with the order (0251).
  final Map<String, dynamic>? supplierDetect;

  Map<String, dynamic> toJson() => {
        if (orderId != null) 'order_id': orderId,
        'warehouse_id': warehouseId,
        if (supplierDetect != null) 'supplier_detect': supplierDetect,
        'class_code': classCode,
        'wish_date': wishDate == null ? null : _day(wishDate!),
        'title': title,
        'note': note,
        'file_name': fileName,
        if (at != null) 'happened_at': at!.toUtc().toIso8601String(),
        'lines': [for (final l in lines) l.toStepJson(PcStepKind.inquiry)],
        'suppliers': [
          for (final (id, name, nos) in suppliers) {'supplier_id': id, 'supplier_name': name, if (nos != null) 'line_nos': nos},
        ],
      };
}

/// A name a file may give for its supplier, and where it was seen:
/// file_name (its name) or file_content (read inside it).
typedef PcFoundName = ({String name, String source});

/// A supplier of the master a found name matches: how well (100 its name,
/// 95 a short name learnt, 80 one inside the other), by what, from where.
typedef PcSupplierMatch = ({int id, String name, int score, String via, String source, String found});

/// A supplier whose orders have [same] of the file's [total] 品番・JAN (0306).
typedef PcSupplierLike = ({int id, String name, int same, int total});

/// The suppliers a file may be from (0251): the names found, those matched,
/// the best, and those not known yet.
class PcSupplierGuess {
  const PcSupplierGuess({this.names = const [], this.matches = const [], this.best, this.unknown = const [], this.similar = const []});

  final List<PcFoundName> names;
  final List<PcSupplierMatch> matches;
  final PcSupplierMatch? best;
  final List<PcFoundName> unknown;

  /// The suppliers whose orders look like the file (0306): how many of its
  /// 品番・JAN they have, of how many.
  final List<PcSupplierLike> similar;

  /// The name to register a file's supplier by, when none matched: the full
  /// name read inside the file, else the one in the file's name. (name,
  /// short name).
  (String, String?)? get newName {
    if (best != null || unknown.isEmpty) return null;
    final inName = unknown.where((u) => u.source == 'file_name').firstOrNull?.name;
    final inside = unknown.where((u) => u.source == 'file_content').firstOrNull?.name;
    final name = inside ?? inName!;
    return (name, inName != null && inName != name ? inName : null);
  }

  static PcFoundName _name(Map j) => (name: '${j['name'] ?? ''}', source: '${j['source'] ?? 'file_name'}');
  static PcSupplierMatch _match(Map j) => (
        id: (j['id'] as num).toInt(),
        name: '${j['name'] ?? ''}',
        score: (j['score'] as num?)?.toInt() ?? 0,
        via: '${j['via'] ?? ''}',
        source: '${j['source'] ?? ''}',
        found: '${j['found'] ?? ''}',
      );

  factory PcSupplierGuess.fromJson(Map<String, dynamic> j) => PcSupplierGuess(
        names: [for (final e in (j['names'] is List ? j['names'] as List : const [])) if (e is Map) _name(e)],
        matches: [for (final e in (j['matches'] is List ? j['matches'] as List : const [])) if (e is Map && e['id'] != null) _match(e)],
        best: j['best'] is Map && (j['best'] as Map)['id'] != null ? _match(j['best'] as Map) : null,
        unknown: [for (final e in (j['unknown'] is List ? j['unknown'] as List : const [])) if (e is Map) _name(e)],
        similar: [
          for (final e in (j['similar'] is List ? j['similar'] as List : const []))
            if (e is Map && e['id'] != null)
              (
                id: (e['id'] as num).toInt(),
                name: '${e['name'] ?? ''}',
                same: (e['same'] as num?)?.toInt() ?? 0,
                total: (e['total'] as num?)?.toInt() ?? 0,
              ),
        ],
      );

  Map<String, dynamic> toJson() => {
        'names': [for (final n in names) {'name': n.name, 'source': n.source}],
        'matches': [for (final m in matches) {'id': m.id, 'name': m.name, 'score': m.score, 'via': m.via, 'source': m.source}],
        'unknown': [for (final n in unknown) {'name': n.name, 'source': n.source}],
        if (similar.isNotEmpty) 'similar': [for (final x in similar) {'id': x.id, 'name': x.name, 'same': x.same, 'total': x.total}],
      };
}

/// What a document belongs to: an order, one of its cases, or a shipment.
class PcDocOwner {
  const PcDocOwner.order(int this.orderId) : caseId = null, shipmentId = null;
  const PcDocOwner.pcCase(int this.caseId) : orderId = null, shipmentId = null;
  const PcDocOwner.shipment(int this.shipmentId) : orderId = null, caseId = null;

  final int? orderId;
  final int? caseId;
  final int? shipmentId;

  /// Its folder in procurement-files.
  String get folder => caseId != null ? '$caseId' : (shipmentId != null ? 's$shipmentId' : 'o$orderId');
}

/// The ONLYOFFICE editor: set up (its place and secret), where, answering.

typedef PcOfficeStatus = ({bool configured, String? server, bool ok});

/// A document just kept: its id and version.
typedef PcDocAdded = ({int id, int version, String? label});

abstract class ProcurementRepository {
  /// The products with a picture kept, newest first, as search hits (0308).
  Future<ApiResult<List<PcCodeHit>>> photoGallery({String? maker, int limit = 60});

  Future<ApiResult<List<PcOrderRow>>> orders(PcFilter filter);
  Future<ApiResult<PcOrder>> order(int id);

  Future<ApiResult<int>> createOrder(PcOrderDraft draft);

  /// An order made first, nothing in it yet (作成中, 0265): its id and number.
  Future<ApiResult<(int, String)>> startOrder({String? title, String? classCode, int? warehouseId, DateTime? wishDate});

  /// An order 作成中 with nothing in it put away; its documents stay.
  Future<ApiResult<bool>> closeDraftOrder(int id);

  /// What did not come cancelled (0266): (line, count) of one case, taken
  /// off their 確定数 and kept in 修正履歴 with [note]. The lines done.
  Future<ApiResult<int>> cancelLines(int caseId, List<(int, int)> lines, {String? note});

  /// Products added to one supplier's case after its order was decided
  /// (0280), tied to the order: the new lines' ids.
  Future<ApiResult<List<int>>> addCaseLines(int caseId, List<PcLine> lines);

  /// The settings a system administrator sets (0271): (due days, red days).
  Future<ApiResult<(int, int)>> settings();
  Future<ApiResult<bool>> saveSettings({int? dueDays, int? warnDays});

  /// The products ordered and not all delivered, across the open orders
  /// (0269), the soonest due first.
  Future<ApiResult<List<PcUndeliveredLine>>> undelivered();

  /// What was ordered and what came of it (0316), those with all the words
  /// of [q], shown by [filter].
  Future<ApiResult<PcDeliverySearch>> deliverySearch({String q = '', PcDeliveryFilter filter = PcDeliveryFilter.open});

  /// 入荷は仕入先ごと (0293): for the lines of a supplier's delivery note
  /// ({key, product_code, jan_code, qty, order_date, class_code}), the order
  /// lines each fills — sure, or a guess (目星) — and what is left over.
  /// [docDate]: the paper's own day; [count] (0331): 'auto' — goods already
  /// counted with no paper are proved by it, not counted again — or, said by
  /// a person, all 'new' or all 'proof'.
  Future<ApiResult<List<PcReceiptPlan>>> receiptPlan(int? supplierId, List<Map<String, dynamic>> lines,
      {String kind = 'delivery', DateTime? docDate, String count = 'auto'});

  /// 不足の書類 (0331): every paper missing; the products of some; what a
  /// person did about them (ask, accept, reopen): how many.
  Future<ApiResult<List<PcNeed>>> needs();
  Future<ApiResult<List<PcNeedLine>>> needLines(List<String> needs);
  Future<ApiResult<int>> needAct(List<String> needs, String action, {DateTime? until, String? note});

  /// The file of a paper kept without one.
  Future<ApiResult<bool>> receiptFile(int receiptId, String fileName, Uint8List bytes);

  /// A part taken as new goods was counted before ([proof]), or the reverse.
  Future<ApiResult<bool>> receiptProof(int allocId, bool proof);

  /// The paper kept, its lines put on the orders as decided (each order's
  /// 納品 recorded); the file kept with it. Its id.
  Future<ApiResult<int>> receiptSave(Map<String, dynamic> p, {String? fileName, Uint8List? bytes});

  /// A guess set right: confirmed as it is ({alloc_id}), moved ({alloc_id,
  /// to_line_id, qty}) or what was left over put on an order
  /// ({receipt_line_id, to_line_id, qty}).
  Future<ApiResult<bool>> receiptMove(Map<String, dynamic> p);

  /// 予定外の入荷 (0330): where a paper's line can go; a line (or a whole
  /// paper) looked at ({receipt_line_id | receipt_id, note, undo}); what waits
  /// for a person; and each count set against the records it comes from.
  Future<ApiResult<PcReceiptTargets>> receiptTargets(int lineId);
  Future<ApiResult<int>> receiptSeen(Map<String, dynamic> p);
  Future<ApiResult<PcIrregular>> irregular();
  Future<ApiResult<PcIntegrity>> integrity();

  /// The papers that came in, newest first.
  Future<ApiResult<List<PcReceipt>>> receipts({int? supplierId});
  Future<ApiResult<PcReceipt>> receipt(int id);

  /// 請求書は仕入先ごと (0294): a bill kept, its lines put on the orders it
  /// bills (nothing counted as delivered), its amount and payment, each
  /// order's share. Its id.
  Future<ApiResult<int>> billSave(Map<String, dynamic> p, {String? fileName, Uint8List? bytes});

  /// A bill's head and its one payment set ({id, amount, due_on, paid_on,
  /// paid_amount, …}); the transfer slip kept with it.
  Future<ApiResult<bool>> billUpdate(Map<String, dynamic> p, {String? paymentName, Uint8List? paymentBytes});

  /// お金の流れ (0314): the transfers, the bills and the orders they are of.
  Future<ApiResult<PcMoneyFlow>> moneyFlow({int? supplierId});

  /// A transfer kept ({supplier_id, paid_on, amount, items: [{bill_id |
  /// invoice_id, amount}], again}), its slip with it; each bill is paid its
  /// part. Its id.
  Future<ApiResult<int>> transferSave(Map<String, dynamic> p, {String? fileName, Uint8List? bytes});

  /// What a transfer paid, set again; and a transfer called off.
  Future<ApiResult<bool>> transferItems(int id, List<Map<String, dynamic>> items);
  Future<ApiResult<bool>> transferVoid(int id);

  /// A bill's line set right (as [receiptMove]); the shares follow.
  Future<ApiResult<bool>> billMove(Map<String, dynamic> p);

  /// The supplier bills, newest first.
  Future<ApiResult<List<PcReceipt>>> bills({int? supplierId});

  /// 二重払いの検査 (0298, 0303): the bills paid twice (or about to be), of a
  /// supplier or of the papers of one bill; [withOk]: those set aside too.
  Future<ApiResult<List<PcDoublePay>>> doublePays({int? supplierId, int? billId, bool withOk = false});

  /// A finding set aside as right ([ok]), or brought back.
  Future<ApiResult<bool>> payCheckOk(PcDoublePay d, {bool ok = true, String? note});

  /// Each finding now open with its latest 資料 (0304).
  Future<ApiResult<List<PcPayReportRow>>> payReports();

  /// A finding's 資料 claimed to make it now: (id, folder), or null when it is
  /// made, being made, or not to be tried yet ([again]: a person asks).
  Future<ApiResult<({int id, String folder})?>> payReportClaim(PcDoublePay d, {bool again = false});

  /// A claimed 資料 made — put in its folder and said so — or, with [error],
  /// said not to be.
  Future<ApiResult<bool>> payReportDone(int id, {String? folder, String? fileName, Uint8List? bytes, String? error});

  /// The supplier's 注番 for a case set by hand ('' takes it off) (0296).
  Future<ApiResult<bool>> setCaseOrderCode(int caseId, String code);

  /// What came from a supplier and is not billed yet.
  Future<ApiResult<List<PcUnbilled>>> unbilled(int supplierId);

  /// Everything changed on an order, oldest first (0268): kept behind, for
  /// its records.
  Future<ApiResult<List<Map<String, dynamic>>>> orderChanges(int id);

  /// Another supplier asked for the order's lines (all, or those named). The case's id.
  Future<ApiResult<int>> addSupplier(int orderId, int? supplierId, String supplierName, {List<int>? orderLineIds, DateTime? at});
  Future<ApiResult<bool>> updateOrder(int id, PcDraft header);
  Future<ApiResult<bool>> setOrderClosed(int id, bool closed);
  Future<ApiResult<int>> reorderOrder(int id, {DateTime? wishDate});

  /// The ONLYOFFICE editor's signed settings for a document: (server, config).
  Future<ApiResult<(String, Map<String, dynamic>)>> officeConfig(int docId, {String lang = 'ja'});

  /// Whether the ONLYOFFICE editor is set up, where it is, and whether it
  /// answers.
  Future<ApiResult<PcOfficeStatus>> officeStatus();

  /// 注文AI (order-ask, 0281): a loose question about orders — a 品番, a
  /// JAN, a name, a month, a supplier — answered from the database, with
  /// the orders to go and look at.
  /// [codes], [from] and [to] (0286): 品番 and a 注文日 range set by hand,
  /// kept as they are; with them the question may be empty.
  ///
  /// The cartons known for [codes] (0289): 入数, size, the empty carton,
  /// packing — by 品番 (or one of its series).
  Future<ApiResult<Map<String, PcCarton>>> cartonFacts(List<String> codes);

  /// Cartons put in by hand at packing (0290): [{code, pcs, l, w, h,
  /// tare, packing}]; how many were kept.
  Future<ApiResult<int>> cartonLearn(List<Map<String, dynamic>> items);

  /// Cartons seen on a packing list ([ref], its file), kept by supplier
  /// (0319): [{code, supplier_id, supplier, pcs, l, w, h, kg, cartons}].
  Future<ApiResult<int>> cartonRecord(String ref, List<Map<String, dynamic>> items);

  /// The ink of pens, markers and refills by 品番 (0320), and putting it in.
  Future<ApiResult<Map<String, PcPenInk>>> inks(List<({String code, String? name, String? nameEn})> items);
  Future<ApiResult<int>> setInks(Map<String, String> inks);

  /// The outer cartons of [items] looked for on the web by the AI and
  /// learnt (0291): how many were found.
  Future<ApiResult<PcCartonLookup>> cartonLookup(List<({String code, String? maker, String? name})> items);

  /// The pallet and packing settings, and saving them (0290).
  Future<ApiResult<PcPalletSettings>> palletSettings();
  Future<ApiResult<PcPalletSettings>> savePalletSettings(PcPalletSettings s);

  /// The kinds of carton registered (0317), and keeping one ([active]
  /// false: no longer offered).
  Future<ApiResult<List<PcCartonType>>> cartonTypes();
  Future<ApiResult<bool>> saveCartonType(PcCartonType t, {bool active = true});

  /// [state] (0287/0288): asking 手配中, owed 未納, delivered 納品済み, stock
  /// 在庫（未出庫）, shipped 出庫済み; null for any.
  Future<ApiResult<PcAsk>> askOrders(String question,
      {List<String> codes = const [], DateTime? from, DateTime? to, String? state});

  /// The packing proposal a shipment was made from (0282).
  Future<ApiResult<bool>> linkShipmentPacking(int shipmentId, int proposalId);

  /// The suppliers a file may be from: by its name and the supplier read
  /// inside it (0251).
  ///
  /// [codes] and [jans] (the file's lines, 0306) find the suppliers whose
  /// orders look like the file.
  Future<ApiResult<PcSupplierGuess>> supplierGuess(String? fileName, String? supplierText,
      {List<String> codes = const [], List<String> jans = const []});

  /// A supplier registered by the name found (or the one there by it), [alias]
  /// kept as a short name it goes by. Its id. [auto] (0306): registered by
  /// itself from the file [fileName], marked so.
  Future<ApiResult<int>> supplierAdd(String name, {String? alias, bool auto = false, String? fileName});

  /// The suppliers with what is theirs, and those alike (0306).
  Future<ApiResult<List<PcSupplierRow>>> supplierOverview();

  /// The 統合・分離 done (of one supplier, or all), newest first.
  Future<ApiResult<List<PcSupplierChange>>> supplierHistory({int? supplierId});

  /// A supplier's orders, to choose those to move (分離).
  Future<ApiResult<List<PcSupplierOrder>>> supplierOrders(int supplierId);

  /// 統合: all of [fromId] moved to [intoId]. The record's id.
  Future<ApiResult<int>> supplierMerge(int fromId, int intoId, {String? note});

  /// 分離: the orders [orderIds] and short names [aliases] of [supplierId]
  /// moved to a new supplier [name] (or [intoId]). Its id.
  Future<ApiResult<int>> supplierSplit(int supplierId,
      {String? name, int? intoId, List<int> orderIds = const [], List<int> caseIds = const [], List<String> aliases = const [], String? note});

  /// 元に戻す: a 統合 or 分離 undone. How many rows went back.
  Future<ApiResult<int>> supplierUndo(int changeId);

  /// A short name learnt for a supplier (a person chose it for a file whose
  /// name said so).
  Future<ApiResult<bool>> supplierLearn(int supplierId, String alias);

  /// The supplier's 登録番号 set, or cleared with none (0312).
  Future<ApiResult<bool>> supplierRegNo(int supplierId, String? no);

  /// The documents: of one kind or all, narrowed by a word, only the newest
  /// version of each or every one.
  Future<ApiResult<List<PcDocRow>>> docsList({String? kind, String? q, bool latest = true});

  /// A document kept (uploaded, then recorded with its next version): its id
  /// and version.
  ///
  /// [slot] (0264, 1–10) keeps a document's versions apart from another of
  /// the same kind: the 商品台帳 (社内確認) is a 比較表 of its own.
  Future<ApiResult<PcDocAdded>> addDoc(PcDocOwner owner, String kind, String fileName, Uint8List bytes, {String? title, int? slot});

  /// A 作業用の書類 (0261): a sheet of no order yet — a new 発注表 to make in
  /// ONLYOFFICE, or a file from the computer to edit there — kept in its own
  /// folder of 書類. The document kept.
  Future<ApiResult<PcDoc>> addWorkDoc(String fileName, Uint8List bytes, {String kind = 'order_sheet', String? title});

  Future<ApiResult<PcDashboard>> dashboard();
  Future<ApiResult<List<PcAlert>>> alerts({int days = 35});
  Future<ApiResult<List<PcCase>>> list(PcFilter filter);
  Future<ApiResult<PcCase>> get(int id);
  Future<ApiResult<int>> create(PcDraft draft);
  Future<ApiResult<bool>> update(int id, PcDraft header);

  /// A step (answer, reply, confirm, delivery, note) with its lines. Its id.
  Future<ApiResult<int>> recordStep(int caseId, PcStepKind kind, List<PcLine> lines,
      {DateTime? at, String? note, String? fileName});

  /// A step passed without a file (0245): recorded with the counts carried
  /// on from the step before (請求・支払: paid, no invoice). Its id.
  Future<ApiResult<int>> skipStep(int caseId, PcStepKind kind, {DateTime? at, String? note});

  /// The file a step came in, kept with it.
  Future<ApiResult<bool>> attachFile(int caseId, int stepId, String fileName, Uint8List bytes);
  Future<ApiResult<Uint8List>> fileBytes(String path);

  /// 案件の通し番号 (0284): the number of each stored file in its order
  /// (OD-000037-012), given now to one that has none. {path: label}.
  Future<ApiResult<Map<String, String>>> fileLabels(List<String> paths);
  Future<ApiResult<int>> saveLine(int caseId, PcLine line, {bool removed = false, String? changeNote});
  Future<ApiResult<bool>> setClosed(int id, bool closed);
  Future<ApiResult<int>> reorder(int id, {DateTime? wishDate});

  /// A step's document read into lines (Excel rows here, a PDF by the AI).
  /// [expect]: the case's lines, for the AI to match each line read to one
  /// of them (0253) — quicker, and nothing to look up for those.
  Future<ApiResult<PcRead>> read(PcStepKind kind, String fileName, Uint8List bytes,
      {List<PcLine> expect = const [], String? job, String? sheet});

  /// What reading [job] has done so far (0256): its steps, oldest first.
  Future<ApiResult<List<PcProgressLine>>> progress(String job);

  /// Every line of the open cases (or of one order or case): ordered,
  /// delivered, shipped, planned (0253).
  Future<ApiResult<List<PcOverviewLine>>> overview({int? orderId, int? caseId, int? warehouseId, String? classCode});

  /// What a person did about alerts: [items] (case, line, kind); [action]
  /// remind / wait / cancel_rest / reorder / accept / note.
  Future<ApiResult<int>> alertAct(List<PcAlert> items, String action, {DateTime? until, String? note});
  Future<ApiResult<List<PcAlertAction>>> alertActions(int caseId);

  /// What the knowledge knows of an order's products.
  Future<ApiResult<List<PcPrepLine>>> orderPrep(int orderId);

  /// The person's notices (the alerts past 35 days), and one marked seen.
  Future<ApiResult<List<PcNotice>>> notices();
  Future<ApiResult<bool>> noticeRead(int id);

  Future<ApiResult<List<PcStockLine>>> stock({int? warehouseId, String? classCode, int? except});

  /// 請求書・支払 made or changed (with the unit prices it gave). Its id.
  Future<ApiResult<int>> saveInvoice(int caseId, Map<String, dynamic> invoice);

  /// The invoice's file (role 'invoice') or the transfer slip ('payment').
  Future<ApiResult<bool>> attachInvoiceFile(int caseId, int invoiceId, String role, String fileName, Uint8List bytes);

  /// The JAN each 品番 has (index → found), known ones first, then the web a
  /// few at a time: those not reached yet come back [pending] to ask again.
  /// [strong] (0259): the web asked with the stronger model, also for a 品番
  /// asked lately and not found.
  /// [fileJans] (0261): the JAN the file gives each, which a catalog line
  /// found by the product's name can show right.
  Future<ApiResult<(Map<int, PcFoundJan>, List<int>)>> findJans(List<(int, String, String?, String?)> items,
      {bool strong = false, Map<int, String> fileJans = const {}});

  /// The 品番 each JAN belongs to (index → found), known ones first, then the
  /// web a few at a time: those not reached yet come back [pending] (0257).
  /// [items]: (index, JAN, the file's 品番, maker). [strong]: as for [findJans].
  Future<ApiResult<(Map<int, PcFoundCode>, List<int>)>> codesByJan(List<(int, String, String?, String?)> items, {bool strong = false});

  /// Products a 品番 (typed in part) may be, best first (0243).
  Future<ApiResult<List<PcCodeHit>>> codeSearch(String q, {String? maker, int limit = 30});

  /// What is known of each line by its exact 品番 or JAN (0243): index → hit.
  Future<ApiResult<Map<int, PcCodeHit>>> codeFill(List<(int, String?, String?, String?)> items);

  /// A line's JAN set to the one found for its 品番 (kept as a correction).
  Future<ApiResult<int>> takeFoundJan(int lineId);

  /// The new-order table kept as it is on an order not saved yet (一時保存,
  /// 0276).
  Future<ApiResult<bool>> saveOrderWip(int orderId, Map<String, dynamic> wip);

  /// An order's line put right after it was saved (0276): on the order's
  /// line and every case's line from it, the 未処理 mark let go. How many
  /// case lines.
  Future<ApiResult<int>> fixOrderLine(int orderLineId, PcLine line);

  /// A saved order's products put right, added and taken off (0277):
  /// [lines] as pc_order_lines_edit takes them (with 'order_line_id' for
  /// those already on it), [removed] the order lines taken off. What was
  /// done: (changed, added, taken off).
  Future<ApiResult<(int, int, int)>> editOrderLines(int orderId, List<Map<String, dynamic>> lines, List<int> removed);

  /// An order no longer needed taken back (0277): out of the lists, closed,
  /// with its cases. Refused once goods came in or went out.
  Future<ApiResult<bool>> removeOrder(int id, {String? reason});

  /// An order taken back put back (0277).
  Future<ApiResult<bool>> restoreOrder(int id);

  /// The prices a supplier gave in a file kept where they changed (0275):
  /// [lines] as pc_prices_record takes them. How many were kept.
  Future<ApiResult<int>> recordPrices(Map<String, dynamic> p);

  /// What each supplier asks for the products [q] finds (品番, JAN, 品名):
  /// the newest and up to [history] changes before it.
  Future<ApiResult<List<PcSupplierPrice>>> findPrices(String q, {int history = 2});

  /// What a person settled kept in the knowledge (0272): the 品番 (and
  /// maker) has this JAN, checked by a person.
  Future<ApiResult<int>> knowledgeConfirm(String code, String jan, {String? maker, String? name});

  /// English general names for [names] (the AI), in their order.
  Future<ApiResult<List<String?>>> englishNames(List<String> names);

  /// English names set on lines: id → name. How many.
  Future<ApiResult<int>> setNamesEn(Map<int, String?> names);
  Future<ApiResult<List<PcShipment>>> shipments();
  Future<ApiResult<PcShipment>> shipment(int id);

  /// Every bill of the period, once each (0311): for the tax refund.
  Future<ApiResult<List<PcTaxPurchase>>> taxPurchases(DateTime from, DateTime to);
  Future<ApiResult<int>> saveShipment(Map<String, dynamic> shipment);

  /// The INV's unit prices set by hand (0313): line id → price, null for
  /// what it was bought at.
  Future<ApiResult<bool>> setInvoicePrices(int shipmentId, Map<int, double?> prices);
  Future<ApiResult<bool>> ship(int id, {DateTime? day});
  Future<ApiResult<bool>> cancelShipment(int id);

  /// What a new shipment's invoice starts from: who we are, who we usually
  /// send to, the ports, how and on what terms (0263).
  Future<ApiResult<PcInvoiceTerms>> invoiceDefaults();
  Future<ApiResult<bool>> saveInvoiceDefaults(PcInvoiceTerms terms);
}

class ProcurementRepositoryImpl implements ProcurementRepository {
  ProcurementRepositoryImpl(this._rest, this._functions, this._storage);

  final Dio _rest;
  final Dio _functions;
  final Dio _storage;

  Future<ApiResult<T>> _rpc<T>(String name, Map<String, dynamic> body, T Function(Object? data) read) async {
    try {
      final r = await _rest.post('/rpc/$name', data: body);
      return ApiSuccess(read(r.data));
    } on DioException catch (e) {
      return mapDioError<T>(e);
    }
  }

  static List<Map<String, dynamic>> _list(Object? d) =>
      [for (final e in (d is List ? d : const []).whereType<Map>()) e.cast<String, dynamic>()];

  @override
  Future<ApiResult<List<PcOrderRow>>> orders(PcFilter filter) =>
      _rpc('pc_orders_list', {'p': filter.toJson()}, (d) => [for (final e in _list(d)) PcOrderRow.fromJson(e)]);

  @override
  Future<ApiResult<PcOrder>> order(int id) => _rpc('pc_order_get', {'p_id': id}, (d) => PcOrder.fromJson((d as Map).cast()));

  @override
  @override
  Future<ApiResult<(int, String)>> startOrder({String? title, String? classCode, int? warehouseId, DateTime? wishDate}) =>
      _rpc('pc_order_start', {
        'p': {
          'title': title,
          'class_code': classCode,
          'warehouse_id': warehouseId,
          'wish_date': wishDate == null ? null : _day(wishDate),
        }
      }, (d) {
        final m = (d as Map).cast<String, dynamic>();
        return ((m['id'] as num).toInt(), '${m['order_no'] ?? ''}');
      });

  @override
  Future<ApiResult<bool>> closeDraftOrder(int id) => _rpc('pc_order_draft_close', {'p_id': id}, (d) => d == true);

  @override
  Future<ApiResult<(int, int)>> settings() => _rpc('pc_settings_get', const {}, (d) {
        final m = d is Map ? d.cast<String, dynamic>() : const <String, dynamic>{};
        return ((m['due_days'] as num?)?.toInt() ?? 35, (m['due_warn_days'] as num?)?.toInt() ?? 7);
      });

  @override
  Future<ApiResult<bool>> saveSettings({int? dueDays, int? warnDays}) =>
      _rpc('pc_settings_set', {'p': {'due_days': dueDays, 'due_warn_days': warnDays}}, (d) => d == true);

  @override
  Future<ApiResult<List<PcReceiptPlan>>> receiptPlan(int? supplierId, List<Map<String, dynamic>> lines,
          {String kind = 'delivery', DateTime? docDate, String count = 'auto'}) =>
      _rpc(
          'pc_receipt_plan',
          {'p': {'kind': kind, 'supplier_id': supplierId, 'lines': lines, 'doc_date': docDate?.toIso8601String().substring(0, 10), 'count': count}},
          (d) => [for (final e in _list(d)) PcReceiptPlan.fromJson(e)]);

  @override
  Future<ApiResult<List<PcNeed>>> needs() => _rpc('pc_needs', const {}, (d) => [for (final e in _list(d)) PcNeed.fromJson(e)]);

  @override
  Future<ApiResult<List<PcNeedLine>>> needLines(List<String> needs) =>
      _rpc('pc_need_lines', {'p_needs': needs}, (d) => [for (final e in _list(d)) PcNeedLine.fromJson(e)]);

  @override
  Future<ApiResult<int>> needAct(List<String> needs, String action, {DateTime? until, String? note}) => _rpc(
      'pc_need_act',
      {'p': {'needs': needs, 'action': action, 'until': until?.toIso8601String().substring(0, 10), 'note': note}},
      (d) => (d as num).toInt());

  @override
  Future<ApiResult<bool>> receiptFile(int receiptId, String fileName, Uint8List bytes) async {
    final path = await _keepPaper('receipt', fileName, bytes);
    if (path == null) return const ApiFailure(message: 'pc_file_path');
    return _rpc('pc_receipt_file', {'p_id': receiptId, 'p_path': path, 'p_name': fileName}, (d) => d == true);
  }

  @override
  Future<ApiResult<bool>> receiptProof(int allocId, bool proof) =>
      _rpc('pc_receipt_proof', {'p_alloc': allocId, 'p_proof': proof}, (d) => d == true);

  /// A paper's file put in a workspace folder; its path (null when it could not be).
  Future<String?> _keepPaper(String prefix, String? fileName, Uint8List? bytes) async {
    if (fileName == null || bytes == null) return null;
    final folder = await _rpc('pc_workspace_new', const {}, (d) => d as String);
    if (folder case ApiSuccess(:final data)) {
      final up = await _upload(data, prefix, fileName, bytes);
      if (up case ApiSuccess(:final data)) return data;
    }
    return null;
  }

  @override
  Future<ApiResult<int>> receiptSave(Map<String, dynamic> p, {String? fileName, Uint8List? bytes}) async {
    final path = await _keepPaper('receipt', fileName, bytes);
    return _rpc('pc_receipt_save', {'p': {...p, 'file_name': fileName, 'storage_path': path}}, (d) => (d as num).toInt());
  }

  @override
  Future<ApiResult<int>> billSave(Map<String, dynamic> p, {String? fileName, Uint8List? bytes}) async {
    final path = await _keepPaper('bill', fileName, bytes);
    return _rpc('pc_bill_save', {'p': {...p, 'file_name': fileName, 'storage_path': path}}, (d) => (d as num).toInt());
  }

  @override
  Future<ApiResult<bool>> billUpdate(Map<String, dynamic> p, {String? paymentName, Uint8List? paymentBytes}) async {
    final path = await _keepPaper('payment', paymentName, paymentBytes);
    return _rpc('pc_bill_update',
        {'p': {...p, if (paymentName != null) 'payment_file_name': paymentName, if (path != null) 'payment_path': path}}, (d) => d == true);
  }

  @override
  Future<ApiResult<PcMoneyFlow>> moneyFlow({int? supplierId}) =>
      _rpc('pc_money_flow', {'p': {'supplier_id': supplierId}}, (d) => PcMoneyFlow.fromJson((d as Map).cast<String, dynamic>()));

  @override
  Future<ApiResult<int>> transferSave(Map<String, dynamic> p, {String? fileName, Uint8List? bytes}) async {
    final path = await _keepPaper('payment', fileName, bytes);
    return _rpc('pc_transfer_save', {'p': {...p, 'file_name': fileName, 'path': path}}, (d) => (d as num).toInt());
  }

  @override
  Future<ApiResult<bool>> transferItems(int id, List<Map<String, dynamic>> items) =>
      _rpc('pc_transfer_items_set', {'p_id': id, 'p_items': items}, (_) => true);

  @override
  Future<ApiResult<bool>> transferVoid(int id) => _rpc('pc_transfer_void', {'p_id': id}, (_) => true);

  @override
  Future<ApiResult<bool>> billMove(Map<String, dynamic> p) => _rpc('pc_bill_move', {'p': p}, (d) => d == true);

  @override
  Future<ApiResult<List<PcReceipt>>> bills({int? supplierId}) => _rpc('pc_receipts_list', {'p': {'kind': 'invoice', 'supplier_id': supplierId}},
      (d) => [for (final e in _list(d)) PcReceipt.fromJson(e)]);

  @override
  Future<ApiResult<List<PcDoublePay>>> doublePays({int? supplierId, int? billId, bool withOk = false}) =>
      _rpc('pc_pay_checks', {'p': {'supplier_id': supplierId, 'bill_id': billId, if (withOk) 'with_ok': true}},
          (d) => [for (final e in _list(d)) PcDoublePay.fromJson(e)]);

  @override
  Future<ApiResult<bool>> payCheckOk(PcDoublePay d, {bool ok = true, String? note}) => _rpc(
      'pc_pay_check_ok',
      {'p': {'kind': d.kindName, 'first_id': d.first.id, 'second_id': d.second.id, 'ok': ok, if (note != null) 'note': note}},
      (r) => r == true);

  @override
  Future<ApiResult<List<PcPayReportRow>>> payReports() =>
      _rpc('pc_pay_reports', {'p': const {}}, (d) => [for (final e in _list(d)) PcPayReportRow.fromJson(e)]);

  @override
  Future<ApiResult<({int id, String folder})?>> payReportClaim(PcDoublePay d, {bool again = false}) => _rpc(
      'pc_pay_report_claim',
      {'p': {'kind': d.kindName, 'first_id': d.first.id, 'second_id': d.second.id, if (again) 'again': true}},
      (r) => r is Map && r['id'] is num && r['folder'] is String ? (id: (r['id'] as num).toInt(), folder: r['folder'] as String) : null);

  @override
  Future<ApiResult<bool>> payReportDone(int id, {String? folder, String? fileName, Uint8List? bytes, String? error}) async {
    if (folder == null || fileName == null || bytes == null) {
      return _rpc('pc_pay_report_done', {'p': {'id': id, 'error': error ?? 'failed'}}, (r) => r == true);
    }
    final up = await _upload(folder, 'dbl', fileName, bytes);
    return switch (up) {
      ApiSuccess(:final data) =>
        _rpc('pc_pay_report_done', {'p': {'id': id, 'path': data, 'file_name': fileName, 'size': bytes.length}}, (r) => r == true),
      ApiFailure(:final message) => _rpc('pc_pay_report_done', {'p': {'id': id, 'error': message}}, (r) => r == true),
    };
  }

  @override
  Future<ApiResult<bool>> setCaseOrderCode(int caseId, String code) =>
      _rpc('pc_case_set_order_code', {'p_case': caseId, 'p_code': code}, (d) => d == true);

  @override
  Future<ApiResult<List<PcUnbilled>>> unbilled(int supplierId) =>
      _rpc('pc_unbilled', {'p': {'supplier_id': supplierId}}, (d) => [for (final e in _list(d)) PcUnbilled.fromJson(e)]);

  @override
  Future<ApiResult<bool>> receiptMove(Map<String, dynamic> p) => _rpc('pc_receipt_move', {'p': p}, (d) => d == true);

  @override
  Future<ApiResult<PcReceiptTargets>> receiptTargets(int lineId) =>
      _rpc('pc_receipt_targets', {'p_receipt_line': lineId}, (d) => PcReceiptTargets.fromJson((d as Map).cast()));

  @override
  Future<ApiResult<int>> receiptSeen(Map<String, dynamic> p) => _rpc('pc_receipt_seen', {'p': p}, (d) => (d as num).toInt());

  @override
  Future<ApiResult<PcIrregular>> irregular() => _rpc('pc_irregular', const {}, (d) => PcIrregular.fromJson((d as Map).cast()));

  @override
  Future<ApiResult<PcIntegrity>> integrity() => _rpc('pc_integrity', const {}, (d) => PcIntegrity.fromJson((d as Map).cast()));

  @override
  Future<ApiResult<List<PcReceipt>>> receipts({int? supplierId}) =>
      _rpc('pc_receipts_list', {'p': {'supplier_id': supplierId}}, (d) => [for (final e in _list(d)) PcReceipt.fromJson(e)]);

  @override
  Future<ApiResult<PcReceipt>> receipt(int id) =>
      _rpc('pc_receipt_get', {'p_id': id}, (d) => PcReceipt.fromJson((d as Map).cast<String, dynamic>()));

  @override
  Future<ApiResult<List<PcUndeliveredLine>>> undelivered() =>
      _rpc('pc_undelivered', const {'p': {}}, (d) => [for (final e in _list(d)) PcUndeliveredLine.fromJson(e)]);

  @override
  Future<ApiResult<PcDeliverySearch>> deliverySearch({String q = '', PcDeliveryFilter filter = PcDeliveryFilter.open}) => _rpc(
      'pc_delivery_search',
      {
        'p': {
          if (q.isNotEmpty) 'q': q,
          'state': filter == PcDeliveryFilter.past ? 'open' : filter.name,
          if (filter == PcDeliveryFilter.past) 'past': true,
        }
      },
      (d) => PcDeliverySearch.fromJson((d as Map).cast<String, dynamic>()));

  @override
  Future<ApiResult<List<Map<String, dynamic>>>> orderChanges(int id) => _rpc('pc_order_changes', {'p_id': id}, _list);

  @override
  Future<ApiResult<List<int>>> addCaseLines(int caseId, List<PcLine> lines) => _rpc(
      'pc_case_lines_add',
      {
        'p': {'case_id': caseId, 'lines': [for (final x in lines) x.toStepJson(PcStepKind.inquiry)]}
      },
      (d) => [for (final v in (d is List ? d : const [])) (v as num).toInt()]);

  @override
  Future<ApiResult<int>> cancelLines(int caseId, List<(int, int)> lines, {String? note}) => _rpc(
      'pc_lines_cancel',
      {
        'p': {
          'case_id': caseId,
          'note': note,
          'lines': [for (final (id, qty) in lines) {'line_id': id, 'qty': qty}],
        }
      },
      (d) => (d as num).toInt());

  @override
  Future<ApiResult<int>> createOrder(PcOrderDraft draft) =>
      _rpc('pc_order_create', {'p': draft.toJson()}, (d) => (d as num).toInt());

  @override
  Future<ApiResult<int>> addSupplier(int orderId, int? supplierId, String supplierName, {List<int>? orderLineIds, DateTime? at}) =>
      _rpc(
          'pc_order_add_supplier',
          {
            'p': {
              'order_id': orderId,
              'supplier_id': supplierId,
              'supplier_name': supplierName,
              if (orderLineIds != null) 'order_line_ids': orderLineIds,
              if (at != null) 'happened_at': at.toUtc().toIso8601String(),
            }
          },
          (d) => (d as num).toInt());

  @override
  Future<ApiResult<bool>> updateOrder(int id, PcDraft header) =>
      _rpc('pc_order_update', {'p': {...header.toJson(), 'id': id}..remove('lines')}, (d) => d == true);

  @override
  Future<ApiResult<bool>> setOrderClosed(int id, bool closed) =>
      _rpc('pc_order_set_closed', {'p_id': id, 'p_closed': closed}, (d) => d == true);

  @override
  Future<ApiResult<int>> reorderOrder(int id, {DateTime? wishDate}) => _rpc(
      'pc_order_reorder', {'p_id': id, 'p_wish_date': wishDate == null ? null : _day(wishDate)}, (d) => (d as num).toInt());

  @override
  Future<ApiResult<(String, Map<String, dynamic>)>> officeConfig(int docId, {String lang = 'ja'}) async {
    try {
      final r = await _functions.post('/office-editor', data: {'doc_id': docId, 'lang': lang});
      final d = ((r.data as Map)['data'] as Map).cast<String, dynamic>();
      return ApiSuccess(('${d['server']}', (d['config'] as Map).cast<String, dynamic>()));
    } on DioException catch (e) {
      return mapDioError(e);
    }
  }

  @override
  Future<ApiResult<PcSupplierGuess>> supplierGuess(String? fileName, String? supplierText,
          {List<String> codes = const [], List<String> jans = const []}) =>
      _rpc('pc_supplier_guess', {
        'p': {
          'file_name': fileName,
          'supplier_text': supplierText,
          if (codes.isNotEmpty) 'codes': codes.take(400).toList(),
          if (jans.isNotEmpty) 'jans': jans.take(400).toList(),
        },
      }, (d) => PcSupplierGuess.fromJson((d as Map).cast()));

  @override
  Future<ApiResult<int>> supplierAdd(String name, {String? alias, bool auto = false, String? fileName}) => _rpc('pc_supplier_add', {
        'p': {'name': name, 'alias': alias, if (auto) 'auto': true, if (fileName != null) 'file_name': fileName},
      }, (d) => (d as num).toInt());

  @override
  Future<ApiResult<List<PcSupplierRow>>> supplierOverview() =>
      _rpc('pc_supplier_overview', const {}, (d) => [for (final e in _list(d)) PcSupplierRow.fromJson(e)]);

  @override
  Future<ApiResult<List<PcSupplierChange>>> supplierHistory({int? supplierId}) => _rpc('pc_supplier_history', {
        'p': {if (supplierId != null) 'supplier_id': supplierId},
      }, (d) => [for (final e in _list(d)) PcSupplierChange.fromJson(e)]);

  @override
  Future<ApiResult<List<PcSupplierOrder>>> supplierOrders(int supplierId) => _rpc('pc_supplier_cases', {
        'p': {'supplier_id': supplierId},
      }, (d) => [for (final e in _list(d)) PcSupplierOrder.fromJson(e)]);

  @override
  Future<ApiResult<int>> supplierMerge(int fromId, int intoId, {String? note}) => _rpc('pc_supplier_merge', {
        'p': {'from_id': fromId, 'into_id': intoId, 'note': note},
      }, (d) => (d as num).toInt());

  @override
  Future<ApiResult<int>> supplierSplit(int supplierId,
          {String? name, int? intoId, List<int> orderIds = const [], List<int> caseIds = const [], List<String> aliases = const [], String? note}) =>
      _rpc('pc_supplier_split', {
        'p': {
          'supplier_id': supplierId,
          'name': name,
          'into_id': intoId,
          'order_ids': orderIds,
          'case_ids': caseIds,
          'aliases': aliases,
          'note': note,
        },
      }, (d) => ((d as Map)['supplier_id'] as num).toInt());

  @override
  Future<ApiResult<int>> supplierUndo(int changeId) => _rpc('pc_supplier_unmerge', {
        'p': {'merge_id': changeId},
      }, (d) => (d as num).toInt());

  @override
  Future<ApiResult<bool>> supplierLearn(int supplierId, String alias) => _rpc('pc_supplier_learn', {
        'p': {'supplier_id': supplierId, 'alias': alias},
      }, (d) => d == true);

  @override
  Future<ApiResult<bool>> supplierRegNo(int supplierId, String? no) =>
      _rpc('pc_supplier_reg_no', {'p_id': supplierId, 'p_no': no}, (_) => true);

  @override
  Future<ApiResult<bool>> linkShipmentPacking(int shipmentId, int proposalId) =>
      _rpc('pc_shipment_packing_link', {'p_shipment': shipmentId, 'p_proposal': proposalId}, (d) => d == true);

  @override
  Future<ApiResult<Map<String, PcCarton>>> cartonFacts(List<String> codes) => _rpc('packing_carton_facts', {'p_codes': codes}, (d) {
        final m = (d is Map ? d : const {}).cast<String, dynamic>();
        return {for (final e in m.entries) if (e.value is Map) e.key: PcCarton.fromJson((e.value as Map).cast())};
      });

  @override
  Future<ApiResult<Map<String, PcPenInk>>> inks(List<({String code, String? name, String? nameEn})> items) => _rpc('goods_inks', {
        'p': [for (final x in items) {'code': x.code, 'name': x.name, 'name_en': x.nameEn}],
      }, (d) => {
            if (d is Map)
              for (final e in d.entries)
                if (e.value is Map) '${e.key}': PcPenInk.fromJson((e.value as Map).cast<String, dynamic>()),
          });

  @override
  Future<ApiResult<int>> setInks(Map<String, String> inks) =>
      _rpc('goods_ink_set', {'p': [for (final e in inks.entries) {'code': e.key, 'ink': e.value}]}, (d) => d is num ? d.toInt() : 0);

  @override
  Future<ApiResult<int>> cartonRecord(String ref, List<Map<String, dynamic>> items) =>
      _rpc('pc_carton_record', {'p': {'ref': ref, 'items': items}}, (d) => d is num ? d.toInt() : 0);

  @override
  Future<ApiResult<int>> cartonLearn(List<Map<String, dynamic>> items) =>
      _rpc('pc_carton_learn', {'p': [for (final x in items) {...x, 'from': 'measured'}]}, (d) => d is num ? d.toInt() : 0);

  @override
  Future<ApiResult<PcCartonLookup>> cartonLookup(List<({String code, String? maker, String? name})> items) async {
    try {
      final r = await _functions.post('/packing-ai',
          data: {
            'mode': 'cartons',
            'items': [for (final i in items) {'code': i.code, 'maker': i.maker, 'name': i.name}],
          },
          options: Options(receiveTimeout: const Duration(minutes: 3)));
      final d = ((r.data as Map)['data'] as Map).cast<String, dynamic>();
      int n(Object? v) => v is List ? v.length : 0;
      return ApiSuccess((found: n(d['found']), estimated: n(d['estimated'])));
    } on DioException catch (e) {
      return mapDioError(e);
    }
  }

  @override
  Future<ApiResult<PcPalletSettings>> palletSettings() => _rpc('packing_pallet_settings', {}, PcPalletSettings.fromJson);

  @override
  Future<ApiResult<PcPalletSettings>> savePalletSettings(PcPalletSettings s) =>
      _rpc('packing_settings_save', {'p': s.toJson()}, PcPalletSettings.fromJson);

  @override
  Future<ApiResult<List<PcCartonType>>> cartonTypes() => _rpc('list_carton_types', {},
      (d) => [for (final e in d is List ? d : const []) if (e is Map) PcCartonType.fromJson(e.cast<String, dynamic>())]);

  @override
  Future<ApiResult<bool>> saveCartonType(PcCartonType t, {bool active = true}) =>
      _rpc('save_carton_type', {'p': t.toJson(active: active)}, (_) => true);

  @override
  Future<ApiResult<PcAsk>> askOrders(String question,
      {List<String> codes = const [], DateTime? from, DateTime? to, String? state}) async {
    String? day(DateTime? d) => d?.toIso8601String().substring(0, 10);
    try {
      final r = await _functions.post('/order-ask',
          data: {
            'question': question,
            if (codes.isNotEmpty || from != null || to != null || state != null)
              'filter': {'codes': codes, 'from': day(from), 'to': day(to), if (state != null) 'state': state},
          },
          options: Options(receiveTimeout: const Duration(seconds: 120)));
      return ApiSuccess(PcAsk.fromJson(((r.data as Map)['data'] as Map).cast<String, dynamic>()));
    } on DioException catch (e) {
      return mapDioError(e);
    }
  }

  @override
  Future<ApiResult<PcOfficeStatus>> officeStatus() async {
    try {
      final r = await _functions.post('/office-editor', data: {'status': true});
      final d = ((r.data as Map)['data'] as Map).cast<String, dynamic>();
      return ApiSuccess((configured: d['configured'] == true, server: d['server'] as String?, ok: d['ok'] == true));
    } on DioException catch (e) {
      return mapDioError(e);
    }
  }

  @override
  Future<ApiResult<List<PcDocRow>>> docsList({String? kind, String? q, bool latest = true}) => _rpc(
      'pc_docs_list', {'p': {'kind': kind, 'q': q, 'latest': latest}}, (d) => [for (final e in _list(d)) PcDocRow.fromJson(e)]);

  @override
  Future<ApiResult<PcDocAdded>> addDoc(PcDocOwner owner, String kind, String fileName, Uint8List bytes, {String? title, int? slot}) async {
    final up = await _upload(owner.folder, kind.replaceAll(':', '-'), fileName, bytes);
    return switch (up) {
      ApiSuccess(:final data) => _rpc(
          'pc_doc_add',
          {
            'p': {
              'order_id': owner.orderId,
              'case_id': owner.caseId,
              'shipment_id': owner.shipmentId,
              'kind': kind,
              'title': title,
              'file_name': fileName,
              'storage_path': data,
              if (slot != null) 'slot': slot,
            }
          },
          (d) => (id: ((d as Map)['id'] as num).toInt(), version: (d['version'] as num).toInt(), label: d['label'] as String?)),
      ApiFailure(:final message, :final statusCode) => ApiFailure(message: message, statusCode: statusCode),
    };
  }

  @override
  Future<ApiResult<PcDoc>> addWorkDoc(String fileName, Uint8List bytes, {String kind = 'order_sheet', String? title}) async {
    final folder = await _rpc('pc_workspace_new', const {}, (d) => d as String);
    if (folder case ApiFailure(:final message, :final statusCode)) return ApiFailure(message: message, statusCode: statusCode);
    final up = await _upload((folder as ApiSuccess<String>).data, kind, fileName, bytes);
    return switch (up) {
      ApiSuccess(:final data) => _rpc(
          'pc_doc_add',
          {
            'p': {'kind': kind, 'title': title, 'file_name': fileName, 'storage_path': data},
          },
          (d) => PcDoc(
                id: ((d as Map)['id'] as num).toInt(),
                kind: kind,
                version: (d['version'] as num).toInt(),
                fileName: fileName,
                path: data,
                at: DateTime.now(),
                title: title,
              )),
      ApiFailure(:final message, :final statusCode) => ApiFailure(message: message, statusCode: statusCode),
    };
  }

  @override
  Future<ApiResult<PcDashboard>> dashboard() =>
      _rpc('pc_dashboard', {'p_days': 35}, (d) => PcDashboard.fromJson((d as Map).cast()));

  @override
  Future<ApiResult<List<PcAlert>>> alerts({int days = 35}) =>
      _rpc('pc_alerts', {'p_days': days}, (d) => [for (final e in _list(d)) PcAlert.fromJson(e)]);

  @override
  Future<ApiResult<List<PcCase>>> list(PcFilter filter) =>
      _rpc('pc_cases_list', {'p': filter.toJson()}, (d) => [for (final e in _list(d)) PcCase.fromJson(e)]);

  @override
  Future<ApiResult<PcCase>> get(int id) => _rpc('pc_case_get', {'p_id': id}, (d) => PcCase.fromJson((d as Map).cast()));

  @override
  Future<ApiResult<int>> create(PcDraft draft) =>
      _rpc('pc_case_create', {'p': draft.toJson()}, (d) => (d as num).toInt());

  @override
  Future<ApiResult<bool>> update(int id, PcDraft header) =>
      _rpc('pc_case_update', {'p': {...header.toJson(), 'id': id}..remove('lines')}, (d) => d == true);

  @override
  Future<ApiResult<int>> recordStep(int caseId, PcStepKind kind, List<PcLine> lines,
          {DateTime? at, String? note, String? fileName}) =>
      _rpc(
          'pc_step_record',
          {
            'p': {
              'case_id': caseId,
              'kind': kind.name,
              'happened_at': at?.toUtc().toIso8601String(),
              'note': note,
              'file_name': fileName,
              'lines': [for (final l in lines) l.toStepJson(kind)],
            }
          },
          (d) => (d as num).toInt());

  @override
  Future<ApiResult<bool>> attachFile(int caseId, int stepId, String fileName, Uint8List bytes) async {
    final up = await _upload(caseId, '$stepId', fileName, bytes);
    return switch (up) {
      ApiSuccess(:final data) =>
        _rpc('pc_step_file', {'p_step': stepId, 'p_path': data, 'p_name': fileName}, (d) => d == true),
      ApiFailure(:final message, :final statusCode) => ApiFailure(message: message, statusCode: statusCode),
    };
  }

  @override
  Future<ApiResult<Map<String, String>>> fileLabels(List<String> paths) => _rpc('pc_file_labels', {'p_paths': paths},
      (d) => d is Map ? {for (final e in d.entries) '${e.key}': '${e.value}'} : const <String, String>{});

  @override
  Future<ApiResult<Uint8List>> fileBytes(String path) async {
    try {
      final r = await _storage.get<List<int>>('/object/procurement-files/$path',
          options: Options(responseType: ResponseType.bytes));
      return ApiSuccess(Uint8List.fromList(r.data ?? const []));
    } on DioException catch (e) {
      return mapDioError(e);
    }
  }

  @override
  Future<ApiResult<int>> saveLine(int caseId, PcLine line, {bool removed = false, String? changeNote}) => _rpc(
      'pc_line_save',
      {
        'p': {
          'id': line.id,
          'case_id': caseId,
          'jan_code': line.janCode,
          'maker': line.maker,
          'product_code': line.productCode,
          'name': line.name,
          'name_en': line.nameEn,
          'class_code': line.classCode,
          'wished_qty': line.wished,
          'available': line.available,
          'available_qty': line.availableQty,
          'reply_qty': line.reply,
          'confirmed_qty': line.confirmed,
          'delivered_qty': line.delivered,
          'unit_price': line.unitPrice,
          'note': line.note,
          'removed': removed,
          'change_note': changeNote,
        }
      },
      (d) => (d as num).toInt());

  @override
  Future<ApiResult<bool>> setClosed(int id, bool closed) =>
      _rpc('pc_case_set_closed', {'p_id': id, 'p_closed': closed}, (d) => d == true);

  @override
  Future<ApiResult<int>> reorder(int id, {DateTime? wishDate}) => _rpc(
      'pc_case_reorder', {'p_id': id, 'p_wish_date': wishDate == null ? null : _day(wishDate)}, (d) => (d as num).toInt());

  @override
  Future<ApiResult<PcRead>> read(PcStepKind kind, String fileName, Uint8List bytes,
      {List<PcLine> expect = const [], String? job, String? sheet}) async {
    final rows = readSheetRows(fileName, bytes, sheet: sheet);
    final mime = documentMime(fileName);
    if (rows == null && mime == null) return const ApiFailure(message: 'pc_file_kind');
    try {
      final r = await _functions.post('/procurement-read',
          data: {
            // A mail is read as the order's last word, whichever step it is
            // put in (③ since 0293).
            'kind': mime == 'message/rfc822' ? 'confirm' : kind.name,
            'file_name': fileName,
            if (rows != null) 'rows': rows.take(3000).toList() else ...{'mime': mime, 'file_base64': base64Encode(bytes)},
            if (job != null) 'job': job,
            if (expect.isNotEmpty)
              'expect': [
                for (final x in expect)
                  {
                    'no': x.lineNo,
                    'jan': x.janCode,
                    'code': x.productCode,
                    'maker': x.maker,
                    'name': x.name,
                    'qty': x.confirmed ?? x.reply ?? x.availableQty ?? x.wished,
                    // A mail changes the counts as they stand: what it may
                    // point at, and what has already arrived.
                    if (mime == 'message/rfc822') ...{
                      'qty': x.confirmed ?? x.reply ?? (x.available == 'no' ? 0 : x.availableQty ?? x.wished),
                      'cls': x.classCode,
                      'note': x.note,
                      'delivered': x.delivered,
                    },
                  },
              ],
          },
          options: Options(receiveTimeout: const Duration(seconds: 180)));
      return ApiSuccess(PcRead.fromJson(((r.data as Map)['data'] as Map).cast()));
    } on DioException catch (e) {
      return mapDioError(e);
    }
  }

  Future<ApiResult<String>> _upload(Object folder, String prefix, String fileName, Uint8List bytes) async {
    final safe = fileName.replaceAll(RegExp(r'[^\w.\-]'), '_');
    final path = '$folder/${prefix}_${DateTime.now().millisecondsSinceEpoch}_$safe';
    try {
      await _storage.post('/object/procurement-files/$path',
          data: Stream.fromIterable([bytes]),
          options: Options(headers: {
            Headers.contentLengthHeader: bytes.length,
            'Content-Type': documentMime(fileName) ?? 'application/octet-stream',
            'x-upsert': 'true',
          }));
      return ApiSuccess(path);
    } on DioException catch (e) {
      return mapDioError(e);
    }
  }

  @override
  Future<ApiResult<int>> saveInvoice(int caseId, Map<String, dynamic> invoice) =>
      _rpc('pc_invoice_save', {'p': {...invoice, 'case_id': caseId}}, (d) => (d as num).toInt());

  @override
  Future<ApiResult<bool>> attachInvoiceFile(int caseId, int invoiceId, String role, String fileName, Uint8List bytes) async {
    final up = await _upload(caseId, 'inv${invoiceId}_$role', fileName, bytes);
    return switch (up) {
      ApiSuccess(:final data) => _rpc('pc_invoice_file',
          {'p_invoice': invoiceId, 'p_role': role, 'p_path': data, 'p_name': fileName}, (d) => d == true),
      ApiFailure(:final message, :final statusCode) => ApiFailure(message: message, statusCode: statusCode),
    };
  }

  @override
  Future<ApiResult<int>> skipStep(int caseId, PcStepKind kind, {DateTime? at, String? note}) => _rpc(
      'pc_step_skip',
      {
        'p': {'case_id': caseId, 'kind': kind.name, 'happened_at': at?.toUtc().toIso8601String(), 'note': note},
      },
      (d) => (d as num).toInt());

  @override
  Future<ApiResult<List<PcCodeHit>>> photoGallery({String? maker, int limit = 60}) => _rpc(
      'pc_photo_gallery', {'p': {'maker': maker, 'limit': limit}}, (d) => [for (final e in _list(d)) PcCodeHit.fromJson(e)]);

  @override
  Future<ApiResult<List<PcCodeHit>>> codeSearch(String q, {String? maker, int limit = 30}) => _rpc(
      'pc_code_search', {'p': {'q': q, 'maker': maker, 'limit': limit}}, (d) => [for (final e in _list(d)) PcCodeHit.fromJson(e)]);

  @override
  Future<ApiResult<Map<int, PcCodeHit>>> codeFill(List<(int, String?, String?, String?)> items) => _rpc(
      'pc_code_fill',
      {
        'p': [for (final (key, code, maker, jan) in items) {'key': key, 'code': code, 'maker': maker, 'jan': jan}],
      },
      (d) => {for (final e in _list(d)) (e['key'] as num).toInt(): PcCodeHit.fromJson(e)});

  @override
  Future<ApiResult<(Map<int, PcFoundJan>, List<int>)>> findJans(List<(int, String, String?, String?)> items,
      {bool strong = false, Map<int, String> fileJans = const {}}) async {
    try {
      final r = await _functions.post('/procurement-read',
          data: {
            // 商品ナレッジ (0246): what is known first, then the catalogs,
            // then the web; all of it kept for next time.
            'mode': 'knowledge',
            if (strong) 'strong': true,
            'items': [
              for (final (index, code, maker, name) in items)
                {'index': index, 'code': code, 'maker': maker, 'name': name, if (fileJans[index] != null) 'file_jan': fileJans[index]},
            ],
          },
          options: Options(receiveTimeout: const Duration(seconds: 180)));
      final d = ((r.data as Map)['data'] as Map).cast<String, dynamic>();
      return ApiSuccess((
        {
          for (final e in _list(d['results'])) (e['index'] as num).toInt(): PcFoundJan.fromJson(e),
        },
        [for (final v in (d['pending'] is List ? d['pending'] as List : const [])) (v as num).toInt()],
      ));
    } on DioException catch (e) {
      return mapDioError(e);
    }
  }

  @override
  Future<ApiResult<List<PcProgressLine>>> progress(String job) => _rpc(
      'ai_progress_get',
      {'p_job': job},
      (d) => [
            for (final e in _list(d))
              (at: DateTime.tryParse('${e['at']}')?.toLocal() ?? DateTime.now(), state: '${e['state'] ?? 'info'}', text: '${e['text'] ?? ''}'),
          ]);

  @override
  Future<ApiResult<List<PcOverviewLine>>> overview({int? orderId, int? caseId, int? warehouseId, String? classCode}) => _rpc(
      'pc_overview',
      {
        'p': {'order_id': orderId, 'case_id': caseId, 'warehouse_id': warehouseId, 'class_code': classCode},
      },
      (d) => [for (final e in _list(d)) PcOverviewLine.fromJson(e)]);

  @override
  Future<ApiResult<int>> alertAct(List<PcAlert> items, String action, {DateTime? until, String? note}) => _rpc(
      'pc_alert_act',
      {
        'p': {
          'action': action,
          'until': until == null ? null : _day(until),
          'note': note,
          'items': [
            for (final a in items) {'case_id': a.caseId, 'line_id': a.lineId, 'kind': a.kind},
          ],
        },
      },
      (d) => (d as num).toInt());

  @override
  Future<ApiResult<List<PcAlertAction>>> alertActions(int caseId) =>
      _rpc('pc_alert_actions_list', {'p_case_id': caseId}, (d) => [for (final e in _list(d)) PcAlertAction.fromJson(e)]);

  @override
  Future<ApiResult<List<PcPrepLine>>> orderPrep(int orderId) => _rpc(
      'pc_order_prep',
      {'p_order_id': orderId},
      (d) => [
            for (final e in _list(d))
              (
                lineNo: (e['line_no'] as num?)?.toInt() ?? 0,
                productCode: e['product_code'] as String?,
                maker: e['maker'] as String?,
                name: e['name'] as String?,
                hasJan: e['has_jan'] == true,
                hasWeight: e['has_weight'] == true,
                looked: e['looked'] == true,
              ),
          ]);

  @override
  Future<ApiResult<List<PcNotice>>> notices() => _rpc('pc_notices_list', {}, (d) => [for (final e in _list(d)) PcNotice.fromJson(e)]);

  @override
  Future<ApiResult<bool>> noticeRead(int id) => _rpc('pc_notice_read', {'p_id': id}, (d) => d == true);

  @override
  Future<ApiResult<(Map<int, PcFoundCode>, List<int>)>> codesByJan(List<(int, String, String?, String?)> items, {bool strong = false}) async {
    try {
      final r = await _functions.post('/procurement-read',
          data: {
            'mode': 'codes_by_jan',
            if (strong) 'strong': true,
            'items': [
              for (final (index, jan, code, maker) in items) {'index': index, 'jan': jan, 'code': code, 'maker': maker},
            ],
          },
          options: Options(receiveTimeout: const Duration(seconds: 180)));
      final d = ((r.data as Map)['data'] as Map).cast<String, dynamic>();
      return ApiSuccess((
        {for (final e in _list(d['results'])) (e['index'] as num).toInt(): PcFoundCode.fromJson(e)},
        [for (final v in (d['pending'] is List ? d['pending'] as List : const [])) (v as num).toInt()],
      ));
    } on DioException catch (e) {
      return mapDioError(e);
    }
  }

  @override
  Future<ApiResult<int>> takeFoundJan(int lineId) =>
      _rpc('pc_line_take_found_jan', {'p_id': lineId}, (d) => (d as num).toInt());

  @override
  Future<ApiResult<bool>> saveOrderWip(int orderId, Map<String, dynamic> wip) =>
      _rpc('pc_order_wip_save', {'p_id': orderId, 'p': wip}, (d) => d == true);

  @override
  Future<ApiResult<int>> fixOrderLine(int orderLineId, PcLine line) => _rpc(
      'pc_order_line_fix',
      {
        'p': {
          'order_line_id': orderLineId, 'jan_code': line.janCode, 'product_code': line.productCode, 'maker': line.maker,
          'name': line.name, 'jan_found': line.janFound, if (line.fix != null) 'fix': line.fix!.toJson(),
        }
      },
      (d) => (d as num).toInt());

  @override
  Future<ApiResult<(int, int, int)>> editOrderLines(int orderId, List<Map<String, dynamic>> lines, List<int> removed) => _rpc(
      'pc_order_lines_edit',
      {
        'p': {'order_id': orderId, 'lines': lines, 'removed': removed}
      },
      (d) {
        final m = d is Map ? d : const {};
        int n(String k) => (m[k] as num?)?.toInt() ?? 0;
        return (n('updated'), n('added'), n('removed'));
      });

  @override
  Future<ApiResult<bool>> removeOrder(int id, {String? reason}) =>
      _rpc('pc_order_remove', {'p_id': id, 'p_reason': reason}, (d) => d == true);

  @override
  Future<ApiResult<bool>> restoreOrder(int id) => _rpc('pc_order_restore', {'p_id': id}, (d) => d == true);

  @override
  Future<ApiResult<int>> recordPrices(Map<String, dynamic> p) => _rpc('pc_prices_record', {'p': p}, (d) => (d as num).toInt());

  @override
  Future<ApiResult<List<PcSupplierPrice>>> findPrices(String q, {int history = 2}) => _rpc(
      'pc_prices_find',
      {
        'p': {'q': q, 'history': history}
      },
      (d) => [for (final e in (d is List ? d : const [])) PcSupplierPrice.fromJson((e as Map).cast<String, dynamic>())]);

  @override
  Future<ApiResult<int>> knowledgeConfirm(String code, String jan, {String? maker, String? name}) => _rpc(
      'knowledge_confirm',
      {
        'p': {'code': code, 'jan': jan, 'maker': maker, 'name': name}
      },
      (d) => (d as num).toInt());

  @override
  Future<ApiResult<List<String?>>> englishNames(List<String> names) async {
    try {
      final r = await _functions.post('/procurement-read',
          data: {'mode': 'english', 'names': names}, options: Options(receiveTimeout: const Duration(seconds: 120)));
      final got = (((r.data as Map)['data'] as Map)['names'] as List?) ?? const [];
      return ApiSuccess([for (var i = 0; i < names.length; i++) i < got.length ? got[i]?.toString() : null]);
    } on DioException catch (e) {
      return mapDioError(e);
    }
  }

  @override
  Future<ApiResult<int>> setNamesEn(Map<int, String?> names) => _rpc(
      'pc_lines_name_en', {'p': [for (final e in names.entries) {'id': e.key, 'name_en': e.value}]}, (d) => (d as num).toInt());

  @override
  Future<ApiResult<List<PcStockLine>>> stock({int? warehouseId, String? classCode, int? except}) => _rpc(
      'pc_stock',
      {'p_warehouse_id': warehouseId, 'p_class_code': classCode, 'p_except': except},
      (d) => [for (final e in _list(d)) PcStockLine.fromJson(e)]);

  @override
  Future<ApiResult<List<PcShipment>>> shipments() =>
      _rpc('pc_shipments_list', {'p_with_cancelled': false}, (d) => [for (final e in _list(d)) PcShipment.fromJson(e)]);

  @override
  Future<ApiResult<List<PcTaxPurchase>>> taxPurchases(DateTime from, DateTime to) => _rpc(
      'pc_tax_purchases',
      {'p_from': from.toIso8601String().substring(0, 10), 'p_to': to.toIso8601String().substring(0, 10)},
      (d) => [for (final e in _list(d)) PcTaxPurchase.fromJson(e)]);

  @override
  Future<ApiResult<PcShipment>> shipment(int id) =>
      _rpc('pc_shipment_get', {'p_id': id}, (d) => PcShipment.fromJson((d as Map).cast()));

  @override
  Future<ApiResult<int>> saveShipment(Map<String, dynamic> shipment) =>
      _rpc('pc_shipment_save', {'p': shipment}, (d) => (d as num).toInt());

  @override
  Future<ApiResult<bool>> setInvoicePrices(int shipmentId, Map<int, double?> prices) =>
      _rpc('pc_shipment_prices', {'p_id': shipmentId, 'p': {for (final e in prices.entries) '${e.key}': e.value}}, (_) => true);

  @override
  Future<ApiResult<bool>> ship(int id, {DateTime? day}) =>
      _rpc('pc_shipment_ship', {'p_id': id, 'p_day': day == null ? null : _day(day)}, (d) => d == true);

  @override
  Future<ApiResult<bool>> cancelShipment(int id) => _rpc('pc_shipment_cancel', {'p_id': id}, (d) => d == true);

  @override
  Future<ApiResult<PcInvoiceTerms>> invoiceDefaults() => _rpc('pc_invoice_defaults_get', const {}, PcInvoiceTerms.fromJson);

  @override
  Future<ApiResult<bool>> saveInvoiceDefaults(PcInvoiceTerms terms) {
    // The invoice's own number and date belong to one shipment, never to the defaults.
    final j = terms.toJson()..remove('invoice_no')..remove('invoice_date');
    return _rpc('pc_invoice_defaults_set', {'p': j}, (d) => d == true);
  }
}

final procurementRepositoryProvider = Provider<ProcurementRepository>((ref) => ProcurementRepositoryImpl(
    ref.watch(restDioProvider), ref.watch(functionsDioProvider), ref.watch(storageDioProvider)));

T _or<T>(ApiResult<T> r) => r.when(success: (d) => d, failure: (f) => throw Exception(f.message));

final pcDashboardProvider =
    FutureProvider.autoDispose<PcDashboard>((ref) async => _or(await ref.watch(procurementRepositoryProvider).dashboard()));

/// 予定外の入荷 waiting for a person, and counts that do not agree (0330).
/// 不足の書類 (0331).
final pcNeedsProvider =
    FutureProvider.autoDispose<List<PcNeed>>((ref) async => _or(await ref.watch(procurementRepositoryProvider).needs()));

final pcIrregularProvider =
    FutureProvider.autoDispose<PcIrregular>((ref) async => _or(await ref.watch(procurementRepositoryProvider).irregular()));

final pcAlertsProvider =
    FutureProvider.autoDispose<List<PcAlert>>((ref) async => _or(await ref.watch(procurementRepositoryProvider).alerts()));

final pcCasesProvider = FutureProvider.autoDispose.family<List<PcCase>, PcFilter>(
    (ref, f) async => _or(await ref.watch(procurementRepositoryProvider).list(f)));

final pcCaseProvider =
    FutureProvider.autoDispose.family<PcCase, int>((ref, id) async => _or(await ref.watch(procurementRepositoryProvider).get(id)));

final pcShipmentsProvider =
    FutureProvider.autoDispose<List<PcShipment>>((ref) async => _or(await ref.watch(procurementRepositoryProvider).shipments()));

/// Whether the ONLYOFFICE editor is there (for the 書類 screen).
final pcOfficeStatusProvider =
    FutureProvider.autoDispose<PcOfficeStatus>((ref) async => _or(await ref.watch(procurementRepositoryProvider).officeStatus()));

final pcOrdersProvider = FutureProvider.autoDispose.family<List<PcOrderRow>, PcFilter>(
    (ref, f) async => _or(await ref.watch(procurementRepositoryProvider).orders(f)));

/// The 書類 list: (kind, word, newest only).
final pcDocsProvider = FutureProvider.autoDispose.family<List<PcDocRow>, (String?, String?, bool)>(
    (ref, k) async => _or(await ref.watch(procurementRepositoryProvider).docsList(kind: k.$1, q: k.$2, latest: k.$3)));

final pcOrderProvider =
    FutureProvider.autoDispose.family<PcOrder, int>((ref, id) async => _or(await ref.watch(procurementRepositoryProvider).order(id)));

/// The stock and differences: all open cases, or one order's ([orderId]).
final pcOverviewProvider = FutureProvider.autoDispose.family<List<PcOverviewLine>, int?>(
    (ref, orderId) async => _or(await ref.watch(procurementRepositoryProvider).overview(orderId: orderId)));

/// The person's notices (alerts past 35 days, for those who manage purchasing).
final pcNoticesProvider =
    FutureProvider.autoDispose<List<PcNotice>>((ref) async => _or(await ref.watch(procurementRepositoryProvider).notices()));

final pcOrderPrepProvider = FutureProvider.autoDispose
    .family<List<PcPrepLine>, int>((ref, id) async => _or(await ref.watch(procurementRepositoryProvider).orderPrep(id)));

final pcAlertActionsProvider = FutureProvider.autoDispose
    .family<List<PcAlertAction>, int>((ref, id) async => _or(await ref.watch(procurementRepositoryProvider).alertActions(id)));
