import 'package:flutter/gestures.dart';
import 'package:wms_mobile/features/warehouse_context/application/warehouse_providers.dart';
import 'package:wms_mobile/features/warehouse_context/domain/warehouse.dart';
import 'package:wms_mobile/features/warehouse_context/presentation/warehouse_picker.dart';
import 'package:wms_mobile/features/notifications/application/notification_center.dart';
import 'package:wms_mobile/features/notifications/application/system_notifier.dart';
import 'package:wms_mobile/features/notifications/data/notification_repository.dart';
import '../../../support/fake_notification_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/core/api/api_result.dart';
import 'package:wms_mobile/features/auth/application/auth_controller.dart';
import 'package:wms_mobile/features/auth/data/auth_repository.dart';
import 'package:wms_mobile/features/auth/domain/auth_user.dart';
import 'package:go_router/go_router.dart';
import 'package:wms_mobile/core/router/app_router.dart';
import 'package:wms_mobile/core/scan/scan_field.dart';
import 'package:wms_mobile/core/ui/selectable_app.dart';
import 'package:wms_mobile/features/home/domain/feature_catalog.dart';
import 'package:wms_mobile/features/home/presentation/app_shell.dart';
import 'package:wms_mobile/features/home/presentation/coming_soon_screen.dart';
import 'package:wms_mobile/features/home/presentation/dashboard_overview_screen.dart';
import 'package:wms_mobile/features/picking_ops/application/picking_ops_providers.dart';
import 'package:wms_mobile/features/picking_ops/domain/pick_list.dart';
import 'package:wms_mobile/features/picking_ops/presentation/pick_list_index_screen.dart';
import 'package:wms_mobile/features/shipment/application/shipment_providers.dart';
import 'package:wms_mobile/l10n/app_localizations.dart';

import '../../../support/harness.dart';

/// Offline fake so the auth controller lands "authenticated" without a network.
/// Every permission the catalog gates on, so this fixture exercises the whole
/// menu — a limited user is covered separately below.
const _allPermissions = [
  'ai.review', 'audit.view', 'connector.manage', 'count.approve',
  'count.perform', 'inspection.confirm', 'inspection.view', 'inventory.adjust',
  'pack.complete', 'partner.manage', 'partner.view', 'pick.confirm',
  'product.manage', 'product.view', 'purchase_order.approve',
  'purchase_order.manage', 'purchase_order.view', 'putaway.confirm',
  'receiving.confirm', 'receiving.view', 'report.manage', 'report.view',
  'sales_order.approve', 'sales_order.manage', 'sales_order.view',
  'ship.complete', 'transfer.approve', 'transfer.create', 'transfer.receive',
  'user.manage', 'work_order.manage', 'work_order.view',
];

class _FakeAuthRepository implements AuthRepository {
  const _FakeAuthRepository({this.permissions = _allPermissions});

  final List<String> permissions;

  AuthUser get _user => AuthUser(
      id: '1',
      name: 'Test Operator',
      email: 'e2e@test.com',
      permissions: permissions);

  @override
  Future<ApiResult<AuthUser>> currentUser() async => ApiSuccess(_user);

  @override
  Future<ApiResult<AuthUser>> login(String email, String password) async =>
      ApiSuccess(_user);

  @override
  Future<void> logout() async {}
}

/// Builds the app the way `WmsApp` does — through the real [goRouterProvider]
/// rather than pumping the shell directly — so these tests exercise the
/// redirect chain and the URL, not just the widget tree. Returns the router so
/// a test can assert on the current location.
({Widget widget, GoRouter router, ProviderContainer container}) _wrap({
  List<String> permissions = _allPermissions,
  TransitionBuilder? builder,
  FakeNotificationRepository? notifications,
  List<Override> extra = const [],
}) {
  final container = ProviderContainer(
    overrides: [
      authRepositoryProvider
          .overrideWithValue(_FakeAuthRepository(permissions: permissions)),
      // Empty fakes so navigating into the live Picking screen renders
      // without a network.
      shipmentRepositoryProvider.overrideWithValue(FakeShipmentRepository([])),
      // 通知 (0230): from memory, no polling.
      notificationRepositoryProvider.overrideWithValue(notifications ?? FakeNotificationRepository()),
      notificationPollIntervalProvider.overrideWithValue(Duration.zero),
      systemNotifierProvider.overrideWithValue(FakeSystemNotifier()),
      pickingRepositoryProvider.overrideWithValue(
        FakePickingRepository(
          list: const PickList(id: 0, shipmentPlanId: 0),
          started: false,
        ),
      ),
    ],
  );
  addTearDown(container.dispose);
  final router = container.read(goRouterProvider);

  return (
    router: router,
    container: container,
    widget: UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        routerConfig: router,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: builder,
      ),
    ),
  );
}

