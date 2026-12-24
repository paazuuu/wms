import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/state_views.dart';
import '../../../l10n/app_localizations.dart';
import '../../masters/data/masters_repository.dart';
import '../data/procurement_repository.dart';
import '../domain/supplier_admin.dart';
import 'pc_ui.dart';

/// The suppliers with what is theirs (0306).
final pcSupplierRowsProvider = FutureProvider.autoDispose<List<PcSupplierRow>>((ref) async =>
    (await ref.watch(procurementRepositoryProvider).supplierOverview()).when(success: (d) => d, failure: (f) => throw f.message));

/// The 統合・分離 done, newest first.
final pcSupplierChangesProvider = FutureProvider.autoDispose<List<PcSupplierChange>>((ref) async =>
    (await ref.watch(procurementRepositoryProvider).supplierHistory()).when(success: (d) => d, failure: (f) => throw f.message));

/// 仕入先 (0306): the suppliers, those registered by themselves from a file
/// marked, two made one (統合) or one made two (分離), and each undone from
/// the history.
class SuppliersScreen extends ConsumerStatefulWidget {
  const SuppliersScreen({super.key});

  @override
  ConsumerState<SuppliersScreen> createState() => _SuppliersScreenState();
}

class _SuppliersScreenState extends ConsumerState<SuppliersScreen> {
  final _q = TextEditingController();
  bool _showMerged = false;

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  void _reload() {
    ref.invalidate(pcSupplierRowsProvider);
    ref.invalidate(pcSupplierChangesProvider);
    ref.invalidate(suppliersProvider);
  }

  Future<void> _merge(PcSupplierRow from, List<PcSupplierRow> all, {int? into}) async {
    final l = AppLocalizations.of(context);
    final target = await showDialog<PcSupplierRow>(
      context: context,
      builder: (_) => _MergeDialog(from: from, choices: [for (final x in all) if (x.active && x.id != from.id) x], into: into),
    );
    if (target == null || !mounted) return;
    final id = await pcRun(context, ref.read(procurementRepositoryProvider).supplierMerge(from.id, target.id));
    if (id == null || !mounted) return;
    _reload();
    pcToast(context, l.suaMergeDone(from.name, target.name));
  }

  Future<void> _split(PcSupplierRow from, List<PcSupplierRow> all) async {
    final l = AppLocalizations.of(context);
    final repo = ref.read(procurementRepositoryProvider);
    final orders = await pcRun(context, repo.supplierOrders(from.id));
    if (orders == null || !mounted) return;
    final got = await showDialog<_SplitChoice>(
      context: context,
      builder: (_) => _SplitDialog(from: from, orders: orders, others: [for (final x in all) if (x.active && x.id != from.id) x]),
    );
    if (got == null || !mounted) return;
    final id = await pcRun(
        context,
        repo.supplierSplit(from.id,
            name: got.into == null ? got.name : null,
            intoId: got.into?.id,
            orderIds: [for (final o in got.orders) if (o.orderId != null) o.orderId!],
            caseIds: [for (final o in got.orders) if (o.orderId == null) ...o.caseIds],
            aliases: got.aliases));
    if (id == null || !mounted) return;
    _reload();
    pcToast(context, l.suaSplitDone('${got.orders.length}', got.into?.name ?? got.name));
  }

  Future<void> _regNo(PcSupplierRow r) async {
    final no = await showDialog<String>(context: context, builder: (_) => _RegNoDialog(row: r));
    if (no == null || !mounted) return;
    final ok = await pcRun(context, ref.read(procurementRepositoryProvider).supplierRegNo(r.id, no.isEmpty ? null : no));
    if (ok == null || !mounted) return;
    _reload();
    pcToast(context, AppLocalizations.of(context).pcSavedToast);
  }

