import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/ai_harness/presentation/ai_harness_screen.dart';
import '../../features/auth/application/auth_controller.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/catalog/presentation/catalog_screen.dart';
import '../../features/home/presentation/app_shell.dart';
import '../../features/home/presentation/dashboard_screen.dart';
import '../../features/goods/presentation/good_screen.dart';
import '../../features/goods/presentation/goods_screen.dart';
import '../../features/knowledge/presentation/knowledge_screen.dart';
import '../../features/trade_qa/presentation/trade_qa_screen.dart';
import '../../features/invoice_ai/presentation/invoice_ai_screen.dart';
import '../../features/packing_ai/presentation/packing_ai_screen.dart';
import '../../features/procurement/presentation/suppliers_screen.dart';
import '../../features/procurement/presentation/case_detail_screen.dart';
import '../../features/procurement/presentation/documents_screen.dart';
import '../../features/procurement/presentation/order_detail_screen.dart';
import '../../features/procurement/presentation/order_new_screen.dart';
import '../../features/procurement/presentation/bill_screen.dart';
import '../../features/procurement/presentation/receipt_screen.dart';
import '../../features/procurement/presentation/undelivered_screen.dart';
import '../../features/procurement/domain/procurement.dart' show PcDeliveryFilter;
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/procurement/presentation/stock_screen.dart';
import '../../features/procurement/presentation/inbox_screen.dart';
import '../../features/procurement/presentation/money_screen.dart';
import '../../features/procurement/presentation/needs_screen.dart';
import '../../features/procurement/presentation/orders_screen.dart';
import '../../features/shipping/presentation/shipment_screen.dart';
import '../../features/shipping/presentation/shipments_screen.dart';
import '../../features/splash/presentation/splash_screen.dart';

/// Where each screen lives.
class AppRoutes {
  const AppRoutes._();

  static const dashboard = '/';
  static const login = '/login';
  static const splash = '/splash';
  static const orders = '/orders';

  /// システム設定 (0271): system administrators only.
  static const settings = '/settings';
  static const orderNew = '/orders/new';

  /// 納品の確認（未納を探す）(0269, 0316).
  static const undelivered = '/orders/undelivered';
  static String undeliveredFor(String q, {String? show}) =>
      Uri(path: undelivered, queryParameters: {'q': q, if (show != null) 'show': show}).toString();

  /// 入荷は仕入先ごと (0293): the delivery notes that came in.
  static const receipts = '/receipts';
  static const receiptNew = '/receipts/new';
  static String receipt(int id) => '/receipts/$id';
  static const bills = '/bills';

  /// 試験版 (0314): any papers put in at one place; the money's one table.
  static const inbox = '/inbox';
  static const money = '/money';

  /// 不足の書類 (0331).
  static const needs = '/needs';
  static const suppliers = '/suppliers';
  static const billNew = '/bills/new';
  static String bill(int id) => '/bills/$id';

  /// An order 作成中 (0265), continued where it was made.
  static String orderDraft(int id) => '/orders/new?draft=$id';
  static String order(int id) => '/orders/$id';
  static String caseDetail(int id) => '/cases/$id';
  static const shipments = '/shipments';
  static const shipmentNew = '/shipments/new';
  static String shipment(int id) => '/shipments/$id';

  /// A new packing list, its goods picked by [classCode] (識別コード);
  /// [ai]: the AI proposes the packing at once (from step ⑦, 0282).
  static String shipmentNewFor(String? classCode, {bool ai = false}) {
    final q = [
      if (classCode != null && classCode.isNotEmpty) 'class=${Uri.encodeQueryComponent(classCode)}',
      if (ai) 'ai=1',
    ];
    return q.isEmpty ? shipmentNew : '$shipmentNew?${q.join('&')}';
  }
  static const catalogs = '/catalogs';
  static const documents = '/documents';
  static const knowledge = '/knowledge';
  static const tradeQa = '/trade-qa';
  static const goods = '/goods';
  static String good(String key) => '/goods/${Uri.encodeComponent(key)}';
  static String goodsFor(String q) => '$goods?q=${Uri.encodeComponent(q)}';
  static const packingAi = '/packing-ai';
  static const invoiceAi = '/invoice-ai';
  static String invoiceAiFor(int shipmentId) => '$invoiceAi?shipment=$shipmentId';
  static const aiHarness = '/ai-harness';
  static const stock = '/stock';
  static String stockFor(int orderId) => '$stock?order=$orderId';
}

