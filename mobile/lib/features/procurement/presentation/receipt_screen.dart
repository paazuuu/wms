import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/ui/menu_button.dart';
import '../../../core/api/api_result.dart';
import '../../../core/router/app_router.dart';
import '../../../core/ui/state_views.dart';
import '../../../l10n/app_localizations.dart';
import '../../masters/data/masters_repository.dart';
import '../data/procurement_repository.dart';
import '../domain/procurement.dart';
import '../domain/receipt.dart';
import 'undelivered_screen.dart';
import 'pc_file_read.dart';
import 'line_others.dart';
import 'pc_ui.dart';

// 入荷は仕入先ごと (0293): a supplier's delivery note for the goods of many
// orders at once. Its lines are allotted to the orders they fill — sure by a
// 識別コード or a 注文日 written on them, or by there being one order only;
// else a guess (目星, amber) from the orders still owed them, the oldest
// first. What is more than owed, or owed by no order (過剰・注文外, red), is
// held back. Each order's 納品 is recorded from it; guesses are set right
// later — kept as they are, or moved to another order.

final pcReceiptsProvider = FutureProvider.autoDispose<List<PcReceipt>>((ref) async {
  final r = await ref.watch(procurementRepositoryProvider).receipts();
  return r.when(success: (d) => d, failure: (m) => throw m);
});

final pcReceiptProvider = FutureProvider.autoDispose.family<PcReceipt, int>((ref, id) async {
  final r = await ref.watch(procurementRepositoryProvider).receipt(id);
  return r.when(success: (d) => d, failure: (m) => throw m);
});

String pcAllocBasisLabel(AppLocalizations l, PcAllocBasis b) => switch (b) {
      PcAllocBasis.classCode => l.rvBasisClassCode,
      PcAllocBasis.orderDate => l.rvBasisOrderDate,
      PcAllocBasis.onlyOne => l.rvBasisOnlyOne,
      PcAllocBasis.exactQty => l.rvBasisExactQty,
      PcAllocBasis.fifo => l.rvBasisFifo,
      PcAllocBasis.manual => l.rvBasisManual,
    };

/// Why an allotment went where it went: what exactly matched (注番, a
/// 注文日 a few days off) when known, else its basis.
String pcAllocLabel(AppLocalizations l, PcAlloc a) => switch ((a.detail, a.basis)) {
      ('order_code', _) => l.rvBasisOrderCode,
      ('near_date', _) => l.rvBasisNearDate,
      (_, PcAllocBasis.onlyOne) when a.back => l.rtnBasisOnly,
      (_, PcAllocBasis.exactQty) when a.back => l.rtnBasisExact,
      (_, PcAllocBasis.fifo) when a.back => l.rtnBasisLatest,
      _ => pcAllocBasisLabel(l, a.basis),
    };

/// A plan's note in words: what the paper said that matched no order, or
/// how far off the 注文日 was.
String pcPlanNote(AppLocalizations l, String n) {
  if (n == 'class_code_unmatched') return l.rvNoteClass;
  if (n == 'order_code_unmatched') return l.rvNoteOrderCode;
  if (n.startsWith('order_date_near:')) return l.rvNoteNear(int.tryParse(n.substring(16)) ?? 0);
  return l.rvNoteDate;
}

String _iso(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// One allotment: the order (its 注文日), how many, and why — amber when
/// only a guess.
class PcAllocChip extends StatelessWidget {
  const PcAllocChip({super.key, required this.a});

  final PcAlloc a;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final amber = Colors.amber.shade800;
    final color = a.sure ? Theme.of(context).colorScheme.primary : amber;
    return Tooltip(
      message: pcAllocLabel(l, a),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          border: Border.all(color: color),
          borderRadius: BorderRadius.circular(12),
          color: a.sure ? null : Colors.amber.withValues(alpha: 0.12),
        ),
        child: Text(
          '${l.rvOrderChip(a.orderNo ?? a.caseNo ?? '#${a.caseId}', fmtDay(a.orderedOn))}'
          '${a.classCode == null ? '' : ' ${a.classCode}'} ×${fmtQty(a.signed)} · '
          '${a.sure ? l.rvSure : l.rvGuess}（${pcAllocLabel(l, a)}）',
          style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 12),
        ),
      ),
    );
  }
}

