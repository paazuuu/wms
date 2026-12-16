import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/export/xlsx.dart';
import '../../../l10n/app_localizations.dart';
import '../data/procurement_repository.dart';
import '../domain/procurement.dart';
import 'order_fill.dart';
import 'pc_ui.dart';

/// Why a product is ordered as proposed (正式発注の提案, 0280).
enum PcProposeWhy { yes, partial, no, none }

/// What to order of [x] after the supplier's answer: in stock (あり), all
/// that was wished (no more than it can give); a part (一部), all it can
/// give; none (なし) or no answer (未回答), nothing — struck through.
({int qty, PcProposeWhy why}) pcPropose(PcLine x) {
  final w = x.wished, a = x.availableQty;
  if (x.available == 'no') return (qty: 0, why: PcProposeWhy.no);
  if (x.available == null && a == null) return (qty: 0, why: PcProposeWhy.none);
  if (x.available == 'partial' || (a != null && w != null && a < w)) {
    return (qty: a ?? 0, why: (a ?? 0) > 0 ? PcProposeWhy.partial : PcProposeWhy.no);
  }
  final q = [w, a].whereType<int>().fold<int?>(null, (m, v) => m == null || v < m ? v : m) ?? 0;
  return (qty: q, why: q > 0 ? PcProposeWhy.yes : PcProposeWhy.no);
}

/// Today as the file name starts (20261214), so the 正式発注書 sent each
/// day is told apart.
String pcDayStamp([DateTime? d]) {
  final t = d ?? DateTime.now();
  String two(int v) => v.toString().padLeft(2, '0');
  return '${t.year}${two(t.month)}${two(t.day)}';
}

/// The file name of the 正式発注書: `20261214_正式発注書.xlsx`.
String pcPurchaseOrderFileName(AppLocalizations l, [DateTime? d]) => '${pcDayStamp(d)}_${l.purchaseOrderHeading}.xlsx';

/// One product of the proposal: the case's line, the count to order and why.
typedef PcProposalLine = ({PcLine line, int qty, String why, bool partial});

/// The proposal as the Excel sent to the supplier (正式発注書): the products
/// to order above, with their total; those not ordered (なし・未回答・取り
/// 消し) below, under their own heading, struck through. A count less than
/// wished is yellow.
Uint8List pcProposalXlsx(AppLocalizations l, PcCase c, List<PcProposalLine> lines, {DateTime? on}) {
  final order = [for (final x in lines) if (x.qty > 0) x];
  final cancel = [for (final x in lines) if (x.qty <= 0) x];
  final rows = <List<Object?>>[];
  final flagged = <(int, int)>{};
  final struck = <int>{}, bold = <int>{};
  List<Object?> cells(PcProposalLine x, int? qty) => [
        x.line.classCode ?? c.classCode ?? '', x.line.maker ?? '', x.line.productCode ?? '', x.line.janCode ?? '', x.line.wished,
        x.line.available == null && x.line.availableQty == null ? l.ppWhyNone : pcAvailableLabel(l, x.line.available), x.line.availableQty, qty,
        x.why,
      ];
  for (final x in order) {
    if (x.partial || (x.line.wished != null && x.qty < x.line.wished!)) flagged.add((rows.length, 7));
    rows.add(cells(x, x.qty));
  }
  bold.add(rows.length);
  rows.add(['', '', l.pcTotal, '', order.fold<int>(0, (a, x) => a + (x.line.wished ?? 0)), '', '', order.fold<int>(0, (a, x) => a + x.qty), '']);
  if (cancel.isNotEmpty) {
    rows.add([]);
    bold.add(rows.length);
    rows.add([l.ppCancelHeading]);
    for (final x in cancel) {
      struck.add(rows.length);
      rows.add(cells(x, 0));
    }
  }
  return buildXlsxBook([
    XlsxSheet(
      name: l.purchaseOrderHeading,
      top: [
        [l.purchaseOrderHeading],
        [l.pcCaseNo, c.caseNo],
        if (c.orderNo != null) [l.pcOrderNo, c.orderNo!],
        [l.pcSupplier, c.supplierName ?? ''],
        [l.ppOrderedOn, fmtDay(on ?? DateTime.now())],
        [l.ppSheetNote],
        [],
      ],
      headers: [...pcOrderSheetHeads(l), l.pcColAvailable, l.shColAvailableQty, l.ppColQty, l.ppColWhy],
      rows: rows,
      flagged: flagged,
      struck: struck,
      boldRows: bold,
      widths: const [8, 14, 20, 18, 10, 8, 12, 12, 30],
    ),
  ]);
}

