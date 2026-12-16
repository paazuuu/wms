import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/home/presentation/dashboard_screen.dart';
import 'package:wms_mobile/features/procurement/domain/order_ask.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

PcAsk _reply({bool ai = true}) => PcAsk.fromJson({
      'answer': ai ? 'OD-000031（テスト通商）の ABC-123 は 2026/11/20 に SH-000007 で 100 個出荷しました。' : null,
      'targets': [
        {'kind': 'order', 'id': 31, 'label': 'OD-000031 · テスト通商 · ABC-123 テストペン', 'why': '出荷済みの注文'},
        {'kind': 'shipment', 'id': 7, 'label': 'SH-000007 · 2026-11-20 · 天津', 'why': ''},
      ],
      'plan': {
        'codes': ['ABC-123'],
        'words': [],
        'suppliers': ['テスト通商'],
        'orders': [],
        'ships': [],
        'from': '2026-10-01',
        'to': '2026-10-31',
        'date_of': 'order',
      },
      'widened': ['supplier'],
      'total': 12,
      'lines': [
        for (var i = 0; i < 10; i++)
          {
            'order_id': 31,
            'order_no': 'OD-000031',
            'order_day': '2026-10-16',
            'case_id': 4,
            'case_no': 'PC-000004',
            'supplier_name': 'テスト通商',
            'product_code': 'ABC-12$i',
            'jan': '4909999000014',
            'name': 'テストペン',
            'wished_qty': 400,
            'confirmed_qty': 300,
            'delivered_qty': 300,
            'shipped_qty': 100,
            'ships': [
              {'id': 7, 'no': 'SH-000007', 'status': 'shipped', 'on': '2026-11-20', 'to': '天津', 'qty': 100},
            ],
          },
      ],
      'prices': [
        {'supplier_name': 'テスト通商', 'code': 'ABC-123', 'unit_price': 110, 'observed_on': '2026-10-20', 'file_name': '見積.xlsx'},
      ],
      'ai': ai,
      'ai_error': ai ? null : 'quota',
    });

void main() {
  testWidgets('the dashboard asks the order AI and shows the answer and where to go', (tester) async {
    final repo = FakeProcurementRepository()..askReply = _reply();
    await pumpPc(tester, const DashboardScreen(), repo);
    expect(find.text('AIに注文を聞く'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('ask-q')), '10月に頼んだ ABC-123 はいつ出荷した？');
    await tester.tap(find.byKey(const ValueKey('ask-go')));
    await tester.pumpAndSettle();
    expect(repo.askQuestions, ['10月に頼んだ ABC-123 はいつ出荷した？']);
    expect(find.textContaining('SH-000007 で 100 個出荷'), findsOneWidget);
    // What was looked for, and what was let go of.
    expect(find.text('品番・JAN: ABC-123'), findsOneWidget);
    expect(find.text('仕入先: テスト通商'), findsOneWidget);
    expect(find.text('2026/10/01〜2026/10/31（注文日）'), findsOneWidget);
    expect(find.textContaining('仕入先の条件を外して'), findsOneWidget);
    // The lines: 8 at first, then all; how many in all.
    expect(find.text('見つかった明細 12 件'), findsOneWidget);
    expect(find.text('上位 10 件を表示（全 12 件）'), findsOneWidget);
    expect(find.textContaining('ABC-127'), findsOneWidget);
    expect(find.textContaining('ABC-128'), findsNothing);
    await tester.ensureVisible(find.byKey(const ValueKey('ask-more')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('ask-more')));
    await tester.pumpAndSettle();
    expect(find.textContaining('ABC-129'), findsOneWidget);
    expect(find.text('希望 400・正式 300・納品 300・出荷 100'), findsWidgets);
    expect(find.text('過去の単価'), findsOneWidget);
    // Where to go.
    await tester.ensureVisible(find.byKey(const ValueKey('ask-go-shipment-7')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('ask-go-shipment-7')));
    await tester.pumpAndSettle();
    expect(find.text('at /shipments/7'), findsOneWidget);
  });

  testWidgets('without the AI the orders found are still given, and why', (tester) async {
    final repo = FakeProcurementRepository()..askReply = _reply(ai: false);
    await pumpPc(tester, const DashboardScreen(), repo);
    await tester.enterText(find.byKey(const ValueKey('ask-q')), 'ABC-123');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('ask-answer')), findsNothing);
    expect(find.textContaining('AIの無料枠の上限'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('ask-go-order-31')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('ask-go-order-31')));
    await tester.pumpAndSettle();
    expect(find.text('at /orders/31'), findsOneWidget);
  });

  testWidgets('nothing found says so', (tester) async {
    final repo = FakeProcurementRepository()..askReply = PcAsk.fromJson({'plan': {'codes': ['ZZZ-9']}, 'total': 0, 'ai': false});
    await pumpPc(tester, const DashboardScreen(), repo);
    await tester.enterText(find.byKey(const ValueKey('ask-q')), 'ZZZ-9');
    await tester.tap(find.byKey(const ValueKey('ask-go')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('ask-nothing')), findsOneWidget);
    expect(find.text('品番・JAN: ZZZ-9'), findsOneWidget);
  });
}