/// What was left of a paper's line: more than owed (過剰) or owed by no
/// order (注文外) — red.
Widget pcOverText(BuildContext context, int over, {required bool unknown, bool back = false, Key? key}) {
  final l = AppLocalizations.of(context);
  return Text(back ? l.rtnNone(fmtQty(over)) : unknown ? l.rvUnknown(over) : l.rvExtra(over),
      key: key, style: TextStyle(color: Theme.of(context).colorScheme.error, fontWeight: FontWeight.w600, fontSize: 12));
}

/// 返品 (0328): on a line of a paper that takes goods back.
class PcReturnTag extends StatelessWidget {
  const PcReturnTag({super.key, required this.qty});

  final int qty;

  @override
  Widget build(BuildContext context) {
    final red = Theme.of(context).colorScheme.error;
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(Icons.undo, size: 16, color: red),
      const SizedBox(width: 4),
      Text(AppLocalizations.of(context).rtnTag(fmtQty(qty)), style: TextStyle(color: red, fontWeight: FontWeight.w600)),
    ]);
  }
}

/// A count as papers write it: digits, a minus before them for a return.
final pcSignedDigits = FilteringTextInputFormatter.allow(RegExp(r'^-?[0-9]*'));

/// What a return does to the order, said once on a paper that has one.
Widget pcReturnHelp(BuildContext context) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(AppLocalizations.of(context).rtnHelp,
          key: const ValueKey('rtn-help'), style: TextStyle(color: Colors.amber.shade800, fontSize: 13)),
    );

/// 入荷: the papers that came in, newest first.
class ReceiptsScreen extends ConsumerWidget {
  const ReceiptsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final all = ref.watch(pcReceiptsProvider);
    final rights = ref.watch(pcRightsProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.rvTitle),
        actions: [IconButton(onPressed: () => ref.invalidate(pcReceiptsProvider), icon: const Icon(Icons.refresh))],
      ),
      body: all.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorStateView(message: '$e', onRetry: () => ref.invalidate(pcReceiptsProvider)),
        data: (rows) => ListView(padding: const EdgeInsets.all(16), children: [
          Text(l.rvHelp, style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant)),
          const SizedBox(height: 12),
          if (rights.receive || rights.edit)
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.icon(
                key: const ValueKey('rv-new'),
                onPressed: () => context.go(AppRoutes.receiptNew),
                icon: const Icon(Icons.move_to_inbox_outlined),
                label: Text(l.rvNew),
              ),
            ),
          const SizedBox(height: 12),
          if (rows.isEmpty) Padding(padding: const EdgeInsets.all(24), child: Text(l.rvNone)),
          for (final r in rows)
            Card(
              key: ValueKey('rv-row-${r.id}'),
              child: ListTile(
                onTap: () => context.go(AppRoutes.receipt(r.id)),
                title: Text('${r.receiptNo}  ${r.supplierName ?? ''}  ${fmtDay(r.receivedOn)}'),
                subtitle: Wrap(spacing: 12, runSpacing: 4, children: [
                  Text(l.rvSummary(r.lineCount, r.qty, r.unsure, r.over)),
                  Text(l.rvCases(r.cases)),
                  if (r.unsure > 0)
                    Text(l.rvUnsureShort(r.unsure), style: TextStyle(color: Colors.amber.shade800, fontWeight: FontWeight.w600)),
                  if (r.back > 0) PcReturnTag(key: ValueKey('rv-back-${r.id}'), qty: r.back),
                  if (r.over > 0)
                    Text(l.rvExtra(r.over), style: TextStyle(color: t.colorScheme.error, fontWeight: FontWeight.w600)),
                ]),
                trailing: const Icon(Icons.chevron_right),
              ),
            ),
        ]),
      ),
    );
  }
}

