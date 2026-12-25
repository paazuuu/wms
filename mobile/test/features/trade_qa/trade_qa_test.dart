import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/core/api/api_result.dart';
import 'package:wms_mobile/features/procurement/presentation/pc_ui.dart';
import 'package:wms_mobile/features/trade_qa/data/trade_qa_repository.dart';
import 'package:wms_mobile/features/trade_qa/domain/trade_qa.dart';
import 'package:wms_mobile/features/trade_qa/presentation/trade_qa_screen.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

void main() {
  final all = [
    for (final x in jsonDecode(File('assets/data/trade_qa.json').readAsStringSync()) as List) TradeQa.fromJson((x as Map).cast()),
  ];
  List<String> ids(String q) => [for (final x in tradeFind(all, q)) x.id];

  test('every question is under a heading, with its page', () {
    expect(all.length, greaterThan(35));
    for (final x in all) {
      expect(tradeGroups, contains(x.group), reason: x.id);
      expect(x.url, startsWith('https://www.'), reason: x.id);
    }
    expect({for (final x in all) x.group}, tradeGroups.toSet());
  });

  test('found by a word, by several, and as it is spoken', () {
    expect(ids('還付').first, 'tax');
    expect(ids('ＦＯＢ'), contains('incoterms'));
    expect(ids('輸入 保存').first, 'import_keep');
    expect(ids('ペンのインクは危険物になりますか？').first, 'danger');
    expect(ids('姉妹会社に安く売りたい').first, 'sister');
    expect(ids('返品された商品の税金').take(2), contains('returned'));
    expect(ids('zzzz'), isEmpty);
    expect(ids('  '), hasLength(all.length));
  });

  final overrides = [tradeQaProvider.overrideWith((ref) async => all)];

  testWidgets('the headings open to the questions, a question to its points, how we do it and its page', (tester) async {
    await pumpPc(tester, const TradeQaScreen(), FakeProcurementRepository(), overrides: overrides, rights: const PcRights());
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('tq-ask')), findsNothing); // the AI: the system administrator's, for now
    expect(find.byKey(const ValueKey('tq-pl')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('tq-group-papers')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('tq-pl')));
    await tester.pumpAndSettle();
    expect(find.textContaining('容積などを書きます'), findsOneWidget);
    expect(find.textContaining('このアプリでは：'), findsOneWidget);
    expect(find.text('最後の確認先：通関業者'), findsOneWidget);
    expect(find.text('ジェトロのページを開く'), findsOneWidget);
    expect(find.textContaining('読んだ日 2026/12/25'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('tq-q')), '増値税');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('tq-group-papers')), findsNothing);
    expect(find.byKey(const ValueKey('tq-vat')), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('tq-q')), 'zzzz');
    await tester.pumpAndSettle();
    expect(find.textContaining('当てはまる質問がありません'), findsOneWidget);
  });

  testWidgets('the AI: its points with their pages numbered, what is not said, who to ask; out of use, said so', (tester) async {
    var answer = const TradeAnswer(points: [
      (text: '書類は5年間とっておきます。', ids: ['keep']),
      (text: 'INVとPLも入ります。', ids: ['docs', 'keep']),
    ], missing: '箱の写真のことは書かれていません。');
    final sent = <(String, String)>[];
    await pumpPc(tester, const TradeQaScreen(), FakeProcurementRepository(), rights: const PcRights(systemAdmin: true), overrides: [
      ...overrides,
      tradeAskProvider.overrideWithValue((q, lang) async {
        sent.add((q, lang));
        return ApiSuccess(answer);
      }),
    ]);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('tq-q')), ' 書類はいつまで置く？ ');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('tq-ask')));
    await tester.pumpAndSettle();
    expect(sent, [('書類はいつまで置く？', 'ja')]);
    expect(find.textContaining('書類は5年間とっておきます。 [1]'), findsOneWidget);
    expect(find.textContaining('INVとPLも入ります。 [2][1]'), findsOneWidget);
    expect(find.textContaining('[1] 税関「輸出の書類は何年とっておく？」'), findsOneWidget);
    expect(find.text('箱の写真のことは書かれていません。'), findsOneWidget);
    expect(find.text('最後の確認先：税関・税理士・税務署・通関業者'), findsOneWidget);

    answer = const TradeAnswer(ai: false, aiError: 'quota');
    await tester.tap(find.byKey(const ValueKey('tq-ask')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('tq-no-ai')), findsOneWidget);
    expect(find.textContaining('最後の確認先'), findsNothing);
  });

  test('read half a year ago: to be looked at again', () {
    expect(all.first.old(DateTime(2027, 1, 10)), isFalse);
    expect(all.first.old(DateTime(2027, 7, 10)), isTrue);
  });
}
