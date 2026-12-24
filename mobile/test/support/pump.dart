import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:wms_mobile/features/goods/data/goods_repository.dart';
import 'package:wms_mobile/features/masters/data/masters_repository.dart';
import 'package:wms_mobile/features/procurement/data/procurement_repository.dart';
import 'package:wms_mobile/features/procurement/presentation/pc_ui.dart';
import 'package:wms_mobile/l10n/app_localizations.dart';

import 'fake_goods_repository.dart';
import 'fake_procurement_repository.dart';

/// The pull-down (or ⋮) [menu] opened, and [item] in it tapped.
Future<void> tapMenu(WidgetTester tester, String menu, String item) async {
  final m = find.byKey(ValueKey(menu));
  await tester.ensureVisible(m);
  await tester.tap(m);
  await tester.pump(const Duration(milliseconds: 300));
  await tester.tap(find.byKey(ValueKey(item)));
  await tester.pump();
}

/// Opens the part [id] folded above a table (TableFirst), if it is not open.
Future<void> openPanel(WidgetTester tester, String id) async {
  if (find.byKey(ValueKey('panel-body-$id')).evaluate().isNotEmpty) return;
  await tester.tap(find.byKey(ValueKey('panel-$id')));
  await tester.pump();
}

/// On an order's screen, its tab [name] (todo, products, suppliers, ship, log).
Future<void> orderTab(WidgetTester tester, String name) async {
  await tester.tap(find.byKey(ValueKey('order-tab-$name')));
  await tester.pumpAndSettle();
}

/// [child] on a screen of its own, in Japanese, with every right, against
/// [repo]; any route it goes to shows the location (so a test can see where).
Future<void> pumpPc(WidgetTester tester, Widget child, FakeProcurementRepository repo,
    {Size size = const Size(1400, 1000), List<Override> overrides = const [], FakeGoodsRepository? goods,
    PcRights rights = const PcRights(edit: true, receive: true, ship: true)}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, __) => child),
    GoRoute(path: '/:a', builder: (_, s) => Text('at ${s.uri}')),
    GoRoute(path: '/:a/:b', builder: (_, s) => Text('at ${s.uri}')),
  ]);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      procurementRepositoryProvider.overrideWithValue(repo),
      pcRightsProvider.overrideWithValue(rights),
      goodsRepositoryProvider.overrideWithValue(goods ?? FakeGoodsRepository()),
      warehousesProvider.overrideWith((ref) async => const [Named(1, '東京倉庫', code: 'TK')]),
      suppliersProvider.overrideWith((ref) async => const [Named(5, 'テスト商事')]),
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
}
