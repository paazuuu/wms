import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/ui/state_views.dart';
import '../../../core/ui/status_pill.dart';
import '../../../l10n/app_localizations.dart';
import '../data/procurement_repository.dart';
import '../domain/procurement.dart';
import 'pc_ui.dart';

/// The 仕入れ案件: filtered by where they stand, the 識別コード, the days
/// goods came in (納品日 from–to) and a word (案件番号, 仕入先, JAN, 品番, 品名).
class CasesScreen extends ConsumerStatefulWidget {
  const CasesScreen({super.key});

  @override
  ConsumerState<CasesScreen> createState() => _CasesScreenState();
}

class _CasesScreenState extends ConsumerState<CasesScreen> {
  PcFilter _f = const PcFilter();
  final _q = TextEditingController();
  final _cls = TextEditingController();

  @override
  void dispose() {
    _q.dispose();
    _cls.dispose();
    super.dispose();
  }

  void _apply({String? status, bool keepStatus = true, DateTime? from, DateTime? to, bool clearDates = false}) => setState(() {
        _f = PcFilter(
          status: keepStatus ? _f.status : status,
          classCode: _cls.text.trim().isEmpty ? null : _cls.text.trim().toUpperCase(),
          q: _q.text.trim().isEmpty ? null : _q.text.trim(),
          deliveredFrom: clearDates ? null : (from ?? _f.deliveredFrom),
          deliveredTo: clearDates ? null : (to ?? _f.deliveredTo),
        );
      });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final list = ref.watch(pcCasesProvider(_f));
    final rights = ref.watch(pcRightsProvider);
    final statuses = <(String?, String)>[
      ('open', l.pcFilterOpen),
      (null, l.pcFilterAll),
      for (final s in PcStatus.values) (s.name, pcStatusLabel(l, s)),
    ];
    return Scaffold(
      floatingActionButton: rights.edit
          ? FloatingActionButton.extended(
              key: const ValueKey('case-new'),
              onPressed: () => context.go(AppRoutes.caseNew),
              icon: const Icon(Icons.add),
              label: Text(l.pcNewInquiry),
            )
          : null,
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(l.pcNavCases, style: Theme.of(context).textTheme.headlineSmall),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
            SizedBox(
              width: 260,
              child: TextField(
                key: const ValueKey('cases-q'),
                controller: _q,
                decoration: InputDecoration(
                    isDense: true, prefixIcon: const Icon(Icons.search), hintText: l.pcSearchHint, border: const OutlineInputBorder()),
                onSubmitted: (_) => _apply(),
              ),
            ),
            SizedBox(
              width: 150,
              child: TextField(
                key: const ValueKey('cases-class'),
                controller: _cls,
                decoration: InputDecoration(isDense: true, labelText: l.pcClassCode, border: const OutlineInputBorder()),
                onSubmitted: (_) => _apply(),
              ),
            ),
            DropdownButton<String?>(
              value: _f.status,
              items: [for (final (v, t) in statuses) DropdownMenuItem(value: v, child: Text(t))],
              onChanged: (v) => _apply(status: v, keepStatus: false),
            ),
            OutlinedButton.icon(
              icon: const Icon(Icons.event, size: 18),
              label: Text(_f.deliveredFrom == null && _f.deliveredTo == null
                  ? l.pcDeliveredRange
                  : '${l.pcDeliveredRange} ${fmtDay(_f.deliveredFrom)} – ${fmtDay(_f.deliveredTo)}'),
              onPressed: () async {
                final now = DateTime.now();
                final r = await showDateRangePicker(
                  context: context,
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                  initialDateRange: _f.deliveredFrom == null
                      ? DateTimeRange(start: DateTime(now.year, now.month), end: now)
                      : DateTimeRange(start: _f.deliveredFrom!, end: _f.deliveredTo ?? _f.deliveredFrom!),
                );
                if (r != null) _apply(from: r.start, to: r.end);
              },
            ),
            if (_f.deliveredFrom != null)
              IconButton(tooltip: l.pcClearDates, icon: const Icon(Icons.clear), onPressed: () => _apply(clearDates: true)),
            FilledButton.tonal(onPressed: _apply, child: Text(l.search)),
          ]),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: list.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => ErrorStateView(message: '$e', onRetry: () => ref.invalidate(pcCasesProvider(_f))),
            data: (cases) => cases.isEmpty
                ? EmptyStateView(icon: Icons.request_quote_outlined, title: l.pcNoCases)
                : RefreshIndicator(
                    onRefresh: () async => ref.invalidate(pcCasesProvider(_f)),
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(8, 0, 8, 96),
                      itemCount: cases.length + 1,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (_, i) => i == 0 ? _ListHead(cases, filter: _f) : _CaseTile(cases[i - 1]),
                    ),
                  ),
          ),
        ),
      ]),
    );
  }
}

