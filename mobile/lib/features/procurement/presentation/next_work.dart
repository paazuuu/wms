import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../l10n/app_localizations.dart';
import '../data/pc_export.dart';
import '../data/procurement_repository.dart';
import '../domain/order.dart';
import '../domain/procurement.dart';
import 'invoice_screen.dart';
import 'pc_ui.dart';
import 'step_screen.dart';

/// The paper that goes out at a stage: 発注書 (Excel①) with the inquiry, the
/// 比較表 to weigh an answer, the 最終案 after our reply, the 正式発注書 once
/// ordered. The three order sheets are versions of one 発注書.
enum PcSendDoc { orderSheet, comparison, finalOffer, purchaseOrder }

/// The step a supplier's case waits for, in the order of the work: its
/// answer, our reply (最終案), the formal order, the invoice and payment, the
/// delivery. Null when closed, or when all came and it is paid.
PcStepKind? pcNextStep(PcCase c) => switch (c.status) {
      PcStatus.closed => null,
      PcStatus.inquiry => PcStepKind.answer,
      PcStatus.answered => PcStepKind.reply,
      PcStatus.replied => PcStepKind.confirm,
      PcStatus.confirmed => c.isPaid ? PcStepKind.delivery : PcStepKind.invoice,
      PcStatus.delivered => c.isPaid ? null : PcStepKind.invoice,
    };

/// The paper to send out where the case stands (null: none).
PcSendDoc? pcSendDoc(PcCase c) => switch (c.status) {
      PcStatus.inquiry => PcSendDoc.orderSheet,
      PcStatus.answered => PcSendDoc.comparison,
      PcStatus.replied => PcSendDoc.finalOffer,
      PcStatus.confirmed when !c.isPaid => PcSendDoc.purchaseOrder,
      _ => null,
    };

/// What to do now, in a sentence.
String pcNextHint(AppLocalizations l, PcCase c) => switch (c.status) {
      PcStatus.closed => l.pcClosedHint,
      PcStatus.inquiry => l.hintInquiry,
      PcStatus.answered => l.hintAnswered,
      PcStatus.replied => l.hintReplied,
      PcStatus.confirmed => c.isPaid ? l.hintWaitDelivery : l.hintPay,
      PcStatus.delivered => c.isPaid ? l.hintDelivered : l.hintPay,
    };

String pcSendDocLabel(AppLocalizations l, PcSendDoc d) => switch (d) {
      PcSendDoc.orderSheet => l.docSendOrderSheet,
      PcSendDoc.comparison => l.docSendComparison,
      PcSendDoc.finalOffer => l.docSendFinalOffer,
      PcSendDoc.purchaseOrder => l.docSendPurchaseOrder,
    };

/// Makes [d] for [c]: saved for the person to send, and kept with the case
/// as the next version of its 発注書 (or 比較表).
Future<void> pcSendOut(BuildContext context, WidgetRef ref, PcCase c, PcSendDoc d) async {
  final l = AppLocalizations.of(context);
  final repo = ref.read(procurementRepositoryProvider);
  final owner = ref.read(pcRightsProvider).edit ? PcDocOwner.pcCase(c.id) : null;
  final (kind, title, bytes) = switch (d) {
    PcSendDoc.orderSheet => ('order_sheet', l.pcStepInquiry, buildInquiryXlsx(l, c)),
    PcSendDoc.comparison => ('comparison', null, buildComparisonXlsx(l, c)),
    PcSendDoc.finalOffer => ('order_sheet', l.finalOfferHeading, buildOrderSheetXlsx(l, c, PcStepKind.reply)),
    PcSendDoc.purchaseOrder => ('order_sheet', l.purchaseOrderHeading, buildOrderSheetXlsx(l, c, PcStepKind.confirm)),
  };
  await pcKeepDoc(context, repo, owner, kind, '${c.caseNo}_${title ?? l.pcComparison}.xlsx', bytes, title: title);
}

/// Opens the screen that records [k] for [c]; true when it was recorded.
Future<bool> pcOpenStep(BuildContext context, PcCase c, PcStepKind k) async {
  final ok = await Navigator.of(context).push<bool>(MaterialPageRoute(
      builder: (_) => k == PcStepKind.invoice
          // One invoice per case, as a rule: the step opens the last one again.
          ? InvoiceScreen(pcCase: c, invoice: c.invoices.lastOrNull)
          : StepScreen(pcCase: c, kind: k)));
  return ok == true;
}

bool _may(PcRights r, PcStepKind k) => k == PcStepKind.delivery ? r.receive : r.edit;

/// The case's "今やること": where it stands, what to do, the paper to send
/// and the step to record — and below, every other step that can be
/// recorded out of turn.
class PcCaseNextWork extends ConsumerWidget {
  const PcCaseNextWork(this.c, {super.key, required this.onChanged});

  final PcCase c;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final rights = ref.watch(pcRightsProvider);
    if (c.status == PcStatus.closed) return Text(l.pcClosedHint);
    final next = pcNextStep(c);
    final doc = pcSendDoc(c);
    final others = [
      for (final k in const [PcStepKind.answer, PcStepKind.reply, PcStepKind.confirm, PcStepKind.invoice, PcStepKind.delivery,
        PcStepKind.note])
        if (k != next && _may(rights, k)) k,
    ];
    Future<void> open(PcStepKind k) async {
      if (await pcOpenStep(context, c, k)) onChanged();
    }