/// 正式発注の提案 (0280): from the supplier's answer, what to order of each
/// product — to change by hand — saved as the 正式発注書 to send and
/// recorded as the order.
Future<bool> pcOpenProposal(BuildContext context, PcCase c) async =>
    await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => PcProposalScreen(c))) == true;

/// Whether [c]'s 最終案 is recorded and orders something, and nothing is
/// ordered yet: it can become the 正式発注 as it is, in one go.
bool pcCanOrderFinal(PcCase c) => c.status == PcStatus.replied && c.lines.any((x) => (x.reply ?? 0) > 0);

/// The 最終案 as the products of the 正式発注書: its count each, those at 0
/// struck through below.
List<PcProposalLine> pcFinalOrderLines(AppLocalizations l, PcCase c) => [
      for (final x in c.lines)
        (
          line: x,
          qty: x.reply ?? 0,
          why: (x.reply ?? 0) > 0 ? l.foWhyFinal : l.foWhyZero,
          partial: x.wished != null && (x.reply ?? 0) > 0 && x.reply! < x.wished!,
        ),
    ];

/// 最終案のまま正式発注 (one button): after asking, records the 最終案's
/// counts as the 正式発注, keeps the 正式発注書 (named by today) with that
/// step and gives it to save. True when it was recorded.
Future<bool> pcOrderFinal(BuildContext context, PcCase c) async {
  final l = AppLocalizations.of(context);
  final lines = pcFinalOrderLines(l, c);
  final order = [for (final x in lines) if (x.qty > 0) x];
  if (order.isEmpty) {
    pcToast(context, l.foNone);
    return false;
  }
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      key: const ValueKey('final-order-dialog'),
      icon: const Icon(Icons.verified_outlined),
      title: Text(l.foTitle),
      content: SizedBox(width: 480, child: Text(l.foBody(order.length, fmtQty(order.fold<int>(0, (a, x) => a + x.qty))))),
      actions: [
        TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(l.pcCancel)),
        FilledButton.icon(
          key: const ValueKey('final-order-do'),
          onPressed: () => Navigator.of(ctx).pop(true),
          icon: const Icon(Icons.check),
          label: Text(l.foDo),
        ),
      ],
    ),
  );
  if (ok != true || !context.mounted) return false;
  final repo = ProviderScope.containerOf(context).read(procurementRepositoryProvider);
  final name = pcPurchaseOrderFileName(l);
  final bytes = pcProposalXlsx(l, c, lines);
  final id = await pcRun(context,
      repo.recordStep(c.id, PcStepKind.confirm, [for (final x in lines) x.line.withCount(PcStepKind.confirm, x.qty)], fileName: name));
  if (id == null) return false;
  await repo.attachFile(c.id, id, name, bytes);
  await pcSaveOnly(name, bytes);
  if (context.mounted) pcToast(context, l.foDone);
  return true;
}

class PcProposalScreen extends ConsumerStatefulWidget {
  const PcProposalScreen(this.c, {super.key});

  final PcCase c;

  @override
  ConsumerState<PcProposalScreen> createState() => _PcProposalScreenState();
}

class _PcProposalScreenState extends ConsumerState<PcProposalScreen> {
  late final _lines = [for (final x in widget.c.lines) x];
  late final _first = {for (final x in _lines) x.id: pcPropose(x)};
  late final _qty = {for (final x in _lines) x.id: TextEditingController(text: _first[x.id]!.qty > 0 ? '${_first[x.id]!.qty}' : '')};
  bool _busy = false;

  @override
  void dispose() {
    for (final c in _qty.values) {
      c.dispose();
    }
    super.dispose();
  }

  int _now(PcLine x) => int.tryParse(_qty[x.id]!.text.replaceAll(RegExp(r'[,\s]'), '')) ?? 0;

  String _why(AppLocalizations l, PcLine x) {
    final f = _first[x.id]!;
    final now = _now(x);
    if (now != f.qty) return now <= 0 ? l.ppWhyZero : l.ppWhyHand;
    return switch (f.why) {
      PcProposeWhy.yes => l.ppWhyYes,
      PcProposeWhy.partial => l.ppWhyPartial(fmtQty(x.availableQty), fmtQty(x.wished)),
      PcProposeWhy.no => l.ppWhyNo,
      PcProposeWhy.none => l.ppWhyNone,
    };
  }