  Future<void> _undo(PcSupplierChange c) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.suaUndo),
        content: Text(l.suaUndoAsk(c.split ? l.suaKindSplit : l.suaKindMerge)),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(l.pcCancel)),
          FilledButton(key: const ValueKey('sua-undo-ok'), onPressed: () => Navigator.of(ctx).pop(true), child: Text(l.suaUndo)),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final n = await pcRun(context, ref.read(procurementRepositoryProvider).supplierUndo(c.id));
    if (n == null || !mounted) return;
    _reload();
    pcToast(context, l.suaUndone);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final rights = ref.watch(pcRightsProvider);
    final rows = ref.watch(pcSupplierRowsProvider);
    final changes = ref.watch(pcSupplierChangesProvider).valueOrNull ?? const <PcSupplierChange>[];
    return Scaffold(
      appBar: AppBar(
        title: Text(l.suaTitle),
        actions: [IconButton(tooltip: l.suaReload, onPressed: _reload, icon: const Icon(Icons.refresh))],
      ),
      body: rows.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorStateView(message: '$e', onRetry: _reload),
        data: (all) {
          final q = _q.text.trim().toLowerCase();
          final shown = [
            for (final r in all)
              if ((_showMerged || r.active) &&
                  (q.isEmpty || [r.name, ...r.aliases, ...r.files].any((x) => x.toLowerCase().contains(q))))
                r
          ];
          final auto = all.where((r) => r.active && r.auto).length;
          return ListView(padding: const EdgeInsets.all(16), children: [
            Text(l.suaHelp, style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant)),
            if (!rights.edit)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(l.suaNoRight, style: TextStyle(color: Colors.amber.shade800)),
              ),
            const SizedBox(height: 12),
            Wrap(spacing: 12, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
              SizedBox(
                width: 320,
                child: TextField(
                  key: const ValueKey('sua-search'),
                  controller: _q,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                      isDense: true, prefixIcon: const Icon(Icons.search), labelText: l.suaSearch, border: const OutlineInputBorder()),
                ),
              ),
              FilterChip(
                key: const ValueKey('sua-show-merged'),
                label: Text(l.suaShowMerged),
                selected: _showMerged,
                onSelected: (v) => setState(() => _showMerged = v),
              ),
              if (auto > 0)
                Chip(
                  avatar: Icon(Icons.auto_awesome, size: 16, color: Colors.amber.shade800),
                  label: Text(l.suaAutoCount('$auto')),
                ),
            ]),
            const SizedBox(height: 12),
            if (shown.isEmpty) Padding(padding: const EdgeInsets.all(24), child: Text(l.suaEmpty)),
            for (final r in shown)
              _SupplierCard(
                key: ValueKey('sua-row-${r.id}'),
                row: r,
                canEdit: rights.edit && r.active,
                onMerge: ({int? into}) => _merge(r, all, into: into),
                onSplit: () => _split(r, all),
                onRegNo: () => _regNo(r),
              ),
            const SizedBox(height: 20),
            Text(l.suaHistory, style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            if (changes.isEmpty)
              Padding(padding: const EdgeInsets.all(8), child: Text(l.suaHistoryNone, style: t.textTheme.bodySmall)),
            for (final c in changes)
              Card(
                key: ValueKey('sua-change-${c.id}'),
                child: ListTile(
                  leading: Icon(c.split ? Icons.call_split : Icons.merge_type,
                      color: c.undoneAt != null ? t.colorScheme.onSurfaceVariant : t.colorScheme.primary),
                  title: Text(c.split ? l.suaHistSplit(c.fromName, c.intoName, '${c.cases}') : l.suaHistMerge(c.fromName, c.intoName),
                      style: c.undoneAt != null ? const TextStyle(decoration: TextDecoration.lineThrough) : null),
                  subtitle: Wrap(spacing: 12, runSpacing: 2, children: [
                    Text([fmtDay(c.at), if (c.by != null) c.by!].join(' · ')),
                    Text(l.suaMoved('${c.moved}')),
                    if (c.aliases.isNotEmpty) Text(l.suaAliasesMoved(c.aliases.join('・'))),
                    if (c.kept > 0) Text(l.suaKept('${c.kept}'), style: TextStyle(color: Colors.amber.shade800)),
                    if (c.undoneAt != null) Text(l.suaUndoneAt(fmtDay(c.undoneAt))),
                  ]),
                  trailing: rights.edit && c.undoneAt == null
                      ? OutlinedButton.icon(
                          key: ValueKey('sua-undo-${c.id}'),
                          onPressed: () => _undo(c),
                          icon: const Icon(Icons.undo, size: 18),
                          label: Text(l.suaUndo),
                        )
                      : null,
                ),
              ),
          ]);
        },
      ),
    );
  }
}

