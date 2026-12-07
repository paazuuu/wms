import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app.dart';
import '../../../core/l10n/language_menu.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/text_scale_menu.dart';
import '../../../core/theme/theme_menu.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/application/auth_controller.dart';

/// The frame around every screen: the three places (ダッシュボード, 仕入れ案件,
/// 出庫・パッキング) on a rail at the side, or a bar at the bottom on a phone.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  static const _paths = [AppRoutes.dashboard, AppRoutes.orders, AppRoutes.shipments, AppRoutes.catalogs];

  int get _index {
    if (location.startsWith(AppRoutes.catalogs)) return 3;
    if (location.startsWith(AppRoutes.shipments)) return 2;
    if (location.startsWith(AppRoutes.orders) || location.startsWith('/cases')) return 1;
    return 0;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final user = ref.watch(authControllerProvider).user;
    final wide = MediaQuery.sizeOf(context).width >= 840;
    final items = [
      (Icons.space_dashboard_outlined, Icons.space_dashboard, l.pcNavDashboard),
      (Icons.request_quote_outlined, Icons.request_quote, l.pcNavCases),
      (Icons.local_shipping_outlined, Icons.local_shipping, l.pcNavShipments),
      (Icons.menu_book_outlined, Icons.menu_book, l.catNav),
    ];
    void go(int i) => context.go(_paths[i]);
    final actions = [
      const LanguageMenuButton(),
      const TextScaleMenuButton(),
      const ThemeMenuButton(),
      PopupMenuButton<String>(
        key: const ValueKey('account-menu'),
        icon: const Icon(Icons.account_circle_outlined),
        itemBuilder: (_) => [
          PopupMenuItem(enabled: false, child: Text(user?.name ?? user?.email ?? '')),
          PopupMenuItem(value: 'out', child: Text(l.signOut)),
        ],
        onSelected: (v) {
          if (v == 'out') ref.read(authControllerProvider.notifier).logout();
        },
      ),
      const SizedBox(width: 8),
    ];
    final bar = AppBar(
      titleSpacing: 12,
      title: const Row(mainAxisSize: MainAxisSize.min, children: [
        BrandMark(size: 30),
        SizedBox(width: 10),
        BrandWordmark(),
      ]),
      actions: actions,
    );
    if (wide) {
      return Scaffold(
        appBar: bar,
        body: Row(children: [
          NavigationRail(
            selectedIndex: _index,
            onDestinationSelected: go,
            labelType: NavigationRailLabelType.all,
            destinations: [
              for (final (o, s, t) in items)
                NavigationRailDestination(icon: Icon(o), selectedIcon: Icon(s), label: Text(t)),
            ],
          ),
          const VerticalDivider(width: 1),
          Expanded(child: child),
        ]),
      );
    }
    return Scaffold(
      appBar: bar,
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: go,
        destinations: [for (final (o, s, t) in items) NavigationDestination(icon: Icon(o), selectedIcon: Icon(s), label: t)],
      ),
    );
  }
}
