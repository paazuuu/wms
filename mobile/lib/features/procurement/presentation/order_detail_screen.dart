import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/ui/menu_button.dart';
import '../../../core/ui/state_views.dart';
import '../../../core/ui/status_pill.dart';
import '../../../l10n/app_localizations.dart';
import '../../home/application/shell_state.dart';
import '../../masters/data/masters_repository.dart';
import '../data/pc_export.dart';
import '../data/procurement_repository.dart';
import '../domain/order.dart';
import '../domain/procurement.dart';
import 'case_detail_screen.dart' show pcFillEnglishNames;
import 'flow_stepper.dart';
import 'next_work.dart';
import 'ledger_screen.dart';
import 'order_complete.dart';
import 'needs_screen.dart';
import 'order_edit.dart';
import 'pc_timeline.dart';
import 'order_prep.dart';
import 'lines_editor.dart';
import '../domain/line_others.dart';
import 'line_others.dart';
import 'irregular.dart';
import 'pc_ui.dart';
import 'undelivered_screen.dart' show pcDeliverySearchProvider;

/// One order whole, from 発注 to the invoice that goes with the goods: the
/// nine steps and how far each has come, each supplier's own progress, the
/// products wished against what the suppliers can give and what came, the
/// shipments, the documents, and everything on one line of time.
class OrderDetailScreen extends ConsumerWidget {
  const OrderDetailScreen({super.key, required this.id});

  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final o = ref.watch(pcOrderProvider(id));
    return o.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => ErrorStateView(message: '$e', onRetry: () => ref.invalidate(pcOrderProvider(id))),
      data: (o) {
        nameTab(ref, AppRoutes.order(id), o.orderNo);
        final names = {for (final c in o.cases) if (c.supplierName != null) c.supplierName!};
        final under = [names.join('・'), if (o.classCode != null) o.classCode!].where((x) => x.isNotEmpty).join('  ');
        final t = Theme.of(context);
        // One thing at a time: what to do now, and the rest each on its tab.
        return DefaultTabController(
          key: ValueKey('order-tabs-$id'),
          length: 5,
          child: Scaffold(
            appBar: AppBar(
              leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => context.go(AppRoutes.orders)),
              title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Flexible(child: Text(o.orderNo, overflow: TextOverflow.ellipsis)),
                  if (o.removed)
                    ...[const SizedBox(width: 8), StatusPill(tone: StatusTone.danger, label: l.pcFilterRemoved, dense: true)]
                  else if (o.closed)
                    ...[const SizedBox(width: 8), StatusPill(tone: StatusTone.neutral, label: l.pcStatusClosed, dense: true)],
                ]),
                if (under.isNotEmpty)
                  Text(under,
                      key: const ValueKey('order-under-title'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
              ]),
              actions: [_Actions(o), const SizedBox(width: 8)],
              bottom: TabBar(isScrollable: true, tabAlignment: TabAlignment.start, tabs: [
                Tab(
                  key: const ValueKey('order-tab-todo'),
                  child: Badge(
                    isLabelVisible: o.unchecked.isNotEmpty,
                    label: Text('${o.unchecked.length}'),
                    offset: const Offset(14, -8),
                    child: Text(l.odtTodo),
                  ),
                ),
                Tab(key: const ValueKey('order-tab-products'), text: l.odtProducts('${o.lines.length}')),
                Tab(key: const ValueKey('order-tab-suppliers'), text: l.odtSuppliers),
                Tab(key: const ValueKey('order-tab-ship'), text: l.odtShip),
                Tab(key: const ValueKey('order-tab-log'), text: l.pcTimeline),
              ]),
            ),
            body: Builder(builder: (context) {
              final tabs = DefaultTabController.of(context);
              return ListenableBuilder(
                listenable: tabs,
                builder: (context, _) => Consumer(
                  builder: (context, ref, _) => RefreshIndicator(
                    onRefresh: () async => ref.invalidate(pcOrderProvider(id)),
                    child: ListView(key: ValueKey('order-tab-body-${tabs.index}'), padding: const EdgeInsets.all(16), children: [
                      ..._banners(context, ref, l, o),
                      ...switch (tabs.index) {
                        0 => _todo(ref, l, o),
                        1 => _products(context, ref, l, o),
                        2 => _suppliers(context, ref, l, o),
                        3 => _ship(context, ref, l, o),
                        _ => [PcTimeline(pcOrderEvents(l, o, openShipment: (sid) => context.go(AppRoutes.shipment(sid))))],
                      },
                    ]),
                  ),
                ),
              );
            }),
          ),
        );
      },
    );
  }

  List<Widget> _banners(BuildContext context, WidgetRef ref, AppLocalizations l, PcOrder o) => [
        // 削除した注文 (0277): said first, with 元に戻す.
        if (o.removed) ...[
          PcRemovedBanner(o, onChanged: () => _refreshOrder(ref, o.id)),
          const SizedBox(height: 16),
        ],
        PcOrderNeeds(o.id),
        if (o.draft && !o.closed) ...[
          MaterialBanner(
            key: const ValueKey('order-draft-banner'),
            content: Text(l.ordDraftBanner(o.orderNo)),
            leading: const Icon(Icons.edit_note),
            actions: [
              FilledButton(
                key: const ValueKey('order-draft-continue'),
                onPressed: () => context.go(AppRoutes.orderDraft(o.id)),
                child: Text(l.ordContinue),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ];

  List<Widget> _todo(WidgetRef ref, AppLocalizations l, PcOrder o) => [
        // The whole way, from the wish list to the invoice, large and first.
        PcSection(
          key: const ValueKey('order-flow'),
          foldKey: 'order-flow',
          title: l.flowOrderTitle,
          child: PcFlowStepper(stages: pcOrderStages(o), now: pcOrderNow(pcOrderStages(o))),
        ),
        // 未処理 (0276): rows saved before anyone put them right — red, first.
        if (o.unchecked.isNotEmpty) ...[
          const SizedBox(height: 16),
          _UncheckedBanner(o),
        ],
        const SizedBox(height: 16),
        // 次にやること: a yellow hand pointing at it, set in a little.
        PcSection(
          key: const ValueKey('order-next-work'),
          foldKey: 'order-next-work',
          title: l.nextWorkTitle,
          child: Padding(
            padding: const EdgeInsets.only(left: 8),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Padding(
                padding: EdgeInsets.only(top: 2),
                child: RotatedBox(
                    quarterTurns: 1, child: Icon(Icons.pan_tool_alt, key: ValueKey('next-work-hand'), size: 30, color: pcNowColor)),
              ),
              const SizedBox(width: 20),
              Expanded(child: PcOrderNextWork(o, onChanged: () => _refreshOrder(ref, o.id))),
            ]),
          ),
        ),
        if (pcUndelivered(o).isNotEmpty) ...[
          const SizedBox(height: 16),
          PcUndeliveredSection(o, onChanged: () => _refreshOrder(ref, o.id)),
        ],
        if (pcOrderCompletable(o)) ...[
          const SizedBox(height: 16),
          PcCompleteBanner(o, onChanged: () => _refreshOrder(ref, o.id)),
        ],
      ];

  List<Widget> _products(BuildContext context, WidgetRef ref, AppLocalizations l, PcOrder o) => [
        PcSection(
          title: '${l.pcLines} (${o.lines.length})',
          padding: false,
          trailing: Wrap(spacing: 4, children: [
            // 発注のあとも (0277): the products put right, added, taken off.
            if (ref.watch(pcRightsProvider).edit && !o.closed)
              TextButton.icon(
                key: const ValueKey('order-edit-lines-btn'),
                onPressed: () => _editLines(context, ref, o),
                icon: const Icon(Icons.edit_note),
                label: Text(l.oeEditLines),
              ),
            TextButton.icon(
              key: const ValueKey('order-stock'),
              onPressed: () => context.go(AppRoutes.stockFor(o.id)),
              icon: const Icon(Icons.inventory_outlined),
              label: Text(l.stOpenStock),
            ),
          ]),
          child: _Products(o),
        ),
        if (ref.watch(pcRightsProvider).edit && !o.draft && o.lines.isNotEmpty) ...[
          const SizedBox(height: 16),
          // 商品台帳 (社内確認): what does not add up, what has ended nowhere.
          PcLedgerCard(o),
        ],
        const SizedBox(height: 16),
        PcSection(
          key: const ValueKey('order-prep'),
          foldKey: 'order-prep',
          open: false,
          title: l.prepTitle,
          child: PcPrepCard(orderId: o.id, items: [
            for (final x in o.lines)
              if ((x.productCode ?? '').trim().isNotEmpty) (x.lineNo, x.productCode!, x.maker, x.name),
          ]),
        ),
      ];

  List<Widget> _suppliers(BuildContext context, WidgetRef ref, AppLocalizations l, PcOrder o) => [
        _Header(o),
        const SizedBox(height: 16),
        PcSection(
          title: l.pcSuppliersSection(o.cases.length),
          padding: false,
          trailing: ref.watch(pcRightsProvider).edit && !o.closed
              ? TextButton.icon(
                  key: const ValueKey('order-add-supplier'),
                  onPressed: () => _addSupplier(context, ref, o),
                  icon: const Icon(Icons.person_add_alt),
                  label: Text(l.pcAddSupplier),
                )
              : null,
          child: _Suppliers(o),
        ),
      ];

  List<Widget> _ship(BuildContext context, WidgetRef ref, AppLocalizations l, PcOrder o) => [
        PcSection(
          title: l.pcShipmentsSection,
          trailing: ref.watch(pcRightsProvider).ship && !o.closed
              ? TextButton.icon(
                  key: const ValueKey('order-new-shipment'),
                  onPressed: () => context.go(AppRoutes.shipmentNewFor(o.classCode)),
                  icon: const Icon(Icons.pallet),
                  label: Text(l.pcNewShipment),
                )
              : null,
          child: _Shipments(o),
        ),
        const SizedBox(height: 16),
        PcSection(
          title: l.pcDocsSection,
          // 書類一式（輸出・税務）: 発注・税務 only (0271).
          trailing: ref.watch(pcRightsProvider).edit
              ? TextButton.icon(
                  key: const ValueKey('order-bundle'),
                  onPressed: () => pcSaveBundle(context, ref, o),
                  icon: const Icon(Icons.folder_zip_outlined),
                  label: Text(l.tbButton),
                )
              : null,
          child: _Docs(o),
        ),
      ];
}

void _refreshOrder(WidgetRef ref, int id) {
  ref.invalidate(pcOrderProvider(id));
  ref.invalidate(pcOrdersProvider);
  ref.invalidate(pcDashboardProvider);
  ref.invalidate(pcAlertsProvider);
  // 未納の案件 on the dashboard, 納品の確認.
  ref.invalidate(pcDeliverySearchProvider);
}

Future<void> _editLines(BuildContext context, WidgetRef ref, PcOrder o) async {
  if (await pcEditOrderLines(context, o)) _refreshOrder(ref, o.id);
}

Future<void> _addSupplier(BuildContext context, WidgetRef ref, PcOrder o) async {
  final id = await showDialog<int>(context: context, builder: (_) => _AddSupplierDialog(o));
  if (id != null) _refreshOrder(ref, o.id);
}

class _Actions extends ConsumerWidget {
  const _Actions(this.o);

  final PcOrder o;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final rights = ref.watch(pcRightsProvider);
    final repo = ref.read(procurementRepositoryProvider);
    return PopupMenuButton<String>(
      key: const ValueKey('order-actions'),
      icon: const Icon(Icons.more_vert),
      itemBuilder: (_) => [
        PopupMenuItem(value: 'compare', child: ListTile(leading: const Icon(Icons.table_view), title: Text(l.pcExportComparison))),
        if (rights.edit && !o.removed) ...[
          if (!o.closed)
            PopupMenuItem(
                key: const ValueKey('order-action-lines'),
                value: 'lines',
                child: ListTile(leading: const Icon(Icons.edit_note), title: Text(l.oeEditLines))),
          PopupMenuItem(value: 'english', child: ListTile(leading: const Icon(Icons.translate), title: Text(l.pcFillEnglish))),
          PopupMenuItem(value: 'edit', child: ListTile(leading: const Icon(Icons.edit_outlined), title: Text(l.pcEditOrder))),
          PopupMenuItem(value: 'reorder', child: ListTile(leading: const Icon(Icons.replay), title: Text(l.pcReorder))),
          PopupMenuItem(
            value: 'close',
            child: ListTile(
              leading: Icon(o.closed ? Icons.lock_open : Icons.lock_outline),
              title: Text(o.closed ? l.pcReopen : l.pcClose),
            ),
          ),
          // 注文を削除 (0277): only while no goods came in or went out.
          if (!o.hasGoods)
            PopupMenuItem(
              key: const ValueKey('order-action-remove'),
              value: 'remove',
              child: ListTile(
                leading: Icon(Icons.delete_outline, color: Theme.of(context).colorScheme.error),
                title: Text(l.orRemove, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ),
            ),
        ],
      ],
      onSelected: (v) async {
        switch (v) {
          case 'compare':
            await pcKeepDoc(context, repo, rights.edit || rights.receive ? PcDocOwner.order(o.id) : null, 'comparison',
                '${o.orderNo}_${l.pcComparison}.xlsx', buildOrderComparisonXlsx(l, o));
            _refreshOrder(ref, o.id);
          case 'english':
            final lines = [for (final c in o.cases) ...c.lines];
            final n = await pcFillEnglishNames(context, ref, lines);
            if (n != null) {
              _refreshOrder(ref, o.id);
              if (context.mounted) pcToast(context, l.pcEnglishFilled(n));
            }
          case 'edit':
            final ok = await showDialog<bool>(context: context, builder: (_) => _EditOrderDialog(o));
            if (ok == true) _refreshOrder(ref, o.id);
          case 'reorder':
            final day = await pickDay(context, DateTime.now());
            if (day == null || !context.mounted) return;
            final id = await pcRun(context, repo.reorderOrder(o.id, wishDate: day));
            if (id != null && context.mounted) {
              _refreshOrder(ref, o.id);
              context.go(AppRoutes.order(id));
            }
          case 'close':
            final ok = await pcRun(context, repo.setOrderClosed(o.id, !o.closed));
            if (ok != null) _refreshOrder(ref, o.id);
          case 'lines':
            await _editLines(context, ref, o);
          case 'remove':
            if (!await pcRemoveOrder(context, ref, o)) return;
            _refreshOrder(ref, o.id);
            ref.invalidate(pcCasesProvider);
            if (context.mounted) context.go(AppRoutes.orders);
        }
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.o);

  final PcOrder o;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    Widget kv(String k, String v) => SizedBox(
          width: 220,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(k, style: t.textTheme.labelSmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
            Text(v, style: t.textTheme.bodyLarge),
          ]),
        );
    final days = o.wishDate == null ? null : DateTime.now().difference(o.wishDate!).inDays;
    return PcSection(
      title: o.title ?? l.pcOrderHeader,
      foldKey: 'order-header',
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Wrap(spacing: 16, runSpacing: 12, children: [
          kv(l.pcWishDate, '${fmtDay(o.wishDate)}${days == null ? '' : '  (${l.pcDaysSince(days)})'}'),
          kv(l.pcClassCode, o.classCode ?? '—'),
          kv(l.pcWarehouse, o.warehouseName ?? '—'),
          kv(l.pcSupplier, o.cases.map((c) => c.supplierName ?? c.caseNo).join('・')),
          if (o.fileName != null) kv(l.pcFile, o.fileName!),
        ]),
        if (o.sourceOrderNo != null) ...[
          const SizedBox(height: 8),
          InkWell(
            onTap: o.sourceOrderId == null ? null : () => context.go(AppRoutes.order(o.sourceOrderId!)),
            child: Text(l.pcReorderOf(o.sourceOrderNo!), style: TextStyle(color: t.colorScheme.primary)),
          ),
        ],
        if (o.note != null) ...[const SizedBox(height: 8), Text(o.note!)],
      ]),
    );
  }
}

