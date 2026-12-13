import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../data/procurement_repository.dart';
import '../domain/order.dart';
import '../domain/procurement.dart';
import 'check_report.dart';
import 'lines_editor.dart';
import 'pc_ui.dart';

/// 発注のあとも (0277): a saved order's products put right, added and taken
/// off, as many times as the work needs. Opens full screen; true when
/// something was saved.
Future<bool> pcEditOrderLines(BuildContext context, PcOrder o) async =>
    await Navigator.of(context).push<bool>(PageRouteBuilder(
      // A short fade both ways: the order's screen does not show through
      // for long while the table comes or goes.
      transitionDuration: const Duration(milliseconds: 120),
      reverseTransitionDuration: const Duration(milliseconds: 90),
      pageBuilder: (_, __, ___) => PcOrderLinesEditScreen(o),
      transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
    )) ==
    true;

/// The order's products in the same table as when ordering: each row can be
/// changed (品番, JAN, メーカー, 品名, 識別, 数量), checked again, settled by
/// hand, taken off (×), and rows added. Products that goods came in or went
/// out for keep who they are and cannot be taken off.
class PcOrderLinesEditScreen extends ConsumerStatefulWidget {
  const PcOrderLinesEditScreen(this.o, {super.key});

  final PcOrder o;

  @override
  ConsumerState<PcOrderLinesEditScreen> createState() => _PcOrderLinesEditScreenState();
}

class _PcOrderLinesEditScreenState extends ConsumerState<PcOrderLinesEditScreen> {
  final _rows = <PcEditRow>[];

  /// Each row from the order, with the line it came from.
  final _origin = <PcEditRow, PcOrderLine>{};
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    for (final x in widget.o.lines) {
      final line = PcLine(
        // Goods came for it: it keeps who it is (only the count can change).
        id: x.hasGoods ? x.id : null,
        lineNo: x.lineNo,
        janCode: x.janCode,
        maker: x.maker,
        productCode: x.productCode,
        name: x.name,
        classCode: x.classCode,
        wished: x.wished,
        note: x.note,
      );
      // Only a line saved 未処理 starts marked (the rest were taken as right).
      final r = PcEditRow(line, count: x.wished, read: line)
        ..checked = x.checkState != null
        ..fix = x.fix;
      if (x.janFound != null) r.found = PcFoundJan(jan: x.janFound, source: x.janFoundSource);
      _rows.add(r);
      _origin[r] = x;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => pcMarkJanWarnings(_rows, AppLocalizations.of(context)));
    });
  }

  @override
  void dispose() {
    for (final r in _rows) {
      r.dispose();
    }
    super.dispose();
  }

  /// What to send for [r]: null when it is as it was (or blank).
  Map<String, dynamic>? _change(PcEditRow r) {
    if (r.isBlank) return null;
    final now = r.toLine(PcStepKind.inquiry);
    final e = now.toStepJson(PcStepKind.inquiry)..remove('line_id');
    final x = _origin[r];
    if (x == null) return e..['check'] = r.needsCheck ? 'unconfirmed' : null;
    String n(String? v) => (v ?? '').trim().toUpperCase();
    final sameWho = n(now.janCode) == n(x.janCode) &&
        n(now.productCode) == n(x.productCode) &&
        n(now.maker) == n(x.maker) &&
        n(now.name) == n(x.name);
    // 未処理: a changed product is marked again if nothing shows it right;
    // one as it was keeps its mark until it is shown right or settled.
    final check = !sameWho
        ? (r.needsCheck ? 'unconfirmed' : null)
        : (x.checkState != null && (r.fix != null || r.confirmed) ? null : x.checkState);
    e['check'] = check;
    final same = sameWho && n(now.classCode) == n(x.classCode) && now.wished == x.wished && r.fix == x.fix && check == x.checkState;
    if (same) return null;
    return e..['order_line_id'] = x.id;
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final lines = [for (final r in _rows) if (_change(r) case final e?) e];
    final kept = _rows.toSet();
    final removed = [for (final e in _origin.entries) if (!kept.contains(e.key)) e.value.id];
    if (lines.isEmpty && removed.isEmpty) {
      pcToast(context, l.oeNothing);
      Navigator.of(context).pop(false);
      return;
    }
    setState(() => _saving = true);
    final repo = ref.read(procurementRepositoryProvider);
    final done = await pcRun(context, repo.editOrderLines(widget.o.id, lines, removed));
    if (!mounted) return;
    setState(() => _saving = false);
    if (done == null) return;
    // What a person settled is remembered for the next time (0272).
    await pcKeepFixes(repo, [for (final r in _rows) if (r.fix != null && r.fix != _origin[r]?.fix) r]);
    if (!mounted) return;
    pcToast(context, l.oeSaved(done.$1, done.$2, done.$3));
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final repo = ref.read(procurementRepositoryProvider);
    final locked = widget.o.lines.where((x) => x.hasGoods).length;
    return Scaffold(
      key: const ValueKey('order-edit-lines'),
      appBar: AppBar(
        title: Text(l.oeTitle(widget.o.orderNo)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.icon(
              key: const ValueKey('oe-save'),
              onPressed: _saving ? null : _save,
              icon: const Icon(Icons.save_outlined),
              label: Text(l.oeSave),
            ),
          ),
        ],
      ),
      // The table fills the screen and builds only the rows in sight.
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(l.oeHelp, key: const ValueKey('oe-help'), style: t.textTheme.bodyMedium),
        if (locked > 0) ...[
          const SizedBox(height: 6),
          Row(children: [
            Icon(Icons.lock_outline, size: 16, color: t.colorScheme.onSurfaceVariant),
            const SizedBox(width: 6),
            Text('${l.oeGoodsLocked}: $locked', style: t.textTheme.bodySmall),
          ]),
        ],
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, children: [
          OutlinedButton.icon(
            key: const ValueKey('oe-add-row'),
            // At the top, in sight (a long order's end is far down).
            onPressed: () => setState(() => _rows.insert(0, PcEditRow(const PcLine()))),
            icon: const Icon(Icons.add),
            label: Text(l.pcAddRow),
          ),
          OutlinedButton.icon(
            key: const ValueKey('oe-verify'),
            onPressed: () async {
              await pcVerifyWithProgress(context, repo, _rows);
              if (mounted) setState(() {});
            },
            icon: const Icon(Icons.fact_check_outlined),
            label: Text(l.oeVerify),
          ),
          OutlinedButton.icon(
            key: const ValueKey('oe-save-check'),
            onPressed: () => pcSaveCheckReport(l, _rows, fileName: widget.o.orderNo),
            icon: const Icon(Icons.file_download_outlined),
            label: Text(l.ckrButton),
          ),
        ]),
        const SizedBox(height: 12),
        Expanded(
          child: PcLinesEditor(
            rows: _rows,
            kind: PcStepKind.inquiry,
            lazy: true,
            onChanged: () => setState(() {}),
            onRecheck: (r) => pcRecheckRow(context, repo, _rows, r),
          ),
        ),
      ]),
      ),
    );
  }
}

