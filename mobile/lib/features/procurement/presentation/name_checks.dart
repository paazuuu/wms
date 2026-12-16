import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../data/doc_name.dart';
import '../domain/procurement.dart';
import 'pc_ui.dart';

/// What a file's name says (doc_name.dart), shown where a file is chosen,
/// and what it shows against the case: another step's paper, another
/// supplier, an older version, another order's day; a bill and its transfer
/// of one deal or not.

enum PcNameLevel { red, yellow, blue }

typedef PcNameNote = (PcNameLevel, String);

String pcNameKindLabel(AppLocalizations l, PcNameKind k) => switch (k) {
      PcNameKind.order => l.nmOrder,
      PcNameKind.answer => l.nmAnswer,
      PcNameKind.answerFix => l.nmAnswerFix,
      PcNameKind.delivery => l.nmDelivery,
      PcNameKind.bill => l.nmBill,
      PcNameKind.transfer => l.nmTransfer,
      PcNameKind.quote => l.nmQuote,
      PcNameKind.pl => l.nmPl,
      PcNameKind.inv => l.nmInv,
      PcNameKind.exportPermit => l.nmPermit,
      PcNameKind.bl => l.nmBl,
    };

String _money(double v) => fmtMoney(v);

/// 2026/10/09・新東光・注文回答の修正・版 3.
String pcNameSummary(AppLocalizations l, PcDocName n) => [
      if (n.dates.isNotEmpty) n.dates.map(fmtDay).join('、'),
      if (n.amount != null) _money(n.amount!),
      if (n.partner != null) n.partner!,
      if (n.division != null) n.division!,
      ...n.kinds.map((k) => pcNameKindLabel(l, k)),
      if (n.version != null) l.nmVersion(n.version!),
      if (n.refundOf != null) l.nmRefund(fmtDay(n.refundOf)),
      if (n.rest) l.nmRest,
    ].join('・');

/// The kinds of paper each step's file is.
const _stepKinds = <PcStepKind, Set<PcNameKind>>{
  PcStepKind.inquiry: {PcNameKind.order},
  PcStepKind.answer: {PcNameKind.answer, PcNameKind.answerFix, PcNameKind.quote},
  PcStepKind.reply: {PcNameKind.answerFix, PcNameKind.answer, PcNameKind.order},
  PcStepKind.confirm: {PcNameKind.answerFix, PcNameKind.answer, PcNameKind.order, PcNameKind.quote},
  PcStepKind.invoice: {PcNameKind.bill, PcNameKind.transfer},
  PcStepKind.delivery: {PcNameKind.delivery, PcNameKind.bill},
};

/// A file chosen for [step] of [c], by its name: another step's paper,
/// another party, the same or an older version than one recorded, another
/// day than the order's (or the same: one case).
List<PcNameNote> pcStepNameNotes(AppLocalizations l, PcDocName n, PcStepKind step, PcCase c) {
  final out = <PcNameNote>[];
  final want = _stepKinds[step];
  if (want != null && n.kinds.isNotEmpty && n.kinds.intersection(want).isEmpty) {
    out.add((PcNameLevel.yellow, l.nmKindOther(n.kinds.map((k) => pcNameKindLabel(l, k)).join('・'), pcStepLabel(l, step))));
  }
  if (sameParty(n.partner, c.supplierName) == false) {
    out.add((PcNameLevel.yellow, l.nmPartyOther(n.partner!, c.supplierName!)));
  }
  final before = [
    for (final s in c.steps)
      if (s.kind == step && (s.fileName ?? '').isNotEmpty && s.fileName != n.fileName) parseDocName(s.fileName!),
  ];
  for (final b in before) {
    if (n.version != null && b.version != null && n.version! <= b.version! && sameDeal(b, n)) {
      out.add((PcNameLevel.yellow, l.nmOlderVersion(b.fileName)));
      break;
    }
  }
  // The answers and the delivery notes of one case carry the order's day.
  if (step != PcStepKind.inquiry && step != PcStepKind.invoice && step != PcStepKind.delivery && n.dates.isNotEmpty) {
    final order = [
      for (final s in c.steps)
        if (s.kind == PcStepKind.inquiry && (s.fileName ?? '').isNotEmpty) parseDocName(s.fileName!),
    ].where((o) => o.dates.isNotEmpty).firstOrNull;
    if (order != null) {
      final same = order.dates.any(n.dates.contains);
      out.add(same
          ? (PcNameLevel.blue, l.nmSameCase(fmtDay(order.date)))
          : (PcNameLevel.yellow, l.nmDateOther(order.dates.map(fmtDay).join('、'))));
    }
  }
  if (n.refund) out.add((PcNameLevel.yellow, l.nmRefundNote(pcNameSummary(l, n))));
  return out;
}

