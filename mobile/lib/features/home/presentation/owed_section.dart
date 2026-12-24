import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../l10n/app_localizations.dart';
import '../../procurement/domain/procurement.dart';
import '../../procurement/presentation/order_complete.dart';
import '../../procurement/presentation/pc_ui.dart';
import '../../procurement/presentation/undelivered_screen.dart';

/// One case with products still to come (未納の案件).
class OwedCase {
  OwedCase(this.lines);

  final List<PcUndeliveredLine> lines;

  PcUndeliveredLine get first => lines.first;
  int get rest => lines.fold(0, (a, x) => a + x.rest);

  /// Our own day to ask the supplier by has come.
  bool get past {
    final now = DateTime.now();
    return first.due != null && !DateTime(now.year, now.month, now.day).isBefore(first.due!);
  }
}

/// The cases with products still to come, the day to ask by soonest first
/// (as the database gives them, 0316).
final pcOwedCasesProvider = Provider.autoDispose<AsyncValue<List<OwedCase>>>((ref) {
  return ref.watch(pcDeliverySearchProvider((q: '', filter: PcDeliveryFilter.open))).whenData((d) {
    final by = <int, List<PcUndeliveredLine>>{};
    for (final x in d.rows) {
      by.putIfAbsent(x.caseId, () => []).add(x);
    }
    return [for (final g in by.values) OwedCase(g)];
  });
});

/// 未納の案件 on the dashboard: one line a case — who, which order, what is
/// left and by when to ask — opening its products on 納品の確認. No day of
/// arrival is given: it is not known.
class OwedSection extends ConsumerWidget {
  const OwedSection({super.key});

  static const _most = 5;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final (_, warn) = ref.watch(pcSettingsProvider).valueOrNull ?? (35, 7);
    final got = ref.watch(pcOwedCasesProvider);
    final list = got.valueOrNull;
    if (list == null) {
      return got.hasError ? Text('${got.error}') : const SizedBox(height: 48, child: Center(child: LinearProgressIndicator()));
    }
    if (list.isEmpty) {
      return Row(key: const ValueKey('owed-none'), children: [
        Icon(Icons.check_circle_outline, color: t.colorScheme.primary),
        const SizedBox(width: 8),
        Expanded(child: Text(l.hoOwedNone)),
      ]);
    }
    final late = list.where((x) => x.past).length;
    return PcSection(
      key: const ValueKey('owed-section'),
      title: l.hoOwedTitle('${list.length}'),
      foldKey: 'home-owed',
      padding: false,
      trailing: Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
        if (late > 0)
          Text(l.hoOwedPast('$late'), style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.error, fontWeight: FontWeight.w700)),
        TextButton(key: const ValueKey('owed-all'), onPressed: () => context.go(AppRoutes.undelivered), child: Text(l.hoOwedAll)),
      ]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (final x in list.take(_most)) _OwedRow(x, warn: warn),
        if (list.length > _most)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
                key: const ValueKey('owed-more'),
                onPressed: () => context.go(AppRoutes.undelivered),
                child: Text(l.hoOwedCases('${list.length - _most}'))),
          ),
        const SizedBox(height: 4),
      ]),
    );
  }
}

class _OwedRow extends StatelessWidget {
  const _OwedRow(this.x, {required this.warn});

  final OwedCase x;
  final int warn;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final f = x.first;
    final ink = x.past ? t.colorScheme.error : Colors.amber.shade800;
    // Which products, with what is left of each.
    final what = [
      for (final e in x.lines.take(3)) '${e.line.productCode ?? e.line.label} ${fmtQty(e.rest)}',
      if (x.lines.length > 3) l.hoOwedMore('${x.lines.length - 3}'),
    ].join('、');
    final who = Text([f.supplierName ?? f.caseNo, if (f.orderNo != null) f.orderNo!].join(' · '),
        maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700));
    final left = Text(l.fdItems('${x.lines.length}', fmtQty(x.rest)), style: TextStyle(color: ink, fontWeight: FontWeight.w700));
    final due = f.due == null ? const SizedBox() : Text.rich(pcDueSpan(context, f.due!, warn: warn));
    final goods = Text(what,
        maxLines: 1, overflow: TextOverflow.ellipsis, style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant));
    return InkWell(
      key: ValueKey('owed-${f.caseId}'),
      onTap: () => context.go(AppRoutes.undeliveredFor(f.orderNo ?? f.caseNo, show: 'open')),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(border: Border(top: BorderSide(color: t.colorScheme.outlineVariant, width: 0.5))),
        child: LayoutBuilder(
          builder: (context, box) => Row(children: [
            Icon(Icons.hourglass_bottom, size: 18, color: ink),
            const SizedBox(width: 10),
            if (box.maxWidth >= 860) ...[
              Expanded(flex: 3, child: who),
              const SizedBox(width: 12),
              SizedBox(width: 160, child: left),
              Expanded(flex: 4, child: goods),
              const SizedBox(width: 12),
              SizedBox(width: 270, child: due),
            ] else
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [who, left, goods, due])),
            Icon(Icons.chevron_right, size: 20, color: t.colorScheme.onSurfaceVariant),
          ]),
        ),
      ),
    );
  }
}
