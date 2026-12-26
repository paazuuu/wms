import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app.dart';
import '../../../core/l10n/language_menu.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/ui/local_prefs.dart';
import '../../../core/theme/text_scale_menu.dart';
import '../../../core/theme/theme_menu.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/application/auth_controller.dart';
import '../../masters/data/masters_repository.dart';
import '../../procurement/data/procurement_repository.dart';
import '../../procurement/domain/double_pay.dart';
import '../../procurement/domain/procurement.dart';
import '../../procurement/presentation/pay_reports.dart';
import '../../procurement/presentation/pc_ui.dart';
import '../application/shell_state.dart';
import '../domain/nav.dart';

const sidebarKey = Key('app-sidebar');
const tabStripKey = Key('app-tab-strip');
const _sidebarWidth = 268.0;
const _railWidth = 76.0;

/// The frame around every screen, as the work goes: a sidebar grouped by
/// step (注文 → 倉庫作業 → 資料) with how many orders wait at each, the trail of
/// where one is, the screens open as tabs, a search over orders, the 35-day
/// alerts under a bell, the warehouse the lists are narrowed to, and who is
/// signed in. A phone gets the sidebar as a drawer.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.location, required this.child});

  /// Path and query of the screen shown.
  final String location;
  final Widget child;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  final _scaffold = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _visit();
    // 二重払いの資料 (0304): made in the background while one works on, and
    // said on screen once made.
    _maker = ref.read(pcReportMakerProvider.notifier)..onMade = _made;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _maker.run(AppLocalizations.of(context));
    });
  }

  void _made(PcDoublePay d) {
    if (!mounted) return;
    final l = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(l.pcrMade(d.supplierName ?? '')),
      // With a button, a notice stays for good unless told not to.
      persist: false,
      duration: const Duration(seconds: 10),
      action: SnackBarAction(label: l.pcrSee, onPressed: () => _go(AppRoutes.dashboard)),
    ));
  }

  late final PcReportMaker _maker;

  @override
  void dispose() {
    if (_maker.onMade == _made) _maker.onMade = null;
    super.dispose();
  }

  @override
  void didUpdateWidget(AppShell old) {
    super.didUpdateWidget(old);
    if (old.location != widget.location) _visit();
  }

  void _visit() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ref.read(openTabsProvider.notifier).visit(widget.location);
      });

  void _go(String location) {
    if (_scaffold.currentState?.isDrawerOpen ?? false) Navigator.of(context).pop();
    context.go(location);
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final collapsed = ref.watch(sidebarCollapsedProvider);
    final sidebar = _Sidebar(location: widget.location, collapsed: wide && collapsed, onGo: _go, inDrawer: !wide);
    final tabs = ref.watch(openTabsProvider);
    final body = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _TopBar(location: widget.location, wide: wide, onMenu: wide ? null : () => _scaffold.currentState?.openDrawer(), onGo: _go),
      if (wide && tabs.length > 1) _TabStrip(tabs: tabs, active: widget.location, onGo: _go),
      Expanded(child: widget.child),
    ]);
    if (!wide) {
      return Scaffold(key: _scaffold, drawer: Drawer(width: _sidebarWidth, child: SafeArea(child: sidebar)), body: SafeArea(child: body));
    }
    return Scaffold(
      key: _scaffold,
      body: Row(children: [
        SizedBox(width: collapsed ? _railWidth : _sidebarWidth, child: sidebar),
        const VerticalDivider(width: 1),
        Expanded(child: body),
      ]),
    );
  }
}

String _labelFor(AppLocalizations l, String location, Map<String, String> titles) {
  if (titles[location] != null) return titles[location]!;
  final (_, e) = navFor(location);
  if (e == null) return l.pcNavDashboard;
  if (isDetailLocation(location)) {
    final p = Uri.parse(location).path;
    if (p.startsWith('/cases')) return l.navCaseDetail;
    if (p.startsWith('/shipments')) return l.navShipmentDetail;
    return l.navOrderDetail;
  }
  return e.label(l);
}

IconData _iconFor(String location) => navFor(location).$2?.icon ?? Icons.space_dashboard_outlined;

class _Sidebar extends ConsumerStatefulWidget {
  const _Sidebar({required this.location, required this.collapsed, required this.onGo, required this.inDrawer});

  final String location;
  final bool collapsed;
  final ValueChanged<String> onGo;
  final bool inDrawer;

  @override
  ConsumerState<_Sidebar> createState() => _SidebarState();
}

class _SidebarState extends ConsumerState<_Sidebar> {
  final _filter = TextEditingController();
  String _q = '';

