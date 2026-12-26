import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/ui/state_views.dart';
import '../../../core/ui/status_pill.dart';
import '../../../l10n/app_localizations.dart';
import '../../home/application/shell_state.dart';
import '../../masters/data/masters_repository.dart';
import '../data/pc_export.dart';
import '../data/procurement_repository.dart';
import '../domain/procurement.dart';
import 'delivery_diff.dart';
import 'irregular.dart';
import 'pc_ui.dart';
import 'lines_editor.dart';
import '../domain/order.dart';
import 'flow_stepper.dart';
import 'next_work.dart';
import 'pc_timeline.dart';
import '../domain/line_others.dart';
import 'line_others.dart';
import 'undelivered_screen.dart' show pcDeliverySearchProvider;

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
      data: (c) {
        nameTab(ref, AppRoutes.caseDetail(id), [c.caseNo, if (c.supplierName != null) c.supplierName!].join(' '));
        return Scaffold(
        appBar: AppBar(
          leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => context.go(c.orderId == null ? AppRoutes.orders : AppRoutes.order(c.orderId!))),
          title: Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
            Text(c.caseNo),
            if (c.supplierName != null) Text(c.supplierName!, style: Theme.of(context).textTheme.titleSmall),
            PcStatusPill(c.status),
            if (c.orderNo != null)
              ActionChip(
                key: const ValueKey('case-order-link'),
                avatar: const Icon(Icons.folder_open, size: 16),
                label: Text(c.orderNo!),
                onPressed: () => context.go(AppRoutes.order(c.orderId!)),
              ),
          ]),
          actions: [_Actions(c), const SizedBox(width: 8)],
        ),
        body: RefreshIndicator(
          onRefresh: () async => ref.invalidate(pcCaseProvider(id)),
          child: ListView(padding: const EdgeInsets.all(16), children: [
            PcSection(
              key: const ValueKey('case-flow'),
              title: l.flowCaseTitle,
              child: PcFlowStepper(
                  stages: pcCaseStages(c), now: pcNextStep(c) == null ? null : pcStageOfStep(pcNextStep(c)!)),
            ),
            const SizedBox(height: 16),
            PcCaseNextWork(c, onChanged: () => _refresh(ref, c.id)),
            const SizedBox(height: 16),
            _Header(c),
            const SizedBox(height: 16),
            PcSection(title: '${l.pcLines} (${c.lines.length})', padding: false, child: _LinesTable(c)),
            const SizedBox(height: 16),
            if (c.status.index >= PcStatus.confirmed.index || c.lines.any((x) => (x.delivered ?? 0) > 0)) ...[
              PcSection(
                key: const ValueKey('case-diff'),
                title: l.stDiffSection,
                padding: false,
                child: PcDeliveryDiff(lines: pcCaseOverview(c)),
              ),
              const SizedBox(height: 16),
            ],
            PcSection(title: l.pcTimeline, child: _Timeline(c)),
          ]),
        ),
      );
      },
    );
  }
}

