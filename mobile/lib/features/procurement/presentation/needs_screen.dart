import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/export/save_bytes.dart';
import '../../../core/router/app_router.dart';
import '../../../core/ui/menu_button.dart';
import '../../../core/ui/state_views.dart';
import '../../../l10n/app_localizations.dart';
import '../../masters/data/masters_repository.dart';
import '../data/need_request.dart';
import '../data/procurement_repository.dart';
import '../domain/needs.dart';
import 'bill_screen.dart';
import 'irregular.dart' show PcTag;
import 'pc_file_read.dart';
import 'pc_ui.dart';
import 'receipt_screen.dart';

// 不足の書類 (0331): each record with no paper to show for it, by whom to ask.
// Ask (the words and the products made ready), put the paper in when it
// comes — which takes the line off by itself — or agree to go without.

String pcNeedLabel(AppLocalizations l, PcNeedKind k) => switch (k) {
      PcNeedKind.slip => l.ndSlip,
      PcNeedKind.bill || PcNeedKind.billFile || PcNeedKind.invoiceFile => l.ndBill,
      PcNeedKind.payProof || PcNeedKind.invoicePay => l.ndPay,
      PcNeedKind.permit => l.ndPermit,
      PcNeedKind.bl => l.ndBl,
    };

/// What is missing about it, in one line.
String pcNeedWhy(AppLocalizations l, PcNeed n) => switch (n.kind) {
      PcNeedKind.slip => l.ndWhySlip(fmtQty(n.total), fmtQty(n.qty)),
      PcNeedKind.bill => l.ndWhyBill(fmtQty(n.qty)),
      PcNeedKind.billFile || PcNeedKind.invoiceFile => l.ndWhyFile,
      PcNeedKind.payProof || PcNeedKind.invoicePay => l.ndWhyPay,
      PcNeedKind.permit || PcNeedKind.bl => l.ndWhyShip,
    };

String pcNeedStateLabel(AppLocalizations l, PcNeed n) => switch (n.state) {
      PcNeedState.open => l.ndOpen,
      PcNeedState.asked => l.ndAsked(fmtDay(n.until)),
      PcNeedState.late => l.ndLate(fmtDay(n.until)),
      PcNeedState.accepted => l.ndAccepted,
    };

Color pcNeedColor(BuildContext context, PcNeedState s) => switch (s) {
      PcNeedState.late => Theme.of(context).colorScheme.error,
      PcNeedState.open => Colors.amber.shade800,
      _ => Theme.of(context).colorScheme.primary,
    };

String _who(AppLocalizations l, PcNeedGroup g) => g.export ? l.ndExport : g.supplierName ?? '—';

/// Its paper chosen and put where it belongs: read and recorded on the
/// screen for its kind, or kept with the record. True when something was.
Future<bool> pcNeedPut(BuildContext context, WidgetRef ref, PcNeed n) async {
  final f = (await pcPickFiles()).firstOrNull;
  if (f == null || !context.mounted) return false;
  final (String name, Uint8List bytes) = f;
  final repo = ref.read(procurementRepositoryProvider);
  final nav = Navigator.of(context);
  final suppliers = await ref.read(suppliersProvider.future);
  if (!context.mounted) return false;
  final supplier = suppliers.where((s) => s.id == n.supplierId).firstOrNull;
  switch (n.kind) {
    case PcNeedKind.slip:
      return await nav.push<String>(
              MaterialPageRoute(builder: (_) => ReceiptNewScreen(start: (name: name, bytes: bytes, supplier: supplier)))) !=
          null;
    case PcNeedKind.bill:
      return await nav
              .push<String>(MaterialPageRoute(builder: (_) => BillNewScreen(start: (name: name, bytes: bytes, supplier: supplier)))) !=
          null;
    case PcNeedKind.billFile:
      return await pcRun(context, repo.receiptFile(n.receiptId!, name, bytes)) == true;
    case PcNeedKind.payProof:
      return await pcRun(context, repo.billUpdate({'id': n.receiptId}, paymentName: name, paymentBytes: bytes)) == true;
    case PcNeedKind.invoiceFile || PcNeedKind.invoicePay:
      return await pcRun(context,
              repo.attachInvoiceFile(n.caseId!, n.invoiceId!, n.kind == PcNeedKind.invoiceFile ? 'invoice' : 'payment', name, bytes)) ==
          true;
    case PcNeedKind.permit || PcNeedKind.bl:
      return await pcRun(
              context,
              repo.addDoc(
                  PcDocOwner.shipment(n.shipmentId!), n.kind == PcNeedKind.permit ? 'other:export_permit' : 'other:bl_awb', name, bytes)) !=
          null;
  }
}