/// Each supplier asked: where it stands, and the day of each of its steps.
class _Suppliers extends StatelessWidget {
  const _Suppliers(this.o);

  final PcOrder o;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    DateTime? last(PcCase c, PcStepKind k) {
      final xs = [for (final s in c.steps) if (s.kind == k) s.at];
      return xs.isEmpty ? null : xs.reduce((a, b) => a.isAfter(b) ? a : b);
    }

    DataCell day(DateTime? d) => DataCell(Text(d == null ? '—' : fmtDay(d)));
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        key: const ValueKey('order-suppliers'),
        showCheckboxColumn: false,
        columnSpacing: 18,
        columns: [
          DataColumn(label: Text(l.pcSupplier)),
          DataColumn(label: Text(l.pcStatus)),
          DataColumn(label: Text(l.pcStageOrder)),
          DataColumn(label: Text(l.pcStageAnswer)),
          DataColumn(label: Text(l.pcStageReply)),
          DataColumn(label: Text(l.pcStageConfirm)),
          DataColumn(label: Text(l.pcEventInvoice)),
          DataColumn(label: Text(l.pcEventPayment)),
          DataColumn(label: Text(l.pcStageDelivery)),
          DataColumn(label: Text(l.pcColConfirmed), numeric: true),
          DataColumn(label: Text(l.pcColDelivered), numeric: true),
        ],
        rows: [
          for (final c in o.cases)
            DataRow(
              key: ValueKey('supplier-${c.id}'),
              onSelectChanged: (_) => context.go(AppRoutes.caseDetail(c.id)),
              cells: [
                DataCell(Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(c.supplierName ?? '—', style: const TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(width: 6),
                  Text(c.caseNo, style: Theme.of(context).textTheme.bodySmall),
                ])),
                DataCell(PcStatusPill(c.status)),
                day(last(c, PcStepKind.inquiry)),
                day(last(c, PcStepKind.answer)),
                day(last(c, PcStepKind.reply)),
                day(last(c, PcStepKind.confirm)),
                day(c.invoices.map((i) => i.invoicedAt).whereType<DateTime>().firstOrNull),
                day(c.invoices.map((i) => i.paidAt).whereType<DateTime>().firstOrNull),
                day(last(c, PcStepKind.delivery)),
                DataCell(Text(fmtQty(c.lines.fold<int>(0, (a, x) => a + (x.confirmed ?? 0))))),
                DataCell(Text(fmtQty(c.lines.fold<int>(0, (a, x) => a + (x.delivered ?? 0))))),
              ],
            ),
        ],
      ),
    );
  }
}

