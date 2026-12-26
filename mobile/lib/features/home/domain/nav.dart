import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';

/// What a menu entry needs the person to be allowed: nothing more than seeing
/// orders, managing them, or shipping.
enum NavRight { view, edit, ship, admin }

/// One place in the menu.
class NavEntry {
  const NavEntry(this.id, this.path, this.icon, this.label, {this.help, this.right = NavRight.view, this.waiting});

  final String id;

  /// Where it goes (with its query, for the "waiting" views of orders).
  final String path;
  final IconData icon;
  final String Function(AppLocalizations) label;
  final String Function(AppLocalizations)? help;
  final NavRight right;

  /// For a view of the orders waiting at one step: which.
  final String? waiting;
}

/// A heading of the menu and its entries, in the order the work goes.
class NavGroup {
  const NavGroup(this.id, this.title, this.entries);

  final String id;
  final String Function(AppLocalizations) title;
  final List<NavEntry> entries;
}

/// The menu: 注文（発注 → 返信 → 正式発注 → 請求・支払）, 倉庫作業（納品 →
/// 在庫整理・パッキング → 出庫・インボイス）, 資料（書類・商品ナレッジ・輸出入のQ&A・カタログ）.
final List<NavGroup> navGroups = [
  // 試験版 (0314): beside the screens there are, to be set against them.
  NavGroup('trial', (l) => l.mfTrialGroup, [
    NavEntry('inbox', '/inbox', Icons.drive_folder_upload_outlined, (l) => l.ibxNav, help: (l) => l.ibxNavHelp, right: NavRight.edit),
    NavEntry('money', '/money', Icons.account_balance_outlined, (l) => l.mfNav, help: (l) => l.mfNavHelp, right: NavRight.edit),
  ]),
  NavGroup('orders', (l) => l.navGroupOrders, [
    NavEntry('orders', '/orders', Icons.request_quote_outlined, (l) => l.navOrders, help: (l) => l.navOrdersHelp),
    NavEntry('order_new', '/orders/new', Icons.note_add_outlined, (l) => l.pcNewInquiry,
        help: (l) => l.navOrderNewHelp, right: NavRight.edit),
    NavEntry('wait_answer', '/orders?waiting=answer', Icons.mark_email_unread_outlined, (l) => l.navWaitAnswer,
        help: (l) => l.navWaitAnswerHelp, waiting: 'answer', right: NavRight.edit),
    NavEntry('wait_confirm', '/orders?waiting=confirm', Icons.rule_outlined, (l) => l.navWaitConfirm,
        help: (l) => l.navWaitConfirmHelp, waiting: 'confirm', right: NavRight.edit),
    NavEntry('wait_pay', '/orders?waiting=pay', Icons.receipt_long_outlined, (l) => l.navWaitPay,
        help: (l) => l.navWaitPayHelp, waiting: 'pay', right: NavRight.edit),
    NavEntry('bills', '/bills', Icons.receipt_outlined, (l) => l.blNav, help: (l) => l.blNavHelp, right: NavRight.edit),
  ]),
  NavGroup('warehouse', (l) => l.navGroupWarehouse, [
    NavEntry('wait_delivery', '/orders?waiting=delivery', Icons.inventory_2_outlined, (l) => l.navWaitDelivery,
        help: (l) => l.navWaitDeliveryHelp, waiting: 'delivery'),
    NavEntry('receipts', '/receipts', Icons.move_to_inbox_outlined, (l) => l.rvNav, help: (l) => l.rvNavHelp),
    NavEntry('packing', '/shipments/new', Icons.pallet, (l) => l.navPacking, help: (l) => l.navPackingHelp, right: NavRight.ship),
    NavEntry('undelivered', '/orders/undelivered', Icons.hourglass_bottom, (l) => l.unButton, help: (l) => l.unHelp),
    NavEntry('packing_ai', '/packing-ai', Icons.auto_awesome, (l) => l.pkaNav, help: (l) => l.pkaNavHelp, right: NavRight.ship),
    NavEntry('invoice_ai', '/invoice-ai', Icons.request_page_outlined, (l) => l.ivaNav, help: (l) => l.ivaNavHelp, right: NavRight.edit),
    NavEntry('stock', '/stock', Icons.inventory_outlined, (l) => l.stNav, help: (l) => l.stNavHelp),
    NavEntry('shipments', '/shipments', Icons.local_shipping_outlined, (l) => l.navShipments, help: (l) => l.navShipmentsHelp),
  ]),
  NavGroup('library', (l) => l.navGroupLibrary, [
    NavEntry('documents', '/documents', Icons.folder_copy_outlined, (l) => l.navDocuments, help: (l) => l.navDocumentsHelp),
    NavEntry('needs', '/needs', Icons.find_in_page_outlined, (l) => l.ndNav, help: (l) => l.ndNavHelp),
    NavEntry('knowledge', '/knowledge', Icons.lightbulb_outline, (l) => l.knNav, help: (l) => l.knNavHelp),
    NavEntry('trade_qa', '/trade-qa', Icons.help_outline, (l) => l.tqNav, help: (l) => l.tqNavHelp),
    NavEntry('goods', '/goods', Icons.account_tree_outlined, (l) => l.gdsNav, help: (l) => l.gdsNavHelp),
    NavEntry('suppliers', '/suppliers', Icons.storefront_outlined, (l) => l.suaNav, help: (l) => l.suaNavHelp),
    NavEntry('catalogs', '/catalogs', Icons.menu_book_outlined, (l) => l.catNav, help: (l) => l.navCatalogsHelp),
    NavEntry('ai_harness', '/ai-harness', Icons.auto_fix_high, (l) => l.hxNav, help: (l) => l.hxNavHelp, right: NavRight.edit),
    NavEntry('settings', '/settings', Icons.settings_outlined, (l) => l.setNav, help: (l) => l.setNavHelp, right: NavRight.admin),
  ]),
];

