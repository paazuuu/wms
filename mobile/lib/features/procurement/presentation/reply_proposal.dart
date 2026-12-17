import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/export/xlsx.dart';
import '../../../core/ui/open_window.dart';
import '../../../l10n/app_localizations.dart';
import '../data/procurement_repository.dart';
import '../domain/procurement.dart';
import 'order_proposal.dart' show pcDayStamp;
import 'pc_ui.dart';

/// 最終案の提案 (0284): every product the supplier can give taken as it is
/// (all it can give), so the 最終案 is that; what it cannot give (なし) and
/// what it did not answer (未回答) set apart, drawn through.
enum PcReplyKind { all, short, more, no, none }

typedef PcReplyLine = ({PcLine line, int qty, PcReplyKind kind, List<String> notes});

/// What to take of [x]: all it can give.
PcReplyLine pcReplyLine(AppLocalizations l, PcLine x) {
  final w = x.wished, a = x.availableQty;
  final PcReplyKind kind;
  final int qty;
  if (x.available == 'no') {
    (kind, qty) = (PcReplyKind.no, 0);
  } else if (x.available == null && a == null) {
    (kind, qty) = (PcReplyKind.none, 0);
  } else {
    qty = a ?? (x.available == 'yes' ? (w ?? 0) : 0);
    kind = qty <= 0
        ? PcReplyKind.no
        : (w != null && qty < w ? PcReplyKind.short : (w != null && qty > w ? PcReplyKind.more : PcReplyKind.all));
  }
  // What did not agree when it was read and checked.
  final notes = <String>[
    if (kind == PcReplyKind.short) l.rpShort(fmtQty(w! - qty)),
    if (kind == PcReplyKind.more) l.rpMore(fmtQty(qty - w!)),
    if (x.janMismatch) l.rpJan(x.janCode ?? '', x.janFound ?? ''),
    if (x.codeFound != null && x.productCode != null && _key(x.codeFound!) != _key(x.productCode!))
      l.rpCode(x.productCode ?? '', x.codeFound ?? ''),
    if (x.addedAtStep == 'answer') l.rpAdded,
    if ((x.note ?? '').trim().isNotEmpty) x.note!.trim(),
  ];
  return (line: x, qty: qty, kind: kind, notes: notes);
}

String _key(String v) => v.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');

List<PcReplyLine> pcReplyLines(AppLocalizations l, PcCase c) => [for (final x in c.lines) pcReplyLine(l, x)];

/// The name of the proposal's Excel: `20261217_PC-000044_最終案の提案.xlsx`.
String pcReplyProposalName(AppLocalizations l, PcCase c) => '${pcDayStamp()}_${c.caseNo}_${l.rpTitle}.xlsx';

/// The proposal as an Excel to look over, change and send: what can be
/// given (all of it, then a part — the count short in yellow), then what
/// cannot (なし・未回答) drawn through under its own heading, so it can be
/// taken out in one go; what did not agree in the last column, in red.
Uint8List pcReplyProposalXlsx(AppLocalizations l, PcCase c, List<PcReplyLine> lines) {
  final rows = <List<Object?>>[];
  final flagged = <(int, int)>{}, red = <(int, int)>{};
  final struck = <int>{}, bold = <int>{};
  List<Object?> cells(PcReplyLine x) => [
        x.line.lineNo,
        x.line.classCode ?? c.classCode ?? '',
        x.line.maker ?? '',
        x.line.productCode ?? '',
        x.line.janCode ?? '',
        x.line.name ?? '',
        x.line.wished,
        x.kind == PcReplyKind.none ? l.ppWhyNone : pcAvailableLabel(l, x.line.available),
        x.line.availableQty,
        x.qty,
        x.line.wished == null ? null : x.qty - x.line.wished!,
        x.notes.join(' / '),
      ];
  void section(String head, Iterable<PcReplyLine> xs, {bool strike = false}) {
    final list = xs.toList();
    if (list.isEmpty) return;
    bold.add(rows.length);
    rows.add([head]);
    for (final x in list) {
      final at = rows.length;
      if (strike) struck.add(at);
      if (x.kind == PcReplyKind.short) {
        flagged.add((at, 9));
        flagged.add((at, 10));
      }
      if (x.notes.isNotEmpty && !strike) red.add((at, 11));
      rows.add(cells(x));
    }
  }

  final take = [for (final x in lines) if (x.qty > 0) x];
  section(l.rpSecAll, take.where((x) => x.kind == PcReplyKind.all || x.kind == PcReplyKind.more));
  section(l.rpSecShort, take.where((x) => x.kind == PcReplyKind.short));
  bold.add(rows.length);
  rows.add(['', '', '', '', '', l.pcTotal, take.fold<int>(0, (a, x) => a + (x.line.wished ?? 0)), '', '',
    take.fold<int>(0, (a, x) => a + x.qty), '', '']);
  rows.add([]);
  section(l.rpSecNo, lines.where((x) => x.kind == PcReplyKind.no), strike: true);
  section(l.rpSecNone, lines.where((x) => x.kind == PcReplyKind.none), strike: true);
  final n = {for (final k in PcReplyKind.values) k: lines.where((x) => x.kind == k).length};
  return buildXlsxBook([
    XlsxSheet(
      name: l.rpTitle,
      top: [
        [l.rpTitle],
        [l.pcCaseNo, c.caseNo],
        if (c.orderNo != null) [l.pcOrderNo, c.orderNo!],
        [l.pcSupplier, c.supplierName ?? ''],
        [l.ppOrderedOn, fmtDay(DateTime.now())],
        [l.rpSummary(n[PcReplyKind.all]! + n[PcReplyKind.more]!, n[PcReplyKind.short]!, n[PcReplyKind.no]!, n[PcReplyKind.none]!)],
        [l.rpSheetNote],
        [],
      ],
      headers: [
        l.pcColNo, l.shColClass, l.shColMaker, l.shColCode, l.shColJan, l.pcColName, l.pcColWished, l.pcColAvailable,
        l.shColAvailableQty, l.rpColQty, l.pcColGap, l.rpColNotes,
      ],
      rows: rows,
      flagged: flagged,
      red: red,
      struck: struck,
      boldRows: bold,
      widths: const [6, 8, 12, 18, 16, 36, 10, 8, 10, 12, 8, 44],
      landscape: true,
    ),
  ]);
}

