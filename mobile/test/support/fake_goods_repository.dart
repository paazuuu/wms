import 'package:wms_mobile/core/api/api_result.dart';
import 'package:wms_mobile/features/goods/data/goods_repository.dart';
import 'package:wms_mobile/features/goods/domain/goods.dart';

class FakeGoodsRepository implements GoodsRepository {
  GoodsData data = const GoodsData();
  final details = <String, GoodsDetail>{};
  final kindsSet = <(String?, int?, String?, List<String>)>[];
  final kindsSaved = <GoodsKind>[];
  final learnt = <({String code, String nameEn, String? maker})>[];

  @override
  Future<ApiResult<GoodsData>> tree() async => ApiSuccess(data);

  @override
  Future<ApiResult<GoodsDetail?>> good(String key) async => ApiSuccess(details[key]);

  @override
  Future<ApiResult<int>> setKind(Good g, {int? kindId, String? nameEn, String? nameJa, List<String> path = const []}) async {
    kindsSet.add((g.code, kindId, nameEn, path));
    return const ApiSuccess(1);
  }

  @override
  Future<ApiResult<bool>> saveKind(GoodsKind k) async {
    kindsSaved.add(k);
    return const ApiSuccess(true);
  }

  @override
  Future<ApiResult<int>> learn(List<({String code, String nameEn, String? maker})> items) async {
    learnt.addAll(items);
    return ApiSuccess(items.length);
  }
}
