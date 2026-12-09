import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../l10n/app_localizations.dart';
import '../data/procurement_repository.dart';
import '../domain/procurement.dart';
import 'pc_ui.dart';

String pcAlertKindLabel(AppLocalizations l, String kind) => switch (kind) {
      'not_delivered' => l.alKindNotDelivered,
      'short' => l.alKindShort,
      _ => l.alKindUnshipped,
    };

String pcAlertGuide(AppLocalizations l, String kind) => switch (kind) {
      'not_delivered' => l.alGuideNotDelivered,
      'short' => l.alGuideShort,
      _ => l.alGuideUnshipped,
    };

String pcAlertActionName(AppLocalizations l, String action) => switch (action) {
      'remind' => l.alActName_remind,
      'wait' => l.alActName_wait,
      'cancel_rest' => l.alActName_cancel_rest,
      'reorder' => l.alActName_reorder,
      'accept' => l.alActName_accept,
      _ => l.alActName_note,
    };

/// What can be done about an alert of [kind].
List<(String, String Function(AppLocalizations), IconData)> pcAlertActions(String kind) => [
      if (kind != 'unshipped') ('remind', (l) => l.alActRemind, Icons.mark_email_unread_outlined),
      ('wait', (l) => l.alActWait, Icons.event_outlined),
      if (kind != 'unshipped') ('cancel_rest', (l) => l.alActCancelRest, Icons.remove_shopping_cart_outlined),
      if (kind != 'unshipped') ('reorder', (l) => l.alActReorder, Icons.replay),
      ('accept', (l) => l.alActAccept, Icons.task_alt),
      ('note', (l) => l.alActNote, Icons.edit_note),
    ];

/// The 35-day alerts, by kind: what it means and what to do (the guide),
/// then each line — how many remain, who ordered it, what was done last —
/// with the things a person can do about it, each kept (0253).
class PcAlertPanel extends ConsumerWidget {
  const PcAlertPanel({super.key, required this.list});

  final List<PcAlert> list;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final s = t.colorScheme;
    final rights = ref.watch(pcRightsProvider);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final kind in const ['not_delivered', 'short', 'unshipped'])
        if (list.any((a) => a.kind == kind)) ...[
          Container(
            key: ValueKey('alert-guide-$kind'),
            margin: const EdgeInsets.fromLTRB(16, 4, 16, 4),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: s.errorContainer.withValues(alpha: 0.35), borderRadius: BorderRadius.circular(8)),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.lightbulb_outline, size: 18, color: s.error),
              const SizedBox(width: 8),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${pcAlertKindLabel(l, kind)}（${list.where((a) => a.kind == kind).length}）',
                      style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                  Text(pcAlertGuide(l, kind), style: t.textTheme.bodySmall),
                ]),
              ),
            ]),
          ),
          for (final a in list.where((a) => a.kind == kind))
            ListTile(
              key: ValueKey('alert-${a.caseId}-${a.label}'),
              leading: CircleAvatar(
                backgroundColor: s.errorContainer,
                foregroundColor: s.onErrorContainer,
                child: Text('${a.days}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              ),
              title: Text(a.label),
              subtitle: Text([
                [
                  if (a.orderNo != null) a.orderNo!,
                  a.caseNo,
                  if (a.supplierName != null) a.supplierName!,
                  if (a.classCode != null) a.classCode!,
                  l.pcWishDateShort(fmtDay(a.wishDate)),
                  if (a.ownerName != null) l.alOwner(a.ownerName!),
                ].join(' · '),
                if (a.lastAction != null)
                  l.alLast(
                      [
                        pcAlertActionName(l, a.lastAction!.action),
                        if (a.lastAction!.until != null) l.alUntil(fmtDay(a.lastAction!.until)),
                        if (a.lastAction!.note != null) a.lastAction!.note!,
                      ].join(' '),
                      a.lastAction!.by ?? '',
                      fmtAt(a.lastAction!.at)),
              ].join('\n')),
              isThreeLine: a.lastAction != null,
              trailing: Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 4, children: [
                Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text(l.alRemaining(a.remaining), style: TextStyle(color: s.error, fontWeight: FontWeight.w700)),
                  Text(l.pcAlertQty(fmtQty(a.shipped), fmtQty(a.target), fmtQty(a.delivered - a.shipped)),
                      style: t.textTheme.bodySmall),
                ]),
                if (rights.edit || rights.receive || rights.ship)
                  PopupMenuButton<String>(
                    key: ValueKey('alert-act-${a.caseId}-${a.lineId}'),
                    tooltip: l.alWhat,
                    icon: const Icon(Icons.more_vert),
                    itemBuilder: (_) => [
                      for (final (code, label, icon) in pcAlertActions(a.kind))
                        PopupMenuItem(
                          value: code,
                          key: ValueKey('alert-act-$code'),
                          child: ListTile(dense: true, leading: Icon(icon), title: Text(label(l))),
                        ),
                    ],
                    onSelected: (code) => pcAlertAct(context, ref, [a], code),
                  ),
              ]),
              onTap: () => context.go(a.orderId == null ? AppRoutes.caseDetail(a.caseId) : AppRoutes.order(a.orderId!)),
            ),
        ],
    ]);
  }
}

/// A person's action on [items]: a note (and, to wait, the day) asked for,
/// then kept; to order again, the case is opened where that is done.
Future<void> pcAlertAct(BuildContext context, WidgetRef ref, List<PcAlert> items, String action) async {
  final l = AppLocalizations.of(context);
  final got = await showDialog<({String note, DateTime? until})>(
    context: context,
    builder: (_) => _ActDialog(items: items, action: action),
  );
  if (got == null || !context.mounted) return;
  final r = await pcRun(context,
      ref.read(procurementRepositoryProvider).alertAct(items, action, until: got.until, note: got.note.isEmpty ? null : got.note));
  if (r == null || !context.mounted) return;
  ref.invalidate(pcAlertsProvider);
  ref.invalidate(pcDashboardProvider);
  pcToast(context, l.alActDone);
  if (action == 'reorder') context.go(AppRoutes.caseDetail(items.first.caseId));
}

class _ActDialog extends StatefulWidget {
  const _ActDialog({required this.items, required this.action});

  final List<PcAlert> items;
  final String action;

  @override
  State<_ActDialog> createState() => _ActDialogState();
}

class _ActDialogState extends State<_ActDialog> {
  final _note = TextEditingController();
  late DateTime? _until = widget.action == 'wait' ? DateTime.now().add(const Duration(days: 14)) : null;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(pcAlertActions(widget.items.first.kind).firstWhere((x) => x.$1 == widget.action).$2(l)),
      content: SizedBox(
        width: 420,
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(widget.items.map((a) => '${a.caseNo} ${a.label}').join('\n'), style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 8),
          if (widget.action == 'wait')
            OutlinedButton.icon(
              key: const ValueKey('alert-act-until'),
              icon: const Icon(Icons.event),
              label: Text(l.alUntil(fmtDay(_until))),
              onPressed: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: _until!,
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (d != null) setState(() => _until = d);
              },
            ),
          TextField(
            key: const ValueKey('alert-act-note'),
            controller: _note,
            maxLines: 3,
            decoration: InputDecoration(hintText: l.alActNoteHint),
          ),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.pcCancel)),
        FilledButton(
          key: const ValueKey('alert-act-ok'),
          onPressed: () => Navigator.of(context).pop((note: _note.text.trim(), until: _until)),
          child: Text(l.alActOk),
        ),
      ],
    );
  }
}
