import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../../../core/api/api_result.dart';
import '../../../core/export/save_bytes.dart';
import '../data/cancel_notice.dart';
import '../data/procurement_repository.dart';
import '../data/tax_bundle.dart';
import '../domain/order.dart';
import '../domain/procurement.dart';
import 'pc_ui.dart';

// 取引を最後まで (0266): what a supplier did not deliver is cancelled, so
// the order can be completed once all the rest is shipped. A shipment may
// carry goods of several orders; each order counts only its own.

/// Per supplier (not closed), the lines still waited for: ordered (確定) more
/// than delivered.
List<(PcCase, List<PcLine>)> pcUndelivered(PcOrder o) => [
      for (final c in o.cases)
        if (c.status != PcStatus.closed)
          (c, [for (final x in c.lines) if ((x.confirmed ?? 0) > (x.delivered ?? 0)) x]),
    ].where((e) => e.$2.isNotEmpty).toList();

/// Whether the order can be completed: something was ordered, a shipment
/// with its goods has gone, and every line ordered is shipped (what did not
/// come having been cancelled).
bool pcOrderCompletable(PcOrder o) {
  if (o.closed || o.draft) return false;
  final lines = [for (final c in o.cases) ...c.lines];
  final ordered = [for (final x in lines) if ((x.confirmed ?? 0) > 0) x];
  // Nothing came at all, and all of it cancelled: done, with nothing to ship.
  if (ordered.isEmpty) return lines.any((x) => (x.cancelled ?? 0) > 0);
  return o.shipments.any((s) => s.status == 'shipped') && ordered.every((x) => x.shipped >= x.confirmed!);
}

/// 未納品: per supplier the lines still waited for, and the button that
/// cancels what did not come.
class PcUndeliveredSection extends ConsumerWidget {
  const PcUndeliveredSection(this.o, {super.key, required this.onChanged});

  final PcOrder o;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final groups = pcUndelivered(o);
    final canEdit = ref.watch(pcRightsProvider).edit && !o.closed;
    return PcSection(
      key: const ValueKey('order-undelivered'),
      title: l.crTitle(groups.fold<int>(0, (a, g) => a + g.$2.length)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (final (c, lines) in groups) ...[
          Row(children: [
            Expanded(
              child: Text.rich(TextSpan(children: [
                TextSpan(text: c.supplierName ?? c.caseNo, style: t.textTheme.titleSmall),
                if ((c.wishDate ?? o.wishDate) != null) ...[
                  const TextSpan(text: '   '),
                  pcDueSpan(context, (c.wishDate ?? o.wishDate)!),
                ],
              ])),
            ),
            if (canEdit)
              OutlinedButton.icon(
                key: ValueKey('order-cancel-rest-${c.id}'),
                onPressed: () async {
                  if (await pcCancelFlow(context, ref, c, lines, orderNo: o.orderNo)) onChanged();
                },
                icon: const Icon(Icons.remove_shopping_cart_outlined),
                label: Text(l.crCancelBtn),
              ),
          ]),
          for (final x in lines)
            Padding(
              padding: const EdgeInsets.only(left: 8, top: 2),
              child: Text(
                '${x.productCode ?? x.janCode ?? '—'}  ${x.name ?? ''}  —  '
                '${l.crLine(x.confirmed!, x.delivered ?? 0, x.confirmed! - (x.delivered ?? 0))}'
                '${(x.delivered ?? 0) == 0 ? '  [${l.cnWhole}]' : ''}'
                '${(x.cancelled ?? 0) > 0 ? '  (${l.crCancelled(x.cancelled!)})' : ''}',
                style: t.textTheme.bodySmall,
              ),
            ),
          const SizedBox(height: 8),
        ],
      ]),
    );
  }
}

/// What was cancelled: each line as it was (its 確定数) with the count, and why.
typedef _Cancelled = ({List<(PcLine, int)> items, String? note});

/// The counts to cancel (each its rest at first — all of it for a product
/// none of which came) and why.
class _CancelDialog extends ConsumerStatefulWidget {
  const _CancelDialog(this.c, this.lines);

  final PcCase c;
  final List<PcLine> lines;

  @override
  ConsumerState<_CancelDialog> createState() => _CancelDialogState();
}

