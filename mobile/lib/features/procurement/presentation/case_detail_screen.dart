import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/export/save_bytes.dart';
import '../../../core/router/app_router.dart';
import '../../../core/ui/state_views.dart';
import '../../../l10n/app_localizations.dart';
import '../../masters/data/masters_repository.dart';
import '../data/pc_export.dart';
import '../data/procurement_repository.dart';
import '../domain/procurement.dart';
import 'pc_ui.dart';
import 'step_screen.dart';

/// One case: who and what, each step on a line of time (with the file it
/// came in), and every line's counts side by side — 希望 against what the
/// supplier can give, what was settled against what came, what left and
/// what this order still holds.
class CaseDetailScreen extends ConsumerWidget {
  const CaseDetailScreen({super.key, required this.id});

  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = ref.watch(pcCaseProvider(id));
    return c.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => ErrorStateView(message: '$e', onRetry: () => ref.invalidate(pcCaseProvider(id))),
      data: (c) => Scaffold(
        appBar: AppBar(
          leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => context.go(AppRoutes.cases)),
          title: Row(children: [Text(c.caseNo), const SizedBox(width: 8), PcStatusPill(c.status)]),
          actions: [_Actions(c), const SizedBox(width: 8)],
        ),
        body: RefreshIndicator(
          onRefresh: () async => ref.invalidate(pcCaseProvider(id)),
          child: ListView(padding: const EdgeInsets.all(16), children: [
            _Header(c),
            const SizedBox(height: 16),
            _StepButtons(c),
            const SizedBox(height: 16),
            PcSection(title: '${l.pcLines} (${c.lines.length})', padding: false, child: _LinesTable(c)),
            const SizedBox(height: 16),
            PcSection(title: l.pcTimeline, child: _Timeline(c)),
          ]),
        ),
      ),
    );
  }
}

void _refresh(WidgetRef ref, int id) {
  ref.invalidate(pcCaseProvider(id));
  ref.invalidate(pcCasesProvider);
  ref.invalidate(pcDashboardProvider);
  ref.invalidate(pcAlertsProvider);
}

class _Actions extends ConsumerWidget {
  const _Actions(this.c);

  final PcCase c;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final rights = ref.watch(pcRightsProvider);
    final repo = ref.read(procurementRepositoryProvider);
    return PopupMenuButton<String>(
      key: const ValueKey('case-actions'),
      icon: const Icon(Icons.more_vert),
      itemBuilder: (_) => [
        PopupMenuItem(value: 'inquiry', child: ListTile(leading: const Icon(Icons.outgoing_mail), title: Text(l.pcExportInquiry))),
        PopupMenuItem(value: 'compare', child: ListTile(leading: const Icon(Icons.table_view), title: Text(l.pcExportComparison))),
        if (rights.edit) ...[
          PopupMenuItem(value: 'edit', child: ListTile(leading: const Icon(Icons.edit_outlined), title: Text(l.pcEditHeader))),
          PopupMenuItem(value: 'reorder', child: ListTile(leading: const Icon(Icons.replay), title: Text(l.pcReorder))),
          PopupMenuItem(
            value: 'close',
            child: ListTile(
              leading: Icon(c.status == PcStatus.closed ? Icons.lock_open : Icons.lock_outline),
              title: Text(c.status == PcStatus.closed ? l.pcReopen : l.pcClose),
            ),
          ),
        ],
      ],
      onSelected: (v) async {
        switch (v) {
          case 'inquiry':
            await saveBytes('${c.caseNo}_${l.pcStepInquiry}.xlsx', buildInquiryXlsx(l, c));
          case 'compare':
            await saveBytes('${c.caseNo}_${l.pcComparison}.xlsx', buildComparisonXlsx(l, c));
          case 'edit':
            final ok = await showDialog<bool>(context: context, builder: (_) => _EditHeaderDialog(c));
            if (ok == true) _refresh(ref, c.id);
          case 'reorder':
            final day = await pickDay(context, DateTime.now());
            if (day == null || !context.mounted) return;
            final id = await pcRun(context, repo.reorder(c.id, wishDate: day));
            if (id != null && context.mounted) {
              _refresh(ref, c.id);
              context.go(AppRoutes.caseDetail(id));
            }
          case 'close':
            final ok = await pcRun(context, repo.setClosed(c.id, c.status != PcStatus.closed));
            if (ok != null) _refresh(ref, c.id);
        }
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.c);

  final PcCase c;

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
    final days = c.wishDate == null ? null : DateTime.now().difference(c.wishDate!).inDays;
    return PcSection(
      title: c.title ?? l.pcCaseHeader,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Wrap(spacing: 16, runSpacing: 12, children: [
          kv(l.pcSupplier, c.supplierName ?? '—'),
          kv(l.pcWarehouse, c.warehouseName ?? '—'),
          kv(l.pcClassCode, c.classCode ?? '—'),
          kv(l.pcWishDate, '${fmtDay(c.wishDate)}${days == null ? '' : '  (${l.pcDaysSince(days)})'}'),
        ]),
        if (c.sourceCaseNo != null) ...[
          const SizedBox(height: 8),
          InkWell(
            onTap: c.sourceCaseId == null ? null : () => context.go(AppRoutes.caseDetail(c.sourceCaseId!)),
            child: Text(l.pcReorderOf(c.sourceCaseNo!), style: TextStyle(color: t.colorScheme.primary)),
          ),
        ],
        if (c.note != null) ...[const SizedBox(height: 8), Text(c.note!)],
      ]),
    );
  }
}

