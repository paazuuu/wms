import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_result.dart';
import '../../../l10n/app_localizations.dart';
import '../data/procurement_repository.dart';
import '../domain/procurement.dart';
import 'pc_ui.dart';

/// What each supplier asks for the products a word finds (0275): the newest
/// and, when [all], every change so far (else up to 前々回).
final pcPricesProvider = FutureProvider.autoDispose.family<List<PcSupplierPrice>, (String, bool)>((ref, k) async {
  final r = await ref.watch(procurementRepositoryProvider).findPrices(k.$1, history: k.$2 ? 50 : 2);
  return switch (r) {
    ApiSuccess(:final data) => data,
    ApiFailure(:final message) => throw message,
  };
});

/// 単価・掛率: for the products [q] finds, each supplier's newest price,
/// 定価, 掛率 and 単位, with 前回・前々回 to open (0275). For 発注・税務.
class PcPricePanel extends ConsumerStatefulWidget {
  const PcPricePanel({super.key, required this.q});

  final String? q;

  @override
  ConsumerState<PcPricePanel> createState() => _PcPricePanelState();
}

class _PcPricePanelState extends ConsumerState<PcPricePanel> {
  bool _all = false;
  final _open = <int>{};

  @override
  void didUpdateWidget(PcPricePanel old) {
    super.didUpdateWidget(old);
    if (old.q != widget.q) _open.clear();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final q = widget.q?.trim();
    return PcSection(
      key: const ValueKey('kn-prices'),
      title: l.prSection,
      trailing: FilterChip(
        key: const ValueKey('pr-all'),
        label: Text(l.prAll),
        selected: _all,
        onSelected: (v) => setState(() => _all = v),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(l.prHelp, style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
        const SizedBox(height: 8),
        if (q == null || q.isEmpty)
          Text(l.prNoQuery, style: t.textTheme.bodyMedium)
        else
          ref.watch(pcPricesProvider((q, _all))).when(
                loading: () => const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator())),
                error: (e, _) => Text('$e', style: TextStyle(color: t.colorScheme.error)),
                data: (items) => items.isEmpty ? Text(l.prEmpty, key: const ValueKey('pr-empty')) : _table(context, items),
              ),
      ]),
    );
  }

  Widget _table(BuildContext context, List<PcSupplierPrice> items) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final faint = t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant);
    String when(int i) => switch (i) { 0 => l.prLatest, 1 => l.prPrev, 2 => l.prPrev2, _ => l.prOlder(i) };
    List<DataCell> priceCells(PcPricePoint p, {PcPricePoint? before, TextStyle? style}) {
      final up = before?.rate != null && p.rate != null && p.rate! > before!.rate!;
      final down = before?.rate != null && p.rate != null && p.rate! < before!.rate!;
      return [
        DataCell(Text(fmtMoney(p.unitPrice), style: style)),
        DataCell(Text(fmtMoney(p.listPrice), style: style)),
        DataCell(Row(mainAxisSize: MainAxisSize.min, children: [
          Text(pcRateText(p.rate), style: style?.copyWith(fontWeight: before == null ? null : FontWeight.w700) ??
              TextStyle(fontWeight: before == null ? null : FontWeight.w700)),
          // Dearer than before: red; cheaper: green.
          if (up) Icon(Icons.arrow_upward, size: 14, color: t.colorScheme.error),
          if (down) const Icon(Icons.arrow_downward, size: 14, color: Colors.green),
        ])),
        DataCell(Text(p.unit ?? '', style: style)),
        DataCell(Text(p.on == null ? '' : fmtDay(p.on), style: style)),
      ];
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        key: const ValueKey('pr-table'),
        headingRowHeight: 36,
        dataRowMinHeight: 36,
        dataRowMaxHeight: 52,
        columns: [
          DataColumn(label: Text(l.pcColProductCode)),
          DataColumn(label: Text(l.pcColName)),
          DataColumn(label: Text(l.prColSupplier)),
          DataColumn(label: Text(l.pcColUnitPrice), numeric: true),
          DataColumn(label: Text(l.prColList), numeric: true),
          DataColumn(label: Text(l.prColRate)),
          DataColumn(label: Text(l.prColUnit)),
          DataColumn(label: Text(l.prColOn)),
          const DataColumn(label: SizedBox()),
        ],
        rows: [
          for (final (i, x) in items.indexed) ...[
            DataRow(key: ValueKey('pr-row-$i'), cells: [
              DataCell(Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(x.code ?? '—'),
                if (x.jan != null) Text(x.jan!, style: faint),
              ])),
              DataCell(ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 220),
                  child: Text([x.maker, x.name].whereType<String>().join(' '), maxLines: 2, overflow: TextOverflow.ellipsis))),
              DataCell(Text(x.supplierName ?? '')),
              ...priceCells(x.history.isEmpty ? const PcPricePoint() : x.history.first,
                  before: x.history.length > 1 ? x.history[1] : null),
              DataCell(x.history.length > 1
                  ? TextButton(
                      key: ValueKey('pr-more-$i'),
                      onPressed: () => setState(() => _open.contains(i) ? _open.remove(i) : _open.add(i)),
                      child: Text(_open.contains(i) ? l.prHideHistory : l.prShowHistory(x.history.length - 1)),
                    )
                  : const SizedBox()),
            ]),
            if (_open.contains(i))
              for (final (k, p) in x.history.indexed.skip(1))
                DataRow(key: ValueKey('pr-row-$i-$k'), color: WidgetStatePropertyAll(t.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4)), cells: [
                  DataCell(Text(when(k), style: faint)),
                  DataCell(Text(p.fileName ?? '', style: faint, maxLines: 1, overflow: TextOverflow.ellipsis)),
                  const DataCell(SizedBox()),
                  ...priceCells(p, before: k + 1 < x.history.length ? x.history[k + 1] : null, style: faint),
                  const DataCell(SizedBox()),
                ]),
          ],
        ],
      ),
    );
  }
}

/// 0.49 → 49%, 0.511 → 51.1%; none → —.
String pcRateText(double? rate) {
  if (rate == null) return '—';
  final p = rate * 100;
  return p == p.roundToDouble() ? '${p.round()}%' : '${p.toStringAsFixed(1)}%';
}