class _Row {
  _Row(this.line, {this.rowNo, DateTime? orderDate})
      : qty = TextEditingController(text: '${line.delivered ?? line.confirmed ?? line.wished ?? 0}'),
        date = TextEditingController(text: orderDate == null ? '' : _iso(orderDate));

  final PcLine line;
  final int? rowNo;
  final TextEditingController qty;
  final TextEditingController date;
  PcReceiptPlan? plan;

  /// Below nothing: goods sent back (返品).
  int get count => int.tryParse(qty.text.trim()) ?? 0;

  /// Goods came (or went back), or the paper says why none did (欠品 …).
  bool get keep => count != 0 || (line.note ?? '').trim().isNotEmpty;

  String? get orderDate {
    final d = DateTime.tryParse(date.text.trim().replaceAll('/', '-'));
    return d == null ? null : _iso(d);
  }

  Map<String, dynamic> toPlan(int key) => {
        'key': key,
        'product_code': line.productCode,
        'jan_code': line.janCode,
        'qty': count,
        'order_date': orderDate,
        'class_code': line.classCode,
        'order_code': line.orderCode,
      };

  Map<String, dynamic> toSave() => {
        'row_no': rowNo,
        'product_code': line.productCode,
        'jan_code': line.janCode,
        'name': line.name,
        'maker': line.maker,
        'qty': count,
        'order_date': orderDate,
        'class_code': line.classCode,
        'order_code': line.orderCode,
        'unit_price': line.unitPrice,
        'note': line.note,
        'extra': line.paperOthers,
        'allocs': [for (final a in plan?.allocs ?? const <PcAlloc>[]) a.toJson()],
      };
}

/// A delivery note put in: the supplier, the file read, each line's
/// allotment shown, and recorded.
class ReceiptNewScreen extends ConsumerStatefulWidget {
  const ReceiptNewScreen({super.key, this.start});

  /// A file handed over (書類を入れる) with its supplier: read as the screen
  /// opens; the screen then gives back where the record is.
  final PcHandOver? start;

  @override
  ConsumerState<ReceiptNewScreen> createState() => _ReceiptNewScreenState();
}