  List<PcProposalLine> _proposal(AppLocalizations l) => [
        for (final x in _lines) (line: x, qty: _now(x), why: _why(l, x), partial: _first[x.id]!.why == PcProposeWhy.partial),
      ];

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final repo = ref.read(procurementRepositoryProvider);
    final owner = ref.read(pcRightsProvider).edit ? PcDocOwner.pcCase(widget.c.id) : null;
    await pcKeepDoc(context, repo, owner, 'order_sheet', pcPurchaseOrderFileName(l), pcProposalXlsx(l, widget.c, _proposal(l)),
        title: l.purchaseOrderHeading);
  }

  Future<void> _record() async {
    final l = AppLocalizations.of(context);
    final lines = [for (final x in _lines) x.withCount(PcStepKind.confirm, _now(x))];
    if (!lines.any((x) => (x.confirmed ?? 0) > 0)) return pcToast(context, l.ppNone);
    setState(() => _busy = true);
    final repo = ref.read(procurementRepositoryProvider);
    // The proposal as it stands is the 正式発注書: recorded as the order, its
    // Excel kept with that step (and offered to send).
    final name = pcPurchaseOrderFileName(l);
    final bytes = pcProposalXlsx(l, widget.c, _proposal(l));
    final id = await pcRun(context, repo.recordStep(widget.c.id, PcStepKind.confirm, lines, fileName: name));
    if (id != null) await repo.attachFile(widget.c.id, id, name, bytes);
    if (!mounted) return;
    setState(() => _busy = false);
    if (id == null) return;
    pcToast(context, l.ppRecorded);
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final order = [for (final x in _lines) if (_now(x) > 0) x];
    final cancel = [for (final x in _lines) if (_now(x) <= 0) x];
    final total = order.fold<int>(0, (a, x) => a + _now(x));
    Widget row(PcLine x, {required bool struck}) {
      final style = struck
          ? t.textTheme.bodyMedium?.copyWith(decoration: TextDecoration.lineThrough, color: t.colorScheme.onSurfaceVariant)
          : t.textTheme.bodyMedium;
      final partial = !struck && x.wished != null && _now(x) < x.wished!;
      Widget cell(double w, String v, {bool end = false}) =>
          SizedBox(width: w, child: Text(v, style: style, textAlign: end ? TextAlign.end : TextAlign.start, overflow: TextOverflow.ellipsis));
      return Padding(
        key: ValueKey('pp-row-${x.id}'),
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(children: [
          cell(40, '${x.lineNo}'),
          cell(140, x.productCode ?? ''),
          cell(130, x.janCode ?? ''),
          Expanded(child: Text(x.label, style: style, overflow: TextOverflow.ellipsis)),
          cell(70, fmtQty(x.wished), end: true),
          const SizedBox(width: 12),
          cell(60, x.available == null && x.availableQty == null ? l.ppWhyNone : pcAvailableLabel(l, x.available)),
          cell(70, fmtQty(x.availableQty), end: true),
          const SizedBox(width: 12),
          SizedBox(
            width: 96,
            child: TextField(
              key: ValueKey('pp-qty-${x.id}'),
              controller: _qty[x.id],
              textAlign: TextAlign.end,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9,]'))],
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                isDense: true,
                border: const OutlineInputBorder(),
                filled: partial,
                fillColor: partial ? const Color(0x55FFD54F) : null,
                contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              ),
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(width: 200, child: Text(_why(l, x), style: t.textTheme.bodySmall, overflow: TextOverflow.ellipsis)),
        ]),
      );
    }

    return Scaffold(
      key: const ValueKey('proposal-screen'),
      appBar: AppBar(
        title: Text(l.ppTitle(widget.c.caseNo)),
        actions: [
          OutlinedButton.icon(
            key: const ValueKey('pp-save'),
            onPressed: _save,
            icon: const Icon(Icons.file_download_outlined),
            label: Text(l.ppSave),
          ),
          const SizedBox(width: 8),
          if (ref.watch(pcRightsProvider).edit)
            FilledButton.icon(
              key: const ValueKey('pp-record'),
              onPressed: _busy ? null : _record,
              icon: const Icon(Icons.check),
              label: Text(l.ppRecord),
            ),
          const SizedBox(width: 12),
        ],
      ),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text(l.ppHelp, style: t.textTheme.bodyMedium),
        const SizedBox(height: 12),
        PcSection(
          key: const ValueKey('pp-order'),
          title: l.ppOrderSection(order.length, fmtQty(total)),
          child: Column(children: [for (final x in order) row(x, struck: false)]),
        ),
        const SizedBox(height: 16),
        PcSection(
          key: const ValueKey('pp-cancel'),
          title: l.ppCancelSection(cancel.length),
          child: Column(children: [for (final x in cancel) row(x, struck: true)]),
        ),
      ]),
    );
  }
}
