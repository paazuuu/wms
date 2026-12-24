import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/export/save_bytes.dart';
import '../../../core/export/xlsx.dart';
import '../../../core/router/app_router.dart';
import '../../../core/ui/state_views.dart';
import '../../../l10n/app_localizations.dart';
import '../../procurement/presentation/order_proposal.dart' show pcDayStamp;
import '../../procurement/presentation/pc_ui.dart';
import '../data/goods_repository.dart';
import '../domain/goods.dart';
import 'goods_edit.dart';

/// The branches left open, for coming back from a product.
final _openProvider = StateProvider<Set<String>>((ref) => const {});

/// 商品の樹形図 (0309): the categories from the top, the kinds of goods
/// (their Description of Goods) under them, the products under those; a
/// product opens its page.
class GoodsScreen extends ConsumerStatefulWidget {
  const GoodsScreen({super.key, this.q});

  /// Words to start with (from a product's page: its kind).
  final String? q;

  @override
  ConsumerState<GoodsScreen> createState() => _GoodsScreenState();
}

class _GoodsScreenState extends ConsumerState<GoodsScreen> {
  late final _q = TextEditingController(text: widget.q);
  bool _past = false;

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  void _toggle(GoodsNode n) {
    final open = ref.read(_openProvider);
    ref.read(_openProvider.notifier).state = open.contains(n.id) ? ({...open}..remove(n.id)) : {...open, n.id};
  }

  Set<String> _ids(List<GoodsNode> ns) => {
        for (final n in ns) ...{n.id, ..._ids(n.children)}
      };

  Future<void> _excel(List<GoodsNode> top) async {
    final l = AppLocalizations.of(context);
    await saveBytes(
        '${pcDayStamp()}_${l.gdsNav}.xlsx',
        buildXlsx(
          sheetName: l.gdsNav,
          headers: [
            for (var i = 1; i <= 4; i++) '${l.gdsCategory}$i',
            l.gdsNameEn, l.gdsNameJa, l.pcColMaker, l.pcColProductCode, l.pcColJan, l.pcColName,
          ],
          rows: goodsTable(top),
          widths: const [14, 16, 18, 18, 24, 22, 14, 20, 16, 44],
          landscape: true,
        ));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final data = ref.watch(goodsTreeProvider);
    final open = ref.watch(_openProvider);
    final canEdit = ref.watch(pcRightsProvider).edit;
    return Scaffold(
      body: data.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorStateView(message: '$e', onRetry: () => ref.invalidate(goodsTreeProvider)),
        data: (d) {
          final q = _q.text.trim();
          final top = goodsTree(d, q: q, past: _past, unknown: l.gdsUnknown);
          // Searching: everything found is shown open.
          final rows = goodsRows(top, (n) => q.isNotEmpty || open.contains(n.id));
          return CustomScrollView(slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              sliver: SliverList.list(children: [
                Text(l.gdsNav, style: t.textTheme.headlineSmall),
                const SizedBox(height: 4),
                Text(l.gdsHelp, style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant)),
                const SizedBox(height: 12),
                Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
                  SizedBox(
                    width: 380,
                    child: TextField(
                      key: const ValueKey('goods-q'),
                      controller: _q,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                          isDense: true, prefixIcon: const Icon(Icons.search), hintText: l.gdsSearch, border: const OutlineInputBorder()),
                    ),
                  ),
                  OutlinedButton.icon(
                    key: const ValueKey('goods-open-all'),
                    onPressed: () => ref.read(_openProvider.notifier).state = _ids(top),
                    icon: const Icon(Icons.unfold_more, size: 18),
                    label: Text(l.gdsOpenAll),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => ref.read(_openProvider.notifier).state = const {},
                    icon: const Icon(Icons.unfold_less, size: 18),
                    label: Text(l.gdsCloseAll),
                  ),
                  FilterChip(
                    key: const ValueKey('goods-past'),
                    label: Text(l.gdsPast),
                    selected: _past,
                    onSelected: (v) => setState(() => _past = v),
                  ),
                  FilledButton.tonalIcon(
                    key: const ValueKey('goods-excel'),
                    onPressed: top.isEmpty ? null : () => _excel(top),
                    icon: const Icon(Icons.grid_on, size: 18),
                    label: Text(l.gdsExcel),
                  ),
                  Text(l.gdsCount('${top.fold<int>(0, (a, n) => a + n.total)}'), style: t.textTheme.bodySmall),
                ]),
              ]),
            ),
            if (rows.isEmpty)
              SliverPadding(padding: const EdgeInsets.all(24), sliver: SliverToBoxAdapter(child: Text(l.gdsNone)))
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                sliver: SliverList.builder(
                  itemCount: rows.length,
                  itemBuilder: (_, i) {
                    final r = rows[i];
                    return _TreeRow(
                      r,
                      open: r.node != null && (q.isNotEmpty || open.contains(r.node!.id)),
                      onTap: r.good != null ? () => context.go(AppRoutes.good(r.good!.key)) : () => _toggle(r.node!),
                      onEdit: canEdit && r.node?.kind != null
                          ? () async {
                              if (await goodsKindDialog(context, r.node!.kind!)) ref.invalidate(goodsTreeProvider);
                            }
                          : null,
                    );
                  },
                ),
              ),
          ]);
        },
      ),
    );
  }
}