class _ReceiptNewScreenState extends ConsumerState<ReceiptNewScreen> {
  late Named? _supplier = widget.start?.supplier;
  DateTime _on = DateTime.now();
  final _docNo = TextEditingController();
  PcPicked? _file;
  List<_Row> _rows = [];
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    if (widget.start case final f?) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final got = await pcReadBytes(context, ref, PcStepKind.delivery, f.name, f.bytes);
        if (got != null && mounted) await _take(got);
      });
    }
  }

  @override
  void dispose() {
    _docNo.dispose();
    for (final r in _rows) {
      r.qty.dispose();
      r.date.dispose();
    }
    super.dispose();
  }

  Future<void> _pick(List<Named> suppliers) async {
    final l = AppLocalizations.of(context);
    if (_supplier == null) return pcToast(context, l.rvPickFirst);
    final got = await pcPickAndRead(context, ref, PcStepKind.delivery);
    if (got == null || !mounted) return;
    await _take(got);
  }

  Future<void> _take(PcPicked got) async {
    setState(() {
      _file = got;
      _rows = [
        for (final (i, x) in got.read.lines.indexed) _Row(x, rowNo: got.read.rowOf(i), orderDate: got.read.orderDateOf(i)),
      ];
    });
    await _plan();
  }

  Future<void> _plan() async {
    if (_rows.isEmpty) return;
    setState(() => _busy = true);
    final r = await pcRun(
        context, ref.read(procurementRepositoryProvider).receiptPlan(_supplier?.id, [for (final (i, x) in _rows.indexed) x.toPlan(i)]));
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (r != null) {
        for (final p in r) {
          if (p.key >= 0 && p.key < _rows.length) _rows[p.key].plan = p;
        }
      }
    });
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    setState(() => _busy = true);
    final id = await pcRun(
      context,
      ref.read(procurementRepositoryProvider).receiptSave({
        'kind': 'delivery',
        'supplier_id': _supplier?.id,
        'supplier_name': _supplier?.name,
        'received_on': _iso(_on),
        'doc_no': _docNo.text.trim(),
        'lines': [for (final r in _rows) if (r.keep) r.toSave()],
      }, fileName: _file?.name, bytes: _file?.bytes),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (id == null) return;
    ref.invalidate(pcReceiptsProvider);
    ref.invalidate(pcDeliverySearchProvider);
    ref.invalidate(pcOrdersProvider);
    pcToast(context, l.rvSaved('RC-${id.toString().padLeft(6, '0')}'));
    if (widget.start != null) return Navigator.of(context).pop(AppRoutes.receipt(id));
    context.go(AppRoutes.receipt(id));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final suppliers = ref.watch(suppliersProvider).valueOrNull ?? const <Named>[];
    final planned = _rows.isNotEmpty && _rows.every((r) => r.plan != null);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => widget.start != null ? Navigator.of(context).pop() : context.go(AppRoutes.receipts)),
        title: Text(l.rvNew),
      ),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text(l.rvHelp, style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
        const SizedBox(height: 12),
        Wrap(spacing: 12, runSpacing: 12, crossAxisAlignment: WrapCrossAlignment.center, children: [
          SizedBox(
            width: 280,
            child: DropdownButtonFormField<int>(
              key: const ValueKey('rv-supplier'),
              initialValue: _supplier?.id,
              isExpanded: true,
              decoration: InputDecoration(labelText: l.rvSupplier, border: const OutlineInputBorder()),
              items: [for (final s in suppliers) DropdownMenuItem(value: s.id, child: Text(s.name))],
              onChanged: (v) {
                setState(() => _supplier = suppliers.where((s) => s.id == v).firstOrNull);
                _plan();
              },
            ),
          ),
          OutlinedButton.icon(
            key: const ValueKey('rv-date'),
            onPressed: () async {
              final d = await showDatePicker(
                  context: context, initialDate: _on, firstDate: DateTime(2020), lastDate: DateTime.now().add(const Duration(days: 30)));
              if (d != null) setState(() => _on = d);
            },
            icon: const Icon(Icons.event, size: 18),
            label: Text('${l.rvReceivedOn} ${fmtDay(_on)}'),
          ),
          SizedBox(
            width: 200,
            child: TextField(
              key: const ValueKey('rv-docno'),
              controller: _docNo,
              decoration: InputDecoration(labelText: l.rvDocNo, border: const OutlineInputBorder()),
            ),
          ),
          FilledButton.tonalIcon(
            key: const ValueKey('rv-file'),
            onPressed: _busy ? null : () => _pick(suppliers),
            icon: const Icon(Icons.upload_file),
            label: Text(_file?.name ?? l.rvPickFile),
          ),
        ]),
        if (_busy) const Padding(padding: EdgeInsets.only(top: 12), child: LinearProgressIndicator()),
        const SizedBox(height: 16),
        if (_rows.any((r) => r.count < 0)) pcReturnHelp(context),
        for (final (i, r) in _rows.indexed) _line(context, i, r),
        if (_rows.isNotEmpty) ...[
          const SizedBox(height: 12),
          Wrap(spacing: 12, children: [
            OutlinedButton.icon(
              key: const ValueKey('rv-replan'),
              onPressed: _busy ? null : _plan,
              icon: const Icon(Icons.refresh, size: 18),
              label: Text(l.rvReplan),
            ),
            FilledButton.icon(
              key: const ValueKey('rv-save'),
              onPressed: _busy || !planned ? null : _save,
              icon: const Icon(Icons.check),
              label: Text(l.rvSave),
            ),
          ]),
        ],
      ]),
    );
  }

  Widget _line(BuildContext context, int i, _Row r) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final p = r.plan;
    return Card(
      key: ValueKey('rv-line-$i'),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Wrap(spacing: 12, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
            SizedBox(
              width: 320,
              child: Text(
                  [r.line.productCode ?? r.line.janCode ?? '—', if ((r.line.name ?? '').isNotEmpty) r.line.name!].join('  '),
                  style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
            SizedBox(
              width: 90,
              child: TextField(
                key: ValueKey('rv-qty-$i'),
                controller: r.qty,
                keyboardType: TextInputType.number,
                inputFormatters: [pcSignedDigits],
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(isDense: true, labelText: l.rvColQty, border: const OutlineInputBorder()),
              ),
            ),
            SizedBox(
              width: 150,
              child: TextField(
                key: ValueKey('rv-odate-$i'),
                controller: r.date,
                decoration: InputDecoration(
                    isDense: true, labelText: l.rvColOrderDate, hintText: '2026-10-01', border: const OutlineInputBorder()),
              ),
            ),
            if (r.count < 0) PcReturnTag(key: ValueKey('rv-back-$i'), qty: -r.count),
            if (r.line.classCode != null) Chip(label: Text(r.line.classCode!), visualDensity: VisualDensity.compact),
            if (r.line.orderCode != null)
              Chip(label: Text(l.rvOrderCode(r.line.orderCode!)), visualDensity: VisualDensity.compact, key: ValueKey('rv-ocode-$i')),
          ]),
          // What reading found on the line, its 備考, and its other columns.
          for (final (k, n) in r.line.contentNotes.indexed)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(n, key: ValueKey('rv-content-$i-$k'), style: TextStyle(color: Colors.amber.shade800, fontSize: 12)),
            ),
          PcRowNote(r.line.note, key: ValueKey('rv-note-$i')),
          PcOthersFold(key: ValueKey('rv-others-$i'), values: r.line.paperOthers),
          const SizedBox(height: 6),
          if (p != null)
            Wrap(spacing: 8, runSpacing: 6, children: [
              for (final (k, a) in p.allocs.indexed) PcAllocChip(key: ValueKey('rv-alloc-$i-$k'), a: a),
              if (p.over > 0) pcOverText(context, p.over, unknown: p.state == PcReceiptState.unknown, back: r.count < 0, key: ValueKey('rv-over-$i')),
              for (final n in p.notes)
                Text(pcPlanNote(l, n), style: t.textTheme.bodySmall?.copyWith(color: Colors.amber.shade800)),
            ]),
        ]),
      ),
    );
  }
}

