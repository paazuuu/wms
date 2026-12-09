import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/export/save_bytes.dart';
import '../../../l10n/app_localizations.dart';
import '../data/procurement_repository.dart';
import '../domain/order.dart';
import '../domain/procurement.dart';
import 'pc_ui.dart';

/// One entry on a timeline: a step, an invoice or payment, a correction, a
/// shipment or a document.
class PcEvent {
  const PcEvent(this.at, this.icon, this.title,
      {this.by, this.lines = 0, this.note, this.files = const [], this.detail, this.who, this.onTap});

  final DateTime at;
  final IconData icon;
  final String title;
  final String? by;
  final int lines;
  final String? note;
  final List<(String, String)> files; // (name, storage path)
  final String? detail;

  /// Whom it concerns (a supplier), shown beside the title.
  final String? who;
  final VoidCallback? onTap;
}

/// What happened to a case, in time: its steps (not 出庫: the order shows
/// shipments itself when [withShipments] is off), the invoice and payment,
/// corrections, and documents.
List<PcEvent> pcCaseEvents(AppLocalizations l, PcCase c, {String? who, bool withShipments = true}) {
  final labels = {for (final x in c.lines) x.id: x.label};
  return [
    for (final s in c.steps)
      if (withShipments || s.kind != PcStepKind.shipment)
        PcEvent(s.at, s.skipped ? Icons.fast_forward : pcStepIcon(s.kind),
            s.skipped ? '${pcStepLabel(l, s.kind)}（${l.flowSkipped}）' : pcStepLabel(l, s.kind),
            who: who,
            by: s.by,
            lines: s.lines,
            note: s.note,
            files: [if (s.storagePath != null) (s.fileName ?? s.storagePath!.split('/').last, s.storagePath!)],
            detail: s.storagePath == null ? s.fileName : null),
    for (final i in c.invoices) ...[
      if (i.invoicedAt != null)
        PcEvent(i.invoicedAt!, Icons.receipt_long_outlined, l.pcEventInvoice,
            who: who,
            by: i.by,
            note: i.note,
            detail: [
              if (i.invoiceNo != null) '${l.pcInvoiceNo} ${i.invoiceNo}',
              if (i.amount != null) '${l.pcInvoiceAmount} ${fmtMoney(i.amount)}'
            ].join('  '),
            files: [if (i.invoicePath != null) (i.invoiceFileName ?? l.pcFile, i.invoicePath!)]),
      if (i.paidAt != null)
        PcEvent(i.paidAt!, i.skipped ? Icons.fast_forward : Icons.payments_outlined,
            i.skipped ? '${l.pcStepInvoice}（${l.flowSkipped}）' : l.pcEventPayment,
            note: i.skipped ? i.note : null,
            who: who,
            by: i.by,
            detail: i.paidAmount == null ? null : '${l.pcPaidAmount} ${fmtMoney(i.paidAmount)}',
            files: [if (i.paymentPath != null) (i.paymentFileName ?? l.pcFile, i.paymentPath!)]),
    ],
    for (final ch in c.changes)
      PcEvent(ch.at, Icons.edit_note, l.pcEventCorrection,
          who: who,
          by: ch.by,
          note: ch.note,
          detail: '${labels[ch.lineId] ?? '#${ch.lineId}'}: '
              '${[for (final e in ch.fields.entries) '${pcFieldLabel(l, e.key)} ${e.value.$1 ?? '—'} → ${e.value.$2 ?? '—'}'].join(', ')}'),
    for (final d in c.docs) pcDocEvent(l, d, who: who),
  ];
}

PcEvent pcDocEvent(AppLocalizations l, PcDoc d, {String? who}) =>
    PcEvent(d.at, Icons.description_outlined, l.pcEventDoc(pcDocLabel(l, d.kind), d.version),
        who: who, by: d.by, detail: d.title, files: [(d.fileName, d.path)]);

/// Everything that happened to an order, oldest first: each supplier's
/// steps, invoices, payments and corrections, the shipments that hold its
/// goods (made, shipped), and every document.
List<PcEvent> pcOrderEvents(AppLocalizations l, PcOrder o, {void Function(int shipmentId)? openShipment}) {
  final list = <PcEvent>[
    for (final c in o.cases) ...pcCaseEvents(l, c, who: c.supplierName ?? c.caseNo, withShipments: false),
    for (final s in o.shipments) ...[
      if (s.createdAt != null)
        PcEvent(s.createdAt!, Icons.pallet, l.pcEventPacking(s.shipNo),
            detail: '${l.pcColQty} ${fmtQty(s.orderQty)}', onTap: openShipment == null ? null : () => openShipment(s.id)),
      if (s.status == 'shipped' && (s.shippedAt ?? s.shippedOn) != null)
        PcEvent((s.shippedAt ?? s.shippedOn)!, Icons.local_shipping_outlined, l.pcEventShipped(s.shipNo),
            detail: [if (s.destination != null) s.destination!, '${l.pcColQty} ${fmtQty(s.orderQty)}'].join('  '),
            onTap: openShipment == null ? null : () => openShipment(s.id)),
      for (final d in s.docs) pcDocEvent(l, d, who: s.shipNo),
    ],
    for (final d in o.docs) pcDocEvent(l, d),
  ];
  list.sort((a, b) => a.at.compareTo(b.at));
  return list;
}