class _StepButtons extends ConsumerWidget {
  const _StepButtons(this.c);

  final PcCase c;

  PcStepKind get _next => switch (c.status) {
        PcStatus.inquiry => PcStepKind.answer,
        PcStatus.answered => PcStepKind.reply,
        PcStatus.replied => PcStepKind.confirm,
        _ => PcStepKind.delivery,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final rights = ref.watch(pcRightsProvider);
    if (c.status == PcStatus.closed) return Text(l.pcClosedHint);
    Future<void> open(PcStepKind k) async {
      final ok = await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => StepScreen(pcCase: c, kind: k)));
      if (ok == true) _refresh(ref, c.id);
    }

    final kinds = [
      if (rights.edit) ...[PcStepKind.answer, PcStepKind.reply, PcStepKind.confirm],
      if (rights.receive) PcStepKind.delivery,
      if (rights.edit) PcStepKind.note,
    ];
    return Wrap(spacing: 8, runSpacing: 8, children: [
      for (final k in kinds)
        k == _next
            ? FilledButton.icon(
                key: ValueKey('step-${k.name}'),
                onPressed: () => open(k),
                icon: Icon(pcStepIcon(k)),
                label: Text(l.pcRecordStep(pcStepLabel(l, k))),
              )
            : OutlinedButton.icon(
                key: ValueKey('step-${k.name}'),
                onPressed: () => open(k),
                icon: Icon(pcStepIcon(k)),
                label: Text(l.pcRecordStep(pcStepLabel(l, k))),
              ),
    ]);
  }
}

class _LinesTable extends StatefulWidget {
  const _LinesTable(this.c);

  final PcCase c;

  @override
  State<_LinesTable> createState() => _LinesTableState();
}

class _LinesTableState extends State<_LinesTable> {
  final _h = ScrollController();

