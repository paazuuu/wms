import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_error_mapper.dart';
import '../../../core/api/api_result.dart';
import '../../delivery/application/delivery_providers.dart';
import '../domain/app_notification.dart';

/// 通知 (0230): read, marked read, and which kinds are wanted.
abstract class NotificationRepository {
  Future<ApiResult<NotificationFeed>> list({int limit = 50});

  /// [ids] marked read, or all of them when null. How many were.
  Future<ApiResult<int>> markRead([List<int>? ids]);

  /// The kinds switched off.
  Future<ApiResult<Set<String>>> offKinds();

  Future<ApiResult<bool>> setOffKinds(Set<String> off);
}

class NotificationRepositoryImpl implements NotificationRepository {
  NotificationRepositoryImpl(this._rest);

  final Dio _rest;

  @override
  Future<ApiResult<NotificationFeed>> list({int limit = 50}) async {
    try {
      final r = await _rest.post('/rpc/notifications_list', data: {'p_limit': limit});
      return ApiSuccess(r.data is Map
          ? NotificationFeed.fromJson((r.data as Map).cast<String, dynamic>())
          : const NotificationFeed(loaded: true));
    } on DioException catch (e) {
      return mapDioError(e);
    }
  }

  @override
  Future<ApiResult<int>> markRead([List<int>? ids]) async {
    try {
      final r = await _rest.post('/rpc/notifications_mark_read', data: {'p_ids': ids});
      return ApiSuccess((r.data as num?)?.toInt() ?? 0);
    } on DioException catch (e) {
      return mapDioError(e);
    }
  }

  @override
  Future<ApiResult<Set<String>>> offKinds() async {
    try {
      final r = await _rest.post('/rpc/notification_prefs_get', data: const <String, dynamic>{});
      final off = r.data is Map ? (r.data as Map)['off'] : null;
      return ApiSuccess({for (final k in (off is List ? off : const [])) '$k'});
    } on DioException catch (e) {
      return mapDioError(e);
    }
  }

  @override
  Future<ApiResult<bool>> setOffKinds(Set<String> off) async {
    try {
      final r = await _rest.post('/rpc/notification_prefs_set', data: {'p_off': off.toList()});
      return ApiSuccess(r.data == true);
    } on DioException catch (e) {
      return mapDioError(e);
    }
  }
}

final notificationRepositoryProvider =
    Provider<NotificationRepository>((ref) => NotificationRepositoryImpl(ref.watch(restDioProvider)));

final notificationOffKindsProvider = FutureProvider.autoDispose<Set<String>>((ref) async =>
    (await ref.watch(notificationRepositoryProvider).offKinds())
        .when(success: (d) => d, failure: (f) => throw Exception(f.message)));