/// A paper kept: each line, where it went, and for each order its numbers
/// side by side — 要望・返信・最終案・届いた分・残り; a guess set right here.
class ReceiptScreen extends ConsumerWidget {
  const ReceiptScreen({super.key, required this.id});

  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final got = ref.watch(pcReceiptProvider(id));
    final rights = ref.watch(pcRightsProvider);
    final may = rights.receive || rights.edit;
    Future<void> after(bool? ok) async {
      if (ok != true) return;
      ref.invalidate(pcReceiptProvider(id));
      ref.invalidate(pcReceiptsProvider);
      ref.invalidate(pcDeliverySearchProvider);
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => context.go(AppRoutes.receipts)),
        title: Text(got.valueOrNull?.receiptNo ?? l.rvTitle),
        actions: [IconButton(onPressed: () => ref.invalidate(pcReceiptProvider(id)), icon: const Icon(Icons.refresh))],
      ),
      body: got.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorStateView(message: '$e', onRetry: () => ref.invalidate(pcReceiptProvider(id))),
        data: (r) {
          final over = r.lines.fold<int>(0, (a, x) => a + x.over);
          final unsure = [for (final x in r.lines) for (final a in x.allocs) if (!a.sure) a.qty].fold<int>(0, (a, b) => a + b);
          return ListView(padding: const EdgeInsets.all(16), children: [
            Wrap(spacing: 16, runSpacing: 4, children: [
              Text('${r.supplierName ?? ''}  ${l.rvReceivedOn} ${fmtDay(r.receivedOn)}', style: t.textTheme.titleMedium),
              if (r.docNo != null) Text('${l.rvDocNo} ${r.docNo}'),
              if (r.fileName != null) Text(r.fileName!, style: t.textTheme.bodySmall),
              Text(l.rvSummary(r.lines.length, r.lines.fold(0, (a, x) => a + x.signed), unsure, over)),
            ]),
            const SizedBox(height: 12),
            if (r.lines.any((x) => x.back)) pcReturnHelp(context),
            for (final x in r.lines)
              Card(
                key: ValueKey('rv-rline-${x.id}'),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Wrap(spacing: 12, children: [
                      Text(x.label, style: const TextStyle(fontWeight: FontWeight.w600)),
                      if (x.back) PcReturnTag(qty: x.qty) else Text('${l.rvColQty} ${fmtQty(x.qty)}'),
                      if (x.orderDate != null) Text('${l.rvColOrderDate} ${fmtDay(x.orderDate)}'),
                      if (x.classCode != null) Text(x.classCode!),
                      if (x.orderCode != null) Text(l.rvOrderCode(x.orderCode!)),
                    ]),
                    PcRowNote(x.note, key: ValueKey('rv-rnote-${x.id}')),
                    PcOthersFold(key: ValueKey('rv-rothers-${x.id}'), values: x.extra),
                    for (final a in x.allocs)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
                          InkWell(
                            onTap: a.orderId == null ? null : () => context.go(AppRoutes.order(a.orderId!)),
                            child: PcAllocChip(a: a),
                          ),
                          Text(
                            l.rvCompare(
                              fmtQty(a.wished),
                              fmtQty(a.available),
                              fmtQty(a.confirmed ?? a.reply),
                              fmtQty(a.delivered),
                              fmtQty((a.confirmed ?? a.reply ?? 0) - (a.delivered ?? 0)),
                            ),
                            key: ValueKey('rv-compare-${a.id}'),
                            style: t.textTheme.bodySmall,
                          ),
                          if (!a.sure && may) ...[
                            TextButton(
                              key: ValueKey('rv-sure-${a.id}'),
                              onPressed: () async => after(await pcRun(
                                  context, ref.read(procurementRepositoryProvider).receiptMove({'alloc_id': a.id}))),
                              child: Text(l.rvConfirmGuess),
                            ),
                          ],
                          if (may)
                            MenuButton(key: ValueKey('rv-more-${a.id}'), tooltip: l.mnMore, actions: [
                              MenuAction(l.rvMove, () async {
                                final to = await _pickOrderLine(context, ref, x, r, a.qty, except: a.lineId);
                                if (to == null || !context.mounted) return;
                                after(await pcRun(context,
                                    ref.read(procurementRepositoryProvider).receiptMove({'alloc_id': a.id, 'to_line_id': to.$1, 'qty': to.$2})));
                              }, icon: Icons.swap_horiz, key: ValueKey('rv-move-${a.id}')),
                            ]),
                        ]),
                      ),
                    if (x.over > 0)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
                          pcOverText(context, x.over, unknown: x.allocs.isEmpty, back: x.back),
                          if (may)
                            TextButton(
                              key: ValueKey('rv-assign-${x.id}'),
                              onPressed: () async {
                                final to = await _pickOrderLine(context, ref, x, r, x.over);
                                if (to == null || !context.mounted) return;
                                after(await pcRun(context,
                                    ref.read(procurementRepositoryProvider).receiptMove({'receipt_line_id': x.id, 'to_line_id': to.$1, 'qty': to.$2})));
                              },
                              child: Text(l.rvAssign),
                            ),
                        ]),
                      ),
                  ]),
                ),
              ),
          ]);
        },
      ),
    );
  }
}

