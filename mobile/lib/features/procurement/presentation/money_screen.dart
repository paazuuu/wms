import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/ui/file_drop.dart';
import '../../../core/ui/menu_button.dart';
import '../../../core/ui/state_views.dart';
import '../../../l10n/app_localizations.dart';
import '../data/procurement_repository.dart';
import '../domain/money_flow.dart';
import 'pc_file_read.dart';
import 'pc_ui.dart';
import 'transfer_dialog.dart';

/// お金の流れ（試験版, 0314）: one table, 振込 → 請求書 → 注文 → 状態. Each
/// transfer with every bill it paid and the orders those are of; then the
/// bills to pay; then those paid with no transfer kept.
class MoneyScreen extends ConsumerStatefulWidget {
  const MoneyScreen({super.key});

  @override
  ConsumerState<MoneyScreen> createState() => _MoneyScreenState();
}

enum _Show { all, look, unpaid }

class _MoneyScreenState extends ConsumerState<MoneyScreen> {
  _Show _show = _Show.all;
  String? _supplier;
  final _q = TextEditingController();

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  bool _hit(PcFlowGroup g) {
    final q = _q.text.trim().toLowerCase();
    if (_supplier != null && g.transfer?.supplierName != _supplier && !g.bills.any((b) => b.$1.supplierName == _supplier)) return false;
    if (q.isEmpty) return true;
    final digits = q.replaceAll(RegExp(r'[,，¥￥円\s]'), '');
    final amounts = [g.transfer?.amount, for (final (b, a) in g.bills) ...[b.amount, a]];
    if (RegExp(r'^\d+$').hasMatch(digits) && amounts.any((a) => a != null && '${a.round()}'.contains(digits))) return true;
    return [
      g.transfer?.fileName,
      g.transfer?.supplierName,
      for (final (b, _) in g.bills) ...[b.docNo, b.no, b.supplierName, b.paymentFileName, for (final o in b.orders) o.label],
    ].any((v) => v != null && v.toLowerCase().contains(q));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final got = ref.watch(pcMoneyFlowProvider);
    final edit = ref.watch(pcRightsProvider).edit;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.mfNav),
        actions: [
          if (edit)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: FilledButton.icon(
                key: const ValueKey('mf-add'),
                onPressed: () => pcOpenTransfer(context, ref),
                icon: const Icon(Icons.payments_outlined, size: 18),
                label: Text(l.mfAdd),
              ),
            ),
        ],
      ),
      body: got.when(
        skipLoadingOnReload: true,
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorStateView(message: pcErrorText(l, '$e'), onRetry: () => ref.invalidate(pcMoneyFlowProvider)),
        data: (flow) {
          final groups = flow.groups();
          final open = flow.open;
          final openKeys = {for (final b in open) b.key};
          final look = [for (final g in groups) if (g.level != PcFlowLevel.blue) g];
          final suppliers = {
            for (final x in flow.transfers) if (x.supplierName != null) x.supplierName!,
            for (final b in flow.bills) if (b.supplierName != null) b.supplierName!,
          }.toList()
            ..sort();
          final shown = [
            for (final g in switch (_show) {
              _Show.all => groups,
              _Show.look => look,
              _Show.unpaid => [for (final g in groups) if (g.bills.any((b) => openKeys.contains(b.$1.key))) g],
            })
              if (_hit(g)) g,
          ];
          final body = LayoutBuilder(builder: (context, box) {
            final wide = box.maxWidth >= 860;
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: shown.length + 2,
              itemBuilder: (context, i) {
                if (i == 0) {
                  return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(l.mfTrial, style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
                    const SizedBox(height: 12),
                    Wrap(spacing: 12, runSpacing: 12, crossAxisAlignment: WrapCrossAlignment.center, children: [
                      SegmentedButton<_Show>(
                        key: const ValueKey('mf-show'),
                        showSelectedIcon: false,
                        segments: [
                          ButtonSegment(value: _Show.all, label: Text(l.mfAll)),
                          ButtonSegment(value: _Show.look, label: Text(l.mfLook('${look.length}'))),
                          ButtonSegment(value: _Show.unpaid, label: Text(l.mfUnpaid('${open.length}'))),
                        ],
                        selected: {_show},
                        onSelectionChanged: (v) => setState(() => _show = v.first),
                      ),
                      SizedBox(
                        width: 240,
                        child: DropdownButtonFormField<String?>(
                          key: const ValueKey('mf-filter-supplier'),
                          initialValue: suppliers.contains(_supplier) ? _supplier : null,
                          isExpanded: true,
                          decoration: const InputDecoration(isDense: true, border: OutlineInputBorder()),
                          items: [
                            DropdownMenuItem(value: null, child: Text(l.mfAnySupplier)),
                            for (final s in suppliers) DropdownMenuItem(value: s, child: Text(s, overflow: TextOverflow.ellipsis)),
                          ],
                          onChanged: (v) => setState(() => _supplier = v),
                        ),
                      ),
                      SizedBox(
                        width: 280,
                        child: TextField(
                          key: const ValueKey('mf-search'),
                          controller: _q,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                              isDense: true, prefixIcon: const Icon(Icons.search, size: 18), hintText: l.mfSearch, border: const OutlineInputBorder()),
                        ),
                      ),
                      if (flow.openTotal > 0)
                        Text(l.mfUnpaidTotal(fmtMoney(flow.openTotal)),
                            key: const ValueKey('mf-open-total'), style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                    ]),
                    const SizedBox(height: 12),
                    if (shown.isEmpty) Padding(padding: const EdgeInsets.all(24), child: Text(l.mfNothing, key: const ValueKey('mf-empty'))),
                  ]);
                }
                if (i == 1) return wide && shown.isNotEmpty ? const _Head() : const SizedBox.shrink();
                return _GroupCard(shown[i - 2], flow: flow, wide: wide, edit: edit);
              },
            );
          });
          if (!edit) return body;
          return FileDropTarget(
            key: const ValueKey('mf-drop'),
            label: l.mfAddDrop,
            extensions: pcFileExtensions,
            onFile: (name, bytes) => pcOpenTransfer(context, ref, file: (name, bytes)),
            child: body,
          );
        },
      ),
    );
  }
}