void _refresh(WidgetRef ref, int id) {
  ref.invalidate(pcCaseProvider(id));
  ref.invalidate(pcOrdersProvider);
  ref.invalidate(pcOrderProvider);
  ref.invalidate(pcDashboardProvider);
  ref.invalidate(pcAlertsProvider);
  // 未納の案件 on the dashboard, 納品の確認.
  ref.invalidate(pcDeliverySearchProvider);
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
          PopupMenuItem(value: 'english', child: ListTile(leading: const Icon(Icons.translate), title: Text(l.pcFillEnglish))),
          PopupMenuItem(value: 'jans', child: ListTile(leading: const Icon(Icons.qr_code_2), title: Text(l.pcCheckJans))),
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
            await pcKeepDoc(context, repo, rights.edit ? PcDocOwner.pcCase(c.id) : null, 'order_sheet',
                '${c.caseNo}_${l.pcStepInquiry}.xlsx', buildInquiryXlsx(l, c));
            _refresh(ref, c.id);
          case 'compare':
            await pcKeepDoc(context, repo, rights.edit ? PcDocOwner.pcCase(c.id) : null, 'comparison',
                '${c.caseNo}_${l.pcComparison}.xlsx', buildComparisonXlsx(l, c));
            _refresh(ref, c.id);
          case 'english':
            final n = await pcFillEnglishNames(context, ref, c.lines);
            if (n != null) {
              _refresh(ref, c.id);
              if (context.mounted) pcToast(context, l.pcEnglishFilled(n));
            }
          case 'jans':
            // Each line's 品番 looked up again; what was found kept on the lines.
            final rows = [for (final x in c.lines) PcEditRow(x, read: x)];
            final bad = await pcFindJansWithProgress(context, repo, rows);
            final found = [for (final r in rows) if (r.found?.jan != null) r.toLine(PcStepKind.note)];
            for (final r in rows) {
              WidgetsBinding.instance.addPostFrameCallback((_) => r.dispose());
            }
            if (found.isNotEmpty && context.mounted) {
              await pcRun(context, repo.recordStep(c.id, PcStepKind.note, found, note: l.pcCheckedJansNote(found.length, bad)));
            }
            _refresh(ref, c.id);
            if (context.mounted) pcToast(context, l.pcCheckedJansNote(found.length, bad));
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
        if (c.isInvoiced || c.isPaid)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Wrap(spacing: 8, children: [
              if (c.isInvoiced) StatusPill(tone: StatusTone.info, label: l.pcInvoiced, icon: Icons.receipt_long, dense: true),
              if (c.isPaid) StatusPill(tone: StatusTone.success, label: l.pcPaid, icon: Icons.payments_outlined, dense: true),
            ]),
          ),
        Wrap(spacing: 16, runSpacing: 12, children: [
          kv(l.pcSupplier, c.supplierName ?? '—'),
          kv(l.pcWarehouse, c.warehouseName ?? '—'),
          kv(l.pcClassCode, c.classCode ?? '—'),
          kv(l.pcOrderCode, c.orderCode ?? '—'),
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

class _LinesTable extends ConsumerStatefulWidget {
  const _LinesTable(this.c);

  final PcCase c;

  @override
  ConsumerState<_LinesTable> createState() => _LinesTableState();
}

class _LinesTableState extends ConsumerState<_LinesTable> {
  final _h = ScrollController();

  @override
  void dispose() {
    _h.dispose();
    super.dispose();
  }

  Future<void> _correct(PcLine x) async {
    final ok = await showDialog<bool>(context: context, builder: (_) => LineCorrectionDialog(caseId: widget.c.id, line: x));
    if (ok == true) _refresh(ref, widget.c.id);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final c = widget.c;
    final canCorrect = ref.watch(pcRightsProvider).edit && c.status != PcStatus.closed;
    final corrected = {for (final ch in c.changes) ch.lineId};
    DataColumn col(String s, {bool n = true}) => DataColumn(label: Text(s), numeric: n);
    DataCell q(int? v) => DataCell(Text(fmtQty(v)));
    int sum(int? Function(PcLine) f) => c.lines.fold(0, (a, x) => a + (f(x) ?? 0));
    final bold = t.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700);
    DataCell b(String s) => DataCell(Text(s, style: bold));
    const blank = DataCell(SizedBox());
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (c.lines.any((x) => x.janMismatch))
        Container(
          key: const ValueKey('jan-mismatch-banner'),
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: t.colorScheme.errorContainer, borderRadius: BorderRadius.circular(8)),
          child: Row(children: [
            Icon(Icons.error_outline, color: t.colorScheme.onErrorContainer),
            const SizedBox(width: 8),
            Expanded(
              child: Text(l.pcJanMismatchBanner(c.lines.where((x) => x.janMismatch).length),
                  style: TextStyle(color: t.colorScheme.onErrorContainer)),
            ),
            if (canCorrect)
              TextButton(
                key: const ValueKey('take-all-found'),
                onPressed: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      content: Text(l.pcTakeAllFoundConfirm(c.lines.where((x) => x.janMismatch).length)),
                      actions: [
                        TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l.pcCancel)),
                        FilledButton(onPressed: () => Navigator.of(context).pop(true), child: Text(l.pcTakeAllFound)),
                      ],
                    ),
                  );
                  if (ok != true || !context.mounted) return;
                  final repo = ref.read(procurementRepositoryProvider);
                  for (final x in c.lines.where((x) => x.janMismatch && x.id != null)) {
                    await pcRun(context, repo.takeFoundJan(x.id!));
                    if (!context.mounted) return;
                  }
                  _refresh(ref, c.id);
                },
                child: Text(l.pcTakeAllFound),
              ),
          ]),
        ),
      if (canCorrect)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
          child: Text(l.pcTapToCorrect, style: t.textTheme.bodySmall),
        ),
      Scrollbar(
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
            showCheckboxColumn: false,
            columns: [
              col(l.pcColNo),
              col(l.pcColJan, n: false),
              col(l.pcColJanFound, n: false),
              col(l.pcColMaker, n: false),
              col(l.pcColProductCode, n: false),
              col(l.pcColName, n: false),
              col(l.pcColNameEn, n: false),
              col(l.pcClassCode, n: false),
              col(l.pcColWished),
              col(l.pcColAvailable, n: false),
              col(l.pcColAvailableQty),
              col(l.pcColOfferGap),
              col(l.pcColReply),
              col(l.pcColConfirmed),
              col(l.pcColUnitPrice),
              col(l.pcColDelivered),
              col(l.pcColDeliveryGap),
              col(l.pcColShipped),
              col(l.pcColStock),
            ],
            rows: [
              for (final x in c.lines)
                DataRow(
                  key: ValueKey('line-${x.id}'),
                  onSelectChanged: canCorrect ? (_) => _correct(x) : null,
                  color: x.janMismatch
                      ? WidgetStatePropertyAll(t.colorScheme.errorContainer.withValues(alpha: 0.4))
                      : (x.addedAtStep != null && x.addedAtStep != 'inquiry'
                          ? WidgetStatePropertyAll(t.colorScheme.tertiaryContainer.withValues(alpha: 0.3))
                          : null),
                  cells: [
                    DataCell(Row(mainAxisSize: MainAxisSize.min, children: [
                      Text('${x.lineNo}'),
                      if (corrected.contains(x.id))
                        Padding(
                          padding: const EdgeInsets.only(left: 4),
                          child: Tooltip(message: l.pcCorrected, child: Icon(Icons.edit_note, size: 16, color: t.colorScheme.primary)),
                        ),
                      PcOthersMark(key: ValueKey('case-others-${x.id}'), all: pcOthersOf(c, x), title: x.label),
                    ])),
                    DataCell(Row(mainAxisSize: MainAxisSize.min, children: [
                      Text(x.janCode ?? '',
                          style: x.janMismatch && x.fix == null ? TextStyle(color: t.colorScheme.error, fontWeight: FontWeight.w700) : null),
                      // 手動 (0272): settled by a person when ordered.
                      if (x.fix != null) Padding(padding: const EdgeInsets.only(left: 4), child: PcFixMark(x.fix!, key: ValueKey('case-fix-${x.id}'))),
                    ])),
                    DataCell(PcFoundJanText(x)),
                    DataCell(Text(x.maker ?? '')),
                    DataCell(Text(x.productCode ?? '')),
                    DataCell(ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 260),
                      child: Text(x.name ?? '—', maxLines: 2, overflow: TextOverflow.ellipsis),
                    )),
                    DataCell(ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 180),
                      child: Text(x.nameEn ?? '—', maxLines: 2, overflow: TextOverflow.ellipsis),
                    )),
                    DataCell(Text(x.classCode ?? c.classCode ?? '')),
                    q(x.wished),
                    DataCell(Text(pcAvailableLabel(l, x.available),
                        style: TextStyle(color: x.available == 'no' ? t.colorScheme.error : null))),
                    q(x.availableQty),
                    DataCell(GapText(x.offerGap)),
                    q(x.reply),
                    q(x.confirmed),
                    DataCell(Text(fmtPrice(x.unitPrice))),
                    // 0293: what counts here only as a guess (目星), in amber.
                    x.unsure > 0
                        ? DataCell(Text('${fmtQty(x.delivered)}（${l.rvUnsureShort(x.unsure)}）',
                            key: ValueKey('line-unsure-${x.id}'),
                            style: TextStyle(color: Colors.amber.shade800, fontWeight: FontWeight.w600)))
                        : DataCell(PcCameText(key: ValueKey('line-came-${x.id}'), promised: x.confirmed ?? x.reply, delivered: x.delivered)),
                    DataCell(GapText(x.deliveryGap)),
                    q(x.shipped),
                    DataCell(Text(fmtQty(x.stock), style: x.stock > 0 ? bold : null)),
                  ],
                ),
              DataRow(cells: [
                blank,
                blank,
                blank,
                blank,
                blank,
                b(l.pcTotal),
                blank,
                blank,
                b(fmtQty(sum((x) => x.wished))),
                blank,
                b(fmtQty(sum((x) => x.availableQty))),
                DataCell(GapText(c.lines.any((x) => x.offerGap != null) ? sum((x) => x.offerGap) : null)),
                b(fmtQty(sum((x) => x.reply))),
                b(fmtQty(sum((x) => x.confirmed))),
                blank,
                b(fmtQty(sum((x) => x.delivered))),
                DataCell(GapText(c.lines.any((x) => x.deliveryGap != null) ? sum((x) => x.deliveryGap) : null)),
                b(fmtQty(sum((x) => x.shipped))),
                b(fmtQty(sum((x) => x.stock))),
              ]),
            ],
          ),
        ),
      ),
    ]);
  }
}

