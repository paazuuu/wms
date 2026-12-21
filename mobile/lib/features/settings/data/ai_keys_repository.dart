import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_error_mapper.dart';
import '../../../core/api/api_result.dart';
import '../../../core/api/clients.dart';
import '../domain/ai_keys.dart';

/// The Gemini keys (0137, 0141, 0300): registered, chosen, tried, edited and
/// taken away by the system administrator only — the database refuses
/// everyone else. The key is sent once, when it is registered or replaced,
/// and never comes back.
abstract class AiKeysRepository {
  Future<ApiResult<AiKeys>> list();

  /// [purpose]: general (reading) or spec_lookup. With [use] it is put to
  /// that use at once. The new key's id.
  Future<ApiResult<int>> add(
      {required String label, required String key, String purpose = 'general', String tier = 'unknown', String? model, bool use = false, String? note});

  /// Choose the key for [purpose]; null goes back to the server's key (for
  /// reading) or to the reading key (for the lookup).
  Future<ApiResult<bool>> use(String purpose, int? id);

  /// Only what is given changes; an empty [model] or [note] clears it, a
  /// [newKey] replaces the key.
  Future<ApiResult<bool>> update(int id, {String? label, String? tier, String? model, String? note, String? newKey});

  /// Stop using the key and blank it on the server.
  Future<ApiResult<bool>> retire(int id);

  /// Ask Gemini a one-word question with key [id].
  Future<ApiResult<AiPing>> ping(int id);

  /// Makes [id] the spare, or none with null (0301).
  Future<ApiResult<bool>> spare(int? id);

  /// 0307: a Claude key registered (the newest is the one used); its id.
  Future<ApiResult<int>> addClaude({required String label, required String key, String? model, String? note});

  /// No longer used.
  Future<ApiResult<bool>> retireClaude(int id);
}

class AiKeysRepositoryImpl implements AiKeysRepository {
  AiKeysRepositoryImpl(this._rest, this._functions);

  final Dio _rest;
  final Dio _functions;

  Future<ApiResult<T>> _rpc<T>(String name, Map<String, dynamic> body, T Function(Object? data) read) async {
    try {
      final r = await _rest.post('/rpc/$name', data: body);
      return ApiSuccess(read(r.data));
    } on DioException catch (e) {
      return mapDioError<T>(e);
    }
  }

  @override
  Future<ApiResult<AiKeys>> list() =>
      _rpc('ai_keys_list', const {}, (d) => d is Map ? AiKeys.fromJson(d.cast()) : const AiKeys());

  @override
  Future<ApiResult<int>> add(
          {required String label, required String key, String purpose = 'general', String tier = 'unknown', String? model, bool use = false, String? note}) =>
      _rpc('ai_key_add_for', {
        'p_purpose': purpose,
        'p_label': label,
        'p_key': key,
        'p_tier': tier,
        'p_model': model,
        'p_activate': use,
        'p_note': note,
      }, (d) => (d as num).toInt());

  @override
  Future<ApiResult<bool>> use(String purpose, int? id) => _rpc('ai_key_use', {'p_purpose': purpose, 'p_id': id}, (d) => d == true);

  @override
  Future<ApiResult<bool>> update(int id, {String? label, String? tier, String? model, String? note, String? newKey}) =>
      _rpc('ai_key_update', {
        'p_id': id,
        'p_label': label,
        'p_tier': tier,
        'p_model': model,
        'p_note': note,
        'p_new_key': newKey,
      }, (d) => d == true);

  @override
  Future<ApiResult<bool>> retire(int id) => _rpc('ai_key_retire', {'p_id': id}, (d) => d == true);

  @override
  Future<ApiResult<bool>> spare(int? id) => _rpc('ai_key_spare', {'p_id': id}, (d) => d == true);

  @override
  Future<ApiResult<int>> addClaude({required String label, required String key, String? model, String? note}) =>
      _rpc('ai_claude_key_add', {'p_label': label, 'p_key': key, 'p_model': model, 'p_note': note}, (d) => (d as num).toInt());

  @override
  Future<ApiResult<bool>> retireClaude(int id) => _rpc('ai_claude_key_retire', {'p_id': id}, (d) => d == true);

  @override
  Future<ApiResult<AiPing>> ping(int id) async {
    try {
      final r = await _functions.post('/import-plan', data: {'mode': 'ai_ping', 'key_id': id});
      final d = r.data is Map ? (r.data as Map)['data'] : null;
      return ApiSuccess(d is Map ? AiPing.fromJson(d.cast()) : const AiPing(ok: false));
    } on DioException catch (e) {
      return mapDioError<AiPing>(e);
    }
  }
}

final aiKeysRepositoryProvider =
    Provider<AiKeysRepository>((ref) => AiKeysRepositoryImpl(ref.watch(restDioProvider), ref.watch(functionsDioProvider)));

final aiKeysProvider = FutureProvider.autoDispose<AiKeys>((ref) async =>
    (await ref.watch(aiKeysRepositoryProvider).list()).when(success: (d) => d, failure: (e) => throw Exception(e.message)));