/// How long ago [at] was, in words ("4日前").
String pcAgo(AppLocalizations l, DateTime at, [DateTime? now]) {
  final d = (now ?? DateTime.now()).difference(at);
  if (d.inMinutes < 1) return l.tlJustNow;
  if (d.inMinutes < 60) return l.tlMinutesAgo(d.inMinutes);
  if (d.inHours < 24) return l.tlHoursAgo(d.inHours);
  if (d.inDays < 30) return l.tlDaysAgo(d.inDays);
  if (d.inDays < 365) return l.tlMonthsAgo(d.inDays ~/ 30);
  return l.tlYearsAgo(d.inDays ~/ 365);
}

/// What happened, newest first, as a line of dots: above each, how long ago
/// (and when, exactly, below); its title a link when it opens something;
/// the latest few, and the rest behind "すべて表示".
class PcTimeline extends ConsumerStatefulWidget {
  const PcTimeline(this.events, {super.key, this.limit = 5, this.now});

  final List<PcEvent> events;

  /// How many to show before "すべて表示".
  final int limit;

  /// The time "ago" is counted from (now, unless a test says).
  final DateTime? now;

  @override
  ConsumerState<PcTimeline> createState() => _PcTimelineState();
}

class _PcTimelineState extends ConsumerState<PcTimeline> {
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    if (widget.events.isEmpty) return Text(l.pcNoSteps);
    final first = widget.events.map((e) => e.at).reduce((a, b) => a.isBefore(b) ? a : b);
    final sorted = [...widget.events]..sort((a, b) => b.at.compareTo(a.at));
    final more = sorted.length > widget.limit && !_all;
    final shown = more ? sorted.take(widget.limit).toList() : sorted;
    final muted = t.colorScheme.onSurfaceVariant;
    final rail = t.colorScheme.outlineVariant;
    // A link looks like one (blue, underlined), whatever the theme's colours.
    final link = t.brightness == Brightness.dark ? const Color(0xFF4493F8) : const Color(0xFF0969DA);

    Widget railed(Widget child, {required bool dot, required bool last}) => IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            SizedBox(
              width: 22,
              child: Stack(alignment: Alignment.topCenter, children: [
                // The line runs on below the last one when there is more.
                Positioned(top: dot ? 8 : 0, bottom: last ? null : 0, height: last ? 8 : null, child: Container(width: 2, color: rail)),
                if (dot)
                  Positioned(
                    top: 4,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(color: t.colorScheme.outline, shape: BoxShape.circle),
                    ),
                  ),
              ]),
            ),
            const SizedBox(width: 16),
            Expanded(child: child),
          ]),
        );

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final (i, s) in shown.indexed)
        KeyedSubtree(
          key: ValueKey('event-$i'),
          child: railed(
            dot: true,
            last: i == shown.length - 1 && !more && sorted.length <= widget.limit,
            Padding(
              padding: const EdgeInsets.only(bottom: 22),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Tooltip(
                  message: fmtAt(s.at),
                  child: Text(pcAgo(l, s.at, widget.now), style: t.textTheme.bodyLarge?.copyWith(color: muted)),
                ),
                const SizedBox(height: 4),
                MouseRegion(
                  cursor: s.onTap == null ? MouseCursor.defer : SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: s.onTap,
                    child: Text(
                      s.title,
                      style: t.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                        color: s.onTap == null ? null : link,
                        decoration: s.onTap == null ? null : TextDecoration.underline,
                        decorationColor: link,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(spacing: 10, runSpacing: 2, crossAxisAlignment: WrapCrossAlignment.center, children: [
                  Icon(s.icon, size: 15, color: muted),
                  if (s.who != null) Text(s.who!, style: t.textTheme.labelMedium?.copyWith(color: t.colorScheme.primary)),
                  Text(fmtAt(s.at), style: t.textTheme.bodySmall?.copyWith(color: muted)),
                  if (s.at != first)
                    Text(l.pcAfterDays(s.at.difference(first).inDays), style: t.textTheme.bodySmall?.copyWith(color: muted)),
                  if (s.by != null) Text(s.by!, style: t.textTheme.bodySmall?.copyWith(color: muted)),
                  if (s.lines > 0) Text(l.pcLinesCount(s.lines), style: t.textTheme.bodySmall?.copyWith(color: muted)),
                ]),
                if (s.detail != null && s.detail!.isNotEmpty) Text(s.detail!, style: t.textTheme.bodySmall),
                if (s.note != null) Text(s.note!),
                for (final (name, path) in s.files)
                  TextButton.icon(
                    style: TextButton.styleFrom(padding: EdgeInsets.zero, visualDensity: VisualDensity.compact),
                    onPressed: () async {
                      final b = await pcRun(context, ref.read(procurementRepositoryProvider).fileBytes(path));
                      if (b != null) await saveBytes(name, b);
                    },
                    icon: const Icon(Icons.attach_file, size: 16),
                    label: Text(name),
                  ),
              ]),
            ),
          ),
        ),
      if (sorted.length > widget.limit)
        railed(
          dot: false,
          last: true,
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              key: const ValueKey('timeline-all'),
              style: TextButton.styleFrom(padding: EdgeInsets.zero, foregroundColor: muted),
              onPressed: () => setState(() => _all = !_all),
              child: Text(_all ? l.tlShowLess : l.tlShowAll(sorted.length)),
            ),
          ),
        ),
    ]);
  }
}