class _CancelDialogState extends ConsumerState<_CancelDialog> {
  late final Map<int, TextEditingController> _qty = {
    for (final x in widget.lines) x.id!: TextEditingController(text: '${x.confirmed! - (x.delivered ?? 0)}'),
  };
  final _note = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    for (final c in _qty.values) {
      c.dispose();
    }
    _note.dispose();
    super.dispose();
  }

  Future<void> _go() async {
    final chosen = [
      for (final x in widget.lines)
        if ((int.tryParse(_qty[x.id]!.text.trim()) ?? 0) > 0) (x, int.parse(_qty[x.id]!.text.trim())),
    ];
    final note = _note.text.trim().isEmpty ? null : _note.text.trim();
    if (chosen.isEmpty) return Navigator.of(context).pop();
    setState(() => _busy = true);
    final n = await pcRun(context,
        ref.read(procurementRepositoryProvider).cancelLines(widget.c.id, [for (final (x, q) in chosen) (x.id!, q)], note: note));
    if (!mounted) return;
    setState(() => _busy = false);
    if (n != null) Navigator.of(context).pop<_Cancelled>((items: chosen, note: note));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    return AlertDialog(
      title: Text(l.crDialogTitle(widget.c.supplierName ?? widget.c.caseNo)),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Text(l.crDialogHelp, style: t.textTheme.bodySmall),
            const SizedBox(height: 12),
            for (final x in widget.lines)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(children: [
                  Expanded(
                    child: Text(
                        '${x.productCode ?? x.janCode ?? '—'}  ${x.name ?? ''}\n'
                        '${l.crLine(x.confirmed!, x.delivered ?? 0, x.confirmed! - (x.delivered ?? 0))}'
                        '${(x.delivered ?? 0) == 0 ? '  [${l.cnWhole}]' : ''}',
                        style: t.textTheme.bodySmall),
                  ),
                  SizedBox(
                    width: 100,
                    child: TextField(
                      key: ValueKey('cancel-qty-${x.id}'),
                      controller: _qty[x.id],
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(labelText: l.crQty, border: const OutlineInputBorder(), isDense: true),
                    ),
                  ),
                ]),
              ),
            TextField(
              key: const ValueKey('cancel-note'),
              controller: _note,
              decoration: InputDecoration(labelText: l.crNote, border: const OutlineInputBorder(), isDense: true),
            ),
          ]),
        ),
      ),
      actions: [
        TextButton(onPressed: _busy ? null : () => Navigator.of(context).pop(), child: Text(l.pcCancel)),
        FilledButton(key: const ValueKey('cancel-go'), onPressed: _busy ? null : _go, child: Text(l.crCancelBtn)),
      ],
    );
  }
}

/// All shipped or cancelled: the order completed with one press.
class PcCompleteBanner extends ConsumerWidget {
  const PcCompleteBanner(this.o, {super.key, required this.onChanged});

  final PcOrder o;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return MaterialBanner(
      key: const ValueKey('order-completable'),
      leading: const Icon(Icons.task_alt),
      content: Text(l.crCompleteBanner),
      actions: [
        if (ref.watch(pcRightsProvider).edit)
          FilledButton(
            key: const ValueKey('order-complete'),
            onPressed: () async {
              final ok = await pcRun(context, ref.read(procurementRepositoryProvider).setOrderClosed(o.id, true));
              if (ok == true && context.mounted) {
                pcToast(context, l.crCompleted);
                onChanged();
              }
            },
            child: Text(l.crComplete),
          ),
      ],
    );
  }
}

/// 書類一式（輸出・税務）: the order's documents and records gathered in one
/// ZIP and saved; what is missing is said, and listed in its index.
Future<void> pcSaveBundle(BuildContext context, WidgetRef ref, PcOrder o) async {
  final l = AppLocalizations.of(context);
  final repo = ref.read(procurementRepositoryProvider);
  pcToast(context, l.tbMaking);
  final changes = await repo.orderChanges(o.id);
  final (zip, files, missing) = await pcBundleZip(
    l,
    o,
    (path) async => switch (await repo.fileBytes(path)) {
      ApiSuccess(:final data) => data,
      _ => null,
    },
    changes is ApiSuccess<List<Map<String, dynamic>>> ? changes.data : const [],
  );
  await saveBytes('${o.orderNo}_${l.tbButton}.zip', zip);
  if (context.mounted) pcToast(context, missing == 0 ? l.tbDone(files) : l.tbDoneMissing(files, missing));
}