/// The products wished, each against what every supplier can give and was
/// ordered, and what came, left and is held.
class _Products extends StatefulWidget {
  const _Products(this.o);

  final PcOrder o;

  @override
  State<_Products> createState() => _ProductsState();
}

/// A long order shows its first rows; the rest on asking, so the screen
/// opens and comes back quickly.
const _productsFirst = 30;

class _ProductsState extends State<_Products> {
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final o = widget.o;
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final cases = o.cases;
    DataColumn col(String s, {bool n = true}) => DataColumn(label: Text(s), numeric: n);
    String perText(PcOrderPer? p) {
      if (p == null) return '';
      final a = p.available == 'no' ? l.pcAvailNo : fmtQty(p.availableQty);
      return p.confirmed == null ? a : '$a / ${fmtQty(p.confirmed)}';
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
        child: Text(l.pcPerSupplierHint, style: t.textTheme.bodySmall),
      ),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          key: const ValueKey('order-products'),
          columnSpacing: 16,
          columns: [
            col(l.pcColNo),
            col(l.pcColProductCode, n: false),
            col(l.pcColJan, n: false),
            col(l.pcColJanFound, n: false),
            col(l.pcColName, n: false),
            col(l.pcColWished),
            for (final c in cases) col(c.supplierName ?? c.caseNo),
            col(l.pcColAvailableQty),
            col(l.pcColOfferGap),
            col(l.pcColConfirmed),
            col(l.pcColOrderGap),
            col(l.pcColDelivered),
            col(l.pcColShipped),
            col(l.pcColStock),
          ],
          rows: [
            for (final x in _all ? o.lines : o.lines.take(_productsFirst))
              DataRow(key: ValueKey('oline-${x.id}'), cells: [
                DataCell(Row(mainAxisSize: MainAxisSize.min, children: [
                  Text('${x.lineNo}'),
                  // 未処理 (0276): red, and put right from here.
                  if (x.checkState != null) ...[
                    const SizedBox(width: 6),
                    _UncheckedTag(o, x),
                  ],
                  PcOthersMark(key: ValueKey('order-others-${x.id}'), all: pcOrderOthersOf(o, x), title: x.label),
                ])),
                DataCell(Text(x.productCode ?? '')),
                DataCell(Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(x.janCode ?? '',
                      style: x.janMismatch && x.fix == null ? TextStyle(color: t.colorScheme.error, fontWeight: FontWeight.w700) : null),
                  // 手動 (0272): settled by a person when ordered.
                  if (x.fix != null) Padding(padding: const EdgeInsets.only(left: 4), child: PcFixMark(x.fix!, key: ValueKey('order-fix-${x.id}'))),
                ])),
                DataCell(PcFoundJanText(PcLine(janCode: x.janCode, janFound: x.janFound, janFoundSource: x.janFoundSource))),
                DataCell(ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 240),
                  child: Text(x.label, maxLines: 2, overflow: TextOverflow.ellipsis),
                )),
                DataCell(Text(fmtQty(x.wished))),
                for (final c in cases) DataCell(Text(perText(x.per.where((p) => p.caseId == c.id).firstOrNull))),
                DataCell(Text(fmtQty(x.availableQty))),
                DataCell(GapText(x.offerGap)),
                DataCell(Text(fmtQty(x.confirmed))),
                DataCell(GapText(x.orderGap)),
                DataCell(PcCameText(key: ValueKey('oline-came-${x.id}'), promised: x.confirmed, delivered: x.delivered)),
                DataCell(Text(fmtQty(x.shipped))),
                DataCell(Text(fmtQty(x.stock), style: x.stock > 0 ? const TextStyle(fontWeight: FontWeight.w700) : null)),
              ]),
          ],
        ),
      ),
      if (!_all && o.lines.length > _productsFirst)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              key: const ValueKey('order-products-all'),
              onPressed: () => setState(() => _all = true),
              icon: const Icon(Icons.expand_more),
              label: Text(l.ordShowAllLines(o.lines.length - _productsFirst)),
            ),
          ),
        ),
      if (o.extras.isNotEmpty)
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.pcExtrasTitle, style: t.textTheme.titleSmall),
            for (final (x, who) in o.extras)
              Text('${who ?? ''}: ${[x.productCode, x.janCode, x.label].whereType<String>().join(' · ')}  '
                  '${l.pcColAvailableQty} ${fmtQty(x.availableQty)} / ${l.pcColConfirmed} ${fmtQty(x.confirmed)} / '
                  '${l.pcColDelivered} ${fmtQty(x.delivered)}'),
          ]),
        ),
    ]);
  }
}

