import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/menu_button.dart';
import '../../../core/export/xlsx.dart';
import '../../../l10n/app_localizations.dart';
import '../data/ledger.dart';
import '../data/procurement_repository.dart';
import '../domain/order.dart';
import 'order_proposal.dart';
import 'pc_ui.dart';

/// 商品台帳 (社内確認) — the order's products through every step, what does
/// not add up and what has ended nowhere; on screen, and as the Excel kept
/// in-house (never sent out).

String pcLedgerIssueText(AppLocalizations l, PcLedgerIssue i) => switch (i.kind) {
      PcLedgerIssueKind.notAsked => l.lgIsNotAsked,
      PcLedgerIssueKind.noAnswer => l.lgIsNoAnswer,
      PcLedgerIssueKind.short => l.lgIsShort(fmtQty(i.n)),
      PcLedgerIssueKind.offeredNotOrdered => l.lgIsOfferedNotOrdered(fmtQty(i.n)),
      PcLedgerIssueKind.overDelivered => l.lgIsOverDelivered(fmtQty(i.n)),
      PcLedgerIssueKind.deliveredNotOrdered => l.lgIsDeliveredNotOrdered(fmtQty(i.n)),
      PcLedgerIssueKind.overShipped => l.lgIsOverShipped(fmtQty(i.n)),
      PcLedgerIssueKind.noPrice => l.lgIsNoPrice,
      PcLedgerIssueKind.janMismatch => l.lgIsJanMismatch,
      PcLedgerIssueKind.unconfirmed => l.lgIsUnconfirmed,
    };

String pcLedgerStateText(AppLocalizations l, PcLedgerRow r) => switch (r.state) {
      PcLedgerState.asking => l.lgStAsking,
      PcLedgerState.waiting => l.lgStWaiting(fmtQty(r.owed)),
      PcLedgerState.inStock => l.lgStInStock(fmtQty(r.stock)),
      PcLedgerState.shipped => l.lgStShipped,
      PcLedgerState.cancelled => l.lgStCancelled,
      PcLedgerState.notOrdered => l.lgStNotOrdered,
      PcLedgerState.nowhere => l.lgStNowhere,
    };

String pcLedgerLevelText(AppLocalizations l, PcLedgerLevel? v) => switch (v) {
      PcLedgerLevel.red => l.lgLevelRed,
      PcLedgerLevel.yellow => l.lgLevelYellow,
      null => '',
    };

/// The file kept: 【社内確認】20261216_OD-000031_商品台帳.xlsx.
String pcLedgerFileName(AppLocalizations l, PcOrder o, [DateTime? d]) =>
    '${l.lgInternalMark}${pcDayStamp(d)}_${o.orderNo}_${l.lgFile}.xlsx';

/// The internal check document of an order is a 比較表 of its own (slot 2),
/// apart from the order's comparison of suppliers.
const pcLedgerSlot = 2;

int? _gap(int? a, int? b) => a == null || b == null ? null : a - b;