  @override
  void dispose() {
    _h.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final c = widget.c;
    DataColumn col(String s, {bool n = true}) => DataColumn(label: Text(s), numeric: n);
    DataCell q(int? v) => DataCell(Text(fmtQty(v)));
    int sum(int? Function(PcLine) f) => c.lines.fold(0, (a, x) => a + (f(x) ?? 0));
    final bold = t.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700);
    DataCell b(String s) => DataCell(Text(s, style: bold));
    return Scrollbar(
      controller: _h,
      thumbVisibility: true,
      child: SingleChildScrollView(
        controller: _h,
        scrollDirection: Axis.horizontal,
        child: DataTable(
          key: const ValueKey('case-lines'),
          headingRowHeight: 40,
          dataRowMinHeight: 36,
          dataRowMaxHeight: 52,
          columnSpacing: 18,
          columns: [
            col(l.pcColNo),
            col(l.pcColJan, n: false),
            col(l.pcColMaker, n: false),
            col(l.pcColProductCode, n: false),
            col(l.pcColName, n: false),
            col(l.pcClassCode, n: false),
            col(l.pcColWished),
            col(l.pcColAvailable, n: false),
            col(l.pcColAvailableQty),
            col(l.pcColOfferGap),
            col(l.pcColReply),
            col(l.pcColConfirmed),
            col(l.pcColDelivered),
            col(l.pcColDeliveryGap),
            col(l.pcColShipped),
            col(l.pcColStock),
          ],
          rows: [
            for (final x in c.lines)
              DataRow(
                color: x.addedAtStep != null && x.addedAtStep != 'inquiry'
                    ? WidgetStatePropertyAll(t.colorScheme.tertiaryContainer.withValues(alpha: 0.3))
                    : null,
                cells: [
                  DataCell(Text('${x.lineNo}')),
                  DataCell(Text(x.janCode ?? '')),
                  DataCell(Text(x.maker ?? '')),
                  DataCell(Text(x.productCode ?? '')),
                  DataCell(ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 260),
                    child: Text(x.name ?? '—', maxLines: 2, overflow: TextOverflow.ellipsis),
                  )),
                  DataCell(Text(x.classCode ?? c.classCode ?? '')),
                  q(x.wished),
                  DataCell(Text(pcAvailableLabel(l, x.available),
                      style: TextStyle(color: x.available == 'no' ? t.colorScheme.error : null))),
                  q(x.availableQty),
                  DataCell(GapText(x.offerGap)),
                  q(x.reply),
                  q(x.confirmed),
                  q(x.delivered),
                  DataCell(GapText(x.deliveryGap)),
                  q(x.shipped),
                  DataCell(Text(fmtQty(x.stock), style: x.stock > 0 ? bold : null)),
                ],
              ),
            DataRow(cells: [
              const DataCell(SizedBox()),
              const DataCell(SizedBox()),
              const DataCell(SizedBox()),
              const DataCell(SizedBox()),
              b(l.pcTotal),
              const DataCell(SizedBox()),
              b(fmtQty(sum((x) => x.wished))),
              const DataCell(SizedBox()),
              b(fmtQty(sum((x) => x.availableQty))),
              DataCell(GapText(c.lines.any((x) => x.offerGap != null) ? sum((x) => x.offerGap) : null)),
              b(fmtQty(sum((x) => x.reply))),
              b(fmtQty(sum((x) => x.confirmed))),
              b(fmtQty(sum((x) => x.delivered))),
              DataCell(GapText(c.lines.any((x) => x.deliveryGap != null) ? sum((x) => x.deliveryGap) : null)),
              b(fmtQty(sum((x) => x.shipped))),
              b(fmtQty(sum((x) => x.stock))),
            ]),
          ],
        ),
      ),
    );
  }
}

class _Timeline extends ConsumerWidget {
  const _Timeline(this.c);