/// The bill and the transfer chosen on 請求・支払, by their names: each in its
/// place, their amounts as entered, of one deal, of this supplier.
List<PcNameNote> pcBillNameNotes(AppLocalizations l,
    {PcDocName? bill, PcDocName? transfer, double? billed, double? paid, String? supplier}) {
  final out = <PcNameNote>[];
  if (bill != null && bill.kinds.contains(PcNameKind.transfer)) out.add((PcNameLevel.red, l.nmBillIsTransfer));
  if (transfer != null && transfer.kinds.contains(PcNameKind.bill) && !transfer.kinds.contains(PcNameKind.transfer)) {
    out.add((PcNameLevel.red, l.nmTransferIsBill));
  }
  if (bill?.amount != null && billed != null && (bill!.amount!.abs() - billed).abs() >= 1) {
    out.add((PcNameLevel.red, l.nmBillAmount(_money(bill.amount!), _money(billed))));
  }
  if (transfer?.amount != null && paid != null && (transfer!.amount!.abs() - paid).abs() >= 1) {
    out.add((PcNameLevel.red, l.nmPaidAmount(_money(transfer.amount!), _money(paid))));
  }
  if (bill?.amount != null && transfer?.amount != null) {
    if (sameDeal(bill!, transfer!, days: 30)) {
      out.add((PcNameLevel.blue, l.nmSameDeal));
    } else if (transfer.rest && transfer.amount! < bill.amount!) {
      out.add((PcNameLevel.yellow, l.nmRestPaid(_money(bill.amount!), _money(transfer.amount!))));
    } else {
      out.add((PcNameLevel.yellow, l.nmDealOther(_money(bill.amount!), _money(transfer.amount!))));
    }
  }
  for (final n in [bill, transfer]) {
    if (n == null) continue;
    if (sameParty(n.partner, supplier) == false) out.add((PcNameLevel.yellow, l.nmPartyOther(n.partner!, supplier!)));
    if (n.refund) out.add((PcNameLevel.yellow, l.nmRefundNote(pcNameSummary(l, n))));
  }
  return out;
}

/// What a name says and what it shows, under the file chosen.
class PcNameNotes extends StatelessWidget {
  const PcNameNotes(this.name, this.notes, {super.key});

  final PcDocName name;
  final List<PcNameNote> notes;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    if (name.blank && notes.isEmpty) return const SizedBox.shrink();
    Color color(PcNameLevel v) => switch (v) {
          PcNameLevel.red => t.colorScheme.error,
          PcNameLevel.yellow => pcNowColor,
          PcNameLevel.blue => t.colorScheme.primary,
        };
    IconData icon(PcNameLevel v) => switch (v) {
          PcNameLevel.red => Icons.error_outline,
          PcNameLevel.yellow => Icons.help_outline,
          PcNameLevel.blue => Icons.link,
        };
    return Padding(
      key: const ValueKey('name-notes'),
      padding: const EdgeInsets.only(top: 4),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (!name.blank)
          Text(l.nmFromName(pcNameSummary(l, name)), style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
        for (final (v, text) in notes)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(icon(v), size: 16, color: color(v)),
              const SizedBox(width: 6),
              Expanded(child: Text(text, style: t.textTheme.bodySmall?.copyWith(color: color(v), fontWeight: FontWeight.w600))),
            ]),
          ),
      ]),
    );
  }
}

/// The day of [c]'s order: the first wish's day, else the day its 注文
/// file is named by.
DateTime? pcCaseOrderDay(PcCase c) =>
    c.wishDate ??
    [
      for (final s in c.steps)
        if (s.kind == PcStepKind.inquiry && (s.fileName ?? '').isNotEmpty) parseDocName(s.fileName!).date,
    ].whereType<DateTime>().firstOrNull;

/// The rows of a delivery note by the order day each names: how many are of
/// this order, how many of others (to be recorded with those).
List<(DateTime?, int)> pcOrderDays(Iterable<Map<String, String>> extras) {
  final by = <DateTime?, int>{};
  for (final e in extras) {
    final d = orderDayOf(e);
    by[d] = (by[d] ?? 0) + 1;
  }
  final days = by.keys.whereType<DateTime>().toList()..sort();
  return [for (final d in days) (d, by[d]!), if (by.containsKey(null)) (null, by[null]!)];
}

class PcOrderDaysCard extends StatelessWidget {
  const PcOrderDaysCard({super.key, required this.extras, this.orderDay});

  final List<Map<String, String>> extras;
  final DateTime? orderDay;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final days = pcOrderDays(extras);
    if (days.every((d) => d.$1 == null)) return const SizedBox.shrink();
    return Card(
      key: const ValueKey('order-days'),
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: t.colorScheme.primary)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.odTitle, style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700, color: t.colorScheme.primary)),
          const SizedBox(height: 4),
          Text(l.odHint, style: t.textTheme.bodySmall),
          const SizedBox(height: 6),
          Wrap(spacing: 12, runSpacing: 4, children: [
            for (final (d, n) in days)
              Text(
                d == null ? l.odNone(n) : (orderDay != null && d == orderDay ? l.odThis(fmtDay(d), n) : l.odOther(fmtDay(d), n)),
                style: t.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: d == null ? null : (orderDay != null && d == orderDay ? t.colorScheme.primary : pcNowColor),
                ),
              ),
          ]),
        ]),
      ),
    );
  }
}
