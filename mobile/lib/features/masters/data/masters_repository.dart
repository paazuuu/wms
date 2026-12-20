import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_error_mapper.dart';
import '../../../core/api/api_result.dart';
import '../../../core/api/clients.dart';

/// A warehouse the person may see, or a supplier: an id and a name.
class Named extends Equatable {
  const Named(this.id, this.name, {this.code});

  final int id;
  final String name;
  final String? code;

  @override
  List<Object?> get props => [id, name, code];
}

abstract class MastersRepository {
  Future<ApiResult<List<Named>>> warehouses();
  Future<ApiResult<List<Named>>> suppliers();
}

class MastersRepositoryImpl implements MastersRepository {
  MastersRepositoryImpl(this._rest);

  final Dio _rest;

  Future<ApiResult<List<Named>>> _get(String table, String order, {Map<String, String> where = const {}}) async {
    try {
      final r = await _rest.get('/$table', queryParameters: {'select': 'id,name,code', 'order': order, ...where});
      return ApiSuccess([
        for (final e in (r.data is List ? r.data as List : const []).whereType<Map>())
          Named((e['id'] as num).toInt(), '${e['name'] ?? ''}', code: e['code']?.toString()),
      ]);
    } on DioException catch (e) {
      return mapDioError(e);
    }
  }

  @override
  Future<ApiResult<List<Named>>> warehouses() => _get('warehouses', 'id');

  @override
  // A supplier made part of another (統合, 0306) is not chosen any more.
  Future<ApiResult<List<Named>>> suppliers() => _get('delivery_suppliers', 'name', where: const {'status': 'eq.active'});
}

final mastersRepositoryProvider = Provider<MastersRepository>((ref) => MastersRepositoryImpl(ref.watch(restDioProvider)));

final warehousesProvider = FutureProvider<List<Named>>((ref) async =>
    (await ref.watch(mastersRepositoryProvider).warehouses()).when(success: (d) => d, failure: (_) => const []));

final suppliersProvider = FutureProvider<List<Named>>((ref) async =>
    (await ref.watch(mastersRepositoryProvider).suppliers()).when(success: (d) => d, failure: (_) => const []));