/// The app's router: the sign-in screens, then the shell with the
/// dashboard, the 注文 (and each supplier's case) and the 出庫・パッキング.
final goRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.dashboard,
    refreshListenable: _AuthRefresh(ref),
    redirect: (context, state) {
      final status = ref.read(authControllerProvider).status;
      final loc = state.matchedLocation;
      return switch (status) {
        AuthStatus.unknown => loc == AppRoutes.splash ? null : AppRoutes.splash,
        AuthStatus.unauthenticated => loc == AppRoutes.login ? null : AppRoutes.login,
        AuthStatus.authenticated => (loc == AppRoutes.login || loc == AppRoutes.splash) ? AppRoutes.dashboard : null,
      };
    },
    routes: [
      GoRoute(path: AppRoutes.splash, builder: (_, __) => const SplashScreen()),
      GoRoute(path: AppRoutes.login, builder: (_, __) => const LoginScreen()),
      ShellRoute(
        builder: (context, state, child) => AppShell(location: state.uri.toString(), child: child),
        routes: [
          GoRoute(path: AppRoutes.dashboard, builder: (_, __) => const DashboardScreen()),
          GoRoute(
            path: AppRoutes.orders,
            builder: (_, s) => OrdersScreen(
              key: ValueKey('orders-${s.uri.queryParameters['waiting'] ?? ''}'),
              waiting: s.uri.queryParameters['waiting'],
              q: s.uri.queryParameters['q'],
            ),
          ),
          GoRoute(path: AppRoutes.settings, builder: (_, __) => const SettingsScreen()),
          GoRoute(
            path: AppRoutes.undelivered,
            builder: (_, s) => UndeliveredScreen(
              key: ValueKey('undelivered-${s.uri.query}'),
              q: s.uri.queryParameters['q'] ?? '',
              filter: PcDeliveryFilter.values.asNameMap()[s.uri.queryParameters['show']] ?? PcDeliveryFilter.open,
            ),
          ),
          GoRoute(path: AppRoutes.inbox, builder: (_, __) => const InboxScreen()),
          GoRoute(path: AppRoutes.money, builder: (_, __) => const MoneyScreen()),
          GoRoute(path: AppRoutes.needs, builder: (_, __) => const NeedsScreen()),
          GoRoute(path: AppRoutes.bills, builder: (_, __) => const BillsScreen()),
          GoRoute(path: AppRoutes.suppliers, builder: (_, __) => const SuppliersScreen()),
          GoRoute(path: AppRoutes.billNew, builder: (_, __) => const BillNewScreen()),
          GoRoute(
            path: '/bills/:id',
            builder: (_, s) => BillScreen(key: ValueKey('bill-${s.pathParameters['id']}'), id: int.parse(s.pathParameters['id']!)),
          ),
          GoRoute(path: AppRoutes.receipts, builder: (_, __) => const ReceiptsScreen()),
          GoRoute(path: AppRoutes.receiptNew, builder: (_, __) => const ReceiptNewScreen()),
          GoRoute(
            path: '/receipts/:id',
            builder: (_, s) => ReceiptScreen(key: ValueKey('receipt-${s.pathParameters['id']}'), id: int.parse(s.pathParameters['id']!)),
          ),
          GoRoute(
            path: AppRoutes.orderNew,
            builder: (_, s) => OrderNewScreen(
              key: ValueKey('order-new-${s.uri.queryParameters['draft'] ?? ''}'),
              draftId: int.tryParse(s.uri.queryParameters['draft'] ?? ''),
            ),
          ),
          GoRoute(
            path: '/orders/:id',
            builder: (_, s) => OrderDetailScreen(id: int.tryParse(s.pathParameters['id'] ?? '') ?? 0),
          ),
          GoRoute(
            path: '/cases/:id',
            builder: (_, s) => CaseDetailScreen(id: int.tryParse(s.pathParameters['id'] ?? '') ?? 0),
          ),
          GoRoute(path: AppRoutes.shipments, builder: (_, __) => const ShipmentsScreen()),
          GoRoute(path: AppRoutes.catalogs, builder: (_, __) => const CatalogScreen()),
          GoRoute(path: AppRoutes.documents, builder: (_, __) => const DocumentsScreen()),
          GoRoute(path: AppRoutes.knowledge, builder: (_, __) => const KnowledgeScreen()),
          GoRoute(path: AppRoutes.tradeQa, builder: (_, __) => const TradeQaScreen()),
          GoRoute(
              path: AppRoutes.goods,
              builder: (_, s) => GoodsScreen(key: ValueKey('goods-${s.uri.queryParameters['q'] ?? ''}'), q: s.uri.queryParameters['q'])),
          GoRoute(
            path: '/goods/:key',
            builder: (_, s) => GoodScreen(key: ValueKey('good-${s.pathParameters['key']}'), goodKey: s.pathParameters['key'] ?? ''),
          ),
          GoRoute(path: AppRoutes.packingAi, builder: (_, s) => PackingAiScreen(tab: s.uri.queryParameters['tab'])),
          GoRoute(path: AppRoutes.aiHarness, builder: (_, __) => const AiHarnessScreen()),
          GoRoute(
              path: AppRoutes.stock,
              builder: (_, s) => StockScreen(key: ValueKey(s.uri.toString()), orderId: int.tryParse(s.uri.queryParameters['order'] ?? ''))),
          GoRoute(
              path: AppRoutes.invoiceAi,
              builder: (_, s) => InvoiceAiScreen(
                  key: ValueKey(s.uri.toString()), shipmentId: int.tryParse(s.uri.queryParameters['shipment'] ?? ''))),
          GoRoute(path: AppRoutes.shipmentNew, builder: (_, s) => ShipmentScreen(classCode: s.uri.queryParameters['class'], ai: s.uri.queryParameters['ai'] == '1')),
          GoRoute(
            path: '/shipments/:id',
            builder: (_, s) => ShipmentScreen(id: int.tryParse(s.pathParameters['id'] ?? '')),
          ),
        ],
      ),
    ],
  );
});

/// Re-runs the redirect when the sign-in state changes (not on a token
/// refresh that leaves the person signed in).
class _AuthRefresh extends ChangeNotifier {
  _AuthRefresh(Ref ref) {
    _last = ref.read(authControllerProvider).status;
    ref.listen<AuthState>(authControllerProvider, (previous, next) {
      if (next.status != _last) {
        _last = next.status;
        notifyListeners();
      }
    });
  }

  late AuthStatus _last;
}