class _Shipments extends StatelessWidget {
  const _Shipments(this.o);

  final PcOrder o;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (o.shipments.isEmpty) return Text(l.pcNoShipmentsForOrder);
    return Column(children: [
      for (final s in o.shipments)
        ListTile(
          key: ValueKey('order-shipment-${s.id}'),
          contentPadding: EdgeInsets.zero,
          leading: Icon(s.status == 'shipped' ? Icons.local_shipping : Icons.pallet),
          title: Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
            Text(s.shipNo, style: const TextStyle(fontWeight: FontWeight.w700)),
            StatusPill(
                tone: s.status == 'shipped' ? StatusTone.success : StatusTone.warning,
                label: s.status == 'shipped' ? l.pcShipShipped : l.pcShipPlanned,
                dense: true),
            if (s.docs.any((d) => d.kind == 'invoice')) StatusPill(tone: StatusTone.info, label: l.pcDocInvoice, dense: true),
            if (s.orders.length > 1) Text(l.pcWithOtherOrders(s.orders.length - 1)),
          ]),
          subtitle: Text([
            fmtDay(s.shippedOn),
            if (s.destination != null) s.destination!,
            '${l.pcColQty} ${fmtQty(s.orderQty)} / ${fmtQty(s.totalQty)}',
          ].join(' · ')),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.go(AppRoutes.shipment(s.id)),
        ),
    ]);
  }
}