/// The order line a paper's line is for, chosen among those still waiting
/// for the product (the supplier's) — for a return, among those it came
/// for — and how many: (line id, qty).
Future<(int, int)?> _pickOrderLine(BuildContext context, WidgetRef ref, PcReceiptLine x, PcReceipt r, int max,
    {int? except}) async {
  final supplier = r.supplierName;
  if (x.back) {
    // Asked for more than there can be: every line goods can come off.
    final got = await ref.read(procurementRepositoryProvider).receiptPlan(r.supplierId, [
      {'key': 0, 'product_code': x.productCode, 'jan_code': x.janCode, 'qty': -(1 << 30)},
    ]);
    if (!context.mounted) return null;
    final plan = got is ApiSuccess<List<PcReceiptPlan>> ? got.data.firstOrNull : null;
    final l = AppLocalizations.of(context);
    return showDialog<(int, int)>(
      context: context,
      builder: (_) => _PickOrderLine(none: l.rtnPickNone, max: max, options: [
        for (final a in plan?.allocs ?? const <PcAlloc>[])
          if (a.lineId != except)
            (
              id: a.lineId,
              title: l.rvOrderChip(a.orderNo ?? a.caseNo ?? '#${a.caseId}', fmtDay(a.orderedOn)),
              detail: [if (a.classCode != null) a.classCode!, l.rtnLeft(fmtQty(a.owed ?? a.qty))].join(' · '),
            ),
      ]),
    );
  }
  final got = await ref.read(procurementRepositoryProvider).undelivered();
  if (!context.mounted) return null;
  final key = pcCodeKey(x.productCode);
  final all = got is ApiSuccess<List<PcUndeliveredLine>> ? got.data : const <PcUndeliveredLine>[];
  final l = AppLocalizations.of(context);
  final options = [
    for (final u in all)
      if (u.line.id != null && u.line.id != except &&
          (supplier == null || u.supplierName == null || u.supplierName == supplier) &&
          ((key != null && pcCodeKey(u.line.productCode) == key) || (x.janCode != null && u.line.janCode == x.janCode)))
        (
          id: u.line.id!,
          title: l.rvOrderChip(u.orderNo ?? u.caseNo, fmtDay(u.madeOn)),
          detail: [if (u.classCode != null) u.classCode!, l.rvOwedLeft(u.rest)].join(' · '),
        ),
  ];
  return showDialog<(int, int)>(context: context, builder: (_) => _PickOrderLine(options: options, max: max, none: l.rvMoveNone));
}

