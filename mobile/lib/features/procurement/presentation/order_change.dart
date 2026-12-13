import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../data/cancel_notice.dart';
import '../data/procurement_repository.dart';
import '../domain/procurement.dart';
import 'order_proposal.dart';
import 'pc_ui.dart';

/// Whether a supplier's order is decided and can still be changed (0280):
/// confirmed or delivered, not closed.
bool pcCanChangeOrder(PcCase c) => c.status == PcStatus.confirmed || c.status == PcStatus.delivered;

/// 正式発注を直す (0280): after the order was decided, products added,
/// counts raised, and counts cut — a part cancelled or a product cancelled
/// whole (a supplier that cannot make it in time). True when it was saved.
Future<bool> pcOpenOrderChange(BuildContext context, PcCase c, {String? orderNo}) async =>
    await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => PcOrderChangeScreen(c, orderNo: orderNo))) == true;

/// A product added on this screen.
class _Added {
  final code = TextEditingController(), jan = TextEditingController(), maker = TextEditingController();
  final name = TextEditingController(), qty = TextEditingController();

  int get count => int.tryParse(qty.text.replaceAll(RegExp(r'[,\s]'), '')) ?? 0;
  bool get blank => [code, jan, name].every((c) => c.text.trim().isEmpty);

  PcLine line() => PcLine(
        productCode: code.text.trim().isEmpty ? null : code.text.trim(),
        janCode: jan.text.trim().isEmpty ? null : jan.text.trim(),
        maker: maker.text.trim().isEmpty ? null : maker.text.trim(),
        name: name.text.trim().isEmpty ? null : name.text.trim(),
        wished: count,
      );

  void dispose() {
    for (final c in [code, jan, maker, name, qty]) {
      c.dispose();
    }
  }
}

class PcOrderChangeScreen extends ConsumerStatefulWidget {
  const PcOrderChangeScreen(this.c, {super.key, this.orderNo});

  final PcCase c;
  final String? orderNo;

  @override
  ConsumerState<PcOrderChangeScreen> createState() => _PcOrderChangeScreenState();
}

