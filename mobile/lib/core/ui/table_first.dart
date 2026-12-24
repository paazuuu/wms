import 'dart:math' as math;

import 'package:flutter/material.dart';

/// One thing said about a table, folded into a small button above it.
class FoldItem {
  const FoldItem(this.id, this.label, this.icon, this.child, {this.color, this.fills = false});

  final String id;
  final String label;
  final IconData icon;
  final Widget child;

  /// Red or yellow when it asks for a look; null: nothing to look at.
  final Color? color;

  /// It scrolls by itself (a list under a search box that stays): given the
  /// height there is, instead of being scrolled as a whole.
  final bool fills;
}

/// A screen whose table comes first: its title and buttons on one line, all
/// that is said about it folded into a row of small buttons ([items], each
/// with its count and colour), and the table over all the rest of the
/// window. A button opens its part under the row — one at a time, no more
/// than some four tenths of the height, scrolled within — and closes it
/// again, so the table is never pushed off the screen.
class TableFirst extends StatelessWidget {
  const TableFirst({
    super.key,
    required this.title,
    required this.items,
    required this.open,
    required this.onOpen,
    required this.table,
    this.trailing,
    this.note,
    this.share = 0.42,
  });

  final String title;
  final Widget? trailing;

  /// The one line to be seen without opening anything.
  final Widget? note;
  final List<FoldItem?> items;

  /// The most of the height an open part takes: more while the table has
  /// nothing in it yet.
  final double share;

  /// Which part is open (its id), and what is asked for (null: none).
  final String? open;
  final ValueChanged<String?> onOpen;

  /// Fills the height it is given.
  final Widget table;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final list = [for (final x in items) if (x != null) x];
    final shown = list.where((x) => x.id == open).firstOrNull;
    return LayoutBuilder(builder: (context, box) {
      final least = shown == null ? 420.0 : 560.0;
      final h = math.max(box.maxHeight, least);
      final page = SizedBox(
        height: h,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 6,
              children: [
                Text(title, style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                if (trailing != null) trailing!,
              ],
            ),
            if (note != null) ...[const SizedBox(height: 6), note!],
            const SizedBox(height: 8),
            Wrap(spacing: 6, runSpacing: 6, children: [
              for (final x in list) _Tab(x, open: x.id == open, onTap: () => onOpen(x.id == open ? null : x.id)),
            ]),
            // What is left of the height is shared: however many lines the
            // buttons take (a phone), nothing runs over the foot.
            Expanded(
              child: LayoutBuilder(builder: (context, rest) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                if (shown != null)
                  Container(
                    key: ValueKey('panel-body-${shown.id}'),
                    margin: const EdgeInsets.only(top: 6),
                    constraints: BoxConstraints(maxHeight: math.min(h * share, rest.maxHeight * 0.85)),
                    decoration: BoxDecoration(
                      color: t.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: shown.fills
                        ? shown.child
                        : SingleChildScrollView(
                            padding: const EdgeInsets.all(12),
                            child: Align(alignment: Alignment.centerLeft, heightFactor: 1, child: shown.child),
                          ),
                  ),
                const SizedBox(height: 4),
                Expanded(child: table),
              ])),
            ),
          ]),
        ),
      );
      return box.maxHeight >= least ? page : SingleChildScrollView(child: page);
    });
  }
}

class _Tab extends StatelessWidget {
  const _Tab(this.x, {required this.open, required this.onTap});

  final FoldItem x;
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final ink = x.color ?? t.colorScheme.onSurface;
    return Semantics(
      expanded: open,
      child: ActionChip(
        key: ValueKey('panel-${x.id}'),
        visualDensity: VisualDensity.compact,
        avatar: Icon(x.icon, size: 18, color: ink),
        label: Row(mainAxisSize: MainAxisSize.min, children: [
          Flexible(
            child: Text(x.label,
                overflow: TextOverflow.ellipsis,
                style: t.textTheme.labelMedium?.copyWith(color: ink, fontWeight: x.color == null ? null : FontWeight.w700)),
          ),
          const SizedBox(width: 2),
          Icon(open ? Icons.expand_less : Icons.expand_more, size: 18, color: ink),
        ]),
        side: BorderSide(color: open ? t.colorScheme.primary : (x.color ?? t.colorScheme.outlineVariant), width: open ? 2 : 1),
        backgroundColor: x.color?.withValues(alpha: 0.10),
        onPressed: onTap,
      ),
    );
  }
}
