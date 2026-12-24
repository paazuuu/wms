import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/ui/menu_button.dart';
import '../../../core/api/api_result.dart';
import '../../../core/router/app_router.dart';
import '../../../l10n/app_localizations.dart';
import '../data/pc_export.dart';
import '../data/procurement_repository.dart';
import '../domain/order.dart';
import '../domain/procurement.dart';
import 'bill_match_table.dart';
import 'flow_stepper.dart';
import 'invoice_screen.dart';
import 'order_change.dart';
import 'order_proposal.dart';
import 'pc_ui.dart';
import 'step_screen.dart';

/// The paper that goes out at a stage: 発注書 (Excel①) with the inquiry, the
/// 比較表 to weigh an answer, the 最終案 after our reply, the 正式発注書 once
/// ordered. The three order sheets are versions of one 発注書.
enum PcSendDoc { orderSheet, comparison, finalOffer, purchaseOrder }

/// The step a supplier's case waits for, in the order of the work: its
/// answer, our reply (最終案), the formal order, the delivery, the invoice and
/// payment (they come with the goods or after them; a bill that comes first
/// can be recorded any time from the others). Null when closed, or when all came and it is paid.
PcStepKind? pcNextStep(PcCase c) => switch (c.status) {
      PcStatus.closed => null,
      PcStatus.inquiry => PcStepKind.answer,
      PcStatus.answered => PcStepKind.reply,
      // ③ is the order (0293): a case left at 返答 from before goes on as ordered.
      PcStatus.replied || PcStatus.confirmed => PcStepKind.delivery,
      PcStatus.delivered => c.isPaid ? null : PcStepKind.invoice,
    };

/// Whether the supplier has answered and nothing is ordered yet: the
/// proposal of the order can be made (0280).
bool pcCanPropose(PcCase c) => c.status == PcStatus.answered || c.status == PcStatus.replied;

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
      PcStatus.confirmed => c.isPaid ? l.hintWaitDelivery : l.hintOrdered,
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
Future<void> pcSendOut(BuildContext context, WidgetRef ref, PcCase c, PcSendDoc d) =>
    _sendOut(context, ProviderScope.containerOf(context), c, d);

Future<void> _sendOut(BuildContext context, ProviderContainer box, PcCase c, PcSendDoc d) async {
  final l = AppLocalizations.of(context);
  final repo = box.read(procurementRepositoryProvider);
  final owner = box.read(pcRightsProvider).edit ? PcDocOwner.pcCase(c.id) : null;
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
  // What was said of the step before is not of this one.
  ScaffoldMessenger.maybeOf(context)?.clearSnackBars();
  // A share of a supplier's bill (0294) is set on that bill.
  final billId = k == PcStepKind.invoice ? c.invoices.lastOrNull?.billId : null;
  if (billId != null) {
    context.go(AppRoutes.bill(billId));
    return false;
  }
  final ok = await Navigator.of(context).push<bool>(MaterialPageRoute(
      builder: (_) => k == PcStepKind.invoice
          // One invoice per case, as a rule: the step opens the last one again.
          ? InvoiceScreen(pcCase: c, invoice: c.invoices.lastOrNull)
          : StepScreen(pcCase: c, kind: k)));
  return ok == true;
}

/// The steps a supplier's case can be given again, in the order of the work.
const _again = [PcStepKind.answer, PcStepKind.reply, PcStepKind.confirm, PcStepKind.delivery, PcStepKind.invoice, PcStepKind.note];

bool _may(PcRights r, PcStepKind k) => k == PcStepKind.delivery ? r.receive : r.edit;

/// What passing [k] without a file records, in a sentence.
String pcSkipMeaning(AppLocalizations l, PcStepKind k) => switch (k) {
      PcStepKind.answer => l.skipAnswer,
      PcStepKind.reply => l.skipReply,
      PcStepKind.confirm => l.skipConfirm,
      PcStepKind.invoice => l.skipInvoice,
      _ => l.skipDelivery,
    };

