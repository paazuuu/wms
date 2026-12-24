import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/ui/menu_button.dart';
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
    final settings = ref.watch(pcSettingsProvider).valueOrNull ?? (35, 7);
    return PcSection(
      key: const ValueKey('order-undelivered'),
      // Not yet due: only waited for, so folded.
      foldKey: groups.any((g) => pcPastDue(o, g.$1, settings.$1) ?? false) ? 'order-undelivered' : 'order-undelivered-waiting',
      open: groups.any((g) => pcPastDue(o, g.$1, settings.$1) ?? false),
      title: l.crTitle(groups.fold<int>(0, (a, g) => a + g.$2.length)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Text(l.unRule(settings.$1), style: t.textTheme.bodySmall)),
          TextButton.icon(
            key: const ValueKey('order-delivery-search'),
            onPressed: () => context.go(AppRoutes.undeliveredFor(o.orderNo, show: 'all')),
            icon: const Icon(Icons.search, size: 18),
            label: Text(l.unFindHere),
          ),
        ]),
        const SizedBox(height: 8),
        for (final (c, lines) in groups) ...[
          Builder(builder: (context) {
            final past = pcPastDue(o, c, settings.$1) ?? false;
            final ink = past ? t.colorScheme.error : Colors.amber.shade800;
            return Row(children: [
              Expanded(
                child: Text.rich(TextSpan(children: [
                  TextSpan(text: c.supplierName ?? c.caseNo, style: t.textTheme.titleSmall),
                  if (pcFirstWish(o, c) != null) ...[
                    const TextSpan(text: '   '),
                    pcDueSpan(context, pcDueOf(pcFirstWish(o, c)!, settings.$1), warn: settings.$2),
                  ],
                  const TextSpan(text: '   '),
                  TextSpan(
                    text: past ? l.unPast : l.unWaiting,
                    style: t.textTheme.labelLarge?.copyWith(color: ink, fontWeight: FontWeight.w700),
                  ),
                ]), key: ValueKey('order-undelivered-state-${c.id}')),
              ),
              if (canEdit)
                (past ? FilledButton.icon : OutlinedButton.icon)(
                  key: ValueKey('order-cancel-rest-${c.id}'),
                  onPressed: () async {
                    if (await pcCancelFlow(context, ref, c, lines, orderNo: o.orderNo, pastDue: past)) onChanged();
                  },
                  icon: const Icon(Icons.remove_shopping_cart_outlined),
                  label: Text(past ? l.unCancelPast : l.unCancelEarly),
                ),
            ]);
          }),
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
  const _CancelDialog(this.c, this.lines, {this.pastDue = false});

  final PcCase c;
  final List<PcLine> lines;

  /// Past our day to ask (0285): the list comes with all of it chosen; before
  /// the day (they may yet come in parts) with none.
  final bool pastDue;

  @override
  ConsumerState<_CancelDialog> createState() => _CancelDialogState();
}

class _CancelDialogState extends ConsumerState<_CancelDialog> {
  late final Map<int, TextEditingController> _qty = {
    for (final x in widget.lines) x.id!: TextEditingController(text: '${x.confirmed! - (x.delivered ?? 0)}'),
  };