class _PcOrderChangeScreenState extends ConsumerState<PcOrderChangeScreen> {
  /// The products ordered, or cancelled before.
  late final _lines = [for (final x in widget.c.lines) if ((x.confirmed ?? 0) > 0 || (x.cancelled ?? 0) > 0) x];
  late final _qty = {for (final x in _lines) x.id!: TextEditingController(text: '${x.confirmed ?? 0}')};
  final _added = <_Added>[];
  final _note = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    for (final c in _qty.values) {
      c.dispose();
    }
    for (final a in _added) {
      a.dispose();
    }
    _note.dispose();
    super.dispose();
  }

  int _now(PcLine x) => int.tryParse(_qty[x.id]!.text.replaceAll(RegExp(r'[,\s]'), '')) ?? 0;
  int _was(PcLine x) => x.confirmed ?? 0;

  String _change(AppLocalizations l, PcLine x) {
    final d = _now(x) - _was(x);
    if (_now(x) <= 0 && _was(x) > 0) return l.chCancelAll;
    if (d < 0) return l.chCancelQty(fmtQty(-d));
    if (d > 0) return l.chUp(fmtQty(d));
    if (_was(x) == 0 && (x.cancelled ?? 0) > 0) return l.chCancelledBefore(fmtQty(x.cancelled));
    return '';
  }

  /// The order as it would stand: for the 正式発注書.
  List<PcProposalLine> _sheet(AppLocalizations l) => [
        for (final x in _lines)
          (line: x, qty: _now(x), why: _change(l, x), partial: false),
        for (final a in _added)
          if (!a.blank) (line: a.line(), qty: a.count, why: l.chAddedRow, partial: false),
      ];

  Future<void> _download() async {
    final l = AppLocalizations.of(context);
    final repo = ref.read(procurementRepositoryProvider);
    await pcKeepDoc(context, repo, PcDocOwner.pcCase(widget.c.id), 'order_sheet', pcPurchaseOrderFileName(l), pcProposalXlsx(l, widget.c, _sheet(l)),
        title: l.purchaseOrderHeading);
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    // Never below what came.
    for (final x in _lines) {
      if (_now(x) < (x.delivered ?? 0)) return pcToast(context, l.chErrBelow(x.productCode ?? x.janCode ?? '${x.lineNo}', x.delivered!));
    }
    final cuts = [for (final x in _lines) if (_now(x) < _was(x)) (x, _was(x) - _now(x))];
    final ups = [for (final x in _lines) if (_now(x) > _was(x)) x.withCount(PcStepKind.confirm, _now(x))];
    final adds = [for (final a in _added) if (!a.blank && a.count > 0) a];
    if (cuts.isEmpty && ups.isEmpty && adds.isEmpty) {
      pcToast(context, l.chNoChange);
      return;
    }
    setState(() => _busy = true);
    final repo = ref.read(procurementRepositoryProvider);
    final note = _note.text.trim().isEmpty ? null : _note.text.trim();
    // A part or a product cancelled: off the order, kept as cancelled.
    if (cuts.isNotEmpty) {
      final n = await pcRun(context, repo.cancelLines(widget.c.id, [for (final (x, q) in cuts) (x.id!, q)], note: note));
      if (n == null) return setState(() => _busy = false);
    }
    // Products added: to this supplier's case (and the order), then ordered.
    var added = <PcLine>[];
    if (adds.isNotEmpty) {
      if (!mounted) return;
      final ids = await pcRun(context, repo.addCaseLines(widget.c.id, [for (final a in adds) a.line()]));
      if (ids == null) return setState(() => _busy = false);
      added = [for (final (i, a) in adds.indexed) if (i < ids.length) PcLine(id: ids[i], confirmed: a.count)];
    }
    // The order recorded again with what went up and what was added, the
    // 正式発注書 as it now stands kept with that step.
    final name = pcPurchaseOrderFileName(l);
    final bytes = pcProposalXlsx(l, widget.c, _sheet(l));
    if (!mounted) return;
    if (ups.isNotEmpty || added.isNotEmpty) {
      final id = await pcRun(context, repo.recordStep(widget.c.id, PcStepKind.confirm, [...ups, ...added], note: note, fileName: name));
      if (id != null) await repo.attachFile(widget.c.id, id, name, bytes);
    }
    if (!mounted) return;
    await pcKeepDoc(context, repo, PcDocOwner.pcCase(widget.c.id), 'order_sheet', name, bytes, title: l.purchaseOrderHeading);
    // What was cancelled, told to the supplier.
    if (cuts.isNotEmpty && mounted) {
      await pcKeepDoc(context, repo, PcDocOwner.pcCase(widget.c.id), 'other:cancel_notice', '${pcDayStamp()}_${l.docCancelNotice}.xlsx',
          buildCancelNoticeXlsx(l, widget.c, cuts, orderNo: widget.orderNo, reason: note),
          title: widget.c.supplierName);
    }
    if (!mounted) return;
    setState(() => _busy = false);
    pcToast(context, l.chSaved);
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final order = [for (final x in _lines) if (_now(x) > 0) x];
    final cancel = [for (final x in _lines) if (_now(x) <= 0) x];
    final total = order.fold<int>(0, (a, x) => a + _now(x)) + _added.fold<int>(0, (a, x) => a + x.count);
    TextStyle? style(bool struck) => struck
        ? t.textTheme.bodyMedium?.copyWith(decoration: TextDecoration.lineThrough, color: t.colorScheme.onSurfaceVariant)
        : t.textTheme.bodyMedium;
    Widget qty(TextEditingController c, String key, {bool cut = false}) => SizedBox(
          width: 96,
          child: TextField(
            key: ValueKey(key),
            controller: c,
            textAlign: TextAlign.end,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9,]'))],
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              isDense: true,
              border: const OutlineInputBorder(),
              filled: cut,
              fillColor: cut ? const Color(0x55FFD54F) : null,
              contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            ),
          ),
        );
    Widget row(PcLine x) {
      final struck = _now(x) <= 0;
      Widget cell(double w, String v, {bool end = false}) =>
          SizedBox(width: w, child: Text(v, style: style(struck), textAlign: end ? TextAlign.end : TextAlign.start, overflow: TextOverflow.ellipsis));
      return Padding(
        key: ValueKey('ch-row-${x.id}'),
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(children: [
          cell(40, '${x.lineNo}'),
          cell(140, x.productCode ?? ''),
          cell(130, x.janCode ?? ''),
          Expanded(child: Text(x.label, style: style(struck), overflow: TextOverflow.ellipsis)),
          cell(80, fmtQty(_was(x)), end: true),
          cell(80, fmtQty(x.delivered ?? 0), end: true),
          const SizedBox(width: 12),
          qty(_qty[x.id]!, 'ch-qty-${x.id}', cut: _now(x) < _was(x)),
          const SizedBox(width: 12),
          SizedBox(width: 170, child: Text(_change(l, x), style: t.textTheme.bodySmall?.copyWith(color: _now(x) < _was(x) ? t.colorScheme.error : null))),
        ]),
      );
    }

    Widget field(TextEditingController c, String label, double w, String key) => SizedBox(
          width: w,
          child: TextField(
            key: ValueKey(key),
            controller: c,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(labelText: label, isDense: true, border: const OutlineInputBorder()),
          ),
        );

    return Scaffold(
      key: const ValueKey('order-change-screen'),
      appBar: AppBar(
        title: Text(l.chTitle(widget.c.caseNo)),
        actions: [
          OutlinedButton.icon(
            key: const ValueKey('ch-download'),
            onPressed: _download,
            icon: const Icon(Icons.file_download_outlined),
            label: Text(l.ppSave),
          ),
          const SizedBox(width: 8),
          FilledButton.icon(
            key: const ValueKey('ch-save'),
            onPressed: _busy ? null : _save,
            icon: const Icon(Icons.check),
            label: Text(l.chSave),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text(l.chHelp, style: t.textTheme.bodyMedium),
        const SizedBox(height: 12),
        TextField(
          key: const ValueKey('ch-note'),
          controller: _note,
          decoration: InputDecoration(labelText: l.chNote, border: const OutlineInputBorder()),
        ),
        const SizedBox(height: 12),
        PcSection(
          key: const ValueKey('ch-order'),
          title: l.chOrderSection(order.length + _added.where((a) => !a.blank && a.count > 0).length, fmtQty(total)),
          trailing: TextButton.icon(
            key: const ValueKey('ch-add'),
            onPressed: () => setState(() => _added.add(_Added())),
            icon: const Icon(Icons.add),
            label: Text(l.chAdd),
          ),
          child: Column(children: [
            for (final x in order) row(x),
            for (final (i, a) in _added.indexed)
              Padding(
                key: ValueKey('ch-added-$i'),
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
                  Chip(label: Text(l.chAddedRow)),
                  field(a.code, l.pcColProductCode, 150, 'ch-add-code-$i'),
                  field(a.jan, l.pcColJan, 150, 'ch-add-jan-$i'),
                  field(a.maker, l.pcColMaker, 120, 'ch-add-maker-$i'),
                  field(a.name, l.pcColName, 240, 'ch-add-name-$i'),
                  qty(a.qty, 'ch-add-qty-$i'),
                  IconButton(
                    tooltip: l.pcRemoveRow,
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: () => setState(() => _added.removeAt(i).dispose()),
                  ),
                ]),
              ),
          ]),
        ),
        const SizedBox(height: 16),
        PcSection(
          key: const ValueKey('ch-cancel'),
          title: l.chCancelSection(cancel.length),
          child: Column(children: [for (final x in cancel) row(x)]),
        ),
      ]),
    );
  }
}