String _location(GoRouter router) =>
    router.routerDelegate.currentConfiguration.uri.path;

void main() {
  testWidgets('renders greeting and grouped feature menu', (tester) async {
    // The dashboard grew a §30 notifications section on top of the feature
    // grid; a tall surface keeps everything in the initial layout instead of
    // needing a manual scroll for every assertion below the fold.
    await tester.binding.setSurfaceSize(const Size(900, 2000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(_wrap().widget);
    await tester.pumpAndSettle();

    expect(find.text('Test Operator'), findsOneWidget);
    expect(find.text('Field Operations'), findsOneWidget);
    // The menu card, not the dashboard's 検品 tab (0102) of the same name.
    expect(find.widgetWithText(Card, 'Inspection'), findsOneWidget);
    // The sales side of shipping is its own group, 出荷, with 出荷手配
    // (its tabs inside); the warehouse side stays in 現場作業.
    expect(find.text('Shipping'), findsOneWidget);
    final groups = {for (final g in buildFeatureCatalog()) g.id: [for (final e in g.entries) if (e.inMenu) e.id]};
    // 受注 and 受注残・発注 are off the menu: 出荷明細の取込 and its キープ do their work.
    expect(groups['shipping'], ['outbound', 'purchase_request', 'virtual_stock', 'work_orders']);
    expect(groups['field_operations'], containsAll(['outbound_calendar', 'stock_adjustment', 'transfer', 'picking']));
    expect(groups['field_operations'], isNot(contains('outbound')));
    // Our product list has its own group at the top, not the bottom of 管理.
    expect(find.text('Products'), findsWidgets);
    expect(buildFeatureCatalog().first.entries.first.id, 'products');
    // Every catalog feature is now built, so no "Soon" badges remain.
    expect(find.text('Soon'), findsNothing);
  });

  // The bell (0230) took room beside the scan box: each width must still lay
  // out with no overflow, and the scan box keep room to type.
  for (final w in const [320.0, 360.0, 390.0, 430.0, 600.0, 700.0, 900.0, 1024.0, 1280.0]) {
    testWidgets('the top bar fits at ${w.toInt()} px', (tester) async {
      tester.view
        ..devicePixelRatio = 1.0
        ..physicalSize = Size(w, 900);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_wrap(extra: [
        // Two warehouses, one with a long name: the picker is on the bar.
        warehouseRepositoryProvider.overrideWithValue(FakeWarehouseRepository(const WarehouseOverview(
          warehouses: [
            Warehouse(id: 1, code: 'MAIN', name: '東京ロジスティクスセンター第二倉庫', skuCount: 1, onHand: 1),
            Warehouse(id: 2, code: 'OSAKA', name: '大阪倉庫', skuCount: 1, onHand: 1),
          ],
          totals: WarehouseTotals(warehouseCount: 2, skuCount: 2, onHand: 2),
        ))),
      ]).widget);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(WarehousePicker), findsOneWidget);
      expect(tester.getSize(find.byType(ScanField).first).width, greaterThanOrEqualTo(120));
    });
  }

  testWidgets('tapping a ready feature opens its live screen', (tester) async {
    await tester.binding.setSurfaceSize(const Size(900, 2000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(_wrap().widget);
    await tester.pumpAndSettle();

    // The Picking card can sit below the fold on the small test viewport;
    // scroll it into view before tapping.
    await tester.ensureVisible(find.text('Picking'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Picking'));
    await tester.pumpAndSettle();

    expect(find.byType(PickListIndexScreen), findsOneWidget);
    expect(find.byType(ComingSoonScreen), findsNothing);
    expect(find.text('Nothing to pick.'), findsOneWidget);
  });

  testWidgets('hides menu entries and whole groups the user cannot open (§37)',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(900, 2000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    // Picking only — everything in "management" and the rest of "field
    // operations" is gated on something else.
    await tester.pumpWidget(_wrap(permissions: const ['pick.confirm']).widget);
    await tester.pumpAndSettle();

    expect(find.text('Picking'), findsOneWidget);
    expect(find.text('Inspection'), findsNothing);
    expect(find.text('Shipping'), findsNothing);
    // The whole "management" group has nothing this user may open.
    expect(find.text('Management'), findsNothing);
    // 'Report builder' is the actual label; the earlier 'Reports' spelling
    // here matched nothing either way, so this assertion passed vacuously and
    // proved nothing about group hiding.
    expect(find.text('Report builder'), findsNothing);
  });

  testWidgets('a user with no role at all is told why the menu is empty (§37)',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(900, 2000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    // Reachable by design: only the first sign-in self-assigns a role
    // (bootstrap_first_admin), so every later account lands here until an
    // admin assigns one. Gating alone would leave an app with no menu and no
    // explanation.
    await tester.pumpWidget(_wrap(permissions: const []).widget);
    await tester.pumpAndSettle();

    expect(find.text('No role assigned yet'), findsOneWidget);
    expect(find.textContaining('Ask an administrator'), findsOneWidget);
  });

  group('routing', () {
    testWidgets('opening a feature puts it in the URL', (tester) async {
      await tester.binding.setSurfaceSize(const Size(900, 2000));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final app = _wrap();
      await tester.pumpWidget(app.widget);
      await tester.pumpAndSettle();

      // Signed in and settled: the dashboard is the location, not the splash
      // or login page the redirect chain passes through.
      expect(_location(app.router), '/');

      await tester.ensureVisible(find.text('Picking'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Picking'));
      await tester.pumpAndSettle();

      // This is the whole point of the change: the screen and the address
      // agree, so the browser has something to put in its history and the
      // operator has something to bookmark.
      expect(_location(app.router), '/picking');
    });

    testWidgets('a URL resolves straight to its screen', (tester) async {
      await tester.binding.setSurfaceSize(const Size(900, 2000));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final app = _wrap();
      await tester.pumpWidget(app.widget);
      await tester.pumpAndSettle();

      // What a reload or a pasted link does: hand the router a location and
      // get that screen, without passing through the dashboard first.
      app.router.go('/picking');
      await tester.pumpAndSettle();

      expect(find.byType(PickListIndexScreen), findsOneWidget);
      expect(_location(app.router), '/picking');
    });

    testWidgets('every catalog feature has a reachable route', (tester) async {
      // Guards the derived-path scheme: adding a catalog entry whose id does
      // not map onto a declared route would silently 404 that menu item.
      // Checked against the router's own configuration rather than by
      // navigating to all eighteen screens, which would need every
      // repository faked.
      final app = _wrap();
      final declared = <String>{};
      void collect(List<RouteBase> routes) {
        for (final r in routes) {
          if (r is GoRoute) declared.add(r.path);
          collect(r.routes);
        }
      }

      collect(app.router.configuration.routes);

      for (final group in buildFeatureCatalog()) {
        for (final entry in group.entries) {
          expect(declared, contains(entry.path), reason: entry.id);
        }
      }
    });

    testWidgets('signing out redirects to the login page', (tester) async {
      await tester.binding.setSurfaceSize(const Size(900, 2000));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final app = _wrap();
      await tester.pumpWidget(app.widget);
      await tester.pumpAndSettle();
      expect(_location(app.router), '/');

      // Ends the session at the controller rather than through the sidebar
      // button, because the redirect — not the button — is what is under test.
      // Driving it this way covers every way a session can end, including a
      // token that simply expires while nobody is clicking anything.
      await app.container.read(authControllerProvider.notifier).logout();
      await tester.pumpAndSettle();

      expect(_location(app.router), '/login');
      expect(find.byType(PickListIndexScreen), findsNothing);
    });

    testWidgets('the sidebar collapses to an icon rail and back',
        (tester) async {
      // The earlier tests run at a logical width below the 900px breakpoint,
      // so they exercise the drawer layout. Collapsing is wide-layout only,
      // which needs a view genuinely wider than the breakpoint (and tall
      // enough that ピッキング is built below the 現場作業 entries).
      tester.view
        ..devicePixelRatio = 1.0
        ..physicalSize = const Size(1400, 1700);
      addTearDown(tester.view.reset);

      final app = _wrap();
      await tester.pumpWidget(app.widget);
      await tester.pumpAndSettle();

      // Scoped to the sidebar throughout: the dashboard's own feature grid
      // renders the same section headings and feature names, so an unscoped
      // finder would match either and prove nothing.
      Finder inSidebar(String text) => find.descendant(
            of: find.byKey(sidebarKey),
            matching: find.text(text),
          );
      double sidebarWidth() =>
          tester.getSize(find.byKey(sidebarKey)).width;

      // Expanded by default. The sidebar uppercases its section headings,
      // which is also what distinguishes them from the dashboard's.
      expect(inSidebar('FIELD OPERATIONS'), findsOneWidget);
      expect(inSidebar('Inspection'), findsOneWidget);
      expect(find.byTooltip('Collapse menu'), findsOneWidget);
      // With its label in sight, an entry says what its screen is for.
      expect(find.byTooltip('Barcode & quantity checks, NG records'), findsOneWidget);
      expect(sidebarWidth(), 268);

      await tester.tap(find.byTooltip('Collapse menu'));
      await tester.pumpAndSettle();

      // Labels give way to icons, and the section heading to a rule.
      expect(inSidebar('FIELD OPERATIONS'), findsNothing);
      expect(inSidebar('Inspection'), findsNothing);
      expect(sidebarWidth(), 76);
      // But nothing is unreachable: the label is one hover away.
      expect(find.byTooltip('Inspection'), findsOneWidget);
      expect(find.byTooltip('Expand menu'), findsOneWidget);

      await tester.tap(find.byTooltip('Expand menu'));
      await tester.pumpAndSettle();

      expect(inSidebar('FIELD OPERATIONS'), findsOneWidget);
      expect(sidebarWidth(), 268);
      expect(find.byTooltip('Collapse menu'), findsOneWidget);
    });

    testWidgets('a collapsed rail still navigates', (tester) async {
      // Tall enough that ピッキング is on screen below the 現場作業 entries.
      tester.view
        ..devicePixelRatio = 1.0
        ..physicalSize = const Size(1400, 1700);
      addTearDown(tester.view.reset);

      final app = _wrap();
      await tester.pumpWidget(app.widget);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Collapse menu'));
      await tester.pumpAndSettle();

      // Collapsing trades labels for content width; it must not cost the
      // operator access to a feature.
      // The ones used now and then are under その他, on the rail too.
      await tester.tap(find.byKey(const ValueKey('menu-more-field_operations')));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Picking'));
      await tester.pumpAndSettle();

      expect(_location(app.router), '/picking');
    });

    testWidgets('the menu filter narrows entries and whole groups',
        (tester) async {
      // Tall enough that every group heading is built before filtering.
      tester.view
        ..devicePixelRatio = 1.0
        ..physicalSize = const Size(1400, 1600);
      addTearDown(tester.view.reset);

      final app = _wrap();
      await tester.pumpWidget(app.widget);
      await tester.pumpAndSettle();

      Finder inSidebar(String text) => find.descendant(
            of: find.byKey(sidebarKey),
            matching: find.text(text),
          );

      expect(inSidebar('Inspection'), findsOneWidget);
      expect(inSidebar('FIELD OPERATIONS'), findsOneWidget);
      expect(inSidebar('SYSTEM ADMINISTRATION'), findsOneWidget);

      await tester.enterText(find.byKey(menuFilterKey), 'inspection');
      await tester.pumpAndSettle();

      expect(inSidebar('Inspection'), findsOneWidget);
      expect(inSidebar('Picking'), findsNothing);
      // A group with no surviving entry disappears with them, rather than
      // leaving a heading over nothing.
      expect(inSidebar('SYSTEM ADMINISTRATION'), findsNothing);
      expect(inSidebar('FIELD OPERATIONS'), findsOneWidget);
      // The dashboard entry is filtered too, so this narrows the whole menu
      // and not everything-but-the-first-item.
      expect(inSidebar('Dashboard'), findsNothing);
    });

    testWidgets('the ones used now and then fold under その他, open on a tap or a filter', (tester) async {
      tester.view
        ..devicePixelRatio = 1.0
        ..physicalSize = const Size(1400, 1600);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_wrap().widget);
      await tester.pumpAndSettle();

      Finder inSidebar(String text) => find.descendant(of: find.byKey(sidebarKey), matching: find.text(text));
      expect(inSidebar('Stock Adjustment'), findsNothing);
      expect(inSidebar('Inspection'), findsOneWidget);
      final more = find.byKey(const ValueKey('menu-more-field_operations'));
      expect(more, findsOneWidget);

      await tester.ensureVisible(more);
      await tester.tap(more);
      await tester.pumpAndSettle();
      expect(inSidebar('Stock Adjustment'), findsOneWidget);
      expect(inSidebar('Picking'), findsOneWidget);
      await tester.tap(more);
      await tester.pumpAndSettle();
      expect(inSidebar('Stock Adjustment'), findsNothing);

      await tester.enterText(find.byKey(menuFilterKey), 'transfer');
      await tester.pumpAndSettle();
      expect(inSidebar('Transfers'), findsWidgets);
    });

    testWidgets('matching descriptions costs some precision, by choice',
        (tester) async {
      tester.view
        ..devicePixelRatio = 1.0
        ..physicalSize = const Size(1400, 1200);
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_wrap().widget);
      await tester.pumpAndSettle();

      Finder inSidebar(String text) => find.descendant(
            of: find.byKey(sidebarKey),
            matching: find.text(text),
          );

      await tester.enterText(find.byKey(menuFilterKey), 'pick');
      await tester.pumpAndSettle();

      expect(inSidebar('Picking'), findsOneWidget);

      // Reports' description says "… as A4 Excel and PDF", so it survives a
      // filter for 'excel' though its label does not say so. Documented
      // rather than tuned away: the same rule is what makes 'approve' find
      // the order screens, and a near-miss that stays visible is cheaper
      // for an operator than a relevant entry that vanishes.
      await tester.enterText(find.byKey(menuFilterKey), 'excel');
      await tester.pumpAndSettle();
      expect(inSidebar('Reports'), findsOneWidget);
    });

    testWidgets('the filter matches descriptions, not just labels',
        (tester) async {
      tester.view
        ..devicePixelRatio = 1.0
        ..physicalSize = const Size(1400, 1200);
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_wrap().widget);
      await tester.pumpAndSettle();

      // 'assortments' appears in no label at all — it is the word an
      // operator looking for set making might type, and it lives in the
      // 流通加工 (Kitting) description. (The order screens it once found by
      // 'approve' are off the menu: 受注 and 発注 work from files now.)
      await tester.enterText(find.byKey(menuFilterKey), 'assortments');
      await tester.pumpAndSettle();

      Finder inSidebar(String text) => find.descendant(
            of: find.byKey(sidebarKey),
            matching: find.text(text),
          );
      expect(inSidebar('Kitting (set assembly)'), findsOneWidget);
      expect(inSidebar('Putaway'), findsNothing);
    });

    testWidgets('on a phone held upright the top bar fits (0177)', (tester) async {
      tester.view
        ..devicePixelRatio = 1.0
        ..physicalSize = const Size(400, 800);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_wrap().widget);
      await tester.pumpAndSettle();
      // No overflow stripes: the text size and language are in the menu's foot.
      expect(tester.takeException(), isNull);
    });

    testWidgets('a filter matching nothing says so', (tester) async {
      tester.view
        ..devicePixelRatio = 1.0
        ..physicalSize = const Size(1400, 1200);
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_wrap().widget);
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(menuFilterKey), 'zzzzz');
      await tester.pumpAndSettle();

      // An empty sidebar with no explanation reads as a broken menu.
      expect(find.text('No matching menu item'), findsOneWidget);
    });

    testWidgets('collapsing clears an active filter', (tester) async {
      tester.view
        ..devicePixelRatio = 1.0
        ..physicalSize = const Size(1400, 1200);
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_wrap().widget);
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(menuFilterKey), 'pick');
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Collapse menu'));
      await tester.pumpAndSettle();

      // Otherwise the rail shows a mysteriously short list, and expanding
      // restores a filter the operator has forgotten about.
      expect(find.byTooltip('Inspection'), findsOneWidget);

      await tester.tap(find.byTooltip('Expand menu'));
      await tester.pumpAndSettle();

      expect(
        find.descendant(
            of: find.byKey(sidebarKey), matching: find.text('Inspection')),
        findsOneWidget,
      );
    });

    testWidgets('no tab strip until a second screen is open', (tester) async {
      tester.view
        ..devicePixelRatio = 1.0
        ..physicalSize = const Size(1400, 1200);
      addTearDown(tester.view.reset);

      final app = _wrap();
      await tester.pumpWidget(app.widget);
      await tester.pumpAndSettle();

      // Nobody should have to learn about tabs to use the app, so the strip
      // stays out of the way until it has something to show.
      expect(find.byKey(tabStripKey), findsNothing);

      app.router.go('/picking');
      await tester.pumpAndSettle();

      expect(find.byKey(tabStripKey), findsOneWidget);
      expect(
        find.descendant(
            of: find.byKey(tabStripKey), matching: find.text('Picking')),
        findsOneWidget,
      );
      expect(
        find.descendant(
            of: find.byKey(tabStripKey), matching: find.text('Dashboard')),
        findsOneWidget,
      );
    });

    testWidgets('Ctrl+A copies the open tab, not the ones behind it', (tester) async {
      tester.view
        ..devicePixelRatio = 1.0
        ..physicalSize = const Size(1400, 900);
      addTearDown(tester.view.reset);
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String?;
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));

      final app = _wrap(builder: (context, child) => SelectableApp(child: child!));
      await tester.pumpWidget(app.widget);
      await tester.pumpAndSettle();
      expect(find.text('Welcome back'), findsOneWidget);

      app.router.go('/picking');
      await tester.pumpAndSettle();
      // The dashboard is still there behind the picking tab, keeping its place.
      expect(find.text('Welcome back', skipOffstage: false), findsOneWidget);

      final page = tester.getRect(find.byType(PickListIndexScreen));
      final g = await tester.startGesture(page.center, kind: PointerDeviceKind.mouse);
      await g.up();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyC);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump();

      expect(copied, isNotNull);
      expect(copied, contains('Picking'));
      expect(copied, isNot(contains('Welcome back')));
      // The sidebar is an area of its own, so its menu is not in the copy.
      expect(copied, isNot(contains('Field Operations')));
    }, variant: TargetPlatformVariant.only(TargetPlatform.linux));

    testWidgets('a tab keeps its scroll position across a switch',
        (tester) async {
      tester.view
        ..devicePixelRatio = 1.0
        ..physicalSize = const Size(1400, 900);
      addTearDown(tester.view.reset);

      final app = _wrap();
      await tester.pumpWidget(app.widget);
      await tester.pumpAndSettle();

      // Scoped to the dashboard's own list: the sidebar is also scrollable
      // and comes first in the tree, so `find.byType(Scrollable).first`
      // would measure the menu instead.
      // `.first` because the dashboard also has a horizontal task strip; the
      // outer vertical list comes first in the tree.
      Finder dashboardList() => find
          .descendant(
            of: find.byType(DashboardOverviewScreen),
            matching: find.byType(Scrollable),
          )
          .first;
      double offset() => tester.state<ScrollableState>(dashboardList()).position.pixels;

      // Scroll the dashboard down, then leave and come back. This is the
      // whole justification for tabs: switching away must not cost the
      // operator their place.
      await tester.drag(dashboardList(), const Offset(0, -400));
      await tester.pumpAndSettle();
      final scrolled = offset();
      expect(scrolled, greaterThan(0));

      app.router.go('/picking');
      await tester.pumpAndSettle();
      app.router.go(AppRoutes.dashboard);
      await tester.pumpAndSettle();

      expect(
        offset(),
        scrolled,
        reason: 'an inactive tab stays mounted, so its scroll survives',
      );
    });

    testWidgets('closing the active tab navigates off it', (tester) async {
      tester.view
        ..devicePixelRatio = 1.0
        ..physicalSize = const Size(1400, 1200);
      addTearDown(tester.view.reset);

      final app = _wrap();
      await tester.pumpWidget(app.widget);
      await tester.pumpAndSettle();

      app.router.go('/picking');
      await tester.pumpAndSettle();
      expect(_location(app.router), '/picking');

      // The close button on the active tab. Leaving the URL pointing at a
      // closed tab would show a screen the strip says is gone.
      await tester.tap(find.descendant(
        of: find.byKey(tabStripKey),
        matching: find.byIcon(Icons.close),
      ).last);
      await tester.pumpAndSettle();

      expect(_location(app.router), AppRoutes.dashboard);
      expect(find.byKey(tabStripKey), findsNothing);
    });

    testWidgets('Ctrl+B collapses the sidebar and Ctrl+K focuses the scan box',
        (tester) async {
      tester.view
        ..devicePixelRatio = 1.0
        ..physicalSize = const Size(1400, 1200);
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_wrap().widget);
      await tester.pumpAndSettle();

      expect(tester.getSize(find.byKey(sidebarKey)).width, 268);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyB);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();

      expect(tester.getSize(find.byKey(sidebarKey)).width, 76);

      // Ctrl+K is the convention for "let me type"; here that means the scan
      // box, which is the field an operator reaches for most.
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();

      final editable = tester.widget<EditableText>(find
          .descendant(
              of: find.byType(ScanField), matching: find.byType(EditableText))
          .first);
      expect(editable.focusNode.hasFocus, isTrue);
    });

    testWidgets('Alt+2 switches to the second tab', (tester) async {
      tester.view
        ..devicePixelRatio = 1.0
        ..physicalSize = const Size(1400, 1200);
      addTearDown(tester.view.reset);

      final app = _wrap();
      await tester.pumpWidget(app.widget);
      await tester.pumpAndSettle();

      app.router.go('/picking');
      await tester.pumpAndSettle();
      expect(_location(app.router), '/picking');

      // Alt rather than Ctrl because a browser keeps Ctrl+1..9 for its own
      // tabs and would never pass them through.
      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.digit1);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      await tester.pumpAndSettle();

      expect(_location(app.router), AppRoutes.dashboard);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.digit2);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      await tester.pumpAndSettle();

      expect(_location(app.router), '/picking');

      // Past the end is ignored rather than clamped: a mis-hit should do
      // nothing, not silently land somewhere plausible.
      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.digit7);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      await tester.pumpAndSettle();

      expect(_location(app.router), '/picking');
    });

    testWidgets('F1 and the top-bar button both open the shortcut list',
        (tester) async {
      tester.view
        ..devicePixelRatio = 1.0
        ..physicalSize = const Size(1400, 1200);
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_wrap().widget);
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.f1);
      await tester.pumpAndSettle();

      expect(find.text('Keyboard shortcuts'), findsOneWidget);
      expect(find.text('Ctrl + K'), findsOneWidget);
      expect(find.text('Alt + 1…9'), findsOneWidget);

      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      expect(find.text('Keyboard shortcuts'), findsNothing);

      // A shortcut list only reachable *by* a shortcut helps nobody who does
      // not already know it exists.
      await tester.tap(find.byTooltip('Show keyboard shortcuts'));
      await tester.pumpAndSettle();
      expect(find.text('Keyboard shortcuts'), findsOneWidget);
    });

    test('a scanned code is carried in the URL, escaped', () {
      expect(AppRoutes.stock('4901234567894'), '/stock/4901234567894');
      // A code containing a slash must not invent a path segment.
      expect(AppRoutes.stock('AB/12'), '/stock/AB%2F12');
    });
  });
}
