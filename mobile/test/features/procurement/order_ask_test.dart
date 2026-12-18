import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/home/presentation/dashboard_screen.dart';
import 'package:wms_mobile/features/procurement/domain/order_ask.dart';
import 'package:wms_mobile/features/procurement/presentation/order_ask_card.dart';
import 'package:wms_mobile/features/procurement/presentation/pc_ui.dart';
import 'package:wms_mobile/l10n/app_localizations_ja.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

PcAsk _reply({bool ai = true}) => PcAsk.fromJson(_json(ai: ai));

Map<String, dynamic> _json({bool ai = true}) => {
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
    };

const _admin = PcRights(edit: true, receive: true, ship: true, admin: true, systemAdmin: true);

void main() {
  testWidgets('the dashboard asks the order AI and shows the answer and where to go', (tester) async {
    final repo = FakeProcurementRepository()..askReply = _reply();
    await pumpPc(tester, const DashboardScreen(), repo, rights: _admin);
    expect(find.text('AIに注文を聞く（試験中・システム管理者のみ）'), findsOneWidget);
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
    await pumpPc(tester, const DashboardScreen(), repo, rights: _admin);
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
    await pumpPc(tester, const DashboardScreen(), repo, rights: _admin);
    await tester.enterText(find.byKey(const ValueKey('ask-q')), 'ZZZ-9');
    await tester.tap(find.byKey(const ValueKey('ask-go')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('ask-nothing')), findsOneWidget);
    expect(find.text('品番・JAN: ZZZ-9'), findsOneWidget);
  });

  test('品番 typed with spaces and commas, once each; the lines as Excel', () {
    expect(pcAskCodes(' ABC-1, ABC-2、ABC-1\nXY 9 '), ['ABC-1', 'ABC-2', 'XY', '9']);
    expect(pcAskCodes('  '), isEmpty);
    final bytes = pcAskXlsx(AppLocalizationsJa(), _reply());
    expect(bytes.length, greaterThan(1000));
  });

  testWidgets('品番 and 注文日 narrow the search, with no question; each line opens its order', (tester) async {
    final repo = FakeProcurementRepository()
      ..askReply = PcAsk.fromJson({
        ..._json(),
        'filtered': true,
        'answer': null,
        'ai': false,
        'ai_error': null,
      });
    await pumpPc(tester, const DashboardScreen(), repo, size: const Size(1400, 2400), rights: _admin);
    expect(find.text('品番・注文日で絞り込む'), findsOneWidget);
    // Nothing set, nothing asked.
    await tester.tap(find.byKey(const ValueKey('ask-go')));
    await tester.pumpAndSettle();
    expect(repo.askQuestions, isEmpty);
    await tester.enterText(find.byKey(const ValueKey('ask-codes')), 'ABC-120, ABC-121');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('ask-from')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1').first);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.textContaining('注文日 から: 20'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('ask-go')));
    await tester.pumpAndSettle();
    expect(repo.askQuestions, ['']);
    final (codes, from, to) = repo.askFilters.single;
    expect(codes, ['ABC-120', 'ABC-121']);
    expect(from?.day, 1);
    expect(to, isNull);
    // A filtered list shows 20 lines at first, and saves as Excel.
    expect(find.textContaining('ABC-129'), findsOneWidget);
    expect(find.byKey(const ValueKey('ask-xlsx')), findsOneWidget);
    // A line opens its order.
    await tester.ensureVisible(find.textContaining('ABC-125'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('ABC-125'));
    await tester.pumpAndSettle();
    expect(find.text('at /orders/31'), findsOneWidget);
  });

  testWidgets('the filter is cleared in one tap', (tester) async {
    final repo = FakeProcurementRepository()..askReply = _reply();
    await pumpPc(tester, const DashboardScreen(), repo, size: const Size(1400, 2000), rights: _admin);
    expect(find.byKey(const ValueKey('ask-clear')), findsNothing);
    await tester.enterText(find.byKey(const ValueKey('ask-codes')), 'ABC-1');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('ask-clear')));
    await tester.pump();
    expect(find.byKey(const ValueKey('ask-clear')), findsNothing);
    await tester.enterText(find.byKey(const ValueKey('ask-q')), 'ABC-1');
    await tester.tap(find.byKey(const ValueKey('ask-go')));
    await tester.pumpAndSettle();
    final (codes, from, to) = repo.askFilters.single;
    expect(codes, isEmpty);
    expect([from, to], [null, null]);
  });

  testWidgets('編集者・倉庫管理者 find orders by 品番・注文日 only; the AI question is not theirs yet', (tester) async {
    final repo = FakeProcurementRepository()..askReply = PcAsk.fromJson({..._json(), 'filtered': true, 'answer': null, 'ai': false});
    await pumpPc(tester, const DashboardScreen(), repo,
        size: const Size(1400, 2000), rights: const PcRights(edit: true, receive: true, ship: true, admin: true));
    expect(find.text('注文を探す（品番・注文日）'), findsOneWidget);
    expect(find.textContaining('AIに注文を聞く'), findsNothing);
    expect(find.byKey(const ValueKey('ask-q')), findsNothing);
    await tester.enterText(find.byKey(const ValueKey('ask-codes')), 'ABC-120');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('ask-go')));
    await tester.pumpAndSettle();
    expect(repo.askQuestions, ['']);
    expect(repo.askFilters.single.$1, ['ABC-120']);
    expect(find.textContaining('ABC-125'), findsOneWidget);
  });

  testWidgets('a state narrows the lines: 未納・納品済み・在庫・出庫済み, alone or with 品番', (tester) async {
    final repo = FakeProcurementRepository()..askReply = PcAsk.fromJson({..._json(), 'filtered': true, 'answer': null, 'ai': false});
    await pumpPc(tester, const DashboardScreen(), repo, size: const Size(1400, 2000));
    await tester.tap(find.byKey(const ValueKey('ask-state-stock')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('ask-go')));
    await tester.pumpAndSettle();
    expect(repo.askStates, ['stock']);
    expect(repo.askFilters.single.$1, isEmpty);
    await tester.tap(find.byKey(const ValueKey('ask-state-any')));
    await tester.enterText(find.byKey(const ValueKey('ask-codes')), 'ABC-1');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('ask-go')));
    await tester.pumpAndSettle();
    expect(repo.askStates.last, isNull);
  });
}
