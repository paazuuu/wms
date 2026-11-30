import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_error_mapper.dart';
import '../../../core/api/api_result.dart';
import '../../delivery/application/delivery_providers.dart';

/// A step the server took while reading a file (0231).
class AiJobStep {
  const AiJobStep({required this.id, required this.at, required this.step, this.detail = const {}});

  final int id;
  final DateTime at;
  final String step;
  final Map<String, dynamic> detail;

  int? n(String key) => detail[key] is num ? (detail[key] as num).toInt() : null;
  String? s(String key) => (detail[key] as String?)?.trim().isNotEmpty == true ? (detail[key] as String).trim() : null;

  factory AiJobStep.fromJson(Map<String, dynamic> j) => AiJobStep(
        id: (j['id'] as num?)?.toInt() ?? 0,
        at: DateTime.tryParse('${j['at']}')?.toLocal() ?? DateTime.now(),
        step: '${j['step'] ?? ''}',
        detail: j['detail'] is Map ? (j['detail'] as Map).cast<String, dynamic>() : const {},
      );
}

/// A new job id (a v4 uuid), sent with the file.
String newAiJobId([Random? rnd]) {
  final r = rnd ?? Random.secure();
  final b = List<int>.generate(16, (_) => r.nextInt(256));
  b[6] = (b[6] & 0x0f) | 0x40;
  b[8] = (b[8] & 0x3f) | 0x80;
  final h = b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
  return '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-${h.substring(16, 20)}-${h.substring(20)}';
}

abstract class AiJobStepsRepository {
  /// The steps of [job] after [after] (the last id seen).
  Future<ApiResult<List<AiJobStep>>> list(String job, {int after = 0});
}

class AiJobStepsRepositoryImpl implements AiJobStepsRepository {
  AiJobStepsRepositoryImpl(this._rest);

  final Dio _rest;

  @override
  Future<ApiResult<List<AiJobStep>>> list(String job, {int after = 0}) async {
    try {
      final r = await _rest.post('/rpc/ai_job_steps_list', data: {'p_job': job, 'p_after': after});
      return ApiSuccess([
        for (final e in (r.data is List ? r.data as List : const []).whereType<Map>())
          AiJobStep.fromJson(e.cast<String, dynamic>()),
      ]);
    } on DioException catch (e) {
      return mapDioError(e);
    }
  }
}

final aiJobStepsRepositoryProvider =
    Provider<AiJobStepsRepository>((ref) => AiJobStepsRepositoryImpl(ref.watch(restDioProvider)));