  @override
  void dispose() {
    _filter.dispose();
    super.dispose();
  }

  bool _may(PcRights r, NavRight need) => switch (need) {
        NavRight.view => true,
        NavRight.edit => r.edit,
        NavRight.ship => r.ship,
        NavRight.admin => r.admin,
      };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final s = t.colorScheme;
    final collapsed = widget.collapsed;
    final rights = ref.watch(pcRightsProvider);
    final user = ref.watch(authControllerProvider).user;
    final warehouse = ref.watch(selectedWarehouseProvider);
    final open = ref.watch(pcOrdersProvider(const PcFilter())).valueOrNull;
    final (_, current) = navFor(widget.location);
    int? count(NavEntry e) {
      if (e.waiting == null || open == null) return null;
      return open.where((o) => (warehouse == null || o.warehouseId == warehouse) && o.waitingAt(e.waiting!)).length;
    }

    bool matches(String label) => _q.trim().isEmpty || label.toLowerCase().contains(_q.trim().toLowerCase());
    Widget item(IconData icon, String label, String? help, bool selected, VoidCallback onTap, {int? badge, Key? key}) =>
        _SidebarItem(key: key, icon: icon, label: label, help: help, selected: selected, collapsed: collapsed, onTap: onTap, badge: badge);

    return Container(
      key: sidebarKey,
      color: s.surface,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: collapsed ? const EdgeInsets.symmetric(vertical: AppSpacing.md) : const EdgeInsets.fromLTRB(16, 16, 8, 12),
          child: collapsed
              ? Column(children: [
                  const BrandMark(size: 32),
                  IconButton(
                    tooltip: l.navExpand,
                    icon: const Icon(Icons.chevron_right),
                    onPressed: () => ref.read(sidebarCollapsedProvider.notifier).toggle(),
                  ),
                ])
              : Row(children: [
                  const BrandMark(size: 36),
                  const SizedBox(width: 12),
                  const Expanded(child: BrandWordmark()),
                  if (!widget.inDrawer)
                    IconButton(
                      key: const ValueKey('sidebar-collapse'),
                      tooltip: l.navCollapse,
                      icon: Icon(Icons.chevron_left, color: s.onSurfaceVariant),
                      onPressed: () => ref.read(sidebarCollapsedProvider.notifier).toggle(),
                    ),
                ]),
        ),
        const Divider(height: 1),
        if (!collapsed)
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
            child: TextField(
              key: const ValueKey('menu-filter'),
              controller: _filter,
              onChanged: (v) => setState(() => _q = v),
              decoration: InputDecoration(
                isDense: true,
                hintText: l.navFilter,
                prefixIcon: const Icon(Icons.filter_list, size: 18),
                suffixIcon: _q.isEmpty
                    ? null
                    : IconButton(icon: const Icon(Icons.close, size: 18), onPressed: () => setState(() {
                          _filter.clear();
                          _q = '';
                        })),
              ),
            ),
          ),
        Expanded(
          child: ListView(padding: const EdgeInsets.all(8), children: [
            if (matches(l.pcNavDashboard))
              item(Icons.space_dashboard_outlined, l.pcNavDashboard, l.navDashboardHelp, current == null && Uri.parse(widget.location).path == '/',
                  () => widget.onGo(AppRoutes.dashboard), key: const ValueKey('nav-dashboard')),
            for (final g in navGroups) ...() {
              final entries = [for (final e in g.entries) if (_may(rights, e.right) && matches(e.label(l))) e];
              if (entries.isEmpty) return const <Widget>[];
              // A category folds (0285): its heading tapped; kept so in this
              // browser. Searching, the narrow bar and the page you are on
              // still show what is in it.
              final folded = !collapsed &&
                  _q.trim().isEmpty &&
                  readLocalPref('nav.fold.${g.id}') == '1' &&
                  !entries.any((e) => current?.id == e.id);
              final waiting = folded ? entries.fold<int>(0, (a, e) => a + (count(e) ?? 0)) : 0;
              return [
                if (collapsed)
                  const Divider(height: 16, indent: 12, endIndent: 12)
                else
                  Tooltip(
                    message: l.navFoldHint,
                    waitDuration: const Duration(milliseconds: 800),
                    child: InkWell(
                      key: ValueKey('nav-group-${g.id}'),
                      borderRadius: BorderRadius.circular(6),
                      onTap: () => setState(() => writeLocalPref('nav.fold.${g.id}', folded ? '0' : '1')),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 14, 8, 4),
                        child: Row(children: [
                          Expanded(
                            child: Text(g.title(l),
                                style: t.textTheme.labelSmall
                                    ?.copyWith(color: s.onSurfaceVariant, fontWeight: FontWeight.w700, letterSpacing: 0.8)),
                          ),
                          if (waiting > 0)
                            Padding(
                              padding: const EdgeInsets.only(right: 4),
                              child: Text('$waiting',
                                  style: t.textTheme.labelSmall?.copyWith(color: s.primary, fontWeight: FontWeight.w700)),
                            ),
                          Icon(folded ? Icons.chevron_right : Icons.expand_more, size: 18, color: s.onSurfaceVariant),
                        ]),
                      ),
                    ),
                  ),
                if (!folded)
                for (final e in entries)
                  item(e.icon, e.label(l), e.help?.call(l), current?.id == e.id && !isDetailLocation(widget.location) || (current?.id == e.id && e.id == 'orders'),
                      () => widget.onGo(e.path), badge: count(e), key: ValueKey('nav-${e.id}')),
              ];
            }(),
          ]),
        ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.all(8),
          child: collapsed
              ? Column(children: [
                  Tooltip(
                    message: [user?.name, user?.email].whereType<String>().join('\n'),
                    child: CircleAvatar(radius: 18, backgroundColor: s.surfaceContainerHigh, child: Icon(Icons.person_outline, color: s.onSurfaceVariant)),
                  ),
                  const TextScaleMenuButton(),
                  const ThemeMenuButton(),
                  const LanguageMenuButton(),
                  IconButton(tooltip: l.signOut, icon: const Icon(Icons.logout), onPressed: () => ref.read(authControllerProvider.notifier).logout()),
                ])
              : Column(mainAxisSize: MainAxisSize.min, children: [
                  Row(children: [
                    CircleAvatar(radius: 18, backgroundColor: s.surfaceContainerHigh, child: Icon(Icons.person_outline, color: s.onSurfaceVariant)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(user?.name ?? '', style: t.textTheme.titleSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                        if ((user?.email ?? '').isNotEmpty)
                          Text(user!.email, style: t.textTheme.bodySmall?.copyWith(color: s.onSurfaceVariant), maxLines: 1, overflow: TextOverflow.ellipsis),
                      ]),
                    ),
                    IconButton(
                      key: const ValueKey('sign-out'),
                      tooltip: l.signOut,
                      icon: const Icon(Icons.logout),
                      onPressed: () => ref.read(authControllerProvider.notifier).logout(),
                    ),
                  ]),
                  const Row(children: [TextScaleMenuButton(), ThemeMenuButton(), LanguageMenuButton()]),
                ]),
        ),
      ]),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({super.key, required this.icon, required this.label, required this.selected, required this.collapsed,
      required this.onTap, this.help, this.badge});

  final IconData icon;
  final String label;
  final String? help;
  final bool selected;
  final bool collapsed;
  final VoidCallback onTap;
  final int? badge;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final s = t.colorScheme;
    final fg = selected ? s.primary : s.onSurface;
    final count = badge != null && badge! > 0
        ? Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
            decoration: BoxDecoration(color: s.secondaryContainer, borderRadius: BorderRadius.circular(999)),
            child: Text('$badge', style: t.textTheme.labelSmall?.copyWith(color: s.onSecondaryContainer, fontWeight: FontWeight.w700)),
          )
        : null;
    final content = collapsed
        ? Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Badge(isLabelVisible: count != null, label: Text('${badge ?? ''}'), child: Icon(icon, size: 22, color: fg)),
          )
        : Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            child: Row(children: [
              Icon(icon, size: 20, color: fg),
              const SizedBox(width: 12),
              Expanded(
                child: Text(label,
                    style: t.textTheme.bodyMedium?.copyWith(color: fg, fontWeight: selected ? FontWeight.w700 : FontWeight.w500),
                    maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
              if (count != null) count,
            ]),
          );
    final tile = Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Material(
        color: selected ? s.primaryContainer : Colors.transparent,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          onTap: onTap,
          child: collapsed ? Center(child: content) : content,
        ),
      ),
    );
    final tip = collapsed ? label : help;
    return tip == null ? tile : Tooltip(message: tip, waitDuration: const Duration(milliseconds: 400), child: tile);
  }
}