/// Every document made along the way, newest version of each first.
class _Docs extends ConsumerWidget {
  const _Docs(this.o);

  final PcOrder o;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final all = <(PcDoc, String?)>[
      for (final d in o.docs) (d, null),
      for (final c in o.cases) for (final d in c.docs) (d, c.supplierName),
      for (final s in o.shipments) for (final d in s.docs) (d, s.shipNo),
    ]..sort((a, b) => b.$1.at.compareTo(a.$1.at));
    final t = Theme.of(context);
    final hint = Row(children: [
      Icon(Icons.edit_document, size: 16, color: t.colorScheme.onSurfaceVariant),
      const SizedBox(width: 6),
      Expanded(child: Text(l.ofcHint, style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant))),
    ]);
    if (all.isEmpty) return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(l.pcNoDocs), const SizedBox(height: 4), hint]);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      hint,
      for (final (d, who) in all) PcDocTile(d, who: who, onChanged: () => ref.invalidate(pcOrderProvider(o.id))),
    ]);
  }
}

class _AddSupplierDialog extends ConsumerStatefulWidget {
  const _AddSupplierDialog(this.o);

  final PcOrder o;

  @override
  ConsumerState<_AddSupplierDialog> createState() => _AddSupplierDialogState();
}

class _AddSupplierDialogState extends ConsumerState<_AddSupplierDialog> {
  Named? _supplier;
  late final Set<int> _lines = {for (final x in widget.o.lines) x.id};
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final asked = {for (final c in widget.o.cases) c.supplierId};
    final suppliers = [
      for (final s in ref.watch(suppliersProvider).valueOrNull ?? const <Named>[])
        if (!asked.contains(s.id)) s,
    ];
    return AlertDialog(
      title: Text(l.pcAddSupplier),
      content: SizedBox(
        width: 520,
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          DropdownButtonFormField<int>(
            key: const ValueKey('add-supplier-pick'),
            isExpanded: true,
            decoration: InputDecoration(labelText: l.pcSupplier),
            items: [for (final s in suppliers) DropdownMenuItem(value: s.id, child: Text(s.name))],
            onChanged: (v) => setState(() => _supplier = suppliers.firstWhere((s) => s.id == v)),
          ),
          const SizedBox(height: 12),
          Text(l.pcAskForLines, style: Theme.of(context).textTheme.labelLarge),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 320),
            child: ListView(shrinkWrap: true, children: [
              for (final x in widget.o.lines)
                CheckboxListTile(
                  dense: true,
                  value: _lines.contains(x.id),
                  onChanged: (v) => setState(() => v == true ? _lines.add(x.id) : _lines.remove(x.id)),
                  title: Text('${x.lineNo}. ${x.label}'),
                  subtitle: Text('${l.pcColWished} ${fmtQty(x.wished)}'),
                ),
            ]),
          ),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.pcCancel)),
        FilledButton(
          key: const ValueKey('add-supplier-save'),
          onPressed: _supplier == null || _lines.isEmpty || _saving
              ? null
              : () async {
                  setState(() => _saving = true);
                  final id = await pcRun(
                      context,
                      ref.read(procurementRepositoryProvider).addSupplier(widget.o.id, _supplier!.id, _supplier!.name,
                          orderLineIds: _lines.length == widget.o.lines.length ? null : _lines.toList()));
                  if (!context.mounted) return;
                  setState(() => _saving = false);
                  if (id != null) Navigator.of(context).pop(id);
                },
          child: Text(l.pcSendInquiry),
        ),
      ],
    );
  }
}

