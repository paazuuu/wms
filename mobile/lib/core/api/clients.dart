import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import '../errors/error_reporter.dart';
import '../providers.dart';
import 'supabase_auth_interceptor.dart';

/// The three ways to the server, each signed in as the person (the token
/// refreshed when it runs out) and each reporting what fails to エラーログ:
/// the database's functions (PostgREST), the edge functions, and storage.
Dio _signedIn(Ref ref, String baseUrl) {
  final dio = Dio(BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: AppConfig.connectTimeout,
    receiveTimeout: AppConfig.receiveTimeout,
    headers: {
      'Accept': 'application/json',
      'apikey': AppConfig.supabaseAnonKey,
      'Authorization': 'Bearer ${AppConfig.supabaseAnonKey}',
    },
  ));
  SupabaseAuthInterceptor(
    storage: ref.watch(supabaseSessionStorageProvider),
    refresher: ref.watch(supabaseTokenRefresherProvider),
  ).attachTo(dio);
  dio.interceptors.add(ErrorLogInterceptor());
  return dio;
}

final restDioProvider = Provider<Dio>((ref) => _signedIn(ref, '${AppConfig.supabaseUrl}/rest/v1'));

final functionsDioProvider = Provider<Dio>((ref) => _signedIn(ref, AppConfig.functionsBaseUrl));

final storageDioProvider = Provider<Dio>((ref) => _signedIn(ref, AppConfig.storageBaseUrl));
