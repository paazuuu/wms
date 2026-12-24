import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:wms_mobile/core/api/api_result.dart';
import 'package:wms_mobile/core/api/supabase_auth_interceptor.dart';
import 'package:wms_mobile/core/providers.dart';
import 'package:wms_mobile/core/storage/supabase_session_storage.dart';
import 'package:wms_mobile/features/auth/application/auth_controller.dart';
import 'package:wms_mobile/features/auth/data/auth_repository.dart';
import 'package:wms_mobile/features/auth/domain/auth_user.dart';
import 'package:wms_mobile/features/home/application/shell_state.dart';
import 'package:wms_mobile/features/home/domain/nav.dart';
import 'package:wms_mobile/features/home/presentation/app_shell.dart';
import 'package:wms_mobile/features/masters/data/masters_repository.dart';
import 'package:wms_mobile/features/procurement/data/procurement_repository.dart';
import 'package:wms_mobile/features/procurement/domain/double_pay.dart';
import 'package:wms_mobile/features/procurement/domain/order.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/procurement/presentation/documents_screen.dart';
import 'package:wms_mobile/features/procurement/presentation/order_new_screen.dart';
import 'package:wms_mobile/features/procurement/presentation/orders_screen.dart';
import 'package:wms_mobile/features/procurement/presentation/pay_reports.dart';
import 'package:wms_mobile/features/procurement/presentation/pc_ui.dart';
import 'package:wms_mobile/l10n/app_localizations.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

class _Store implements SecureKeyValueStore {
  final values = <String, String>{};
  @override
  Future<String?> read(String key) async => values[key];
  @override
  Future<void> write(String key, String value) async => values[key] = value;
  @override
  Future<void> delete(String key) async => values.remove(key);
}

class _Auth implements AuthRepository {
  @override
  Future<ApiResult<AuthUser>> currentUser() async =>
      const ApiSuccess(AuthUser(id: 'u1', email: 'staff@example.com', name: '倉庫 太郎'));
  @override
  Future<ApiResult<AuthUser>> login(String email, String password) => currentUser();
  @override
  Future<void> logout() async {}
}

PcOrderRow _row(int id, {Set<PcStage> reached = const {}, List<(int, String, PcStatus, bool, bool)> suppliers = const [], int? wh}) =>
    PcOrderRow(id: id, orderNo: 'OD-00000$id', suppliers: suppliers, reached: reached, warehouseId: wh);

final _rows = [
  _row(1, suppliers: [(1, 'A商事', PcStatus.inquiry, false, false)], wh: 1), // 返信待ち
  _row(2, reached: {PcStage.answer}, suppliers: [(2, 'B商事', PcStatus.answered, false, false)], wh: 2), // 正式発注待ち
  _row(3,
      reached: {PcStage.answer, PcStage.confirm},
      suppliers: [(3, 'C商事', PcStatus.confirmed, true, false)],
      wh: 1), // 支払・納品待ち
];

Future<GoRouter> _pumpShell(WidgetTester tester, FakeProcurementRepository repo,
    {Size size = const Size(1400, 900), String at = '/', List<Override> overrides = const []}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(initialLocation: at, routes: [
    ShellRoute(
      builder: (_, s, child) => AppShell(location: s.uri.toString(), child: child),
      routes: [
        GoRoute(path: '/', builder: (_, __) => const Text('dashboard')),
        GoRoute(
          path: '/orders',
          builder: (_, s) => OrdersScreen(
              key: ValueKey('o-${s.uri.queryParameters['waiting']}'),
              waiting: s.uri.queryParameters['waiting'],
              q: s.uri.queryParameters['q']),
        ),
        GoRoute(path: '/documents', builder: (_, __) => const DocumentsScreen()),
        GoRoute(path: '/:a', builder: (_, s) => Text('at ${s.uri}')),
        GoRoute(path: '/:a/:b', builder: (_, s) => Text('at ${s.uri}')),
      ],
    ),
  ]);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      procurementRepositoryProvider.overrideWithValue(repo),
      pcRightsProvider.overrideWithValue(const PcRights(edit: true, receive: true, ship: false)),
      warehousesProvider.overrideWith((ref) async => const [Named(1, '東京倉庫'), Named(2, '大阪倉庫')]),
      suppliersProvider.overrideWith((ref) async => const <Named>[]),
      authRepositoryProvider.overrideWithValue(_Auth()),
      supabaseTokenRefresherProvider.overrideWithValue(
          SupabaseTokenRefresher(storage: SupabaseSessionStorage(_Store()), refresh: (_) async => null)),
      ...overrides,
    ],
    child: MaterialApp.router(
      routerConfig: router,
      locale: const Locale('ja'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
    ),
  ));
  await tester.pumpAndSettle();
  return router;
}