/// Asks before passing [k] of [c] without a file — what will be recorded,
/// when, and a note — then records it. True when it was.
Future<bool> pcSkipStep(BuildContext context, ProviderContainer box, PcCase c, PcStepKind k) async {
  final l = AppLocalizations.of(context);
  final note = TextEditingController(text: l.skipNoteDefault);
  var at = DateTime.now();
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, set) => AlertDialog(
        key: const ValueKey('skip-dialog'),
        icon: const Icon(Icons.fast_forward),
        title: Text(l.skipTitle(pcStepLabel(l, k))),
        content: SizedBox(
          width: 460,
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(pcSkipMeaning(l, k)),
            const SizedBox(height: 12),
            InputDecorator(
              decoration: InputDecoration(labelText: l.skipWhen, border: const OutlineInputBorder()),
              child: InkWell(
                onTap: () async {
                  final d = await pickDayTime(ctx, at);
                  if (d != null) set(() => at = d);
                },
                child: Text(fmtAt(at)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const ValueKey('skip-note'),
              controller: note,
              decoration: InputDecoration(labelText: l.pcNote, border: const OutlineInputBorder()),
            ),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(l.pcCancel)),
          FilledButton.icon(
            key: const ValueKey('skip-confirm'),
            onPressed: () => Navigator.of(ctx).pop(true),
            icon: const Icon(Icons.fast_forward),
            label: Text(l.skipDo),
          ),
        ],
      ),
    ),
  );
  final text = note.text.trim();
  WidgetsBinding.instance.addPostFrameCallback((_) => note.dispose());
  if (ok != true || !context.mounted) return false;
  final id = await pcRun(context, box.read(procurementRepositoryProvider).skipStep(c.id, k, at: at, note: text.isEmpty ? null : text));
  return id != null;
}

/// After a step of case [caseId] was recorded (or skipped): a window says it
/// is done and where the case now stands on its way, what comes next and
/// what to send — and goes straight on to the next step, skips it, sends
/// the paper, or (all done) opens packing. One step after another until
/// "あとで".
Future<void> pcGuideAfter(BuildContext context, int caseId, PcStepKind done,
    {bool skipped = false, required VoidCallback onChanged}) async {
  final box = ProviderScope.containerOf(context);
  final nav = Navigator.of(context, rootNavigator: true);
  final router = GoRouter.maybeOf(context);
  final repo = box.read(procurementRepositoryProvider);
  var last = done;
  var wasSkipped = skipped;
  var announce = true;
  for (var round = 0; round < 12; round++) {
    final got = await repo.get(caseId);
    if (got is! ApiSuccess<PcCase> || !nav.mounted) return;
    final c = got.data;
    final next = pcNextStep(c);
    final rights = box.read(pcRightsProvider);
    final choice = await showDialog<String>(
      context: nav.context,
      builder: (_) => _StepDoneDialog(c: c, done: last, skipped: wasSkipped, next: next, rights: rights, announce: announce),
    );
    if (!nav.mounted) return;
    switch (choice) {
      case 'next':
        if (!await pcOpenStep(nav.context, c, next!)) return;
        onChanged();
        (last, wasSkipped, announce) = (next, false, true);
      case 'skip':
        if (!await pcSkipStep(nav.context, box, c, next!)) {
          announce = false;
          continue;
        }
        onChanged();
        (last, wasSkipped, announce) = (next, true, true);
      case 'final':
        if (!await pcOrderFinal(nav.context, c)) {
          announce = false;
          continue;
        }
        onChanged();
        (last, wasSkipped, announce) = (PcStepKind.confirm, false, true);
      case 'doc':
        await _sendOut(nav.context, box, c, pcSendDoc(c)!);
        onChanged();
        announce = false;
      case 'owed':
        router?.go(AppRoutes.undeliveredFor(c.orderNo ?? c.caseNo, show: 'open'));
        return;
      case 'packing':
        router?.go(AppRoutes.shipmentNewFor(c.classCode, ai: true));
        return;
      default:
        return;
    }
  }
}