/// 注文を削除 (0277): asked first, with a reason if any. True when done.
Future<bool> pcRemoveOrder(BuildContext context, WidgetRef ref, PcOrder o) async {
  final l = AppLocalizations.of(context);
  final reason = await showDialog<String>(context: context, builder: (_) => _RemoveDialog(o));
  if (reason == null || !context.mounted) return false;
  final done = await pcRun(context, ref.read(procurementRepositoryProvider).removeOrder(o.id, reason: reason.isEmpty ? null : reason));
  if (done == null || !context.mounted) return false;
  pcToast(context, l.orRemoved);
  return true;
}

/// Gives the reason typed ('' for none), or null when not removed.
class _RemoveDialog extends StatefulWidget {
  const _RemoveDialog(this.o);

  final PcOrder o;

  @override
  State<_RemoveDialog> createState() => _RemoveDialogState();
}

class _RemoveDialogState extends State<_RemoveDialog> {
  final _why = TextEditingController();

  @override
  void dispose() {
    _why.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      key: const ValueKey('order-remove-dialog'),
      title: Text(l.orRemoveTitle(widget.o.orderNo)),
      content: SizedBox(
        width: 460,
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.orRemoveHelp),
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey('order-remove-reason'),
            controller: _why,
            decoration: InputDecoration(labelText: l.orRemoveReason, border: const OutlineInputBorder()),
          ),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.pcCancel)),
        FilledButton(
          key: const ValueKey('order-remove-do'),
          style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
          onPressed: () => Navigator.of(context).pop(_why.text.trim()),
          child: Text(l.orRemoveDo),
        ),
      ],
    );
  }
}

/// On an order taken back: when, why, and 元に戻す.
class PcRemovedBanner extends ConsumerWidget {
  const PcRemovedBanner(this.o, {super.key, required this.onChanged});

  final PcOrder o;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final red = t.colorScheme.error;
    return Container(
      key: const ValueKey('order-removed'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: red.withValues(alpha: 0.08),
        border: Border.all(color: red, width: 2),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(children: [
        Icon(Icons.delete_outline, color: red),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.orRemovedBanner(fmtDay(o.removedAt)), style: t.textTheme.titleSmall?.copyWith(color: red, fontWeight: FontWeight.w800)),
            if (o.removedReason != null) Text(l.orRemovedReason(o.removedReason!), style: t.textTheme.bodySmall),
          ]),
        ),
        if (ref.watch(pcRightsProvider).edit)
          FilledButton.icon(
            key: const ValueKey('order-restore'),
            onPressed: () async {
              final ok = await pcRun(context, ref.read(procurementRepositoryProvider).restoreOrder(o.id));
              if (ok == null || !context.mounted) return;
              pcToast(context, l.orRestored);
              onChanged();
            },
            icon: const Icon(Icons.restore),
            label: Text(l.orRestore),
          ),
      ]),
    );
  }
}
