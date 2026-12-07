import 'dart:typed_data';

import 'package:wms_mobile/core/api/api_result.dart';
import 'package:wms_mobile/features/procurement/data/procurement_repository.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';

/// 仕入れ案件 in memory: what is given back, and what was asked.
class FakeProcurementRepository implements ProcurementRepository {
  FakeProcurementRepository({
    this.cases = const [],
    this.alertList = const [],
    this.stockLines = const [],
    this.shipmentList = const [],
    this.dash = const PcDashboard(),
    this.readResult = const PcRead(),
  });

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
  Future<ApiResult<bool>> attachFile(int caseId, int stepId, String fileName, Uint8List bytes) async => const ApiSuccess(true);

  @override
  Future<ApiResult<Uint8List>> fileBytes(String path) async => ApiSuccess(Uint8List(0));

  @override
  Future<ApiResult<int>> saveLine(int caseId, PcLine line, {bool removed = false}) async => const ApiSuccess(1);

  @override
  Future<ApiResult<bool>> setClosed(int id, bool closed) async => const ApiSuccess(true);

  @override
  Future<ApiResult<int>> reorder(int id, {DateTime? wishDate}) async {
    reordered.add(id);
    return const ApiSuccess(100);
  }

  @override
  Future<ApiResult<PcRead>> read(PcStepKind kind, String fileName, Uint8List bytes) async => ApiSuccess(readResult);

  @override
  Future<ApiResult<List<PcStockLine>>> stock({int? warehouseId, String? classCode, int? except}) async =>
      ApiSuccess(stockLines);

  @override
  Future<ApiResult<List<PcShipment>>> shipments() async => ApiSuccess(shipmentList);

  @override
  Future<ApiResult<PcShipment>> shipment(int id) async {
    final s = shipmentList.where((s) => s.id == id).firstOrNull;
    return s == null ? const ApiFailure(message: 'not found') : ApiSuccess(s);
  }

  @override
  Future<ApiResult<int>> saveShipment(Map<String, dynamic> shipment) async {
    savedShipments.add(shipment);
    return ApiSuccess((shipment['id'] as int?) ?? 7);
  }

  @override
  Future<ApiResult<bool>> ship(int id, {DateTime? day}) async {
    shipped.add((id, day));
    return const ApiSuccess(true);
  }

  @override
  Future<ApiResult<bool>> cancelShipment(int id) async => const ApiSuccess(true);
}