  /// The lines ticked to cancel (0284): one line at once; of several, none
  /// until chosen — all, all of none came, or one by one.
  late final Set<int> _on =
      widget.pastDue || widget.lines.length == 1 ? {for (final x in widget.lines) x.id!} : <int>{};
  final _note = TextEditingController();
  final _q = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    for (final c in _qty.values) {
      c.dispose();
    }
    _note.dispose();
    _q.dispose();
    super.dispose();
  }

  List<PcLine> get _shown {
    final q = _q.text.trim().toLowerCase();
    if (q.isEmpty) return widget.lines;
    return [
      for (final x in widget.lines)
        if ([x.productCode, x.janCode, x.name].whereType<String>().any((v) => v.toLowerCase().contains(q))) x
    ];
  }

  Future<void> _go() async {
    final chosen = [
      for (final x in widget.lines)
        if (_on.contains(x.id) && (int.tryParse(_qty[x.id]!.text.trim()) ?? 0) > 0) (x, int.parse(_qty[x.id]!.text.trim())),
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
    final shown = _shown;
    final many = widget.lines.length > 1;
    return AlertDialog(
      title: Text(l.crDialogTitle(widget.c.supplierName ?? widget.c.caseNo)),
      content: SizedBox(
        width: 560,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Text(l.crDialogHelp, style: t.textTheme.bodySmall),
          const SizedBox(height: 8),
          Text(widget.pastDue ? l.unPickPast : l.unPickEarly,
              key: const ValueKey('cancel-why'),
              style: t.textTheme.bodySmall?.copyWith(
                  color: widget.pastDue ? t.colorScheme.error : Colors.amber.shade800, fontWeight: FontWeight.w700)),
          if (many) ...[
            const SizedBox(height: 8),
            Text(l.crPickHelp, style: t.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Wrap(spacing: 8, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
              Text(l.crPicked(_on.length, widget.lines.length), key: const ValueKey('cancel-count')),
              MenuButton(key: const ValueKey('cancel-select'), label: l.mnSelect, icon: Icons.checklist, actions: [
                MenuAction(l.crPickAll, () => setState(() => _on.addAll(shown.map((x) => x.id!))), key: const ValueKey('cancel-all')),
                MenuAction(l.crPickWhole, () => setState(() => _on.addAll([for (final x in shown) if ((x.delivered ?? 0) == 0) x.id!])),
                    key: const ValueKey('cancel-whole')),
                MenuAction(l.crPickNone, () => setState(_on.clear), key: const ValueKey('cancel-none')),
              ]),
              if (widget.lines.length > 8)
                SizedBox(
                  width: 200,
                  child: TextField(
                    key: const ValueKey('cancel-q'),
                    controller: _q,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                        isDense: true, prefixIcon: const Icon(Icons.search, size: 18), hintText: l.crSearch, border: const OutlineInputBorder()),
                  ),
                ),
            ]),
          ],
          const SizedBox(height: 8),
          Flexible(
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                for (final x in shown)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(children: [
                      Checkbox(
                        key: ValueKey('cancel-check-${x.id}'),
                        value: _on.contains(x.id),
                        onChanged: (v) => setState(() => v == true ? _on.add(x.id!) : _on.remove(x.id)),
                      ),
                      Expanded(
                        child: InkWell(
                          onTap: () => setState(() => _on.contains(x.id) ? _on.remove(x.id) : _on.add(x.id!)),
                          child: Text(
                              '${x.productCode ?? x.janCode ?? '—'}  ${x.name ?? ''}\n'
                              '${l.crLine(x.confirmed!, x.delivered ?? 0, x.confirmed! - (x.delivered ?? 0))}'
                              '${(x.delivered ?? 0) == 0 ? '  [${l.cnWhole}]' : ''}',
                              style: t.textTheme.bodySmall?.copyWith(color: _on.contains(x.id) ? null : t.colorScheme.onSurfaceVariant)),
                        ),
                      ),
                      SizedBox(
                        width: 100,
                        child: TextField(
                          key: ValueKey('cancel-qty-${x.id}'),
                          controller: _qty[x.id],
                          enabled: _on.contains(x.id),
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(labelText: l.crQty, border: const OutlineInputBorder(), isDense: true),
                        ),
                      ),
                    ]),
                  ),
              ]),
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            key: const ValueKey('cancel-note'),
            controller: _note,
            decoration: InputDecoration(labelText: l.crNote, border: const OutlineInputBorder(), isDense: true),
          ),
        ]),
      ),
      actions: [
        TextButton(onPressed: _busy ? null : () => Navigator.of(context).pop(), child: Text(l.pcCancel)),
        FilledButton(
          key: const ValueKey('cancel-go'),
          onPressed: _busy || _on.isEmpty ? null : _go,
          child: Text(many ? l.crCancelPicked(_on.length) : l.crCancelBtn),
        ),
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
  final paths = [for (final f in pcBundlePlan(l, o).files) f.storagePath];
  final labels = await repo.fileLabels(paths);
  final (zip, files, missing) = await pcBundleZip(
    l,
    o,
    (path) async => switch (await repo.fileBytes(path)) {
      ApiSuccess(:final data) => data,
      _ => null,
    },
    changes is ApiSuccess<List<Map<String, dynamic>>> ? changes.data : const [],
    labels: labels is ApiSuccess<Map<String, String>> ? labels.data : const {},
  );
  await saveBytes('${o.orderNo}_${l.tbButton}.zip', zip);
  if (context.mounted) pcToast(context, missing == 0 ? l.tbDone(files) : l.tbDoneMissing(files, missing));
}


/// How many days after the order date (発注日) a product is due, and how
/// many days before that it turns red — a system administrator's settings
/// (0271; 35 and 7 at first).
final pcSettingsProvider = FutureProvider<(int, int)>((ref) async {
  final r = await ref.watch(procurementRepositoryProvider).settings();
  return r.when(success: (d) => d, failure: (_) => (35, 7));
});

/// The first wish of a supplier's products (0285): the order's 注文日, else
/// the case's, else its 正式発注's day — what the 期日 is counted from.
DateTime? pcFirstWish(PcOrder? o, PcCase c) => o?.wishDate ?? c.wishDate ?? pcOrderedOn(c, null);