class NeedsScreen extends ConsumerStatefulWidget {
  const NeedsScreen({super.key});

  @override
  ConsumerState<NeedsScreen> createState() => _NeedsScreenState();
}

class _NeedsScreenState extends ConsumerState<NeedsScreen> {
  /// Only what is still to be got, or what was agreed to go without.
  bool _done = false;

  Future<void> _act(List<PcNeed> needs, String action, {String? note}) async {
    final n = await pcRun(context, ref.read(procurementRepositoryProvider).needAct([for (final x in needs) x.need], action, note: note));
    if (n != null) ref.invalidate(pcNeedsProvider);
  }

  Future<void> _accept(List<PcNeed> needs) async {
    final note = await showDialog<String>(context: context, builder: (_) => _AcceptDialog(count: needs.length));
    if (note == null || !mounted) return;
    await _act(needs, 'accept', note: note);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final all = ref.watch(pcNeedsProvider);
    final rights = ref.watch(pcRightsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.ndNav), actions: [
        IconButton(onPressed: () => ref.invalidate(pcNeedsProvider), icon: const Icon(Icons.refresh)),
      ]),
      body: all.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorStateView(message: '$e', onRetry: () => ref.invalidate(pcNeedsProvider)),
        data: (list) {
          final done = [for (final n in list) if (!n.waits) n];
          final groups = pcNeedGroups(_done ? done : [for (final n in list) if (n.waits) n]);
          return ListView(padding: const EdgeInsets.all(16), children: [
            Text(l.ndHelp, style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
            const SizedBox(height: 8),
            if (done.isNotEmpty || _done)
              Align(
                alignment: Alignment.centerLeft,
                child: FilterChip(
                  key: const ValueKey('nd-done'),
                  label: Text(l.ndDoneCount('${done.length}')),
                  selected: _done,
                  onSelected: (v) => setState(() => _done = v),
                ),
              ),
            const SizedBox(height: 8),
            if (groups.isEmpty)
              Row(key: const ValueKey('nd-none'), children: [
                Icon(Icons.check_circle_outline, color: t.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(child: Text(l.ndNone)),
              ]),
            for (final g in groups) ...[
              PcSection(
                key: ValueKey('nd-group-${g.export ? 'export' : g.supplierId}'),
                title: '${_who(l, g)}  ${l.ndCount('${g.needs.length}')}',
                padding: false,
                trailing: _done || !(rights.edit || rights.receive)
                    ? null
                    : Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
                        if (g.needs.any((n) => n.kind.ask))
                          FilledButton.icon(
                            key: ValueKey('nd-ask-${g.export ? 'export' : g.supplierId}'),
                            onPressed: () async {
                              final ok = await showDialog<bool>(
                                  context: context, builder: (_) => PcNeedAskDialog(who: g.export ? null : g.supplierName, needs: [for (final n in g.needs) if (n.kind.ask) n]));
                              if (ok == true) ref.invalidate(pcNeedsProvider);
                            },
                            icon: const Icon(Icons.outgoing_mail, size: 18),
                            label: Text(l.ndAsk),
                          ),
                        MenuButton(key: ValueKey('nd-gmore-${g.export ? 'export' : g.supplierId}'), tooltip: l.mnMore, actions: [
                          MenuAction(l.ndAcceptAll, () => _accept(g.needs),
                              icon: Icons.task_alt, key: ValueKey('nd-accept-all-${g.export ? 'export' : g.supplierId}')),
                        ]),
                      ]),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  for (final n in g.needs) _row(context, n, rights),
                ]),
              ),
              const SizedBox(height: 12),
            ],
          ]);
        },
      ),
    );
  }

  Widget _row(BuildContext context, PcNeed n, PcRights rights) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final may = switch (n.kind) {
      PcNeedKind.slip => rights.receive || rights.edit,
      PcNeedKind.permit || PcNeedKind.bl => rights.ship || rights.edit,
      _ => rights.edit,
    };
    final to = n.shipmentId != null
        ? AppRoutes.shipment(n.shipmentId!)
        : n.receiptId != null
            ? AppRoutes.bill(n.receiptId!)
            : n.orderId != null
                ? AppRoutes.order(n.orderId!)
                : n.caseId != null
                    ? AppRoutes.caseDetail(n.caseId!)
                    : null;
    return Container(
      key: ValueKey('nd-row-${n.need}'),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(border: Border(top: BorderSide(color: t.colorScheme.outlineVariant, width: 0.5))),
      child: Wrap(spacing: 16, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, alignment: WrapAlignment.spaceBetween, children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Wrap(spacing: 10, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
              Text(pcNeedLabel(l, n.kind), style: const TextStyle(fontWeight: FontWeight.w700)),
              Text([
                n.orderNo ?? n.paperNo ?? n.caseNo ?? '',
                if (n.orderedOn != null) l.ndOrdered(fmtDay(n.orderedOn)),
              ].join('  ')),
              PcTag(pcNeedStateLabel(l, n), key: ValueKey('nd-state-${n.need}'), color: pcNeedColor(context, n.state)),
            ]),
            const SizedBox(height: 2),
            Text(
                [
                  pcNeedWhy(l, n),
                  if (n.amount != null) '¥${fmtQty(n.amount!.round())}',
                  if (n.since != null) l.ndSince(fmtDay(n.since)),
                  if (n.asked > 1) l.ndTimes('${n.asked}'),
                ].join(' · '),
                style: t.textTheme.bodySmall),
            if (n.actAt != null && (n.note != null || n.state == PcNeedState.accepted))
              Text([fmtDay(n.actAt), if (n.by != null) n.by!, if (n.note != null) n.note!].join(' '),
                  style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.primary)),
          ]),
        ),
        Row(mainAxisSize: MainAxisSize.min, children: [
          if (may)
            OutlinedButton.icon(
              key: ValueKey('nd-put-${n.need}'),
              onPressed: () async {
                if (await pcNeedPut(context, ref, n)) {
                  ref.invalidate(pcNeedsProvider);
                  if (context.mounted) pcToast(context, l.ndPutDone);
                }
              },
              icon: const Icon(Icons.upload_file, size: 18),
              label: Text(l.ndPut),
            ),
          MenuButton(key: ValueKey('nd-more-${n.need}'), tooltip: l.mnMore, actions: [
            if (to != null) MenuAction(l.ndOpenRecord, () => context.go(to), icon: Icons.open_in_new, key: ValueKey('nd-open-${n.need}')),
            if (rights.edit || rights.receive)
              if (n.state != PcNeedState.accepted)
                MenuAction(l.ndAccept, () => _accept([n]), icon: Icons.task_alt, key: ValueKey('nd-accept-${n.need}')),
            if ((rights.edit || rights.receive) && n.state != PcNeedState.open)
              MenuAction(l.ndReopen, () => _act([n], 'reopen'), icon: Icons.undo, key: ValueKey('nd-reopen-${n.need}')),
          ]),
        ]),
      ]),
    );
  }
}