class _StepDoneDialog extends StatelessWidget {
  const _StepDoneDialog(
      {required this.c, required this.done, required this.skipped, required this.next, required this.rights, required this.announce});

  final PcCase c;
  final PcStepKind done;
  final bool skipped;
  final PcStepKind? next;
  final PcRights rights;

  /// The step was just done (else: the same window again, after a paper).
  final bool announce;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final doc = pcSendDoc(c);
    final stock = c.lines.fold<int>(0, (a, x) => a + (x.stock > 0 ? x.stock : 0));
    final owed = c.lines.where((x) => (x.confirmed ?? 0) > (x.delivered ?? 0)).length;
    final label = pcStepLabel(l, done);
    return AlertDialog(
      key: const ValueKey('step-done-dialog'),
      icon: Icon(skipped ? Icons.fast_forward : Icons.check_circle, size: 40, color: skipped ? t.colorScheme.secondary : t.colorScheme.primary),
      title: Text(announce ? (skipped ? l.stepSkippedTitle(label) : l.stepDoneTitle(label)) : (c.supplierName ?? c.caseNo)),
      content: SizedBox(
        width: 640,
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text([c.caseNo, if (c.supplierName != null) c.supplierName!].join('  '), textAlign: TextAlign.center,
              style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
          const SizedBox(height: 12),
          PcFlowStepper(stages: pcCaseStages(c), now: next == null ? null : pcStageOfStep(next!), compact: true),
          const SizedBox(height: 16),
          if (next != null) ...[
            Text(l.nextIs(pcStepLabel(l, next!)), textAlign: TextAlign.center,
                style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: t.colorScheme.primary)),
            const SizedBox(height: 4),
            Text(pcNextHint(l, c), textAlign: TextAlign.center),
          ] else ...[
            Text(l.nextWorkDone, textAlign: TextAlign.center, style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(stock > 0 ? l.hintDelivered : l.nextWorkNone, textAlign: TextAlign.center),
          ],
          // Not all came: said where to look for the rest later.
          if (done == PcStepKind.delivery && owed > 0) ...[
            const SizedBox(height: 16),
            Text(l.unDoneLeft('$owed'), key: const ValueKey('guide-owed'), textAlign: TextAlign.center,
                style: TextStyle(color: Colors.amber.shade800)),
            Center(
              child: TextButton.icon(
                key: const ValueKey('guide-owed-search'),
                onPressed: () => Navigator.of(context).pop('owed'),
                icon: const Icon(Icons.search, size: 18),
                label: Text(l.unFindHere),
              ),
            ),
          ],
        ]),
      ),
      actionsOverflowButtonSpacing: 8,
      actions: [
        TextButton(key: const ValueKey('guide-later'), onPressed: () => Navigator.of(context).pop(), child: Text(l.later)),
        if (doc != null && rights.edit)
          OutlinedButton.icon(
            key: const ValueKey('guide-doc'),
            onPressed: () => Navigator.of(context).pop('doc'),
            icon: const Icon(Icons.file_download_outlined, size: 18),
            label: Text(pcSendDocLabel(l, doc)),
          ),
        if (pcCanOrderFinal(c) && rights.edit)
          FilledButton.tonalIcon(
            key: const ValueKey('guide-final-order'),
            onPressed: () => Navigator.of(context).pop('final'),
            icon: const Icon(Icons.verified_outlined, size: 18),
            label: Text(l.foButton),
          ),
        if (next != null && _may(rights, next!)) ...[
          MenuButton(key: const ValueKey('guide-more'), tooltip: l.mnMore, actions: [
            MenuAction(l.skipNoFile, () => Navigator.of(context).pop('skip'), icon: Icons.fast_forward, key: const ValueKey('guide-skip')),
          ]),
          FilledButton.icon(
            key: const ValueKey('guide-next'),
            onPressed: () => Navigator.of(context).pop('next'),
            icon: Icon(pcStepIcon(next!), size: 18),
            label: Text(l.goRecord(pcStepLabel(l, next!))),
          ),
        ],
        if (next == null && stock > 0 && rights.ship)
          FilledButton.icon(
            key: const ValueKey('guide-packing'),
            onPressed: () => Navigator.of(context).pop('packing'),
            icon: const Icon(Icons.pallet, size: 18),
            label: Text(l.goPacking),
          ),
      ],
    );
  }
}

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
    final finalOne = pcCanOrderFinal(c) && rights.edit;
    final others = [
      for (final k in const [PcStepKind.answer, PcStepKind.reply, PcStepKind.confirm, PcStepKind.delivery, PcStepKind.invoice,
        PcStepKind.note])
        if (k != next && _may(rights, k)) k,
    ];
    Future<void> open(PcStepKind k) async {
      if (!await pcOpenStep(context, c, k)) return;
      onChanged();
      if (context.mounted) await pcGuideAfter(context, c.id, k, onChanged: onChanged);
    }

    Future<void> skip(PcStepKind k) async {
      if (!await pcSkipStep(context, ProviderScope.containerOf(context), c, k)) return;
      onChanged();
      if (context.mounted) await pcGuideAfter(context, c.id, k, skipped: true, onChanged: onChanged);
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
          PcBillIssueLine(c),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            // 最終案のまま正式発注: the 最終案 recorded becomes the order in one go.
            if (finalOne)
              FilledButton.icon(
                key: const ValueKey('final-order'),
                onPressed: () async {
                  if (!await pcOrderFinal(context, c)) return;
                  onChanged();
                  if (context.mounted) await pcGuideAfter(context, c.id, PcStepKind.confirm, onChanged: onChanged);
                },
                icon: const Icon(Icons.verified_outlined),
                label: Text(l.foButton),
              ),
            // 正式発注の提案 (0280): from the supplier's answer, once it came.
            if (pcCanPropose(c) && rights.edit)
              FilledButton.tonalIcon(
                key: const ValueKey('proposal'),
                onPressed: () async {
                  if (await pcOpenProposal(context, c)) onChanged();
                },
                icon: const Icon(Icons.playlist_add_check),
                label: Text(l.ppButton),
              ),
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
            // One main button: 最終案のまま when it can be, else the step itself.
            if (next != null && _may(rights, next) && finalOne)
              OutlinedButton.icon(
                key: ValueKey('step-${next.name}'),
                onPressed: () => open(next),
                icon: Icon(pcStepIcon(next)),
                label: Text(l.pcRecordStep(pcStepLabel(l, next))),
              )
            else if (next != null && _may(rights, next))
              FilledButton.icon(
                key: ValueKey('step-${next.name}'),
                onPressed: () => open(next),
                icon: Icon(pcStepIcon(next)),
                label: Text(l.pcRecordStep(pcStepLabel(l, next))),
              ),
            MenuButton(key: const ValueKey('step-others'), label: l.nwMore, icon: Icons.edit_note, actions: [
              for (final k in others)
                MenuAction(l.pcRecordStep(pcStepLabel(l, k)), () => open(k), icon: pcStepIcon(k), key: ValueKey('step-${k.name}')),
            ]),
            MenuButton(key: const ValueKey('step-more-menu'), tooltip: l.mnMore, actions: [
              // 正式発注を直す (0280): add, raise, cancel a part or a product.
              if (pcCanChangeOrder(c) && rights.edit)
                MenuAction(l.chButton, () async {
                  if (await pcOpenOrderChange(context, c, orderNo: c.orderNo)) onChanged();
                }, icon: Icons.edit_note, key: const ValueKey('order-change')),
              if (next != null && _may(rights, next))
                MenuAction(l.skipNoFile, () => skip(next), icon: Icons.fast_forward, key: ValueKey('skip-step-${next.name}')),
            ]),
          ]),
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
    // Every supplier not closed: its next step, and any other step again
    // (each step can take several passes: parts that come apart, a fix).
    final open = [for (final c in o.cases) if (c.status != PcStatus.closed) c];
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
            PcBillIssueLine(c),
          ]),
          hint: pcNextStep(c) == null ? l.nwAllDone : pcNextHint(l, c),
          actions: [
            if (pcCanOrderFinal(c) && rights.edit)
              FilledButton.icon(
                key: ValueKey('next-final-order-${c.id}'),
                onPressed: () async {
                  if (!await pcOrderFinal(context, c)) return;
                  onChanged();
                  if (context.mounted) await pcGuideAfter(context, c.id, PcStepKind.confirm, onChanged: onChanged);
                },
                icon: const Icon(Icons.verified_outlined, size: 18),
                label: Text(l.foButton),
              ),
            // 正式発注の提案 (0280): from the supplier's answer, once it came.
            if (pcCanPropose(c) && rights.edit)
              FilledButton.tonalIcon(
                key: ValueKey('next-proposal-${c.id}'),
                onPressed: () async {
                  if (await pcOpenProposal(context, c)) onChanged();
                },
                icon: const Icon(Icons.playlist_add_check, size: 18),
                label: Text(l.ppButton),
              ),
            if (pcSendDoc(c) case final d?)
              FilledButton.tonal(
                key: ValueKey('next-send-${c.id}'),
                onPressed: () async {
                  await pcSendOut(context, ref, c, d);
                  onChanged();
                },
                child: Text(pcSendDocLabel(l, d)),
              ),
            if (pcNextStep(c) case final k? when _may(rights, k) && !(pcCanOrderFinal(c) && rights.edit))
              FilledButton.icon(
                key: ValueKey('next-step-${c.id}'),
                onPressed: () async {
                  if (!await pcOpenStep(context, c, k)) return;
                  onChanged();
                  if (context.mounted) await pcGuideAfter(context, c.id, k, onChanged: onChanged);
                },
                icon: Icon(pcStepIcon(k), size: 18),
                label: Text(l.pcRecordStep(pcStepLabel(l, k))),
              ),
            MenuButton(key: ValueKey('next-more-${c.id}'), tooltip: l.nwMore, actions: [
              if (pcCanChangeOrder(c) && rights.edit)
                MenuAction(l.chButton, () async {
                  if (await pcOpenOrderChange(context, c, orderNo: o.orderNo)) onChanged();
                }, icon: Icons.edit_note, key: ValueKey('next-change-${c.id}')),
              if (pcNextStep(c) case final k? when _may(rights, k)) ...[
                if (pcCanOrderFinal(c) && rights.edit)
                  MenuAction(l.pcRecordStep(pcStepLabel(l, k)), () async {
                    if (!await pcOpenStep(context, c, k)) return;
                    onChanged();
                    if (context.mounted) await pcGuideAfter(context, c.id, k, onChanged: onChanged);
                  }, icon: pcStepIcon(k), key: ValueKey('next-step-${c.id}')),
                MenuAction(l.skipNoFile, () async {
                  if (!await pcSkipStep(context, ProviderScope.containerOf(context), c, k)) return;
                  onChanged();
                  if (context.mounted) await pcGuideAfter(context, c.id, k, skipped: true, onChanged: onChanged);
                }, icon: Icons.fast_forward, key: ValueKey('next-skip-${c.id}')),
              ],
              for (final k in _again)
                if (k != pcNextStep(c) && _may(rights, k))
                  MenuAction(l.pcRecordStep(pcStepLabel(l, k)), () async {
                    if (!await pcOpenStep(context, c, k)) return;
                    onChanged();
                  }, icon: pcStepIcon(k), key: ValueKey('next-more-${c.id}-${k.name}')),
            ]),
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
                onPressed: () => context.go(AppRoutes.shipmentNewFor(o.classCode, ai: true)),
                icon: const Icon(Icons.pallet, size: 18),
                label: Text(l.goPacking),
              ),
          ],
        ),
    ];
    if (rows.isEmpty) return Text(l.nextWorkNone, style: t.textTheme.bodyMedium);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      for (final (i, r) in rows.indexed) ...[if (i > 0) const Divider(height: 1), r],
      if (open.isNotEmpty && rights.edit)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(l.nwAgainHint, key: const ValueKey('next-again-hint'),
              style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
        ),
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