class _Timeline extends StatelessWidget {
  const _Timeline(this.c);

  final PcCase c;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final events = pcCaseEvents(l, c)..sort((a, b) => a.at.compareTo(b.at));
    return PcTimeline(events);
  }
}

/// A line corrected by hand (a file read wrongly): every field, and why.
/// Kept with what it was before (修正履歴).
class LineCorrectionDialog extends ConsumerStatefulWidget {
  const LineCorrectionDialog({super.key, required this.caseId, required this.line});

  final int caseId;
  final PcLine line;

  @override
  ConsumerState<LineCorrectionDialog> createState() => _LineCorrectionDialogState();
}

class _LineCorrectionDialogState extends ConsumerState<LineCorrectionDialog> {
  late final x = widget.line;
  late final _f = <String, TextEditingController>{
    'jan': TextEditingController(text: x.janCode ?? ''),
    'maker': TextEditingController(text: x.maker ?? ''),
    'code': TextEditingController(text: x.productCode ?? ''),
    'name': TextEditingController(text: x.name ?? ''),
    'en': TextEditingController(text: x.nameEn ?? ''),
    'cls': TextEditingController(text: x.classCode ?? ''),
    'wished': TextEditingController(text: x.wished?.toString() ?? ''),
    'avq': TextEditingController(text: x.availableQty?.toString() ?? ''),
    'reply': TextEditingController(text: x.reply?.toString() ?? ''),
    'confirmed': TextEditingController(text: x.confirmed?.toString() ?? ''),
    'delivered': TextEditingController(text: x.delivered?.toString() ?? ''),
    'price': TextEditingController(text: x.unitPrice == null ? '' : '${x.unitPrice}'),
    'note': TextEditingController(text: x.note ?? ''),
    'why': TextEditingController(),
  };
  late String? _available = x.available;
  bool _remove = false;
  bool _saving = false;

