import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/product/application/product_filter.dart';
import 'package:wms_mobile/features/product/presentation/category_filter.dart';

import '../../support/harness.dart';

const _pen = '文房具 > 筆記具 > ボールペン > ゲル';
const _refill = '文房具 > 筆記具 > 替芯 > ボールペン替芯 > ゲル';
const _sharp = '文房具 > 筆記具 > シャープペン';

void main() {
  test('counts at every level, and none for those with no category', () {
    final c = categoryCounts([_pen, _refill, _sharp, null]);
    expect(c['文房具'], 3);
    expect(c['文房具 > 筆記具 > ボールペン'], 1);
    expect(c[unplacedCategory], 1);
  });

  test('a level chosen takes in everything under it; "no category" those with none', () {
    expect(inChosenCategories(_pen, {}), isTrue);
    expect(inChosenCategories(_pen, {'文房具 > 筆記具'}), isTrue);
    expect(inChosenCategories(_sharp, {'文房具 > 筆記具 > ボールペン'}), isFalse);
    expect(inChosenCategories(null, {unplacedCategory}), isTrue);
    expect(inChosenCategories(_pen, {unplacedCategory}), isFalse);
  });

  test('a file is counted once per level, and kept when any of its products is in', () {
    final c = categoryCountsOfGroups([
      [_pen, _refill],
      [_sharp],
      <String>[],
    ]);
    expect(c['文房具 > 筆記具'], 2);
    expect(c[unplacedCategory], 1);
    expect(anyInChosenCategories([_sharp, _pen], {'文房具 > 筆記具 > ボールペン'}), isTrue);
    expect(anyInChosenCategories([_sharp], {'文房具 > 筆記具 > ボールペン'}), isFalse);
    expect(anyInChosenCategories(<String>[], {unplacedCategory}), isTrue);
  });

  testWidgets('the picker: found by an upper or lower name, chosen, cleared', (tester) async {
    await tester.binding.setSurfaceSize(const Size(900, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    var chosen = <String>{};
    await pumpApp(
      tester,
      Scaffold(
        body: StatefulBuilder(
          builder: (context, set) => CategoryFilterChip(
            counts: categoryCounts([_pen, _refill, _sharp]),
            chosen: chosen,
            onChanged: (v) => set(() => chosen = v),
          ),
        ),
      ),
    );
    expect(find.text('カテゴリー: すべて'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('cf-chip')));
    await tester.pumpAndSettle();
    // The tree: every level, upper first.
    expect(find.byKey(const ValueKey('cf-opt-文房具')), findsOneWidget);
    expect(find.byKey(const ValueKey('cf-opt-文房具 > 筆記具 > ボールペン')), findsOneWidget);
    // A lower name typed: the levels of that name, wherever they sit.
    await tester.enterText(find.byKey(const ValueKey('cf-search')), 'ゲル');
    await tester.pump();
    expect(find.byKey(const ValueKey('cf-opt-$_pen')), findsOneWidget);
    expect(find.byKey(const ValueKey('cf-opt-$_refill')), findsOneWidget);
    expect(find.byKey(const ValueKey('cf-opt-文房具')), findsNothing);
    expect(find.text('文房具 > 筆記具 > ボールペン'), findsOneWidget, reason: 'where it sits');
    await tester.tap(find.byKey(const ValueKey('cf-opt-$_pen')));
    await tester.pump();
    expect(chosen, {_pen});
    await tester.tap(find.byKey(const ValueKey('cf-done')));
    await tester.pumpAndSettle();
    expect(find.text('カテゴリー: ゲル'), findsOneWidget);
    // Cleared at once.
    await tester.tap(find.byKey(const ValueKey('cf-chip')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('cf-clear')));
    await tester.pump();
    expect(chosen, isEmpty);
  });
}