/// 資料なしで了承: a reason, for whoever looks later.
class _AcceptDialog extends StatefulWidget {
  const _AcceptDialog({required this.count});

  final int count;

  @override
  State<_AcceptDialog> createState() => _AcceptDialogState();
}

class _AcceptDialogState extends State<_AcceptDialog> {
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l.ndAcceptTitle('${widget.count}')),
      content: SizedBox(
        width: 440,
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(l.ndAcceptHelp),
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey('nd-accept-note'),
            controller: _note,
            autofocus: true,
            decoration: InputDecoration(labelText: l.ndReason, hintText: l.ndReasonHint, border: const OutlineInputBorder()),
          ),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.pcCancel)),
        FilledButton(key: const ValueKey('nd-accept-ok'), onPressed: () => Navigator.of(context).pop(_note.text.trim()), child: Text(l.ndAccept)),
      ],
    );
  }
}

/// 依頼文: which papers, by when, the words to send (a person can change
/// them) and the products in Excel. Copied, they are marked asked for.
class PcNeedAskDialog extends ConsumerStatefulWidget {
  const PcNeedAskDialog({super.key, required this.who, required this.needs});

  final String? who;
  final List<PcNeed> needs;

  @override
  ConsumerState<PcNeedAskDialog> createState() => _PcNeedAskDialogState();
}