  @override
  void dispose() {
    for (final c in _f.values) {
      c.dispose();
    }
    super.dispose();
  }

  String? _t(String k) => _f[k]!.text.trim().isEmpty ? null : _f[k]!.text.trim();
  int? _n(String k) => int.tryParse(_f[k]!.text.replaceAll(RegExp(r'[,，\s]'), ''));

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    Widget f(String k, String label, {double w = 200, bool n = false}) => SizedBox(
          width: w,
          child: TextField(
            key: ValueKey('fix-$k'),
            controller: _f[k],
            keyboardType: n ? TextInputType.number : null,
            decoration: InputDecoration(labelText: label, isDense: true, border: const OutlineInputBorder()),
          ),
        );
    return AlertDialog(
      title: Text(l.pcCorrectLine(x.lineNo)),
      content: SizedBox(
        width: 640,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.pcCorrectHint, style: Theme.of(context).textTheme.bodySmall),
            if (x.janFound != null) ...[
              const SizedBox(height: 8),
              Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
                Text('${l.pcColJanFound}: ${x.janFound}  (${pcJanSourceLabel(l, x.janFoundSource)})',
                    style: TextStyle(color: x.janMismatch ? Theme.of(context).colorScheme.error : null)),
                if (x.janFound != _f['jan']!.text.trim())
                  OutlinedButton.icon(
                    key: const ValueKey('fix-take-found'),
                    onPressed: () => setState(() {
                      _f['jan']!.text = x.janFound!;
                      if (_f['why']!.text.trim().isEmpty) _f['why']!.text = l.pcTookFoundJanNote;
                    }),
                    icon: const Icon(Icons.keyboard_double_arrow_left, size: 18),
                    label: Text(l.pcTakeFoundJan),
                  ),
              ]),
            ],
            const SizedBox(height: 12),
            Wrap(spacing: 10, runSpacing: 10, children: [
              f('jan', l.pcColJan, w: 180),
              f('maker', l.pcColMaker, w: 160),
              f('code', l.pcColProductCode, w: 160),
              f('name', l.pcColName, w: 320),
              f('en', l.pcColNameEn, w: 240),
              f('cls', l.pcClassCode, w: 120),
              f('wished', l.pcColWished, w: 100, n: true),
              SizedBox(
                width: 120,
                child: DropdownButtonFormField<String?>(
                  initialValue: _available,
                  isDense: true,
                  decoration: InputDecoration(labelText: l.pcColAvailable, isDense: true, border: const OutlineInputBorder()),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('—')),
                    for (final a in const ['yes', 'partial', 'no']) DropdownMenuItem(value: a, child: Text(pcAvailableLabel(l, a))),
                  ],
                  onChanged: (v) => setState(() => _available = v),
                ),
              ),
              f('avq', l.pcColAvailableQty, w: 100, n: true),
              f('reply', l.pcColReply, w: 100, n: true),
              f('confirmed', l.pcColConfirmed, w: 100, n: true),
              f('price', l.pcColUnitPrice, w: 120, n: true),
              f('delivered', l.pcColDelivered, w: 100, n: true),
              f('note', l.pcColNote, w: 320),
            ]),
            const SizedBox(height: 12),
            f('why', l.pcCorrectWhy, w: 640),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _remove,
              onChanged: x.shipped > 0 ? null : (v) => setState(() => _remove = v ?? false),
              title: Text(l.pcRemoveLine),
              controlAffinity: ListTileControlAffinity.leading,
            ),
          ]),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l.pcCancel)),
        FilledButton(
          key: const ValueKey('fix-save'),
          onPressed: _saving
              ? null
              : () async {
                  setState(() => _saving = true);
                  final line = PcLine(
                    id: x.id,
                    lineNo: x.lineNo,
                    janCode: _t('jan'),
                    maker: _t('maker'),
                    productCode: _t('code'),
                    name: _t('name'),
                    nameEn: _t('en'),
                    classCode: _t('cls')?.toUpperCase(),
                    wished: _n('wished'),
                    available: _available,
                    availableQty: _n('avq'),
                    reply: _n('reply'),
                    confirmed: _n('confirmed'),
                    delivered: _n('delivered'),
                    unitPrice: double.tryParse(_f['price']!.text.replaceAll(RegExp(r'[,，\s]'), '')),
                    note: _t('note'),
                  );
                  final ok = await pcRun(context,
                      ref.read(procurementRepositoryProvider).saveLine(widget.caseId, line, removed: _remove, changeNote: _t('why')));
                  if (!context.mounted) return;
                  setState(() => _saving = false);
                  if (ok != null) Navigator.of(context).pop(true);
                },
          child: Text(l.pcSave),
        ),
      ],
    );
  }
}