void main() {
  group('navFor', () {
    test('a waiting view, a list and a detail each find their place in the menu', () {
      expect(navFor('/orders?waiting=pay').$2?.id, 'wait_pay');
      expect(navFor('/orders?waiting=pay').$1?.id, 'orders');
      expect(navFor('/orders?waiting=delivery').$1?.id, 'warehouse');
      expect(navFor('/orders').$2?.id, 'orders');
      expect(navFor('/orders?q=ABC').$2?.id, 'orders');
      expect(navFor('/orders/12').$2?.id, 'orders');
      expect(navFor('/cases/3').$2?.id, 'orders');
      expect(navFor('/orders/new').$2?.id, 'order_new');
      expect(navFor('/shipments/new').$2?.id, 'packing');
      expect(navFor('/shipments/4').$2?.id, 'shipments');
      expect(navFor('/documents').$1?.id, 'library');
      expect(navFor('/').$2, isNull);
      expect(isDetailLocation('/orders/12'), isTrue);
      expect(isDetailLocation('/orders/new'), isFalse);
      expect(isDetailLocation('/orders?waiting=pay'), isFalse);
    });

    test('an order waits at the step it has not passed', () {
      expect([for (final s in ['answer', 'confirm', 'pay', 'delivery']) _rows[0].waitingAt(s)], [true, false, false, false]);
      expect([for (final s in ['answer', 'confirm', 'pay', 'delivery']) _rows[1].waitingAt(s)], [false, true, false, false]);
      expect([for (final s in ['answer', 'confirm', 'pay', 'delivery']) _rows[2].waitingAt(s)], [false, false, true, true]);
      expect(const PcOrderRow(id: 9, orderNo: 'x', closed: true).waitingAt('answer'), isFalse);
    });
  });

  group('OpenTabs', () {
    test('opens each place once, and closing the one shown goes to its neighbour', () {
      final t = OpenTabs();
      t.visit('/orders');
      t.visit('/orders/1');
      t.visit('/orders');
      expect(t.state, ['/', '/orders', '/orders/1']);
      expect(t.close('/orders/1', '/orders/1'), '/orders');
      expect(t.close('/', '/orders'), isNull);
      expect(t.state, ['/orders']);
    });
  });

  testWidgets('the sidebar is grouped by the work, counts what waits, and hides what one may not do', (tester) async {
    await _pumpShell(tester, FakeProcurementRepository(orderRows: _rows));
    expect(find.byKey(sidebarKey), findsOneWidget);
    // 試験版 (0314) first: 書類を入れる, お金の流れ.
    for (final h in ['試験版', '注文', '倉庫作業']) {
      expect(find.text(h), findsWidgets);
    }
    expect(find.byKey(const ValueKey('nav-wait_answer')), findsOneWidget);
    // Not allowed to ship: no packing.
    expect(find.byKey(const ValueKey('nav-packing')), findsNothing);
    // One order waits at each of 返信, 正式発注, 支払, 納品.
    for (final id in ['wait_answer', 'wait_confirm', 'wait_pay', 'wait_delivery']) {
      expect(find.descendant(of: find.byKey(ValueKey('nav-$id')), matching: find.text('1')), findsOneWidget, reason: id);
    }
    expect(find.text('倉庫 太郎'), findsOneWidget);
    await tester.scrollUntilVisible(find.byKey(const ValueKey('nav-documents')), 200,
        scrollable: find.descendant(of: find.descendant(of: find.byKey(sidebarKey), matching: find.byType(ListView)), matching: find.byType(Scrollable)).first);
    expect(find.text('資料'), findsWidgets);
  });

  testWidgets('a category of the menu folds and opens; a fold shows what waits in it, the filter still finds all', (tester) async {
    await _pumpShell(tester, FakeProcurementRepository(orderRows: _rows));
    expect(find.byKey(const ValueKey('nav-wait_delivery')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('nav-group-warehouse')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('nav-wait_delivery')), findsNothing);
    expect(find.byKey(const ValueKey('nav-stock')), findsNothing);
    // What waits inside is still counted on the heading.
    expect(find.descendant(of: find.byKey(const ValueKey('nav-group-warehouse')), matching: find.text('1')), findsOneWidget);
    // Looking for a menu shows it, folded or not.
    await tester.enterText(find.byKey(const ValueKey('menu-filter')), '在庫と');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('nav-stock')), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('menu-filter')), '');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('nav-group-warehouse')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('nav-wait_delivery')), findsOneWidget);
  });

  testWidgets('a waiting view lists only the orders waiting there, with the trail and a tab', (tester) async {
    final router = await _pumpShell(tester, FakeProcurementRepository(orderRows: _rows));
    await tester.tap(find.byKey(const ValueKey('nav-wait_pay')));
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.toString(), '/orders?waiting=pay');
    expect(find.text('OD-000003'), findsOneWidget);
    expect(find.text('OD-000001'), findsNothing);
    final trail = find.byKey(const ValueKey('breadcrumbs'));
    expect(find.descendant(of: trail, matching: find.text('ダッシュボード')), findsOneWidget);
    expect(find.descendant(of: trail, matching: find.text('注文')), findsOneWidget);
    expect(find.descendant(of: trail, matching: find.text('支払待ち')), findsOneWidget);
    // Two places open: the dashboard and this view.
    expect(find.byKey(tabStripKey), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('tab-close-/orders?waiting=pay')));
    await tester.pumpAndSettle();
    expect(find.text('dashboard'), findsOneWidget);
    expect(find.byKey(tabStripKey), findsNothing);
  });

  testWidgets('the warehouse picked narrows the counts and the lists', (tester) async {
    await _pumpShell(tester, FakeProcurementRepository(orderRows: _rows), at: '/orders');
    expect(find.text('OD-000002'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('warehouse-picker')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('東京倉庫').last);
    await tester.pumpAndSettle();
    expect(find.text('OD-000002'), findsNothing);
    expect(find.text('OD-000001'), findsOneWidget);
    expect(find.descendant(of: find.byKey(const ValueKey('nav-wait_confirm')), matching: find.text('1')), findsNothing);
  });

  testWidgets('the search at the top looks through the orders', (tester) async {
    final repo = FakeProcurementRepository(orderRows: _rows);
    final router = await _pumpShell(tester, repo);
    await tester.enterText(find.byKey(const ValueKey('top-search')), 'HB-100');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.toString(), '/orders?q=HB-100');
    expect(repo.listed.last.q, 'HB-100');
  });

  testWidgets('the bell shows the 35-day alerts and goes to the order', (tester) async {
    final repo = FakeProcurementRepository(alertList: const [
      PcAlert(caseId: 7, caseNo: 'PC-7', orderId: 3, orderNo: 'OD-000003', days: 40, label: 'えんぴつ', target: 10, shipped: 0),
    ]);
    final router = await _pumpShell(tester, repo);
    expect(find.descendant(of: find.byKey(const ValueKey('alert-bell')), matching: find.text('1')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('alert-bell')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('えんぴつ'));
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.toString(), '/orders/3');
  });

  testWidgets('a phone gets the menu as a drawer', (tester) async {
    await _pumpShell(tester, FakeProcurementRepository(orderRows: _rows), size: const Size(400, 800));
    expect(find.byKey(sidebarKey), findsNothing);
    await tester.tap(find.byKey(const ValueKey('open-menu')));
    await tester.pumpAndSettle();
    expect(find.byKey(sidebarKey), findsOneWidget);
    // The menu is longer than a phone's screen: it scrolls.
    await tester.scrollUntilVisible(find.byKey(const ValueKey('nav-documents')), 200,
        scrollable: find.descendant(of: find.descendant(of: find.byKey(sidebarKey), matching: find.byType(ListView)), matching: find.byType(Scrollable)).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('nav-documents')));
    await tester.pumpAndSettle();
    expect(find.byKey(sidebarKey), findsNothing);
    expect(find.text('書類はまだありません'), findsOneWidget);
  });

  testWidgets('書類: by kind, every version, with the way to its order and supplier', (tester) async {
    final repo = FakeProcurementRepository()
      ..docRows = [
        PcDocRow(
            PcDoc(id: 1, kind: 'order_sheet', version: 2, fileName: 'wish.xlsx', path: 'o1/a.xlsx', at: DateTime(2026, 12, 1), orderId: 1),
            orderNo: 'OD-000001',
            versions: 2),
        PcDocRow(
            PcDoc(id: 2, kind: 'invoice', version: 1, fileName: 'inv.pdf', path: '3/b.pdf', at: DateTime(2026, 12, 2), caseId: 3),
            orderNo: 'OD-000001',
            caseNo: 'PC-3',
            supplierName: 'A商事'),
      ];
    await pumpPc(tester, const DocumentsScreen(), repo);
    expect(find.textContaining('wish.xlsx'), findsOneWidget);
    expect(find.textContaining('全2版'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('docs-kind-invoice')));
    await tester.pumpAndSettle();
    expect(find.textContaining('wish.xlsx'), findsNothing);
    expect(repo.docsAsked.last, ('invoice', null, true));
    await tester.tap(find.byKey(const ValueKey('docs-all-versions')));
    await tester.pumpAndSettle();
    expect(repo.docsAsked.last, ('invoice', null, false));
    await tester.tap(find.text('PC-3 A商事'));
    await tester.pumpAndSettle();
    expect(find.text('at /cases/3'), findsOneWidget);
  });

  testWidgets('a new order shows where one is in its steps', (tester) async {
    await pumpPc(tester, const OrderNewScreen(), FakeProcurementRepository());
    final steps = find.byKey(const ValueKey('order-new-steps'));
    expect(find.descendant(of: steps, matching: find.text('今: 発注ファイル')), findsOneWidget);
  });

  testWidgets('a 二重払いの資料 made in the background while working elsewhere: said so, the dashboard a tap away (0304)', (tester) async {
    final repo = FakeProcurementRepository(orderRows: _rows)
      ..doublePayList = [
        PcDoublePay.fromJson(const {
          'kind': 'same_bill', 'state': 'warn', 'supplier_id': 44, 'supplier_name': 'テスト商事', 'amount': 3300,
          'first': {'id': 7, 'doc_date': '2026-11-02', 'amount': 3300}, 'second': {'id': 9, 'doc_date': '2026-11-02', 'amount': 3300},
        }),
      ];
    await _pumpShell(tester, repo, at: '/orders', overrides: [
      pcReportBuildProvider.overrideWithValue((l, d, files) async => Uint8List.fromList([1])),
    ]);
    await tester.pumpAndSettle();
    expect(repo.reportsDone.single.$2, '二重払いの資料_テスト商事_3,300.pdf');
    expect(find.text('二重払いの資料ができました（テスト商事）'), findsOneWidget);
    await tester.tap(find.text('ダッシュボードで見る'));
    await tester.pumpAndSettle();
    expect(find.text('dashboard'), findsOneWidget);
  });
}