class _PcNeedAskDialogState extends ConsumerState<PcNeedAskDialog> {
  late final _on = {for (final n in widget.needs) n.need};
  late DateTime _until = DateTime.now().add(const Duration(days: 7));
  final _text = TextEditingController();
  List<PcNeedLine>? _lines;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  List<PcNeed> get _chosen => [for (final n in widget.needs) if (_on.contains(n.need)) n];
  List<PcNeedLine> get _chosenLines => [for (final x in _lines ?? const <PcNeedLine>[]) if (_on.contains(x.need)) x];

  Future<void> _load() async {
    final got = await pcRun(context, ref.read(procurementRepositoryProvider).needLines([for (final n in widget.needs) n.need]));
    if (!mounted) return;
    setState(() => _lines = got ?? const []);
    _write();
  }

  void _write() => _text.text = buildNeedRequest(widget.who, _chosen, _chosenLines, _until);

  Future<void> _done() async {
    final l = AppLocalizations.of(context);
    setState(() => _busy = true);
    await Clipboard.setData(ClipboardData(text: _text.text));
    if (!mounted) return;
    final n = await pcRun(context, ref.read(procurementRepositoryProvider).needAct([for (final x in _chosen) x.need], 'ask', until: _until));
    if (!mounted) return;
    setState(() => _busy = false);
    if (n == null) return;
    pcToast(context, l.ndCopied);
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final ready = _lines != null && !_busy && _on.isNotEmpty;
    return AlertDialog(
      title: Text(l.ndAskTitle(widget.who ?? l.ndExport)),
      content: SizedBox(
        width: 640,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (final n in widget.needs)
              CheckboxListTile(
                key: ValueKey('nd-ask-row-${n.need}'),
                dense: true,
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: _on.contains(n.need),
                title: Text([pcNeedLabel(l, n.kind), n.orderNo ?? n.paperNo ?? n.caseNo ?? ''].join('  ')),
                subtitle: Text(pcNeedWhy(l, n)),
                onChanged: (v) {
                  setState(() => v == true ? _on.add(n.need) : _on.remove(n.need));
                  _write();
                },
              ),
            const SizedBox(height: 8),
            Wrap(spacing: 12, runSpacing: 8, children: [
              OutlinedButton.icon(
                key: const ValueKey('nd-until'),
                onPressed: () async {
                  final d = await showDatePicker(
                      context: context, initialDate: _until, firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 180)));
                  if (d == null) return;
                  setState(() => _until = d);
                  _write();
                },
                icon: const Icon(Icons.event, size: 18),
                label: Text(l.ndUntil(fmtDay(_until))),
              ),
              OutlinedButton.icon(
                key: const ValueKey('nd-excel'),
                onPressed: !ready
                    ? null
                    : () => saveBytes('不足の書類_${widget.who ?? '輸出'}.xlsx', buildNeedXlsx(widget.who, _chosen, _chosenLines)),
                icon: const Icon(Icons.table_view_outlined, size: 18),
                label: Text(l.ndExcel),
              ),
            ]),
            const SizedBox(height: 12),
            if (_lines == null)
              const LinearProgressIndicator()
            else
              TextField(
                key: const ValueKey('nd-text'),
                controller: _text,
                minLines: 8,
                maxLines: 16,
                decoration: const InputDecoration(border: OutlineInputBorder()),
              ),
            const SizedBox(height: 8),
            Text(l.ndAskHelp, style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
          ]),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.pcCancel)),
        FilledButton.icon(
          key: const ValueKey('nd-copy'),
          onPressed: ready ? _done : null,
          icon: const Icon(Icons.copy, size: 18),
          label: Text(l.ndCopy),
        ),
      ],
    );
  }
}