/// The ledger as Excel: 要確認 first (only what to look at, red what must be
/// put right), then every line, the totals of each step with each
/// supplier's money, and what was changed by hand.
Uint8List pcLedgerXlsx(AppLocalizations l, PcOrder o) {
  final g = pcLedger(o);
  // 要確認: one row per issue.
  final issueRows = <List<Object?>>[];
  final issueRed = <(int, int)>{}, issueYellow = <(int, int)>{};
  for (final r in g.issueRows) {
    for (final i in r.issues) {
      final at = issueRows.length;
      (i.level == PcLedgerLevel.red ? issueRed : issueYellow).add((at, 5));
      issueRows.add([
        r.line.lineNo, r.line.productCode ?? '', r.line.janCode ?? '', r.line.label, r.supplier ?? '',
        pcLedgerLevelText(l, i.level), pcLedgerIssueText(l, i), pcLedgerStateText(l, r),
      ]);
    }
  }
  // 全明細.
  final all = <List<Object?>>[];
  final red = <(int, int)>{}, yellow = <(int, int)>{};
  for (final r in g.rows) {
    final at = all.length;
    final offerGap = r.first ? _gap(r.availableQty, r.line.wished) : null;
    final orderGap = _gap(r.confirmed, r.reply ?? r.availableQty);
    if ((offerGap ?? 0) != 0) yellow.add((at, 10));
    if ((orderGap ?? 0) != 0) yellow.add((at, 13));
    for (final i in r.issues) {
      final col = switch (i.kind) {
        PcLedgerIssueKind.notAsked => 6,
        PcLedgerIssueKind.noAnswer || PcLedgerIssueKind.offeredNotOrdered => 9,
        PcLedgerIssueKind.short => 12,
        PcLedgerIssueKind.overDelivered || PcLedgerIssueKind.deliveredNotOrdered => 15,
        PcLedgerIssueKind.overShipped => 18,
        PcLedgerIssueKind.noPrice => 20,
        PcLedgerIssueKind.janMismatch || PcLedgerIssueKind.unconfirmed => 4,
      };
      (i.level == PcLedgerLevel.red ? red : yellow).add((at, col));
      (i.level == PcLedgerLevel.red ? red : yellow).add((at, 23));
    }
    all.add([
      r.line.lineNo, r.line.classCode ?? '', r.line.maker ?? '', r.line.productCode ?? '', r.line.janCode ?? '', r.line.label,
      r.supplier ?? '', r.wished, r.pcCase == null ? '' : pcAvailableLabel(l, r.available), r.availableQty, offerGap, r.reply,
      r.confirmed, orderGap, r.cancelled == 0 ? null : r.cancelled, r.delivered, r.owed == 0 ? null : r.owed,
      r.planned == 0 ? null : r.planned, r.shipped, r.stock == 0 ? null : r.stock, r.unitPrice, r.amount,
      pcLedgerStateText(l, r), r.issues.map((i) => pcLedgerIssueText(l, i)).join(' / '),
    ]);
  }
  // 合計と金額.
  final totals = <List<Object?>>[
    [l.pcColWished, g.total((r) => r.wished)],
    [l.pcColAvailableQty, g.total((r) => r.availableQty)],
    [l.pcColReply, g.total((r) => r.reply)],
    [l.pcColConfirmed, g.total((r) => r.confirmed)],
    [l.lgColCancelled, g.total((r) => r.cancelled)],
    [l.pcColDelivered, g.total((r) => r.delivered)],
    [l.lgColOwed, g.total((r) => r.owed)],
    [l.lgColPlanned, g.total((r) => r.planned)],
    [l.pcColShipped, g.total((r) => r.shipped)],
    [l.pcColStock, g.total((r) => r.stock)],
  ];
  final money = <List<Object?>>[];
  final moneyRed = <(int, int)>{}, moneyYellow = <(int, int)>{};
  for (final m in g.money) {
    final at = money.length;
    final bill = m.billMatches;
    if (bill == false) moneyYellow.add((at, 4));
    if (m.paidOff) moneyRed.add((at, 6));
    money.add([
      m.pcCase.supplierName ?? m.pcCase.caseNo, m.ordered, m.unpriced == 0 ? null : m.unpriced, m.billed,
      bill == null ? l.lgCannot : (bill ? l.lgMatch : l.lgNoMatch), m.paid,
      m.billed == null || m.paid == null ? l.lgCannot : (m.paidOff ? l.lgNoMatch : l.lgMatch),
    ]);
  }
  // 変更履歴.
  final changes = <List<Object?>>[];
  final lineOf = {for (final c in o.cases) for (final x in c.lines) x.id: (c, x)};
  for (final c in o.cases) {
    for (final ch in c.changes) {
      final x = lineOf[ch.lineId]?.$2;
      for (final f in ch.fields.entries) {
        changes.add([fmtAt(ch.at), ch.by ?? '', c.supplierName ?? c.caseNo, x?.productCode ?? '', x?.label ?? '',
          pcFieldLabel(l, f.key), f.value.$1 ?? '', f.value.$2 ?? '', ch.note ?? '']);
      }
    }
  }
  changes.sort((a, b) => '${b[0]}'.compareTo('${a[0]}'));
  final head = [
    [l.lgTitle],
    [l.pcOrderNo, o.orderNo],
    [l.lgSummary(g.products, g.closedProducts, g.red, g.yellow)],
    [l.lgHint],
    [],
  ];
  return buildXlsxBook([
    XlsxSheet(
      name: l.lgSheetIssues,
      top: head,
      headers: [l.pcColNo, l.pcColProductCode, l.pcColJan, l.pcColName, l.lgColSupplier, l.lgColLevel, l.lgColCheck, l.lgColState],
      rows: issueRows.isEmpty ? [['', '', '', l.lgAllGood]] : issueRows,
      red: issueRed,
      flagged: issueYellow,
      widths: const [6, 16, 16, 30, 16, 8, 50, 16],
    ),
    XlsxSheet(
      name: l.lgSheetAll,
      headers: [
        l.pcColNo, l.pcClassCode, l.pcColMaker, l.pcColProductCode, l.pcColJan, l.pcColName, l.lgColSupplier, l.pcColWished,
        l.pcColAvailable, l.pcColAvailableQty, l.pcColOfferGap, l.pcColReply, l.pcColConfirmed, l.pcColOrderGap,
        l.lgColCancelled, l.pcColDelivered, l.lgColOwed, l.lgColPlanned, l.pcColShipped,
        l.pcColStock, l.pcColUnitPrice, l.pcColAmount, l.lgColState, l.lgColCheck,
      ],
      rows: all,
      red: red,
      flagged: yellow,
      bottom: [
        ['', '', '', '', '', l.pcTotal, '', g.total((r) => r.wished), '', g.total((r) => r.availableQty), '', g.total((r) => r.reply),
          g.total((r) => r.confirmed), '', g.total((r) => r.cancelled), g.total((r) => r.delivered), g.total((r) => r.owed),
          g.total((r) => r.planned), g.total((r) => r.shipped), g.total((r) => r.stock), '',
          g.rows.fold<double>(0, (a, r) => a + (r.amount ?? 0))],
      ],
      widths: const [5, 6, 12, 16, 15, 28, 14, 8, 6, 9, 9, 8, 9, 9, 8, 8, 7, 9, 7, 7, 9, 11, 14, 44],
    ),
    XlsxSheet(
      name: l.lgSheetTotals,
      headers: [l.lgStage, l.lgCount],
      rows: totals,
      bottom: [
        [],
        [l.lgColSupplier, l.lgOrderedAmount, l.lgUnpriced, l.lgBilled, l.lgBillCheck, l.lgPaid, l.lgPaidCheck],
        ...money,
      ],
      widths: const [24, 18, 12, 14, 12, 14, 12],
    ),
    XlsxSheet(
      name: l.lgSheetChanges,
      headers: [l.lgChangeAt, l.lgChangeBy, l.lgColSupplier, l.pcColProductCode, l.pcColName, l.lgChangeField, l.lgChangeBefore,
        l.lgChangeAfter, l.pcColNote],
      rows: changes,
      widths: const [17, 12, 16, 16, 28, 14, 14, 14, 30],
    ),
  ]);
}