    return Card(
      key: const ValueKey('case-next-work'),
      margin: EdgeInsets.zero,
      color: t.colorScheme.primaryContainer.withValues(alpha: 0.35),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(next == null ? l.nextWorkDone : l.stepNow(pcStepLabel(l, next)),
              style: t.textTheme.titleMedium?.copyWith(color: t.colorScheme.primary, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(pcNextHint(l, c), style: t.textTheme.bodyMedium),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            if (doc != null)
              FilledButton.tonalIcon(
                key: ValueKey('send-${doc.name}'),
                onPressed: () async {
                  await pcSendOut(context, ref, c, doc);
                  onChanged();
                },
                icon: const Icon(Icons.file_download_outlined),
                label: Text(pcSendDocLabel(l, doc)),
              ),
            if (next != null && _may(rights, next))
              FilledButton.icon(
                key: ValueKey('step-${next.name}'),
                onPressed: () => open(next),
                icon: Icon(pcStepIcon(next)),
                label: Text(l.pcRecordStep(pcStepLabel(l, next))),
              ),
          ]),
          if (others.isNotEmpty) ...[
            const Divider(height: 24),
            Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
              Text(l.otherRecords, style: t.textTheme.labelMedium?.copyWith(color: t.colorScheme.onSurfaceVariant)),
              for (final k in others)
                OutlinedButton.icon(
                  key: ValueKey('step-${k.name}'),
                  style: OutlinedButton.styleFrom(visualDensity: VisualDensity.compact),
                  onPressed: () => open(k),
                  icon: Icon(pcStepIcon(k), size: 18),
                  label: Text(pcStepLabel(l, k)),
                ),
            ]),
          ],
        ]),
      ),
    );
  }
}

/// The order's "次にやること": for each supplier still under way, where it
/// stands with the paper to send and the step to record right here; and the
/// goods that came and have not left, with the way to pack them.
class PcOrderNextWork extends ConsumerWidget {
  const PcOrderNextWork(this.o, {super.key, required this.onChanged});

  final PcOrder o;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final rights = ref.watch(pcRightsProvider);
    if (o.closed) return Text(l.pcStatusClosed);
    final open = [for (final c in o.cases) if (pcNextStep(c) != null) c];
    final stock = o.lines.fold<int>(0, (a, x) => a + (x.stock > 0 ? x.stock : 0));
    final planned = o.shipments.where((s) => s.status != 'shipped').length;
    final rows = <Widget>[
      for (final c in open)
        _Row(
          key: ValueKey('next-${c.id}'),
          title: Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
            InkWell(
              onTap: () => context.go(AppRoutes.caseDetail(c.id)),
              child: Text(c.supplierName ?? c.caseNo, style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
            PcStatusPill(c.status),
          ]),
          hint: pcNextHint(l, c),
          actions: [
            if (pcSendDoc(c) case final d?)
              FilledButton.tonal(
                key: ValueKey('next-send-${c.id}'),
                onPressed: () async {
                  await pcSendOut(context, ref, c, d);
                  onChanged();
                },
                child: Text(pcSendDocLabel(l, d)),
              ),
            if (pcNextStep(c) case final k? when _may(rights, k))
              FilledButton.icon(
                key: ValueKey('next-step-${c.id}'),
                onPressed: () async {
                  if (await pcOpenStep(context, c, k)) onChanged();
                },
                icon: Icon(pcStepIcon(k), size: 18),
                label: Text(l.pcRecordStep(pcStepLabel(l, k))),
              ),
          ],
        ),
      if (stock > 0)
        _Row(
          key: const ValueKey('next-packing'),
          title: Text(l.navPacking, style: const TextStyle(fontWeight: FontWeight.w700)),
          hint: [l.packingHint(stock), if (planned > 0) l.plannedShipments(planned)].join(' · '),
          actions: [
            if (rights.ship)
              FilledButton.icon(
                key: const ValueKey('next-go-packing'),
                onPressed: () => context.go(AppRoutes.shipmentNewFor(o.classCode)),
                icon: const Icon(Icons.pallet, size: 18),
                label: Text(l.goPacking),
              ),
          ],
        ),
    ];
    if (rows.isEmpty) return Text(l.nextWorkNone, style: t.textTheme.bodyMedium);
    return Column(children: [
      for (final (i, r) in rows.indexed) ...[if (i > 0) const Divider(height: 1), r],
    ]);
  }
}

class _Row extends StatelessWidget {
  const _Row({super.key, required this.title, required this.hint, required this.actions});

  final Widget title;
  final String hint;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final text = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      title,
      const SizedBox(height: 2),
      Text(hint, style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
    ]);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: LayoutBuilder(
        builder: (_, box) => box.maxWidth < 640
            ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                text,
                const SizedBox(height: 8),
                Wrap(spacing: 8, runSpacing: 8, children: actions),
              ])
            : Row(children: [
                Expanded(child: text),
                Wrap(spacing: 8, runSpacing: 8, children: actions),
              ]),
      ),
    );
  }
}