class _EditOrderDialog extends ConsumerStatefulWidget {
  const _EditOrderDialog(this.o);

  final PcOrder o;

  @override
  ConsumerState<_EditOrderDialog> createState() => _EditOrderDialogState();
}

class _EditOrderDialogState extends ConsumerState<_EditOrderDialog> {
  late final _cls = TextEditingController(text: widget.o.classCode ?? '');
  late final _title = TextEditingController(text: widget.o.title ?? '');
  late final _note = TextEditingController(text: widget.o.note ?? '');
  late int? _warehouseId = widget.o.warehouseId;
  late DateTime? _wish = widget.o.wishDate;

  @override
  void dispose() {
    _cls.dispose();
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final warehouses = ref.watch(warehousesProvider).valueOrNull ?? const <Named>[];
    return AlertDialog(
      title: Text(l.pcEditOrder),
      content: SizedBox(
        width: 420,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          DropdownButtonFormField<int>(
            key: ValueKey('edit-order-warehouse-${warehouses.length}'),
            initialValue: warehouses.any((w) => w.id == _warehouseId) ? _warehouseId : null,
            isExpanded: true,
            decoration: InputDecoration(labelText: l.pcWarehouse),
            items: [for (final w in warehouses) DropdownMenuItem(value: w.id, child: Text(w.name))],
            onChanged: (v) => setState(() => _warehouseId = v),
          ),
          TextField(key: const ValueKey('edit-order-class'), controller: _cls, decoration: InputDecoration(labelText: l.pcClassCode)),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l.pcWishDate),
            subtitle: Text(fmtDay(_wish)),
            trailing: const Icon(Icons.event),
            onTap: () async {
              final d = await pickDay(context, _wish);
              if (d != null) setState(() => _wish = d);
            },
          ),
          TextField(controller: _title, decoration: InputDecoration(labelText: l.pcTitle)),
          TextField(controller: _note, decoration: InputDecoration(labelText: l.pcNote)),
          const SizedBox(height: 8),
          Text(l.pcEditOrderHint, style: Theme.of(context).textTheme.bodySmall),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l.pcCancel)),
        FilledButton(
          key: const ValueKey('edit-order-save'),
          onPressed: () async {
            final ok = await pcRun(
                context,
                ref.read(procurementRepositoryProvider).updateOrder(
                    widget.o.id,
                    PcDraft(
                      lines: const [],
                      warehouseId: _warehouseId,
                      classCode: _cls.text.trim().isEmpty ? null : _cls.text.trim().toUpperCase(),
                      wishDate: _wish,
                      title: _title.text.trim().isEmpty ? null : _title.text.trim(),
                      note: _note.text.trim().isEmpty ? null : _note.text.trim(),
                    )));
            if (ok != null && context.mounted) Navigator.of(context).pop(true);
          },
          child: Text(l.pcSave),
        ),
      ],
    );
  }
}


