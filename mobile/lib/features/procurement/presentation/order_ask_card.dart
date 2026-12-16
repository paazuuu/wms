import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_result.dart';
import '../../../core/router/app_router.dart';
import '../../../l10n/app_localizations.dart';
import '../data/procurement_repository.dart';
import '../domain/order_ask.dart';
import 'pc_ui.dart';

/// 注文AI on the dashboard (0281): a loose question — a 品番, a JAN, a name,
/// a month, a supplier — answered from the orders, with what was looked
/// for, the orders and shipments to open, the lines found and the prices
/// seen before.
class PcAskCard extends ConsumerStatefulWidget {
  const PcAskCard({super.key});

  @override
  ConsumerState<PcAskCard> createState() => _PcAskCardState();
}

class _PcAskCardState extends ConsumerState<PcAskCard> {
  final _q = TextEditingController();
  bool _busy = false;
  PcAsk? _got;
  String? _error;
  bool _allLines = false;

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  Future<void> _ask() async {
    final q = _q.text.trim();
    if (q.isEmpty || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final r = await ref.read(procurementRepositoryProvider).askOrders(q);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _allLines = false;
      switch (r) {
        case ApiSuccess(:final data):
          _got = data;
        case ApiFailure(:final message):
          _got = null;
          _error = message;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final got = _got;
    return PcSection(
      title: l.askTitle,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: TextField(
              key: const ValueKey('ask-q'),
              controller: _q,
              minLines: 1,
              maxLines: 3,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _ask(),
              decoration: InputDecoration(
                isDense: true,
                border: const OutlineInputBorder(),
                labelText: l.askHint,
                helperText: l.askExample,
                helperMaxLines: 3,
                prefixIcon: const Icon(Icons.auto_awesome_outlined),
              ),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton.icon(
            key: const ValueKey('ask-go'),
            onPressed: _busy ? null : _ask,
            icon: _busy
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.search, size: 18),
            label: Text(l.askGo),
          ),
        ]),
        if (_busy) ...[
          const SizedBox(height: 12),
          Text(l.askAsking, style: t.textTheme.bodySmall),
        ],
        if (_error != null) ...[
          const SizedBox(height: 12),
          Text(pcErrorText(l, _error!), key: const ValueKey('ask-error'), style: TextStyle(color: t.colorScheme.error)),
        ],
        if (got != null && !_busy) ..._result(context, l, got),
      ]),
    );
  }

  List<Widget> _result(BuildContext context, AppLocalizations l, PcAsk a) {
    final t = Theme.of(context);
    final s = t.colorScheme;
    final small = t.textTheme.bodySmall;
    final noAi = !a.ai && a.aiError != null;
    final lines = _allLines ? a.lines : a.lines.take(8).toList();
    return [
      const SizedBox(height: 16),
      // The answer.
      if (a.answer != null)
        Container(
          key: const ValueKey('ask-answer'),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: s.primaryContainer.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(8),
          ),
          child: SelectableText(a.answer!, style: t.textTheme.bodyMedium),
        )
      else if (a.total == 0 && a.prices.isEmpty)
        Text(l.askNothing, key: const ValueKey('ask-nothing')),
      if (noAi) ...[
        const SizedBox(height: 8),
        Row(children: [
          Icon(Icons.info_outline, size: 16, color: Colors.amber.shade800),
          const SizedBox(width: 6),
          Expanded(
            child: Text(l.askNoAi(_aiReason(l, a.aiError!)), key: const ValueKey('ask-no-ai'), style: small),
          ),
        ]),
      ],
      for (final w in a.widened) ...[
        const SizedBox(height: 6),
        Row(children: [
          Icon(Icons.unfold_more, size: 16, color: Colors.amber.shade800),
          const SizedBox(width: 6),
          Expanded(child: Text(_widenText(l, w), style: small)),
        ]),
      ],
      // What was looked for.
      if (!a.plan.isEmpty) ...[
        const SizedBox(height: 12),
        Text(l.askSearched, style: small?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Wrap(spacing: 6, runSpacing: 6, key: const ValueKey('ask-plan'), children: [
          for (final (label, v) in [
            (l.askCodes, a.plan.codes),
            (l.askWords, a.plan.words),
            (l.askSuppliers, a.plan.suppliers),
            (l.askOrderNos, a.plan.orders),
            (l.askShipNos, a.plan.ships),
          ])
            if (v.isNotEmpty) Chip(visualDensity: VisualDensity.compact, label: Text('$label: ${v.join('・')}')),
          if (a.plan.from != null || a.plan.to != null)
            Chip(
              visualDensity: VisualDensity.compact,
              label: Text(l.askDays(
                  '${a.plan.from == null ? '' : fmtDay(a.plan.from)}〜${a.plan.to == null ? '' : fmtDay(a.plan.to)}',
                  _onText(l, a.plan.dateOf))),
            ),
        ]),
      ],
      // Where to go.
      if (a.targets.isNotEmpty) ...[
        const SizedBox(height: 12),
        Text(l.askGoTo, style: small?.copyWith(fontWeight: FontWeight.w700)),
        for (final g in a.targets)
          ListTile(
            key: ValueKey('ask-go-${g.kind.name}-${g.id}'),
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: Icon(switch (g.kind) {
              PcAskKind.order => Icons.request_quote_outlined,
              PcAskKind.kase => Icons.storefront_outlined,
              PcAskKind.shipment => Icons.local_shipping_outlined,
            }, color: s.primary),
            title: Text('${_kindText(l, g.kind)}  ${g.label}'),
            subtitle: g.why.isEmpty ? null : Text(g.why),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.go(switch (g.kind) {
              PcAskKind.order => AppRoutes.order(g.id),
              PcAskKind.kase => AppRoutes.caseDetail(g.id),
              PcAskKind.shipment => AppRoutes.shipment(g.id),
            }),
          ),
      ],
      // The lines found.
      if (a.lines.isNotEmpty) ...[
        const SizedBox(height: 12),
        Text(l.askLines(a.total), key: const ValueKey('ask-lines'), style: small?.copyWith(fontWeight: FontWeight.w700)),
        if (a.total > a.lines.length) Text(l.askLinesShown(a.lines.length, a.total), style: small),
        for (final x in lines) _line(context, l, x),
        if (!_allLines && a.lines.length > lines.length)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              key: const ValueKey('ask-more'),
              onPressed: () => setState(() => _allLines = true),
              child: Text('+${a.lines.length - lines.length}'),
            ),
          ),
      ],
      // The prices seen before.
      if (a.prices.isNotEmpty) ...[
        const SizedBox(height: 12),
        Text(l.askPrices, key: const ValueKey('ask-prices'), style: small?.copyWith(fontWeight: FontWeight.w700)),
        for (final p in a.prices.take(10))
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Text(
              [
                fmtDay(p.on),
                p.supplier,
                p.code,
                p.name,
                if (p.unitPrice != null) '@ ${fmtMoney(p.unitPrice)}',
                p.file,
              ].whereType<String>().join('  '),
              style: small,
            ),
          ),
      ],
    ];
  }

  Widget _line(BuildContext context, AppLocalizations l, PcAskLine x) {
    final small = Theme.of(context).textTheme.bodySmall;
    String q(int? v) => v == null ? '—' : fmtQty(v);
    final head = [
      x.orderNo ?? x.caseNo,
      x.supplier ?? l.askNotSent,
      if (x.orderDay != null) fmtDay(x.orderDay),
    ].whereType<String>().join(' · ');
    final what = [x.code, x.name, if (x.jan != null) 'JAN ${x.jan}'].whereType<String>().join('  ');
    final go = x.orderId != null
        ? AppRoutes.order(x.orderId!)
        : (x.caseId != null ? AppRoutes.caseDetail(x.caseId!) : null);
    return InkWell(
      onTap: go == null ? null : () => context.go(go),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(head, style: const TextStyle(fontWeight: FontWeight.w600)),
          Text(what),
          Text(l.askNums(q(x.wished), q(x.confirmed), q(x.delivered), q(x.shipped)), style: small),
          for (final sh in x.ships)
            Text(
              '${l.askShipLine(sh.no ?? '', fmtDay(sh.on), sh.to ?? '', q(sh.qty))}'
              '${sh.status == 'planned' ? '（${l.askPlanned}）' : ''}',
              style: small,
            ),
        ]),
      ),
    );
  }
}

String _aiReason(AppLocalizations l, String e) => switch (e) {
      'quota' => l.askAiQuota,
      'no_key' => l.askAiNoKey,
      _ => e,
    };

String _widenText(AppLocalizations l, String w) => switch (w) {
      'days' => l.askWidenDays,
      'supplier' => l.askWidenSupplier,
      _ => l.askWidenCodes,
    };

String _onText(AppLocalizations l, String on) => switch (on) {
      'order' => l.askOnOrder,
      'answer' => l.askOnAnswer,
      'confirm' => l.askOnConfirm,
      'delivery' => l.askOnDelivery,
      'invoice' => l.askOnInvoice,
      'shipment' => l.askOnShipment,
      _ => l.askOnAny,
    };

String _kindText(AppLocalizations l, PcAskKind k) => switch (k) {
      PcAskKind.order => l.askKindOrder,
      PcAskKind.kase => l.askKindCase,
      PcAskKind.shipment => l.askKindShipment,
    };
