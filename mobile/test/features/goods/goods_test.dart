import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/core/api/api_result.dart';
import 'package:wms_mobile/features/catalog/data/jan_photos.dart';
import 'package:wms_mobile/features/goods/domain/goods.dart';
import 'package:wms_mobile/features/goods/presentation/good_screen.dart';
import 'package:wms_mobile/features/goods/presentation/goods_screen.dart';

import '../../support/fake_goods_repository.dart';
import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

class _NoPhotos implements JanPhotoRepository {
  @override
  Future<ApiResult<List<JanPhoto>>> photos(List<String> jans, {bool look = false}) async => const ApiSuccess([]);

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

final _data = GoodsData.fromJson({
  'kinds': [
    {'id': 1, 'name_en': 'Ballpoint Pen', 'name_ja': 'ボールペン', 'path': ['文房具', '筆記具']},
    {'id': 2, 'name_en': 'Eraser', 'name_ja': '消しゴム', 'path': ['文房具']},
    {'id': 3, 'name_en': 'Metal Toy', 'name_ja': null, 'path': ['おもちゃ']},
  ],
  'goods': [
    {'key': 'PEN1', 'code': 'PEN-1', 'jan': '4909999000014', 'maker': 'テスト玩具', 'name': '青いペン', 'kind_id': 1, 'how': 'pl', 'cases': 2},
    {'key': 'PEN2', 'code': 'PEN-2', 'name': '黒いペン', 'kind_id': 1, 'how': 'name', 'cases': 1},
    {'key': 'ERA1', 'code': 'ERA-1', 'name': '白い消しゴム', 'kind_id': 2, 'how': 'hand', 'cases': 1},
    {'key': 'CAR1', 'code': 'CAR-1', 'kind_id': 3, 'how': 'pl', 'cases': 0, 'past': true},
    {'key': 'XX9', 'code': 'XX-9', 'name': '不明の品', 'kind_id': null, 'cases': 1},
  ],
});

void main() {
  test('the tree: categories, kinds, products; no kind first; past ones only when asked; searched', () {
    final top = goodsTree(_data, unknown: '不明');
    expect([for (final n in top) (n.name, n.total)], [('不明', 1), ('文房具', 3)]);
    expect([for (final n in top[1].children) (n.name, n.kind?.id, n.total)], [('Eraser', 2, 1), ('筆記具', null, 2)]);
    expect(goodsTree(_data, past: true, unknown: '不明').map((n) => n.name), ['不明', 'おもちゃ', '文房具']);
    expect(goodsTree(_data, q: 'pen2', unknown: '不明').single.total, 1);
    expect(goodsTree(_data, q: 'ballpoint', unknown: '不明').single.total, 2);
    // As drawn: a closed branch hides what is under it; the lines go on.
    expect(goodsRows(top, (_) => false).length, 2);
    final rows = goodsRows(top, (_) => true);
    expect([for (final r in rows) r.node?.name ?? r.good!.code],
        ['不明', 'XX-9', '文房具', 'Eraser', 'ERA-1', '筆記具', 'Ballpoint Pen', 'PEN-1', 'PEN-2']);
    expect(rows[4].rails, [false, true]);
    expect(rows.last.last, isTrue);
    expect(goodsTable(top)[2], ['文房具', '筆記具', null, null, 'Ballpoint Pen', 'ボールペン', 'テスト玩具', 'PEN-1', '4909999000014', '青いペン']);
  });

  testWidgets('a product of the tree opens its own page', (tester) async {
    final goods = FakeGoodsRepository()..data = _data;
    await pumpPc(tester, const GoodsScreen(), FakeProcurementRepository(), goods: goods);
    expect(find.byKey(const ValueKey('good-PEN1')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('node-/文房具')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('node-/文房具/筆記具')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('node-/文房具/筆記具/#Ballpoint Pen')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('good-PEN1')));
    await tester.pumpAndSettle();
    expect(find.text('at /goods/PEN1'), findsOneWidget);
  });

  testWidgets('a product\'s page: what it is, its carton, its orders; its kind put right', (tester) async {
    final goods = FakeGoodsRepository()
      ..data = _data
      ..details['PEN1'] = GoodsDetail.fromJson({
        ...{'key': 'PEN1', 'code': 'PEN-1', 'jan': '4909999000014', 'maker': 'テスト玩具', 'name': '青いペン', 'kind_id': 1, 'how': 'pl'},
        'kind': {'id': 1, 'name_en': 'Ballpoint Pen', 'name_ja': 'ボールペン', 'path': ['文房具', '筆記具']},
        'pl_seen': 3,
        'carton': {'pcs': 100, 'l': 40, 'w': 30, 'h': 20.5, 'kg': 5.2, 'source': 'PL'},
        'known': {'weight_g': 12},
        'cases': [
          {'case_id': 7, 'order_no': 'OD-000007', 'supplier': 'テスト通商', 'made_on': '2026-12-01', 'qty': 300},
        ],
      });
    await pumpPc(tester, const GoodScreen(goodKey: 'PEN1'), FakeProcurementRepository(),
        goods: goods, overrides: [janPhotoRepositoryProvider.overrideWithValue(_NoPhotos())]);
    expect(find.text('Ballpoint Pen'), findsNWidgets(2));
    expect(find.textContaining('1箱 100 個・40×30×20.5 cm・5.2 kg'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('good-fix')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('新しい種類を作る'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('goods-name-en')), 'Gel Pen');
    await tester.enterText(find.byKey(const ValueKey('goods-path')), '文房具 > 筆記具');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('goods-save')));
    await tester.pumpAndSettle();
    final (code, id, en, path) = goods.kindsSet.single;
    expect((code, id, en), ('PEN-1', null, 'Gel Pen'));
    expect(path, ['文房具', '筆記具']);
    await tester.tap(find.byKey(const ValueKey('good-case-7')));
    await tester.pumpAndSettle();
    expect(find.text('at /cases/7'), findsOneWidget);
  });
}