class _SupplierCard extends StatelessWidget {
  const _SupplierCard({super.key, required this.row, required this.canEdit, required this.onMerge, required this.onSplit, required this.onRegNo});

  final PcSupplierRow row;
  final bool canEdit;
  final void Function({int? into}) onMerge;
  final VoidCallback onSplit;
  final VoidCallback onRegNo;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final amber = Colors.amber.shade800;
    final r = row;
    return Card(
      shape: r.auto && r.active
          ? RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: amber.withValues(alpha: 0.7)))
          : null,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
                Text(r.name,
                    style: t.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: r.active ? null : t.colorScheme.onSurfaceVariant,
                        decoration: r.active ? null : TextDecoration.lineThrough)),
                if (r.auto)
                  Tooltip(
                    message: l.suaAutoFrom(r.autoFound ?? r.name, r.autoFile ?? '—'),
                    child: Chip(
                      key: ValueKey('sua-auto-${r.id}'),
                      visualDensity: VisualDensity.compact,
                      avatar: Icon(Icons.auto_awesome, size: 14, color: amber),
                      label: Text(l.suaAutoBadge, style: TextStyle(color: amber, fontWeight: FontWeight.w700)),
                      side: BorderSide(color: amber),
                    ),
                  ),
                if (!r.active && r.mergedIntoName != null)
                  Chip(
                    visualDensity: VisualDensity.compact,
                    avatar: const Icon(Icons.merge_type, size: 14),
                    label: Text(l.suaMergedBadge(r.mergedIntoName!)),
                  ),
              ]),
            ),
            if (canEdit)
              PopupMenuButton<String>(
                key: ValueKey('sua-menu-${r.id}'),
                tooltip: l.suaActions,
                onSelected: (v) => switch (v) {
                  'merge' => onMerge(),
                  'reg' => onRegNo(),
                  _ => onSplit(),
                },
                itemBuilder: (_) => [
                  PopupMenuItem(
                      key: ValueKey('sua-merge-${r.id}'),
                      value: 'merge',
                      child: ListTile(leading: const Icon(Icons.merge_type), title: Text(l.suaMerge))),
                  PopupMenuItem(
                      key: ValueKey('sua-split-${r.id}'),
                      value: 'split',
                      enabled: r.cases > 0 || r.aliases.isNotEmpty,
                      child: ListTile(leading: const Icon(Icons.call_split), title: Text(l.suaSplit))),
                  PopupMenuItem(
                      key: ValueKey('sua-reg-${r.id}'),
                      value: 'reg',
                      child: ListTile(leading: const Icon(Icons.badge_outlined), title: Text(l.suaRegNo))),
                ],
              ),
          ]),
          const SizedBox(height: 4),
          Text(l.suaCounts('${r.orders}', '${r.cases}', '${r.bills}'), style: t.textTheme.bodySmall),
          if ((r.regNo ?? '').isNotEmpty) Text(l.suaRegNoShow(r.regNo!), style: t.textTheme.bodySmall),
          if (r.aliases.isNotEmpty) ...[
            const SizedBox(height: 6),
            Wrap(spacing: 6, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
              Text(l.suaAliases, style: t.textTheme.labelMedium),
              for (final a in r.aliases) Chip(visualDensity: VisualDensity.compact, label: Text(a)),
            ]),
          ],
          if (r.files.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(r.files.join(' / '),
                maxLines: 2, overflow: TextOverflow.ellipsis, style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
          ],
          if (r.active && r.alike.isNotEmpty) ...[
            const SizedBox(height: 6),
            Wrap(spacing: 6, runSpacing: 4, children: [
              for (final a in r.alike)
                canEdit
                    ? ActionChip(
                        key: ValueKey('sua-alike-${r.id}-${a.id}'),
                        avatar: Icon(Icons.merge_type, size: 16, color: t.colorScheme.primary),
                        label: Text(l.suaAlikeMerge(a.name)),
                        onPressed: () => onMerge(into: a.id),
                      )
                    : Chip(label: Text(l.suaAlike(a.name))),
            ]),
          ],
        ]),
      ),
    );
  }
}