const _step = 26.0;

class _TreeRow extends StatelessWidget {
  const _TreeRow(this.row, {required this.open, required this.onTap, this.onEdit});

  final GoodsRow row;
  final bool open;
  final VoidCallback onTap;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final n = row.node;
    final g = row.good;
    final unknown = n != null && n.id == '/?';
    final sub = t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant);
    return InkWell(
      key: ValueKey(n == null ? 'good-${g!.key}' : 'node-${n.id}'),
      onTap: onTap,
      child: CustomPaint(
        painter: _Lines(row, t.colorScheme.outlineVariant),
        child: Padding(
          padding: EdgeInsets.only(left: row.depth * _step),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
            child: Row(children: [
              if (n != null) ...[
                Icon(open ? Icons.expand_more : Icons.chevron_right, size: 20),
                const SizedBox(width: 4),
                Icon(unknown ? Icons.help_outline : (n.kind != null ? Icons.sell_outlined : Icons.folder_outlined),
                    size: 18, color: unknown ? Colors.amber.shade800 : t.colorScheme.primary),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    n.kind?.nameJa == null ? n.name : '${n.name}  ${n.kind!.nameJa}',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontWeight: FontWeight.w700, color: unknown ? Colors.amber.shade800 : null),
                  ),
                ),
                const SizedBox(width: 8),
                Text(l.gdsCount('${n.total}'), style: sub),
                if (onEdit != null)
                  IconButton(
                    key: ValueKey('kind-edit-${n.kind!.id}'),
                    tooltip: l.gdsKindTitle,
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    onPressed: onEdit,
                  ),
              ] else ...[
                const SizedBox(width: 6),
                Expanded(
                  child: Text.rich(
                    TextSpan(children: [
                      TextSpan(text: g!.code ?? g.jan ?? g.key, style: TextStyle(fontWeight: FontWeight.w600, color: t.colorScheme.primary)),
                      if (g.maker != null) TextSpan(text: '  ${g.maker}', style: sub),
                      if (g.name != null) TextSpan(text: '  ${g.name}'),
                    ]),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (g.jan != null && g.code != null) Text(g.jan!, style: sub),
                const Icon(Icons.chevron_right, size: 18),
              ],
            ]),
          ),
        ),
      ),
    );
  }
}

/// The lines of the tree: down past the branches that go on, and into this
/// row.
class _Lines extends CustomPainter {
  _Lines(this.row, this.color);

  final GoodsRow row;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (row.depth == 0) return;
    final p = Paint()
      ..color = color
      ..strokeWidth = 1.2;
    final mid = size.height / 2;
    double x(int level) => level * _step + 10;
    // The levels above that go on below this row (the first rail is the
    // tops' own, which have no line).
    for (var i = 1; i < row.depth; i++) {
      if (row.rails[i]) canvas.drawLine(Offset(x(i - 1), 0), Offset(x(i - 1), size.height), p);
    }
    final at = x(row.depth - 1);
    canvas.drawLine(Offset(at, 0), Offset(at, row.last ? mid : size.height), p);
    canvas.drawLine(Offset(at, mid), Offset(at + _step - 12, mid), p);
  }

  @override
  bool shouldRepaint(_Lines old) => old.row != row || old.color != color;
}