class _TopBar extends ConsumerStatefulWidget {
  const _TopBar({required this.location, required this.wide, required this.onMenu, required this.onGo});

  final String location;
  final bool wide;
  final VoidCallback? onMenu;
  final ValueChanged<String> onGo;

  @override
  ConsumerState<_TopBar> createState() => _TopBarState();
}

class _TopBarState extends ConsumerState<_TopBar> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _find(String q) {
    if (q.trim().isEmpty) return;
    widget.onGo('/orders?q=${Uri.encodeQueryComponent(q.trim())}');
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final s = t.colorScheme;
    final phone = MediaQuery.sizeOf(context).width < 600;
    final titles = ref.watch(tabTitlesProvider);
    return Container(
      height: 64,
      padding: EdgeInsets.symmetric(horizontal: phone ? 4 : 16),
      decoration: BoxDecoration(color: s.surface, border: Border(bottom: BorderSide(color: s.outlineVariant))),
      child: Row(children: [
        if (widget.onMenu != null) IconButton(key: const ValueKey('open-menu'), tooltip: l.navMenu, icon: const Icon(Icons.menu), onPressed: widget.onMenu),
        Expanded(child: _Breadcrumbs(location: widget.location, titles: titles, onGo: widget.onGo, compact: !widget.wide)),
        if (!phone)
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380, minWidth: 200),
            child: TextField(
              key: const ValueKey('top-search'),
              controller: _search,
              onSubmitted: _find,
              decoration: InputDecoration(
                isDense: true,
                hintText: l.navSearchHint,
                prefixIcon: const Icon(Icons.search, size: 20),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppSpacing.radiusMd)),
              ),
            ),
          )
        else
          IconButton(
            tooltip: l.search,
            icon: const Icon(Icons.search),
            onPressed: () async {
              final q = await showDialog<String>(context: context, builder: (_) => _SearchDialog());
              if (q != null) _find(q);
            },
          ),
        const SizedBox(width: 4),
        _AlertBell(onGo: widget.onGo),
        _WarehousePicker(compact: phone),
      ]),
    );
  }
}