/// The proposal taken, on the 最終案's screen: what it took, what it set
/// apart and what did not agree; the Excel to save or to open in
/// ONLYOFFICE (kept with the case: 社内用).
class PcReplyProposalCard extends ConsumerWidget {
  const PcReplyProposalCard(this.c, {super.key});

  final PcCase c;

  Future<void> _open(BuildContext context, WidgetRef ref, {required bool office}) async {
    final l = AppLocalizations.of(context);
    final tab = office ? openHtmlTab() : null;
    final repo = ref.read(procurementRepositoryProvider);
    final name = pcReplyProposalName(l, c);
    final bytes = pcReplyProposalXlsx(l, c, pcReplyLines(l, c));
    if (!office) {
      await pcKeepDoc(context, repo, ref.read(pcRightsProvider).edit ? PcDocOwner.pcCase(c.id) : null, 'comparison', name, bytes,
          title: l.rpTitle, slot: 3);
      return;
    }
    final v = await pcRun(context, repo.addDoc(PcDocOwner.pcCase(c.id), 'comparison', name, bytes, title: l.rpTitle, slot: 3));
    if (v == null || !context.mounted) {
      tab?.close();
      return;
    }
    await pcOpenInOffice(context, repo,
        PcDoc(id: v.id, kind: 'comparison', version: v.version, fileName: name, path: '', at: DateTime.now(), title: l.rpTitle),
        tab: tab);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final lines = pcReplyLines(l, c);
    int n(PcReplyKind k) => lines.where((x) => x.kind == k).length;
    final odd = [for (final x in lines) if (x.notes.isNotEmpty && x.kind != PcReplyKind.short) x];
    final edit = ref.watch(pcRightsProvider).edit;
    Widget mark(Color color, String text, {bool strike = false}) => Row(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 6),
          Text(text,
              style: t.textTheme.bodyMedium?.copyWith(decoration: strike ? TextDecoration.lineThrough : null, color: strike ? t.colorScheme.onSurfaceVariant : null)),
        ]);
    return Container(
      key: const ValueKey('reply-proposal'),
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: pcFixColor.withValues(alpha: 0.08),
        border: Border.all(color: pcFixColor),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.auto_awesome, color: pcFixColor),
          const SizedBox(width: 8),
          Expanded(child: Text(l.rpCardTitle, style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700))),
        ]),
        const SizedBox(height: 4),
        Text(l.rpCardHelp, style: t.textTheme.bodySmall),
        const SizedBox(height: 8),
        Wrap(spacing: 18, runSpacing: 6, children: [
          mark(pcFixColor, l.rpCountAll(n(PcReplyKind.all) + n(PcReplyKind.more))),
          mark(Colors.amber.shade700, l.rpCountShort(n(PcReplyKind.short))),
          mark(t.colorScheme.error, l.rpCountNo(n(PcReplyKind.no)), strike: true),
          mark(t.colorScheme.onSurfaceVariant, l.rpCountNone(n(PcReplyKind.none)), strike: true),
        ]),
        if (odd.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(l.rpOdd(odd.length), style: t.textTheme.labelLarge?.copyWith(color: t.colorScheme.error, fontWeight: FontWeight.w700)),
          for (final x in odd.take(8))
            Text('・${x.line.productCode ?? x.line.janCode ?? '#${x.line.lineNo}'}  ${x.notes.join(' / ')}',
                style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.error)),
          if (odd.length > 8) Text('…', style: t.textTheme.bodySmall),
        ],
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          OutlinedButton.icon(
            key: const ValueKey('reply-proposal-xlsx'),
            onPressed: () => _open(context, ref, office: false),
            icon: const Icon(Icons.file_download_outlined, size: 18),
            label: Text(l.rpDownload),
          ),
          if (edit)
            FilledButton.tonalIcon(
              key: const ValueKey('reply-proposal-office'),
              onPressed: () => _open(context, ref, office: true),
              icon: const Icon(Icons.edit_document, size: 18),
              label: Text(l.rpOffice),
            ),
        ]),
      ]),
    );
  }
}
