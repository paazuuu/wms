import 'package:wms_mobile/core/api/api_result.dart';
import 'package:wms_mobile/features/ai_harness/data/ai_harness_repository.dart';
import 'package:wms_mobile/features/ai_harness/domain/ai_harness.dart';
import 'package:wms_mobile/features/packing_ai/domain/packing_ai.dart';

/// The harness² store in memory: the rules of each kind (in versions), the
/// runs, and what was adopted.
class FakeAiHarnessRepository implements AiHarnessRepository {
  FakeAiHarnessRepository({this.runList = const [], this.adoptVersion = 2});

  final Map<String, List<PkRules>> rules = {
    'order_read': [const PkRules(version: 1, bodyMd: '# 発注ファイル読み取りの決まり（改善ハーネス）\n\n## 手順（INV）\n- 見出しの行を確かめる')],
    'packing': [const PkRules(version: 1, bodyMd: '# パッキングの決まり')],
  };
  final List<AiHarnessRun> runList;
  final int? adoptVersion;

  /// (runId, subjectId, corrections) of each adopt.
  final adopted = <(int, int?, int?)>[];
  final saved = <(String, String, String?)>[];

  @override
  Future<ApiResult<PkRules>> current(String kind) async => ApiSuccess(rules[kind]!.last);

  @override
  Future<ApiResult<List<PkRules>>> history(String kind) async => ApiSuccess(rules[kind]!.reversed.toList());

  @override
  Future<ApiResult<int>> save(String kind, String bodyMd, {String? note}) async {
    saved.add((kind, bodyMd, note));
    final v = rules[kind]!.last.version + 1;
    rules[kind]!.add(PkRules(version: v, bodyMd: bodyMd, note: note));
    return ApiSuccess(v);
  }

  @override
  Future<ApiResult<List<AiHarnessRun>>> runs({String? kind, int limit = 50}) async =>
      ApiSuccess([for (final r in runList) if (kind == null || r.kind == kind) r]);

  @override
  Future<ApiResult<int?>> adopt(int runId, {int? subjectId, int? corrections}) async {
    adopted.add((runId, subjectId, corrections));
    return ApiSuccess(adoptVersion);
  }
}