const _flex = (transfer: 3, bill: 3, order: 4, state: 3);

class _Head extends StatelessWidget {
  const _Head();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = Theme.of(context).textTheme.labelLarge?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Row(children: [
        Expanded(flex: _flex.transfer, child: Text(l.mfColTransfer, style: s)),
        Expanded(flex: _flex.bill, child: Text(l.mfColBill, style: s)),
        Expanded(flex: _flex.order, child: Text(l.mfColOrder, style: s)),
        Expanded(flex: _flex.state, child: Text(l.mfColState, style: s)),
      ]),
    );
  }
}

/// A transfer (or none) and its bills, each beside its orders and its state.
class _GroupCard extends ConsumerWidget {
  const _GroupCard(this.g, {required this.flow, required this.wide, required this.edit});

  final PcFlowGroup g;
  final PcMoneyFlow flow;
  final bool wide, edit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final x = g.transfer;
    final small = t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant);
    final transfer = Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (x == null)
            Text(g.bills.first.$1.paid > 0 ? l.mfNoSlip : l.mfNotPaid, style: small)
          else ...[
            Text('¥${fmtMoney(x.amount)}', style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            Text([fmtDay(x.paidOn), if (x.supplierName != null) x.supplierName!].join(' · '), style: small),
            if (g.bills.length > 1)
              Text(l.mfTogether('${g.bills.length}'), key: ValueKey('mf-together-${x.id}'), style: small?.copyWith(fontWeight: FontWeight.w700)),
            if (x.fileName != null) Text(x.fileName!, style: small, maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
        ]),
      ),
      if (x != null)
        MenuButton(key: ValueKey('mf-more-${x.id}'), tooltip: l.mnMore, actions: [
          if (edit) MenuAction(l.mfRechoose, () => pcOpenTransfer(context, ref, transfer: x), icon: Icons.checklist, key: ValueKey('mf-again-${x.id}')),
          if (x.path != null)
            MenuAction(l.mfSlip, () => pcSaveStored(context, ref.read(procurementRepositoryProvider), x.path!, x.fileName ?? 'furikomi'),
                icon: Icons.file_download_outlined),
          if (edit)
            MenuAction(l.mfVoid, () => _void(context, ref, x), icon: Icons.undo, key: ValueKey('mf-void-${x.id}'), color: t.colorScheme.error),
        ]),
    ]);
    final bills = [
      if (x != null && x.unsettled)
        _line(
          context,
          Text(g.bills.isEmpty ? l.mfNoBill : '—', style: small),
          const SizedBox.shrink(),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _Note(PcFlowLevel.red, l.mfLeft(fmtMoney(x.left)), key: ValueKey('mf-unsettled-${x.id}')),
            if (edit)
              TextButton(key: ValueKey('mf-choose-${x.id}'), onPressed: () => pcOpenTransfer(context, ref, transfer: x), child: Text(g.bills.isEmpty ? l.mfChoose : l.mfRechoose)),
          ]),
        ),
      for (final (b, part) in g.bills)
        _line(
          context,
          InkWell(
            key: ValueKey('mf-open-${b.key}'),
            onTap: () => context.go(b.onCase ? AppRoutes.caseDetail(b.orders.first.caseId) : AppRoutes.bill(b.id)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(b.label, style: TextStyle(color: t.colorScheme.primary, fontWeight: FontWeight.w600)),
              Text(b.amount == null ? '—' : '¥${fmtMoney(b.amount)}'),
              if (part > 0 && b.amount != null && (part - b.amount!).abs() > 0.5) Text(l.mfPart(fmtMoney(part)), style: small),
              Text([if (b.day != null) fmtDay(b.day), if (x == null && b.supplierName != null) b.supplierName!].join(' · '), style: small),
            ]),
          ),
          Wrap(spacing: 6, runSpacing: 4, children: [
            for (final o in b.orders)
              ActionChip(
                key: ValueKey('mf-order-${b.key}-${o.caseId}'),
                visualDensity: VisualDensity.compact,
                label: Text([o.label, if (o.orderedOn != null) fmtDay(o.orderedOn), if (o.amount != null && b.orders.length > 1) '¥${fmtMoney(o.amount)}'].join(' ')),
                onPressed: () => context.go(o.orderId == null ? AppRoutes.caseDetail(o.caseId) : AppRoutes.order(o.orderId!)),
              ),
          ]),
          Wrap(spacing: 6, runSpacing: 4, children: [
            for (final (lv, n) in flow.notes(b)) _Note(lv, _text(l, b, n), key: ValueKey('mf-note-${b.key}-${n.name}')),
          ]),
        ),
    ];
    final lines = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final (i, w) in bills.indexed) ...[if (i > 0) const Divider(height: 16), w],
    ]);
    return Card(
      key: ValueKey(x == null ? 'mf-row-${g.bills.first.$1.key}' : 'mf-row-t${x.id}'),
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: wide
            ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(flex: _flex.transfer, child: Padding(padding: const EdgeInsets.only(right: 12), child: transfer)),
                Expanded(flex: _flex.bill + _flex.order + _flex.state, child: lines),
              ])
            : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [transfer, const Divider(height: 20), lines]),
      ),
    );
  }

  Widget _line(BuildContext context, Widget bill, Widget orders, Widget state) => wide
      ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(flex: _flex.bill, child: Padding(padding: const EdgeInsets.only(right: 12), child: bill)),
          Expanded(flex: _flex.order, child: Padding(padding: const EdgeInsets.only(right: 12), child: orders)),
          Expanded(flex: _flex.state, child: state),
        ])
      : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          bill,
          const SizedBox(height: 6),
          orders,
          const SizedBox(height: 6),
          state,
        ]);

  String _text(AppLocalizations l, PcFlowBill b, PcFlowNote n) => switch (n) {
        PcFlowNote.overPaid => l.mfOverPaid,
        PcFlowNote.late => l.mfLate,
        PcFlowNote.taxOff => l.mfTaxOff,
        PcFlowNote.stray => l.mfStray(fmtQty(b.over)),
        PcFlowNote.noAmount => l.mfNoAmount,
        PcFlowNote.rest => l.mfRest(fmtMoney(b.rest)),
        PcFlowNote.short => l.mfShort(fmtQty(b.short)),
        PcFlowNote.unsure => l.mfUnsure(fmtQty(b.unsure)),
        PcFlowNote.noOrder => l.mfNoOrder,
        PcFlowNote.fine => l.mfFine,
      };

  Future<void> _void(BuildContext context, WidgetRef ref, PcFlowTransfer x) async {
    final l = AppLocalizations.of(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        content: Text(l.mfVoidAsk(fmtMoney(x.amount))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.pcCancel)),
          FilledButton(key: const ValueKey('mf-void-yes'), onPressed: () => Navigator.pop(c, true), child: Text(l.mfVoid)),
        ],
      ),
    );
    if (yes != true || !context.mounted) return;
    if (await pcRun(context, ref.read(procurementRepositoryProvider).transferVoid(x.id)) != true || !context.mounted) return;
    ref.invalidate(pcMoneyFlowProvider);
    ref.invalidate(pcOrdersProvider);
    pcToast(context, l.mfVoided);
  }
}

/// What is said of a bill: red (does not fit), amber (to come, a guess),
/// blue (fits).
class _Note extends StatelessWidget {
  const _Note(this.level, this.text, {super.key});

  final PcFlowLevel level;
  final String text;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final (color, icon) = switch (level) {
      PcFlowLevel.red => (s.error, Icons.error_outline),
      PcFlowLevel.yellow => (Colors.amber.shade800, Icons.schedule),
      PcFlowLevel.blue => (s.primary, Icons.check_circle_outline),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 4),
        Flexible(child: Text(text, style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 13))),
      ]),
    );
  }
}
