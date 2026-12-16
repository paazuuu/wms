import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/ui/state_views.dart';
import '../../../l10n/app_localizations.dart';
import '../data/procurement_repository.dart';
import '../domain/procurement.dart';
import 'pc_ui.dart';

/// 書類: every document made along the way — 発注書, 比較表, 請求書,
/// パッキングリスト, インボイス — newest first, by kind or a word, with the way
/// to its order, supplier or shipment, and to open, download or replace it.
class DocumentsScreen extends ConsumerStatefulWidget {
  const DocumentsScreen({super.key});

  @override
  ConsumerState<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends ConsumerState<DocumentsScreen> {
  static const _kinds = ['order_sheet', 'comparison', 'received', 'invoice', 'packing_list', 'other'];
  final _q = TextEditingController();
  String? _kind;
  PcAudience? _audience;
  String? _word;
  bool _latest = true;

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final key = (_kind, _word, _latest);
    final list = ref.watch(pcDocsProvider(key));
    return Scaffold(
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.navDocuments, style: t.textTheme.headlineSmall),
            Text(l.navDocumentsHelp, style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant)),
            const SizedBox(height: 12),
            const PcOfficePanel(),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
            SizedBox(
              width: 280,
              child: TextField(
                key: const ValueKey('docs-q'),
                controller: _q,
                decoration: InputDecoration(
                    isDense: true, prefixIcon: const Icon(Icons.search), hintText: l.docsSearchHint, border: const OutlineInputBorder()),
                onSubmitted: (v) => setState(() => _word = v.trim().isEmpty ? null : v.trim()),
              ),
            ),
            ChoiceChip(label: Text(l.pcFilterAll), selected: _kind == null, onSelected: (_) => setState(() => _kind = null)),
            for (final k in _kinds)
              if (ref.watch(pcRightsProvider).edit || !const {'invoice', 'comparison'}.contains(k))
              ChoiceChip(
                key: ValueKey('docs-kind-$k'),
                label: Text(pcDocLabel(l, k)),
                selected: _kind == k,
                onSelected: (_) => setState(() => _kind = _kind == k ? null : k),
              ),
            // 社外用・社内用・受け取り: what goes out kept apart from what is ours.
            for (final a in PcAudience.values)
              ChoiceChip(
                key: ValueKey('docs-aud-${a.name}'),
                avatar: const Icon(Icons.filter_alt_outlined, size: 16),
                label: Text(pcAudienceLabel(l, a)),
                selected: _audience == a,
                onSelected: (_) => setState(() => _audience = _audience == a ? null : a),
              ),
            FilterChip(
              key: const ValueKey('docs-all-versions'),
              label: Text(l.docsAllVersions),
              selected: !_latest,
              onSelected: (v) => setState(() => _latest = !v),
            ),
          ]),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: list.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => ErrorStateView(message: '$e', onRetry: () => ref.invalidate(pcDocsProvider(key))),
            data: (got) {
              final all = _audience == null
                  ? got
                  : [for (final x in got) if (pcDocAudience(x.doc.kind, received: x.received) == _audience) x];
              return pcDocsFor(ref.watch(pcRightsProvider), all).isEmpty
                ? EmptyStateView(icon: Icons.folder_copy_outlined, title: l.docsNone, message: l.docsNoneHelp)
                : RefreshIndicator(
                    onRefresh: () async => ref.invalidate(pcDocsProvider(key)),
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                      itemCount: pcDocsFor(ref.watch(pcRightsProvider), all).length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (_, i) => _DocRowTile(pcDocsFor(ref.watch(pcRightsProvider), all)[i],
                          onChanged: () => ref.invalidate(pcDocsProvider(key))),
                    ),
                  );
            },
          ),
        ),
      ]),
    );
  }
}

class _DocRowTile extends StatelessWidget {
  const _DocRowTile(this.row, {required this.onChanged});

  final PcDocRow row;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final d = row.doc;
    final links = <(IconData, String, String)>[
      if (row.orderNo != null && d.orderId != null) (Icons.request_quote_outlined, row.orderNo!, AppRoutes.order(d.orderId!)),
      if (d.caseId != null)
        (Icons.storefront_outlined, [row.caseNo, row.supplierName].whereType<String>().join(' '), AppRoutes.caseDetail(d.caseId!)),
      if (d.shipmentId != null) (Icons.local_shipping_outlined, row.shipNo ?? '#${d.shipmentId}', AppRoutes.shipment(d.shipmentId!)),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        row.received
            ? PcDocTile(d, label: pcReceivedLabel(l, row.sub), readOnly: true)
            : PcDocTile(d, who: row.versions > 1 ? l.docsVersions(row.versions) : null, onChanged: onChanged),
        Wrap(spacing: 6, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
          PcAudienceMark(pcDocAudience(d.kind, received: row.received)),
          if (row.orderNo != null && d.orderId == null) Chip(visualDensity: VisualDensity.compact, label: Text(row.orderNo!)),
          for (final (icon, label, path) in links)
            ActionChip(
              visualDensity: VisualDensity.compact,
              avatar: Icon(icon, size: 16),
              label: Text(label),
              onPressed: () => context.go(path),
            ),
        ]),
      ]),
    );
  }
}

/// The documents one may see (0271): the warehouse sees the order sheets,
/// packing lists and the like; prices, invoices, payments and the export
/// and tax papers are for 発注・税務 and the administrators.
List<PcDocRow> pcDocsFor(PcRights r, List<PcDocRow> rows) => r.edit
    ? rows
    : [
        for (final x in rows)
          if (!const {'invoice', 'comparison', 'other:export_permit', 'other:bl_awb'}.contains(x.doc.kind) &&
              !const {'invoice_file', 'payment_file'}.contains(x.sub))
            x,
      ];