/// The menu entry [location] (path and query) belongs to, and its group;
/// (null, null) for the dashboard. A detail screen belongs to its list.
(NavGroup?, NavEntry?) navFor(String location) {
  final uri = Uri.parse(location);
  NavEntry? hit;
  for (final g in navGroups) {
    for (final e in g.entries) {
      if (e.path == location || (e.waiting != null && uri.path == '/orders' && uri.queryParameters['waiting'] == e.waiting)) {
        return (g, e);
      }
    }
  }
  final p = uri.path;
  String? id;
  if (p == '/orders/new') {
    id = 'order_new';
  } else if (p == '/orders/undelivered') {
    id = 'undelivered';
  } else if (p.startsWith('/receipts')) {
    id = 'receipts';
  } else if (p.startsWith('/inbox')) {
    id = 'inbox';
  } else if (p.startsWith('/needs')) {
    id = 'needs';
  } else if (p.startsWith('/money')) {
    id = 'money';
  } else if (p.startsWith('/bills')) {
    id = 'bills';
  } else if (p.startsWith('/suppliers')) {
    id = 'suppliers';
  } else if (p.startsWith('/settings')) {
    id = 'settings';
  } else if (p.startsWith('/orders') || p.startsWith('/cases')) {
    id = 'orders';
  } else if (p == '/shipments/new') {
    id = 'packing';
  } else if (p.startsWith('/shipments')) {
    id = 'shipments';
  } else if (p.startsWith('/documents')) {
    id = 'documents';
  } else if (p.startsWith('/catalogs')) {
    id = 'catalogs';
  } else if (p.startsWith('/goods')) {
    id = 'goods';
  } else if (p.startsWith('/knowledge')) {
    id = 'knowledge';
  } else if (p.startsWith('/trade-qa')) {
    id = 'trade_qa';
  } else if (p.startsWith('/packing-ai')) {
    id = 'packing_ai';
  } else if (p.startsWith('/invoice-ai')) {
    id = 'invoice_ai';
  } else if (p.startsWith('/stock')) {
    id = 'stock';
  } else if (p.startsWith('/ai-harness')) {
    id = 'ai_harness';
  }
  if (id == null) return (null, null);
  for (final g in navGroups) {
    for (final e in g.entries) {
      if (e.id == id) hit = e;
    }
    if (hit != null) return (g, hit);
  }
  return (null, null);
}

/// Whether [location] is a detail screen (one order, one case, one
/// shipment), shown under its list in the trail.
bool isDetailLocation(String location) =>
    RegExp(r'^/((orders|cases|shipments)/\d+|goods/.)').hasMatch(Uri.parse(location).path);