/// Whether what is still not delivered of [c] is past our day to ask the
/// supplier (when the rest comes is not known); null when there is no day to
/// count from.
bool? pcPastDue(PcOrder? o, PcCase c, int days, {DateTime? today}) {
  final w = pcFirstWish(o, c);
  if (w == null) return null;
  final now = today ?? DateTime.now();
  return !DateTime(now.year, now.month, now.day).isBefore(pcDueOf(w, days));
}

/// The day to ask by about a product ordered on [orderedOn], [days] after it.
DateTime pcDueOf(DateTime orderedOn, [int days = 35]) => DateTime(orderedOn.year, orderedOn.month, orderedOn.day + days);

/// 発注日 of a case: its 正式発注's day; before it, its 作成日 ([made]).
DateTime? pcOrderedOn(PcCase c, DateTime? made) {
  final confirms = [for (final s in c.steps) if (s.kind == PcStepKind.confirm && !s.skipped) s.at.toLocal()];
  if (confirms.isEmpty) return made;
  confirms.sort();
  final d = confirms.last;
  return DateTime(d.year, d.month, d.day);
}

/// 確認の目安日 12/01（あと 3 日）: red from [warn] days before it, bold once past.
TextSpan pcDueSpan(BuildContext context, DateTime due, {DateTime? today, int warn = 7}) {
  final l = AppLocalizations.of(context);
  final t = Theme.of(context);
  final now = today ?? DateTime.now();
  final d = DateTime(due.year, due.month, due.day).difference(DateTime(now.year, now.month, now.day)).inDays;
  final when = d > 0 ? l.unDaysLeft(d) : (d == 0 ? l.unDueToday : l.unDaysOver(-d));
  return TextSpan(
    text: '${l.unDue(fmtDay(due))}（$when）',
    style: t.textTheme.bodySmall?.copyWith(color: d <= warn ? t.colorScheme.error : null, fontWeight: d < 0 ? FontWeight.w700 : null),
  );
}

/// What did not come cancelled for one supplier's case: the counts asked
/// for (each its rest at first), then a キャンセルのご連絡 made, downloaded and
/// kept with the case (0267). Whether something was cancelled.
Future<bool> pcCancelFlow(BuildContext context, WidgetRef ref, PcCase c, List<PcLine> lines,
    {String? orderNo, bool pastDue = false}) async {
  final l = AppLocalizations.of(context);
  final done = await showDialog<_Cancelled>(context: context, builder: (_) => _CancelDialog(c, lines, pastDue: pastDue));
  if (done == null || done.items.isEmpty || !context.mounted) return false;
  pcToast(context, l.crDone(done.items.length));
  final bytes = buildCancelNoticeXlsx(l, c, done.items, orderNo: orderNo, reason: done.note);
  await pcKeepDoc(context, ref.read(procurementRepositoryProvider), PcDocOwner.pcCase(c.id), 'other:cancel_notice',
      '${c.caseNo}_${l.docCancelNotice}.xlsx', bytes, title: c.supplierName);
  return true;
}

/// メモ: a word or two on the lines (what the supplier said, what was told
/// whom) — kept light (pc_alert_actions, note); most is said face to face.
/// Whether it was kept.
Future<bool> pcAskFlow(BuildContext context, WidgetRef ref, String supplier, List<PcAlert> items) async {
  final l = AppLocalizations.of(context);
  final text = await showDialog<String>(context: context, builder: (_) => _MemoDialog(supplier));
  if (text == null || text.isEmpty || !context.mounted) return false;
  final n = await pcRun(context, ref.read(procurementRepositoryProvider).alertAct(items, 'note', note: text));
  if (n == null || !context.mounted) return false;
  pcToast(context, l.unAskDone);
  return true;
}

class _MemoDialog extends StatefulWidget {
  const _MemoDialog(this.supplier);

  final String supplier;

  @override
  State<_MemoDialog> createState() => _MemoDialogState();
}

class _MemoDialogState extends State<_MemoDialog> {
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
      title: Text(l.unAskTitle(widget.supplier)),
      content: SizedBox(
        width: 420,
        child: TextField(
          key: const ValueKey('ask-note'),
          controller: _note,
          autofocus: true,
          decoration: InputDecoration(labelText: l.unAskNote, border: const OutlineInputBorder()),
          onSubmitted: (v) => Navigator.of(context).pop(v.trim()),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.pcCancel)),
        FilledButton(
          key: const ValueKey('ask-save'),
          onPressed: () => Navigator.of(context).pop(_note.text.trim()),
          child: Text(l.unAskSave),
        ),
      ],
    );
  }
}