/// On the dashboard: whom to ask for how many papers; nothing when none.
class NeedsSection extends ConsumerWidget {
  const NeedsSection({super.key});

  static const _most = 4;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final groups = pcNeedGroups([for (final n in ref.watch(pcNeedsProvider).valueOrNull ?? const <PcNeed>[]) if (n.waits) n]);
    if (groups.isEmpty) return const SizedBox.shrink();
    final count = groups.fold(0, (a, g) => a + g.needs.length);
    final late = [for (final g in groups) for (final n in g.needs) if (n.state == PcNeedState.late) n].length;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: PcSection(
        key: const ValueKey('needs-section'),
        title: l.ndHomeTitle('$count'),
        foldKey: 'home-needs',
        padding: false,
        trailing: Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
          if (late > 0)
            Text(l.ndHomeLate('$late'), style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.error, fontWeight: FontWeight.w700)),
          TextButton(key: const ValueKey('needs-all'), onPressed: () => context.go(AppRoutes.needs), child: Text(l.ndHomeAll)),
        ]),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (final g in groups.take(_most))
            InkWell(
              key: ValueKey('needs-home-${g.export ? 'export' : g.supplierId}'),
              onTap: () => context.go(AppRoutes.needs),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(border: Border(top: BorderSide(color: t.colorScheme.outlineVariant, width: 0.5))),
                child: Row(children: [
                  Icon(Icons.find_in_page_outlined, size: 18, color: pcNeedColor(context, g.state)),
                  const SizedBox(width: 10),
                  Expanded(
                      child: Text(_who(l, g), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700))),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: Text(_kinds(l, g),
                        maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: pcNeedColor(context, g.state), fontWeight: FontWeight.w600)),
                  ),
                  const Icon(Icons.chevron_right, size: 18),
                ]),
              ),
            ),
        ]),
      ),
    );
  }
}

/// 納品明細 2・請求書 1.
String _kinds(AppLocalizations l, PcNeedGroup g) {
  final by = <String, int>{};
  for (final n in g.needs) {
    by.update(pcNeedLabel(l, n.kind), (v) => v + 1, ifAbsent: () => 1);
  }
  return [for (final e in by.entries) '${e.key} ${e.value}'].join('・');
}

/// On an order: the papers it still lacks, in one line; nothing when none.
class PcOrderNeeds extends ConsumerWidget {
  const PcOrderNeeds(this.orderId, {super.key});

  final int orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final own = [
      for (final n in ref.watch(pcNeedsProvider).valueOrNull ?? const <PcNeed>[])
        if (n.waits && n.orderId == orderId) n
    ];
    if (own.isEmpty) return const SizedBox.shrink();
    final ink = pcNeedColor(context, pcNeedGroups(own).first.state);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        key: const ValueKey('order-needs'),
        onTap: () => context.go(AppRoutes.needs),
        child: Row(children: [
          Icon(Icons.find_in_page_outlined, size: 18, color: ink),
          const SizedBox(width: 8),
          Expanded(
            child: Text('${l.ndNav}：${[for (final n in own) '${pcNeedLabel(l, n.kind)}（${pcNeedWhy(l, n)}）'].join('、')}',
                style: TextStyle(color: ink, fontWeight: FontWeight.w600)),
          ),
          const Icon(Icons.chevron_right, size: 18),
        ]),
      ),
    );
  }
}
