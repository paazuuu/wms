import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/ui/open_window.dart';
import '../../../core/ui/state_views.dart';
import '../../../l10n/app_localizations.dart';
import '../../catalog/data/jan_photos.dart';
import '../../procurement/presentation/pc_ui.dart';
import '../../procurement/data/procurement_repository.dart';
import '../../shipping/presentation/carton_dialogs.dart' show pcCartonByLine;
import '../../shipping/presentation/ink_dialog.dart';
import '../data/goods_repository.dart';
import '../domain/goods.dart';
import 'goods_edit.dart';

final _photoProvider = FutureProvider.autoDispose.family<String?, String>((ref, jan) async {
  ref.watch(janPhotosKeptProvider);
  final r = await ref.watch(janPhotoRepositoryProvider).photos([jan], look: true);
  return r.when(success: (xs) => xs.where((x) => x.jan == jan).firstOrNull?.url, failure: (_) => null);
});

/// One product (0309), from the tree: its picture, what it is (Description
/// and the categories above), its carton, the orders and catalogs it is in.
class GoodScreen extends ConsumerWidget {
  const GoodScreen({super.key, required this.goodKey});

  final String goodKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final data = ref.watch(goodsDetailProvider(goodKey));
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(tooltip: l.gdsBack, icon: const Icon(Icons.arrow_back), onPressed: () => context.go(AppRoutes.goods)),
        title: Text(data.valueOrNull?.good.label ?? goodKey, overflow: TextOverflow.ellipsis),
      ),
      body: data.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorStateView(message: '$e', onRetry: () => ref.invalidate(goodsDetailProvider(goodKey))),
        data: (d) => d == null ? Center(child: Text(l.gdsNotFound)) : _body(context, ref, l, d),
      ),
    );
  }

  Widget _body(BuildContext context, WidgetRef ref, AppLocalizations l, GoodsDetail d) {
    final t = Theme.of(context);
    final g = d.good;
    final k = d.kind;
    final canEdit = ref.watch(pcRightsProvider).edit;
    final sub = t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant);
    Widget kv(String label, Widget value) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(width: 190, child: Text(label, style: sub)),
            Expanded(child: value),
          ]),
        );
    String n(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : '$v';
    final path = g.path ?? k?.path ?? const <String>[];
    final carton = [
      if (d.pcs != null) l.gdsCartonPcs('${d.pcs}'),
      if (d.l != null && d.w != null && d.h != null) '${n(d.l!)}×${n(d.w!)}×${n(d.h!)} cm',
      if (d.kg != null) '${n(d.kg!)} kg',
    ].join('・');
    final piece = [if (d.weightG != null) '${n(d.weightG!)} g', if (d.sizeText != null) d.sizeText!].join('・');
    final photo = g.jan == null ? null : ref.watch(_photoProvider(g.jan!)).valueOrNull;
    return ListView(padding: const EdgeInsets.all(16), children: [
      Wrap(spacing: 4, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
        for (final p in path) ...[
          ActionChip(
            visualDensity: VisualDensity.compact,
            label: Text(p),
            onPressed: () => context.go(AppRoutes.goodsFor(p)),
          ),
          const Icon(Icons.chevron_right, size: 16),
        ],
        Text(k?.nameEn ?? l.gdsNoDescription,
            style: TextStyle(fontWeight: FontWeight.w700, color: k == null ? Colors.amber.shade800 : t.colorScheme.primary)),
      ]),
      const SizedBox(height: 12),
      PcSection(
        title: g.label,
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 150,
            height: 150,
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
                color: photo == null ? t.colorScheme.surfaceContainerHighest : Colors.white, borderRadius: BorderRadius.circular(8)),
            clipBehavior: Clip.antiAlias,
            child: photo == null
                ? Center(child: Text(l.picNone, style: sub))
                : Image.network(photo, fit: BoxFit.contain, semanticLabel: g.label, errorBuilder: (_, __, ___) => Center(child: Text(l.picNone))),
          ),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              kv(l.gdsDescription, Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
                SelectableText(k?.nameEn ?? l.gdsNoDescription,
                    style: TextStyle(fontWeight: FontWeight.w700, color: k == null ? Colors.amber.shade800 : null)),
                if (k?.nameJa != null) Text(k!.nameJa!),
                if (g.how != null) Text('（${goodsHow(l, g.how)}）', style: sub),
                if (canEdit && g.code != null)
                  OutlinedButton.icon(
                    key: const ValueKey('good-fix'),
                    onPressed: () async {
                      final tree = await pcRun(context, ref.read(goodsRepositoryProvider).tree());
                      if (tree == null || !context.mounted) return;
                      if (await goodsFixDialog(context, g, tree.kinds)) {
                        ref.invalidate(goodsDetailProvider(goodKey));
                        ref.invalidate(goodsTreeProvider);
                      }
                    },
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: Text(l.gdsFix),
                  ),
              ])),
              kv(l.pcColProductCode, SelectableText(g.code ?? '—')),
              kv(l.pcColJan, SelectableText(g.jan ?? '—')),
              kv(l.pcColMaker, Text(g.maker ?? '—')),
              kv(l.gdsCarton, Text(carton.isEmpty ? l.gdsUnknownValue : [carton, if (d.cartonSource != null) '（${d.cartonSource}）'].join())),
              if (d.ink.applies)
                kv(
                    l.inkRow,
                    Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
                      PcInkField(
                        key: const ValueKey('good-ink'),
                        ink: d.ink.ink,
                        onInk: !canEdit || g.code == null
                            ? null
                            : (v) async {
                                if (await pcRun(context, ref.read(procurementRepositoryProvider).setInks({g.code!: v})) != null) {
                                  ref.invalidate(goodsDetailProvider(goodKey));
                                }
                              },
                      ),
                      if (d.ink.how != null) Text('（${inkHow(l, d.ink.how)}）', style: sub),
                    ])),
              if (d.cartonBy.isNotEmpty)
                kv(
                    l.cbyTitle,
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      for (final x in d.cartonBy)
                        Text('${pcCartonByLine(l, x)}（${l.cbyCartons('${x.cartons}')}）',
                            // Not the same as the first's: amber.
                            style: x.alike(d.cartonBy.first) ? null : TextStyle(color: Colors.amber.shade800, fontWeight: FontWeight.w600)),
                    ])),
              kv(
                  l.gdsWeight,
                  d.sourceUrl == null
                      ? Text(piece.isEmpty ? l.gdsUnknownValue : piece)
                      : InkWell(
                          onTap: () => openExternalUrl(d.sourceUrl!),
                          child: Text(piece.isEmpty ? l.gdsUnknownValue : '$piece ↗', style: TextStyle(color: t.colorScheme.primary)),
                        )),
              if (d.plSeen != null) kv('PL', Text(l.gdsPlSeen('${d.plSeen}'))),
            ]),
          ),
        ]),
      ),
      if (k != null) ...[
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            key: const ValueKey('good-same'),
            onPressed: () => context.go(AppRoutes.goodsFor(k.nameEn)),
            icon: const Icon(Icons.account_tree_outlined, size: 18),
            label: Text(l.gdsSame),
          ),
        ),
      ],
      const SizedBox(height: 8),
      PcSection(
        title: l.gdsOrders,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (d.cases.isEmpty) Text(l.gdsNoOrders),
          for (final c in d.cases)
            ListTile(
              key: ValueKey('good-case-${c.caseId}'),
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.receipt_long_outlined),
              title: Text([c.orderNo ?? '#${c.caseId}', if (c.supplier != null) c.supplier!].join('  ')),
              subtitle: Text([fmtDay(c.madeOn), if (c.qty != null) fmtQty(c.qty!)].join('・')),
              trailing: const Icon(Icons.chevron_right, size: 18),
              onTap: () => context.go(AppRoutes.caseDetail(c.caseId)),
            ),
        ]),
      ),
      if (d.catalogs.isNotEmpty) ...[
        const SizedBox(height: 12),
        PcSection(
          title: l.gdsCatalogs,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (final c in d.catalogs)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.menu_book_outlined),
                title: Text(c.name),
                subtitle: Text([if (c.maker != null) c.maker!, if (c.page != null) l.catPage('${c.page}')].join('・')),
                trailing: c.url == null ? null : const Icon(Icons.open_in_new, size: 18),
                onTap: c.url == null || !c.url!.startsWith('http') ? null : () => openExternalUrl(c.url!),
              ),
          ]),
        ),
      ],
    ]);
  }
}