/// How many are shown, and — when they are picked by the day goods came
/// in or by 識別コード — a re-order of them all (one new inquiry per case,
/// each with what came in).
class _ListHead extends ConsumerWidget {
  const _ListHead(this.cases, {required this.filter});

  final List<PcCase> cases;
  final PcFilter filter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final picked = filter.deliveredFrom != null || filter.classCode != null;
    final rights = ref.watch(pcRightsProvider);
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
      child: Wrap(spacing: 12, crossAxisAlignment: WrapCrossAlignment.center, children: [
        Text(l.pcCasesShown(cases.length), style: Theme.of(context).textTheme.bodySmall),
        if (picked && rights.edit)
          OutlinedButton.icon(
            key: const ValueKey('cases-reorder'),
            onPressed: () async {
              final day = await pickDay(context, DateTime.now());
              if (day == null || !context.mounted) return;
              final ok = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  content: Text(l.pcReorderAllConfirm(cases.length, fmtDay(day))),
                  actions: [
                    TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l.pcCancel)),
                    FilledButton(onPressed: () => Navigator.of(context).pop(true), child: Text(l.pcReorder)),
                  ],
                ),
              );
              if (ok != true || !context.mounted) return;
              final repo = ref.read(procurementRepositoryProvider);
              var n = 0;
              for (final c in cases) {
                final id = await pcRun(context, repo.reorder(c.id, wishDate: day));
                if (id != null) n++;
                if (!context.mounted) return;
              }
              ref.invalidate(pcCasesProvider);
              ref.invalidate(pcDashboardProvider);
              pcToast(context, l.pcReorderedN(n));
            },
            icon: const Icon(Icons.replay),
            label: Text(l.pcReorderAll(cases.length)),
          ),
      ]),
    );
  }
}

class _CaseTile extends StatelessWidget {
  const _CaseTile(this.c);

  final PcCase c;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final gap = c.availableTotal == null || c.wishedTotal == null ? null : c.availableTotal! - c.wishedTotal!;
    return ListTile(
      key: ValueKey('case-${c.id}'),
      onTap: () => context.go(AppRoutes.caseDetail(c.id)),
      title: Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
        Text(c.caseNo, style: const TextStyle(fontWeight: FontWeight.w700)),
        PcStatusPill(c.status),
        if (c.paid)
          StatusPill(tone: StatusTone.success, label: l.pcPaid, dense: true)
        else if (c.invoiced)
          StatusPill(tone: StatusTone.info, label: l.pcInvoiced, dense: true),
        if (c.classCode != null) Chip(label: Text(c.classCode!), visualDensity: VisualDensity.compact),
        Text(c.supplierName ?? '—'),
        if (c.title != null) Text(c.title!, style: t.textTheme.bodySmall),
      ]),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Wrap(spacing: 14, runSpacing: 2, children: [
          Text(l.pcWishDateShort(fmtDay(c.wishDate))),
          if (c.days != null) Text(l.pcDaysSince(c.days!)),
          Text(l.pcLinesCount(c.lineCount)),
          Text('${l.pcColWished} ${fmtQty(c.wishedTotal)}'),
          Row(mainAxisSize: MainAxisSize.min, children: [
            Text('${l.pcColAvailableQty} ${fmtQty(c.availableTotal)} '),
            if (gap != null) GapText(gap),
          ]),
          Text('${l.pcColConfirmed} ${fmtQty(c.confirmedTotal)}'),
          Text('${l.pcColDelivered} ${fmtQty(c.deliveredTotal)}'),
          Text('${l.pcColShipped} ${fmtQty(c.shippedTotal)}'),
          if (c.deliveredOn != null) Text(l.pcDeliveredOn(fmtDay(c.deliveredOn))),
          if (c.warehouseName != null) Text(c.warehouseName!),
        ]),
      ),
      trailing: const Icon(Icons.chevron_right),
    );
  }
}