/// 統合: which supplier [from] is made part of.
/// The 登録番号 as it is on the supplier's bill: T and 13 digits, or none.
class _RegNoDialog extends StatefulWidget {
  const _RegNoDialog({required this.row});

  final PcSupplierRow row;

  @override
  State<_RegNoDialog> createState() => _RegNoDialogState();
}

class _RegNoDialogState extends State<_RegNoDialog> {
  late final _no = TextEditingController(text: widget.row.regNo);

  @override
  void dispose() {
    _no.dispose();
    super.dispose();
  }

  /// Digits typed in full width count too.
  static String _digits(String s) => String.fromCharCodes([
        for (final c in s.runes)
          if (c >= 0x30 && c <= 0x39) c else if (c >= 0xFF10 && c <= 0xFF19) c - 0xFEE0,
      ]);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = _no.text.trim(), digits = _digits(text);
    final ok = text.isEmpty || digits.length == 13;
    return AlertDialog(
      title: Text(widget.row.name),
      content: TextField(
        key: const ValueKey('sua-reg-no'),
        controller: _no,
        autofocus: true,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          labelText: l.suaRegNoLabel,
          helperText: l.suaRegNoHelp,
          errorText: ok ? null : l.suaRegNoWrong,
          border: const OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.pcCancel)),
        FilledButton(
          key: const ValueKey('sua-reg-ok'),
          onPressed: ok ? () => Navigator.of(context).pop(text.isEmpty ? '' : 'T$digits') : null,
          child: Text(l.pcSave),
        ),
      ],
    );
  }
}

class _MergeDialog extends StatefulWidget {
  const _MergeDialog({required this.from, required this.choices, this.into});

  final PcSupplierRow from;
  final List<PcSupplierRow> choices;
  final int? into;

  @override
  State<_MergeDialog> createState() => _MergeDialogState();
}

class _MergeDialogState extends State<_MergeDialog> {
  late int? _into = widget.into ?? (widget.choices.length == 1 ? widget.choices.single.id : null);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final target = widget.choices.where((x) => x.id == _into).firstOrNull;
    return AlertDialog(
      title: Text(l.suaMergeTitle(widget.from.name)),
      content: SizedBox(
        width: 460,
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          DropdownButtonFormField<int>(
            key: const ValueKey('sua-merge-into'),
            initialValue: _into,
            isExpanded: true,
            decoration: InputDecoration(labelText: l.suaMergeTarget, border: const OutlineInputBorder()),
            items: [for (final x in widget.choices) DropdownMenuItem(value: x.id, child: Text(x.name, overflow: TextOverflow.ellipsis))],
            onChanged: (v) => setState(() => _into = v),
          ),
          const SizedBox(height: 12),
          if (target != null) Text(l.suaMergeAsk(widget.from.name, target.name)),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.pcCancel)),
        FilledButton.icon(
          key: const ValueKey('sua-merge-ok'),
          onPressed: target == null ? null : () => Navigator.of(context).pop(target),
          icon: const Icon(Icons.merge_type),
          label: Text(l.suaMerge),
        ),
      ],
    );
  }
}