class _SearchDialog extends StatelessWidget {
  final _c = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      content: TextField(
        controller: _c,
        autofocus: true,
        onSubmitted: (v) => Navigator.of(context).pop(v),
        decoration: InputDecoration(hintText: l.navSearchHint, prefixIcon: const Icon(Icons.search)),
      ),
      actions: [FilledButton(onPressed: () => Navigator.of(context).pop(_c.text), child: Text(l.search))],
    );
  }
}

/// Where one is: ダッシュボード › 注文 › 注文一覧 › OD-000001.
class _Breadcrumbs extends StatelessWidget {
  const _Breadcrumbs({required this.location, required this.titles, required this.onGo, required this.compact});

  final String location;
  final Map<String, String> titles;
  final ValueChanged<String> onGo;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final (g, e) = navFor(location);
    final crumbs = <(String, String?)>[
      if (g != null) (l.pcNavDashboard, AppRoutes.dashboard),
      if (g != null) (g.title(l), null),
      if (e != null) (e.label(l), isDetailLocation(location) ? e.path : null),
      if (isDetailLocation(location)) (_labelFor(l, location, titles), null),
      if (g == null) (l.pcNavDashboard, null),
    ];
    final shown = compact ? [crumbs.last] : crumbs;
    return SingleChildScrollView(
      key: const ValueKey('breadcrumbs'),
      scrollDirection: Axis.horizontal,
      child: Row(children: [
        for (final (i, (label, path)) in shown.indexed) ...[
          if (i > 0) Icon(Icons.chevron_right, size: 18, color: t.colorScheme.onSurfaceVariant),
          if (path != null && i < shown.length - 1)
            TextButton(
              style: TextButton.styleFrom(visualDensity: VisualDensity.compact, foregroundColor: t.colorScheme.onSurfaceVariant),
              onPressed: () => onGo(path),
              child: Text(label),
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text(label,
                  style: i == shown.length - 1
                      ? t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)
                      : t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant)),
            ),
        ],
      ]),
    );
  }
}

/// The 35-day alerts under a bell: how many, the first few, and the way to
/// the order of each.
class _AlertBell extends ConsumerWidget {
  const _AlertBell({required this.onGo});

