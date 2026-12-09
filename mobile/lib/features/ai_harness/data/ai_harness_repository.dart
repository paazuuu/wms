import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_error_mapper.dart';
import '../../../core/api/api_result.dart';
import '../../../core/api/clients.dart';
import '../../packing_ai/domain/packing_ai.dart' show PkRules;
import '../domain/ai_harness.dart';

/// harness² (0252): the improvement harness of each kind of AI work (its
/// versions), the runs kept, and a person's taking of a run's result.
abstract class AiHarnessRepository {
  /// [kind]: order_read (reading order files) or packing.
  Future<ApiResult<PkRules>> current(String kind);
  Future<ApiResult<List<PkRules>>> history(String kind);
  Future<ApiResult<int>> save(String kind, String bodyMd, {String? note});
  Future<ApiResult<List<AiHarnessRun>>> runs({String? kind, int limit = 50});

  /// A person took what run [runId] gave (the order read was saved as
  /// [subjectId], after [corrections] lines were changed): the edit that won
  /// becomes the rules' next version. That version (null: the rules stay).
  Future<ApiResult<int?>> adopt(int runId, {int? subjectId, int? corrections});
}

class AiHarnessRepositoryImpl implements AiHarnessRepository {
  AiHarnessRepositoryImpl(this._rest);

  final Dio _rest;

  Future<ApiResult<T>> _rpc<T>(String name, Map<String, dynamic> body, T Function(Object? data) read) async {
    try {
      final r = await _rest.post('/rpc/$name', data: body);
      return ApiSuccess(read(r.data));
    } on DioException catch (e) {
      return mapDioError<T>(e);
    }
  }

  @override
  Future<ApiResult<PkRules>> current(String kind) => _rpc('ai_harness_current', {'p_kind': kind},
      (d) => d is Map ? PkRules.fromJson(d.cast()) : const PkRules(version: 0, bodyMd: ''));

  @override
  Future<ApiResult<List<PkRules>>> history(String kind) => _rpc('ai_harness_list', {'p_kind': kind},
      (d) => [for (final e in (d is List ? d : const []).whereType<Map>()) PkRules.fromJson(e.cast())]);

  @override
  Future<ApiResult<int>> save(String kind, String bodyMd, {String? note}) => _rpc('ai_harness_save', {
        'p': {'kind': kind, 'body_md': bodyMd, 'note': note},
      }, (d) => (d as num).toInt());

  @override
  Future<ApiResult<List<AiHarnessRun>>> runs({String? kind, int limit = 50}) => _rpc('ai_harness_runs_list', {
        'p': {'kind': kind, 'limit': limit},
      }, (d) => [for (final e in (d is List ? d : const []).whereType<Map>()) AiHarnessRun.fromJson(e.cast())]);

  @override
  Future<ApiResult<int?>> adopt(int runId, {int? subjectId, int? corrections}) async {
    if (subjectId != null) {
      final linked = await _rpc('ai_harness_run_link', {'p_id': runId, 'p_subject_id': subjectId}, (d) => d == true);
      if (linked case ApiFailure(:final message, :final statusCode)) return ApiFailure(message: message, statusCode: statusCode);
    }
    return _rpc('ai_harness_adopt', {
      'p': {'run_id': runId, 'corrections': corrections},
    }, (d) => d is Map ? (d['version'] is num ? (d['version'] as num).toInt() : null) : null);
  }
}

final aiHarnessRepositoryProvider = Provider<AiHarnessRepository>((ref) => AiHarnessRepositoryImpl(ref.watch(restDioProvider)));

T _or<T>(ApiResult<T> r) => r.when(success: (d) => d, failure: (e) => throw Exception(e.message));

final aiHarnessCurrentProvider =
    FutureProvider.autoDispose.family<PkRules, String>((ref, kind) async => _or(await ref.watch(aiHarnessRepositoryProvider).current(kind)));
final aiHarnessHistoryProvider = FutureProvider.autoDispose
    .family<List<PkRules>, String>((ref, kind) async => _or(await ref.watch(aiHarnessRepositoryProvider).history(kind)));
final aiHarnessRunsProvider = FutureProvider.autoDispose
    .family<List<AiHarnessRun>, String?>((ref, kind) async => _or(await ref.watch(aiHarnessRepositoryProvider).runs(kind: kind)));