/// English general names for the lines without one (the AI), saved.
/// How many were set; null when it failed (the person is told).
Future<int?> pcFillEnglishNames(BuildContext context, WidgetRef ref, List<PcLine> lines) async {
  final want = [for (final x in lines) if (x.id != null && (x.nameEn ?? '').isEmpty) x];
  if (want.isEmpty) return 0;
  final repo = ref.read(procurementRepositoryProvider);
  final names = await pcRun(context, repo.englishNames([for (final x in want) [x.maker, x.name ?? x.label].whereType<String>().join(' ')]));
  if (names == null || !context.mounted) return null;
  final set = {for (var i = 0; i < want.length; i++) if (names[i] != null) want[i].id!: names[i]};
  if (set.isEmpty) return 0;
  return pcRun(context, repo.setNamesEn(set));
}

class _EditHeaderDialog extends ConsumerStatefulWidget {
  const _EditHeaderDialog(this.c);

  final PcCase c;

  @override
  ConsumerState<_EditHeaderDialog> createState() => _EditHeaderDialogState();
}

class _EditHeaderDialogState extends ConsumerState<_EditHeaderDialog> {
  late final _cls = TextEditingController(text: widget.c.classCode ?? '');
  late final _oc = TextEditingController(text: widget.c.orderCode ?? '');
  late final _title = TextEditingController(text: widget.c.title ?? '');
  late final _note = TextEditingController(text: widget.c.note ?? '');
  late int? _warehouseId = widget.c.warehouseId;
  late int? _supplierId = widget.c.supplierId;
  late DateTime? _wish = widget.c.wishDate;

  @override
  void dispose() {
    _cls.dispose();
    _oc.dispose();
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
          TextField(
            key: const ValueKey('edit-order-code'),
            controller: _oc,
            decoration: InputDecoration(labelText: l.pcOrderCode, helperText: l.pcOrderCodeHelp, helperMaxLines: 2),
          ),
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
            // 注番 (0296): kept apart from the header.
            final oc = _oc.text.trim().toUpperCase();
            if (ok != null && oc != (widget.c.orderCode ?? '') && context.mounted) {
              await pcRun(context, ref.read(procurementRepositoryProvider).setCaseOrderCode(widget.c.id, oc));
            }
            if (ok != null && context.mounted) Navigator.of(context).pop(true);
          },
          child: Text(l.pcSave),
        ),
      ],
    );
  }
}