/// 未処理項目あり (0276): the order's lines saved before anyone put them
/// right, in red — each to open and fix.
class _UncheckedBanner extends ConsumerWidget {
  const _UncheckedBanner(this.o);

  final PcOrder o;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final red = t.colorScheme.error;
    final canFix = ref.watch(pcRightsProvider).edit && !o.closed;
    String row(PcOrderLine x) => [
          l.pcLineNoShort(x.lineNo),
          if ((x.productCode ?? '').isNotEmpty) x.productCode! else if ((x.name ?? '').isNotEmpty) x.name!,
          if ((x.janCode ?? '').isNotEmpty) x.janCode!,
        ].join(' · ');
    return Container(
      key: const ValueKey('order-unchecked'),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: red.withValues(alpha: 0.10),
        border: Border(left: BorderSide(color: red, width: 4)),
      ),
      child: Wrap(spacing: 16, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
        Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.error_outline, color: red),
          const SizedBox(width: 8),
          Flexible(
              child: Text(l.ordUnchecked(o.unchecked.length),
                  style: t.textTheme.titleSmall?.copyWith(color: red, fontWeight: FontWeight.w800))),
          const SizedBox(width: 4),
          Tooltip(message: l.ordUncheckedHelp, child: Icon(Icons.info_outline, size: 18, color: t.colorScheme.onSurfaceVariant)),
        ]),
        MenuButton(key: const ValueKey('unchecked-menu'), label: l.odtFixRow, icon: Icons.build_circle_outlined, actions: [
          for (final x in o.unchecked)
            MenuAction(row(x), canFix ? () => _fixOrderLine(context, ref, o, x) : null, key: ValueKey('unchecked-list-${x.id}')),
        ]),
      ]),
    );
  }
}