/// Saves the ledger for the person and keeps it with the order (社内確認).
Future<void> pcSaveLedger(BuildContext context, WidgetRef ref, PcOrder o) {
  final l = AppLocalizations.of(context);
  return pcKeepDoc(context, ref.read(procurementRepositoryProvider), PcDocOwner.order(o.id), 'comparison', pcLedgerFileName(l, o),
      pcLedgerXlsx(l, o),
      title: l.lgTitle, slot: pcLedgerSlot);
}

Color? _levelColor(ThemeData t, PcLedgerLevel? v) => switch (v) {
      PcLedgerLevel.red => t.colorScheme.error,
      PcLedgerLevel.yellow => pcNowColor,
      null => null,
    };

/// On the order: how many products have ended, how many rows are to be
/// put right or looked at, the first of them — and the ledger and its Excel.
class PcLedgerCard extends ConsumerWidget {
  const PcLedgerCard(this.o, {super.key});

  final PcOrder o;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final g = pcLedger(o);
    final issues = [for (final r in g.issueRows) for (final i in r.issues) (r, i)]
      ..sort((a, b) => a.$2.level.index.compareTo(b.$2.level.index));
    return PcSection(
      key: const ValueKey('order-ledger'),
      foldKey: 'order-ledger',
      open: false,
      title: l.lgTitle,
      trailing: Wrap(spacing: 4, children: [
        TextButton.icon(
          key: const ValueKey('ledger-open'),
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => PcLedgerScreen(o))),
          icon: const Icon(Icons.table_view_outlined),
          label: Text(l.lgOpen),
        ),
        MenuButton(key: const ValueKey('ledger-more'), tooltip: l.mnMore, actions: [
          MenuAction(l.lgSaveXlsx, () => pcSaveLedger(context, ref, o), icon: Icons.grid_on_outlined, key: const ValueKey('ledger-xlsx')),
        ]),
      ]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(l.lgSummary(g.products, g.closedProducts, g.red, g.yellow),
            key: const ValueKey('ledger-summary'),
            style: t.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700, color: g.red > 0 ? t.colorScheme.error : (g.yellow > 0 ? null : t.colorScheme.primary))),
        const SizedBox(height: 4),
        Text(l.lgHint, style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
        if (issues.isEmpty) ...[
          const SizedBox(height: 8),
          Row(children: [
            Icon(Icons.task_alt, size: 18, color: t.colorScheme.primary),
            const SizedBox(width: 6),
            Text(l.lgAllGood, style: TextStyle(color: t.colorScheme.primary)),
          ]),
        ] else ...[
          const SizedBox(height: 8),
          for (final (r, i) in issues.take(8))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(i.level == PcLedgerLevel.red ? Icons.error_outline : Icons.help_outline, size: 18, color: _levelColor(t, i.level)),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                      [
                        '${r.line.lineNo}',
                        if ((r.line.productCode ?? '').isNotEmpty) r.line.productCode!,
                        if (r.supplier != null) r.supplier!,
                        pcLedgerIssueText(l, i),
                      ].join(' · '),
                      style: t.textTheme.bodyMedium),
                ),
              ]),
            ),
          if (issues.length > 8)
            Text('… +${issues.length - 8}', style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
        ],
      ]),
    );
  }
}