/// 期日 12/01（3 日超過）: red once it is past.
TextSpan pcDueSpan(BuildContext context, DateTime due, {DateTime? today}) {
  final l = AppLocalizations.of(context);
  final t = Theme.of(context);
  final now = today ?? DateTime.now();
  final d = DateTime(due.year, due.month, due.day).difference(DateTime(now.year, now.month, now.day)).inDays;
  final when = d > 0 ? l.unDaysLeft(d) : (d == 0 ? l.unDueToday : l.unDaysOver(-d));
  return TextSpan(
    text: '${l.unDue(fmtDay(due))}（$when）',
    style: t.textTheme.bodySmall?.copyWith(color: d < 0 ? t.colorScheme.error : null, fontWeight: d < 0 ? FontWeight.w700 : null),
  );
}

/// What did not come cancelled for one supplier's case: the counts asked
/// for (each its rest at first), then a キャンセルのご連絡 made, downloaded and
/// kept with the case (0267). Whether something was cancelled.
Future<bool> pcCancelFlow(BuildContext context, WidgetRef ref, PcCase c, List<PcLine> lines, {String? orderNo}) async {
  final l = AppLocalizations.of(context);
  final done = await showDialog<_Cancelled>(context: context, builder: (_) => _CancelDialog(c, lines));
  if (done == null || done.items.isEmpty || !context.mounted) return false;
  pcToast(context, l.crDone(done.items.length));
  final bytes = buildCancelNoticeXlsx(l, c, done.items, orderNo: orderNo, reason: done.note);
  await pcKeepDoc(context, ref.read(procurementRepositoryProvider), PcDocOwner.pcCase(c.id), 'other:cancel_notice',
      '${c.caseNo}_${l.docCancelNotice}.xlsx', bytes, title: c.supplierName);
  return true;
}

/// 問い合わせた: what the supplier said, and when to check again (a week on
/// at first) — noted on the lines (pc_alert_actions, remind), which keeps
/// the alert quiet until then. Whether it was noted.
Future<bool> pcAskFlow(BuildContext context, WidgetRef ref, String supplier, List<PcAlert> items) async {
  final l = AppLocalizations.of(context);
  final got = await showDialog<(String, DateTime)>(context: context, builder: (_) => _AskDialog(supplier));
  if (got == null || !context.mounted) return false;
  final (text, until) = got;
  final n = await pcRun(context,
      ref.read(procurementRepositoryProvider).alertAct(items, 'remind', until: until, note: text.isEmpty ? null : text));
  if (n == null || !context.mounted) return false;
  pcToast(context, l.unAskDone);
  return true;
}

class _AskDialog extends StatefulWidget {
  const _AskDialog(this.supplier);

  final String supplier;

  @override
  State<_AskDialog> createState() => _AskDialogState();
}

class _AskDialogState extends State<_AskDialog> {
  final _note = TextEditingController();
  DateTime _until = DateTime.now().add(const Duration(days: 7));

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l.unAskTitle(widget.supplier)),
      content: SizedBox(
        width: 460,
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          TextField(
            key: const ValueKey('ask-note'),
            controller: _note,
            maxLines: 2,
            decoration: InputDecoration(labelText: l.unAskNote, border: const OutlineInputBorder()),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            key: const ValueKey('ask-until'),
            icon: const Icon(Icons.event, size: 18),
            label: Text('${l.unAskUntil}: ${fmtDay(_until)}'),
            onPressed: () async {
              final d = await showDatePicker(
                  context: context, initialDate: _until, firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 365)));
              if (d != null) setState(() => _until = d);
            },
          ),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.pcCancel)),
        FilledButton(
          key: const ValueKey('ask-save'),
          onPressed: () => Navigator.of(context).pop((_note.text.trim(), _until)),
          child: Text(l.unAskSave),
        ),
      ],
    );
  }
}