Future<void> _fixOrderLine(BuildContext context, WidgetRef ref, PcOrder o, PcOrderLine x) async {
  final n = await showDialog<int>(context: context, builder: (_) => _OrderLineFixDialog(x));
  if (n == null || !context.mounted) return;
  pcToast(context, AppLocalizations.of(context).ordFixed(n));
  _refreshOrder(ref, o.id);
}

/// 未処理, in the table: a small red tag beside the row's number; opens the
/// fix when the person may.
class _UncheckedTag extends ConsumerWidget {
  const _UncheckedTag(this.o, this.x);

  final PcOrder o;
  final PcOrderLine x;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canFix = ref.watch(pcRightsProvider).edit && !o.closed;
    final red = Theme.of(context).colorScheme.error;
    return InkWell(
      key: ValueKey('unchecked-row-${x.id}'),
      onTap: canFix ? () => _fixOrderLine(context, ref, o, x) : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
        decoration: BoxDecoration(border: Border.all(color: red), borderRadius: BorderRadius.circular(6)),
        child: Text(AppLocalizations.of(context).ordUncheckedMark,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(color: red, fontWeight: FontWeight.w800)),
      ),
    );
  }
}

/// An order's line put right after it was saved (0276): the same row as when
/// ordering — 品番を優先, JAN を優先, typed and confirmed, the AI again —
/// saved on the order's line and every case's line from it.
class _OrderLineFixDialog extends ConsumerStatefulWidget {
  const _OrderLineFixDialog(this.x);

  final PcOrderLine x;

  @override
  ConsumerState<_OrderLineFixDialog> createState() => _OrderLineFixDialogState();
}

class _OrderLineFixDialogState extends ConsumerState<_OrderLineFixDialog> {
  late final PcEditRow _row = () {
    final x = widget.x;
    final line = PcLine(lineNo: x.lineNo, janCode: x.janCode, maker: x.maker, productCode: x.productCode, name: x.name, wished: x.wished);
    final r = PcEditRow(line, count: x.wished, fromFile: true, read: line)..checked = true;
    if (x.janFound != null) r.found = PcFoundJan(jan: x.janFound, source: x.janFoundSource);
    return r;
  }();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => pcMarkJanWarnings([_row], AppLocalizations.of(context)));
    });
  }

  @override
  void dispose() {
    _row.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final x = widget.x;
    final now = _row.toLine(PcStepKind.inquiry);
    final fix = _row.fix ?? PcLineFix(PcFixKind.manual, fileJan: x.janCode, fileCode: x.productCode, fileName: x.name, at: DateTime.now());
    setState(() => _saving = true);
    final n = await pcRun(
        context,
        ref.read(procurementRepositoryProvider).fixOrderLine(
            x.id,
            PcLine(janCode: now.janCode, productCode: now.productCode, maker: now.maker, name: now.name, janFound: _row.found?.jan, fix: fix)));
    if (!mounted) return;
    setState(() => _saving = false);
    if (n != null) Navigator.of(context).pop(n);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final rows = [_row];
    return AlertDialog(
      key: const ValueKey('oline-fix'),
      title: Text(l.ordFixTitle(widget.x.lineNo)),
      content: SizedBox(
        width: 1200,
        child: PcLinesEditor(
          rows: rows,
          kind: PcStepKind.inquiry,
          onChanged: () => setState(() {}),
          onRecheck: (r) => pcRecheckRow(context, ref.read(procurementRepositoryProvider), rows, r),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.pcCancel)),
        FilledButton(key: const ValueKey('oline-fix-save'), onPressed: _saving || _row.isBlank ? null : _save, child: Text(l.ordFixSave)),
      ],
    );
  }
}