/// The whole ledger on screen: every product and supplier through the
/// steps; only what to look at, or all.
class PcLedgerScreen extends ConsumerStatefulWidget {
  const PcLedgerScreen(this.o, {super.key});

  final PcOrder o;

  @override
  ConsumerState<PcLedgerScreen> createState() => _PcLedgerScreenState();
}

class _PcLedgerScreenState extends ConsumerState<PcLedgerScreen> {
  bool _onlyIssues = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final g = pcLedger(widget.o);
    final rows = _onlyIssues ? g.issueRows : g.rows;
    String q(int? v) => v == null || v == 0 ? '' : fmtQty(v);
    final heads = [
      l.pcColNo, l.pcColProductCode, l.pcColName, l.lgColSupplier, l.pcColWished, l.pcColAvailable, l.pcColReply, l.pcColConfirmed,
      l.pcColDelivered, l.lgColPlanned, l.pcColShipped, l.lgColState, l.lgColCheck,
    ];
    return Scaffold(
      key: const ValueKey('ledger-screen'),
      appBar: AppBar(
        title: Text('${widget.o.orderNo} · ${l.lgTitle}'),
        actions: [
          FilterChip(
            key: const ValueKey('ledger-only-issues'),
            label: Text(l.lgOnlyIssues),
            selected: _onlyIssues,
            onSelected: (v) => setState(() => _onlyIssues = v),
          ),
          const SizedBox(width: 8),
          TextButton.icon(
            key: const ValueKey('ledger-screen-xlsx'),
            onPressed: () => pcSaveLedger(context, ref, widget.o),
            icon: const Icon(Icons.grid_on_outlined),
            label: Text(l.lgSaveXlsx),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text(l.lgSummary(g.products, g.closedProducts, g.red, g.yellow),
            style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700, color: g.red > 0 ? t.colorScheme.error : null)),
        const SizedBox(height: 4),
        Text(l.lgHint, style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowHeight: 40,
            dataRowMinHeight: 36,
            dataRowMaxHeight: 64,
            columnSpacing: 18,
            columns: [for (final h in heads) DataColumn(label: Text(h))],
            rows: [
              for (final r in rows)
                DataRow(
                  key: ValueKey('ledger-row-${r.line.id}-${r.caseLine?.id ?? 0}'),
                  color: WidgetStatePropertyAll(_levelColor(t, r.level)?.withValues(alpha: 0.14)),
                  cells: [
                    DataCell(Text(r.first ? '${r.line.lineNo}' : '')),
                    DataCell(Text(r.first ? r.line.productCode ?? '' : '')),
                    DataCell(ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 220),
                        child: Text(r.first ? r.line.label : '', overflow: TextOverflow.ellipsis))),
                    DataCell(Text(r.supplier ?? '—')),
                    DataCell(Text(q(r.wished))),
                    DataCell(Text(r.pcCase == null ? '' : '${pcAvailableLabel(l, r.available)} ${q(r.availableQty)}'.trim())),
                    DataCell(Text(q(r.reply))),
                    DataCell(Text(q(r.confirmed))),
                    DataCell(Text(q(r.delivered))),
                    DataCell(Text(q(r.planned))),
                    DataCell(Text(q(r.shipped))),
                    DataCell(Text(pcLedgerStateText(l, r))),
                    DataCell(ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 360),
                      child: Text(r.issues.map((i) => pcLedgerIssueText(l, i)).join('\n'),
                          style: TextStyle(color: _levelColor(t, r.level), fontWeight: r.level == null ? null : FontWeight.w600)),
                    )),
                  ],
                ),
            ],
          ),
        ),
        if (g.money.isNotEmpty && ref.watch(pcRightsProvider).edit) ...[
          const SizedBox(height: 20),
          Text(l.lgSheetTotals, style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: [
                for (final h in [l.lgColSupplier, l.lgOrderedAmount, l.lgBilled, l.lgBillCheck, l.lgPaid, l.lgPaidCheck]) DataColumn(label: Text(h)),
              ],
              rows: [
                for (final m in g.money)
                  DataRow(cells: [
                    DataCell(Text(m.pcCase.supplierName ?? m.pcCase.caseNo)),
                    DataCell(Text(fmtMoney(m.ordered))),
                    DataCell(Text(m.billed == null ? '—' : fmtMoney(m.billed!))),
                    DataCell(Text(m.billMatches == null ? l.lgCannot : (m.billMatches! ? l.lgMatch : l.lgNoMatch),
                        style: TextStyle(color: m.billMatches == false ? pcNowColor : null))),
                    DataCell(Text(m.paid == null ? '—' : fmtMoney(m.paid!))),
                    DataCell(Text(m.billed == null || m.paid == null ? l.lgCannot : (m.paidOff ? l.lgNoMatch : l.lgMatch),
                        style: TextStyle(color: m.paidOff ? t.colorScheme.error : null))),
                  ]),
              ],
            ),
          ),
        ],
      ]),
    );
  }
}