  final ValueChanged<String> onGo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final alerts = ref.watch(pcAlertsProvider).valueOrNull ?? const <PcAlert>[];
    // For those who manage purchasing: the morning's notice of the alerts
    // past 35 days, until they mark it seen (0254).
    final notices = [for (final n in ref.watch(pcNoticesProvider).valueOrNull ?? const <PcNotice>[]) if (n.unread) n];
    return PopupMenuButton<String>(
      key: const ValueKey('alert-bell'),
      tooltip: l.pcAlertsTile,
      icon: Badge(
        isLabelVisible: alerts.isNotEmpty || notices.isNotEmpty,
        label: Text('${alerts.length}'),
        backgroundColor: notices.isNotEmpty ? Colors.red.shade900 : null,
        child: const Icon(Icons.notifications_outlined),
      ),
      itemBuilder: (_) => [
        for (final n in notices)
          PopupMenuItem(
            key: ValueKey('notice-${n.id}'),
            value: 'notice:${n.id}',
            child: ListTile(
              dense: true,
              leading: Icon(Icons.campaign_outlined, color: Theme.of(context).colorScheme.error),
              title: Text(n.kind == 'needs'
                  ? l.ndNotice('${n.p('count')}', '${n.p('late')}')
                  : l.ntOverdue(n.p('count'), n.p('cases'), n.p('oldest_days'))),
              subtitle: Text(l.ntSeen),
            ),
          ),
        if (alerts.isEmpty) PopupMenuItem(enabled: false, child: Text(l.pcAlertsNone)),
        for (final a in alerts.take(8))
          PopupMenuItem(
            value: a.orderId == null ? AppRoutes.caseDetail(a.caseId) : AppRoutes.order(a.orderId!),
            child: ListTile(
              dense: true,
              leading: CircleAvatar(radius: 14, child: Text('${a.days}', style: const TextStyle(fontSize: 11))),
              title: Text(a.label, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text([a.orderNo ?? a.caseNo, if (a.supplierName != null) a.supplierName!].join(' · ')),
            ),
          ),
        PopupMenuItem(value: AppRoutes.dashboard, child: Text(l.navAllAlerts)),
      ],
      onSelected: (v) async {
        if (v.startsWith('notice:')) {
          await ref.read(procurementRepositoryProvider).noticeRead(int.parse(v.substring(7)));
          ref.invalidate(pcNoticesProvider);
          final n = notices.where((x) => 'notice:${x.id}' == v).firstOrNull;
          onGo(n?.kind == 'needs' ? AppRoutes.needs : AppRoutes.dashboard);
          return;
        }
        onGo(v);
      },
    );
  }
}

/// The warehouse the lists are narrowed to.
class _WarehousePicker extends ConsumerWidget {
  const _WarehousePicker({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final warehouses = ref.watch(warehousesProvider).valueOrNull ?? const <Named>[];
    final selected = ref.watch(selectedWarehouseProvider);
    final name = warehouses.where((w) => w.id == selected).firstOrNull?.name ?? l.navAllWarehouses;
    return PopupMenuButton<int>(
      key: const ValueKey('warehouse-picker'),
      tooltip: l.pcWarehouse,
      itemBuilder: (_) => [
        PopupMenuItem(value: 0, child: Text(l.navAllWarehouses)),
        for (final w in warehouses) PopupMenuItem(value: w.id, child: Text(w.name)),
      ],
      onSelected: (v) => ref.read(selectedWarehouseProvider.notifier).set(v == 0 ? null : v),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.warehouse_outlined, size: 20),
          if (!compact) ...[
            const SizedBox(width: 6),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 160),
              child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
            const Icon(Icons.expand_more, size: 18),
          ],
        ]),
      ),
    );
  }
}

/// The screens open as tabs.
class _TabStrip extends ConsumerWidget {
  const _TabStrip({required this.tabs, required this.active, required this.onGo});

  final List<String> tabs;
  final String active;
  final ValueChanged<String> onGo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final s = t.colorScheme;
    final titles = ref.watch(tabTitlesProvider);
    return Container(
      key: tabStripKey,
      height: 40,
      decoration: BoxDecoration(color: s.surfaceContainerLow, border: Border(bottom: BorderSide(color: s.outlineVariant))),
      child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 8), children: [
        for (final loc in tabs)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
            child: Material(
              color: loc == active ? s.surface : Colors.transparent,
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              child: InkWell(
                key: ValueKey('tab-$loc'),
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                onTap: () => onGo(loc),
                child: Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: Row(children: [
                    Icon(_iconFor(loc), size: 16, color: loc == active ? s.primary : s.onSurfaceVariant),
                    const SizedBox(width: 4),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 160),
                      child: Text(_labelFor(l, loc, titles),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: t.textTheme.bodySmall?.copyWith(
                              color: loc == active ? s.primary : s.onSurfaceVariant,
                              fontWeight: loc == active ? FontWeight.w700 : FontWeight.w500)),
                    ),
                    IconButton(
                      key: ValueKey('tab-close-$loc'),
                      icon: const Icon(Icons.close, size: 14),
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                      onPressed: () {
                        final next = ref.read(openTabsProvider.notifier).close(loc, active);
                        if (next != null) onGo(next);
                      },
                    ),
                  ]),
                ),
              ),
            ),
          ),
      ]),
    );
  }
}