/// What 分離 moves: the orders and short names chosen, to a new supplier
/// [name] or one there is [into].
class _SplitChoice {
  const _SplitChoice(this.orders, this.aliases, this.name, this.into);

  final List<PcSupplierOrder> orders;
  final List<String> aliases;
  final String name;
  final PcSupplierRow? into;
}

class _SplitDialog extends StatefulWidget {
  const _SplitDialog({required this.from, required this.orders, required this.others});

  final PcSupplierRow from;
  final List<PcSupplierOrder> orders;
  final List<PcSupplierRow> others;

  @override
  State<_SplitDialog> createState() => _SplitDialogState();
}

class _SplitDialogState extends State<_SplitDialog> {
  final _picked = <PcSupplierOrder>{};
  final _aliases = <String>{};
  final _name = TextEditingController();
  int? _into;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _toggle(PcSupplierOrder o, bool on) => setState(() {
        if (on) {
          _picked.add(o);
          // The name the file gave, for the new supplier, when none is put.
          final f = o.found;
          if (_name.text.trim().isEmpty && f != null && f != widget.from.name) _name.text = f;
        } else {
          _picked.remove(o);
        }
      });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final into = widget.others.where((x) => x.id == _into).firstOrNull;
    final ok = (_picked.isNotEmpty || _aliases.isNotEmpty) && (into != null || _name.text.trim().length >= 2);
    return AlertDialog(
      title: Text(l.suaSplitTitle(widget.from.name)),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.suaSplitHelp, style: t.textTheme.bodySmall),
            const SizedBox(height: 8),
            Text(l.suaSplitOrders, style: t.textTheme.labelLarge),
            for (final (i, o) in widget.orders.indexed)
              CheckboxListTile(
                key: ValueKey('sua-split-order-$i'),
                dense: true,
                value: _picked.contains(o),
                onChanged: (v) => _toggle(o, v == true),
                title: Text(o.label, maxLines: 2, overflow: TextOverflow.ellipsis),
                subtitle: Text([
                  if (o.wishDate != null) fmtDay(o.wishDate),
                  l.suaLines('${o.lines}'),
                  if (o.found != null) l.suaFoundAs(o.found!),
                ].join(' · ')),
              ),
            if (widget.from.aliases.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(l.suaSplitAliases, style: t.textTheme.labelLarge),
              Wrap(spacing: 6, children: [
                for (final a in widget.from.aliases)
                  FilterChip(
                    label: Text(a),
                    selected: _aliases.contains(a),
                    onSelected: (v) => setState(() => v ? _aliases.add(a) : _aliases.remove(a)),
                  ),
              ]),
            ],
            const SizedBox(height: 12),
            DropdownButtonFormField<int?>(
              key: const ValueKey('sua-split-into'),
              initialValue: _into,
              isExpanded: true,
              decoration: InputDecoration(labelText: l.suaSplitInto, border: const OutlineInputBorder()),
              items: [
                DropdownMenuItem<int?>(value: null, child: Text(l.suaSplitNew)),
                for (final x in widget.others) DropdownMenuItem<int?>(value: x.id, child: Text(x.name, overflow: TextOverflow.ellipsis)),
              ],
              onChanged: (v) => setState(() => _into = v),
            ),
            if (_into == null) ...[
              const SizedBox(height: 12),
              TextField(
                key: const ValueKey('sua-split-name'),
                controller: _name,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(labelText: l.suaSplitName, border: const OutlineInputBorder()),
              ),
            ],
          ]),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.pcCancel)),
        FilledButton.icon(
          key: const ValueKey('sua-split-ok'),
          onPressed: ok
              ? () => Navigator.of(context).pop(_SplitChoice(_picked.toList(), _aliases.toList(), _name.text.trim(), into))
              : null,
          icon: const Icon(Icons.call_split),
          label: Text(l.suaSplit),
        ),
      ],
    );
  }
}