class _PickOrderLine extends StatefulWidget {
  const _PickOrderLine({required this.options, required this.max, required this.none});

  final String none;
  final List<({int id, String title, String detail})> options;
  final int max;

  @override
  State<_PickOrderLine> createState() => _PickOrderLineState();
}

class _PickOrderLineState extends State<_PickOrderLine> {
  int? _line;
  late final _qty = TextEditingController(text: '${widget.max}');

  @override
  void dispose() {
    _qty.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l.rvMoveTitle),
      content: SizedBox(
        width: 520,
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (widget.options.isEmpty) Text(widget.none),
          for (final u in widget.options)
            ListTile(
              key: ValueKey('rv-pick-${u.id}'),
              dense: true,
              selected: _line == u.id,
              leading: Icon(_line == u.id ? Icons.radio_button_checked : Icons.radio_button_unchecked),
              title: Text(u.title),
              subtitle: Text(u.detail),
              onTap: () => setState(() => _line = u.id),
            ),
          const SizedBox(height: 8),
          TextField(
            key: const ValueKey('rv-pick-qty'),
            controller: _qty,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(labelText: l.rvColQty, border: const OutlineInputBorder()),
          ),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.pcCancel)),
        FilledButton(
          key: const ValueKey('rv-pick-ok'),
          onPressed: _line == null
              ? null
              : () {
                  final q = (int.tryParse(_qty.text.trim()) ?? 0).clamp(0, widget.max);
                  if (q > 0) Navigator.of(context).pop((_line!, q));
                },
          child: Text(MaterialLocalizations.of(context).okButtonLabel),
        ),
      ],
    );
  }
}
