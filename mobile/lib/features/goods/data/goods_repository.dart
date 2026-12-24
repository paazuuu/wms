import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_error_mapper.dart';
import '../../../core/api/api_result.dart';
import '../../../core/api/clients.dart';
import '../domain/goods.dart';

abstract class GoodsRepository {
  Future<ApiResult<GoodsData>> tree();

  /// One product by its key (its 品番 or JAN); null when there is none.
  Future<ApiResult<GoodsDetail?>> good(String key);

  /// A person says what [g] is: a kind there already ([kindId]), or a new one.
  Future<ApiResult<int>> setKind(Good g, {int? kindId, String? nameEn, String? nameJa, List<String> path = const []});

  /// A kind put right: its names, the categories above it.
  Future<ApiResult<bool>> saveKind(GoodsKind k);

  /// What the packing lists made before call their goods, learnt.
  Future<ApiResult<int>> learn(List<({String code, String nameEn, String? maker})> items);
}

class GoodsRepositoryImpl implements GoodsRepository {
  GoodsRepositoryImpl(this._rest);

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
  Future<ApiResult<GoodsData>> tree() => _rpc('goods_tree', const {}, (d) => GoodsData.fromJson((d as Map).cast()));

  @override
  Future<ApiResult<GoodsDetail?>> good(String key) =>
      _rpc('goods_get', {'p_key': key}, (d) => d is Map ? GoodsDetail.fromJson(d.cast()) : null);

  @override
  Future<ApiResult<int>> setKind(Good g, {int? kindId, String? nameEn, String? nameJa, List<String> path = const []}) =>
      _rpc('goods_set', {
        'p': {
          'code': g.code,
          'jan': g.jan,
          'maker': g.maker,
          'name': g.name,
          if (kindId != null) 'kind_id': kindId else ...{'name_en': nameEn, 'name_ja': nameJa, 'path': path},
        },
      }, (d) => (d as num).toInt());

  @override
  Future<ApiResult<bool>> saveKind(GoodsKind k) => _rpc('goods_kind_set', {
        'p': {'id': k.id, 'name_en': k.nameEn, 'name_ja': k.nameJa, 'path': k.path},
      }, (d) => d == true);

  @override
  Future<ApiResult<int>> learn(List<({String code, String nameEn, String? maker})> items) => _rpc('goods_learn', {
        'p': {
          'source': 'pl',
          'items': [for (final x in items) {'code': x.code, 'name_en': x.nameEn, 'maker': x.maker}],
        },
      }, (d) => d is num ? d.toInt() : 0);
}

final goodsRepositoryProvider = Provider<GoodsRepository>((ref) => GoodsRepositoryImpl(ref.watch(restDioProvider)));

final goodsTreeProvider = FutureProvider.autoDispose<GoodsData>((ref) async =>
    (await ref.watch(goodsRepositoryProvider).tree()).when(success: (d) => d, failure: (e) => throw Exception(e.message)));

final goodsDetailProvider = FutureProvider.autoDispose.family<GoodsDetail?, String>((ref, key) async =>
    (await ref.watch(goodsRepositoryProvider).good(key)).when(success: (d) => d, failure: (e) => throw Exception(e.message)));