  final PcCase c;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    if (c.steps.isEmpty) return Text(l.pcNoSteps);
    final first = c.steps.first.at;
    return Column(children: [
      for (final (i, s) in c.steps.indexed)
        IntrinsicHeight(
          key: ValueKey('step-row-${s.id}'),
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            SizedBox(
              width: 40,
              child: Column(children: [
                CircleAvatar(radius: 16, child: Icon(pcStepIcon(s.kind), size: 18)),
                if (i < c.steps.length - 1) Expanded(child: VerticalDivider(width: 2, thickness: 2, color: t.colorScheme.outlineVariant)),
              ]),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Wrap(spacing: 10, crossAxisAlignment: WrapCrossAlignment.center, children: [
                    Text(pcStepLabel(l, s.kind), style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                    Text(fmtAt(s.at)),
                    if (i > 0) Text(l.pcAfterDays(s.at.difference(first).inDays), style: t.textTheme.bodySmall),
                    if (s.by != null) Text(s.by!, style: t.textTheme.bodySmall),
                    if (s.lines > 0) Text(l.pcLinesCount(s.lines), style: t.textTheme.bodySmall),
                  ]),
                  if (s.note != null) Text(s.note!),
                  if (s.storagePath != null)
                    TextButton.icon(
                      style: TextButton.styleFrom(padding: EdgeInsets.zero, visualDensity: VisualDensity.compact),
                      onPressed: () async {
                        final b = await pcRun(context, ref.read(procurementRepositoryProvider).fileBytes(s.storagePath!));
                        if (b != null) await saveBytes(s.fileName ?? s.storagePath!.split('/').last, b);
                      },
                      icon: const Icon(Icons.attach_file, size: 16),
                      label: Text(s.fileName ?? l.pcFile),
                    )
                  else if (s.fileName != null)
                    Text(s.fileName!, style: t.textTheme.bodySmall),
                ]),
              ),
            ),
          ]),
        ),
    ]);
  }
}

class _EditHeaderDialog extends ConsumerStatefulWidget {
  const _EditHeaderDialog(this.c);

  final PcCase c;

  @override
  ConsumerState<_EditHeaderDialog> createState() => _EditHeaderDialogState();
}

class _EditHeaderDialogState extends ConsumerState<_EditHeaderDialog> {
  late final _cls = TextEditingController(text: widget.c.classCode ?? '');
  late final _title = TextEditingController(text: widget.c.title ?? '');
  late final _note = TextEditingController(text: widget.c.note ?? '');
  late int? _warehouseId = widget.c.warehouseId;
  late int? _supplierId = widget.c.supplierId;
  late DateTime? _wish = widget.c.wishDate;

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
    final suppliers = ref.watch(suppliersProvider).valueOrNull ?? const <Named>[];
    final warehouses = ref.watch(warehousesProvider).valueOrNull ?? const <Named>[];
    return AlertDialog(
      title: Text(l.pcEditHeader),
      content: SizedBox(
        width: 420,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          DropdownButtonFormField<int>(
            key: ValueKey('edit-supplier-${suppliers.length}'),
            initialValue: suppliers.any((s) => s.id == _supplierId) ? _supplierId : null,
            isExpanded: true,
            decoration: InputDecoration(labelText: l.pcSupplier),
            items: [for (final s in suppliers) DropdownMenuItem(value: s.id, child: Text(s.name, overflow: TextOverflow.ellipsis))],
            onChanged: (v) => setState(() => _supplierId = v),
          ),
          DropdownButtonFormField<int>(
            key: ValueKey('edit-warehouse-${warehouses.length}'),
            initialValue: warehouses.any((w) => w.id == _warehouseId) ? _warehouseId : null,
            isExpanded: true,
            decoration: InputDecoration(labelText: l.pcWarehouse),
            items: [for (final w in warehouses) DropdownMenuItem(value: w.id, child: Text(w.name))],
            onChanged: (v) => setState(() => _warehouseId = v),
          ),
          TextField(controller: _cls, decoration: InputDecoration(labelText: l.pcClassCode)),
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
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l.pcCancel)),
        FilledButton(
          onPressed: () async {
            final s = suppliers.where((s) => s.id == _supplierId).firstOrNull;
            final ok = await pcRun(
                context,
                ref.read(procurementRepositoryProvider).update(
                    widget.c.id,
                    PcDraft(
                      lines: const [],
                      supplierId: _supplierId,
                      supplierName: s?.name ?? widget.c.supplierName,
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
