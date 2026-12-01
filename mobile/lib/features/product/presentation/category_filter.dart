import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../application/product_filter.dart' show categoryLevels, unplacedCategory;

/// The last step of a level ("文房具 > 筆記具" → 筆記具).
String categoryLeaf(String level) => level.split(' > ').last;

/// Narrowing by category (0218): a chip that opens the tree of the
/// categories there are — upper and lower, each with how many — with a box
/// to find one by name (筆記具, ボールペン …). A level chosen takes in all
/// under it.
class CategoryFilterChip extends StatelessWidget {
  const CategoryFilterChip({
    super.key,
    required this.counts,
    required this.chosen,
    required this.onChanged,
    this.keyPrefix = 'cf',
  });

  /// From [categoryCounts].
  final Map<String, int> counts;
  final Set<String> chosen;
  final ValueChanged<Set<String>> onChanged;
  final String keyPrefix;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final active = chosen.isNotEmpty;
    final names = [for (final c in chosen) c == unplacedCategory ? l10n.cfUnplaced : categoryLeaf(c)];
    return ActionChip(
      key: ValueKey('$keyPrefix-chip'),
      avatar: Icon(Icons.account_tree_outlined, size: 18, color: active ? scheme.onSecondaryContainer : null),
      label: Text(active
          ? l10n.cfChosen(names.take(2).join('・') + (names.length > 2 ? ' +${names.length - 2}' : ''))
          : l10n.cfAll),
      backgroundColor: active ? scheme.secondaryContainer : null,
      onPressed: counts.isEmpty
          ? null
          : () => showDialog<void>(
                context: context,
                builder: (_) => _CategoryPicker(counts: counts, chosen: chosen, onChanged: onChanged, keyPrefix: keyPrefix),
              ),
    );
  }
}

class _CategoryPicker extends StatefulWidget {
  const _CategoryPicker({required this.counts, required this.chosen, required this.onChanged, required this.keyPrefix});

  final Map<String, int> counts;
  final Set<String> chosen;
  final ValueChanged<Set<String>> onChanged;
  final String keyPrefix;

  @override
  State<_CategoryPicker> createState() => _CategoryPickerState();
}

class _CategoryPickerState extends State<_CategoryPicker> {
  late Set<String> _on = {...widget.chosen};
  final _q = TextEditingController();

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  void _set(Set<String> next) {
    setState(() => _on = next);
    widget.onChanged({...next});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final q = _q.text.trim().toLowerCase();
    final levels = [for (final k in widget.counts.keys) if (k != unplacedCategory) k]..sort();
    final shown = [
      for (final l in levels)
        if (q.isEmpty || categoryLeaf(l).toLowerCase().contains(q)) l,
      if (q.isEmpty && widget.counts.containsKey(unplacedCategory)) unplacedCategory,
    ];
    return AlertDialog(
      key: ValueKey('${widget.keyPrefix}-dialog'),
      title: Text(l10n.cfCategory),
      content: SizedBox(
        width: 460,
        height: 480,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          TextField(
            key: ValueKey('${widget.keyPrefix}-search'),
            controller: _q,
            autofocus: true,
            decoration: InputDecoration(
              isDense: true,
              prefixIcon: const Icon(Icons.search),
              hintText: l10n.cfSearchHint,
              border: const OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(l10n.cfHelp, style: muted),
          const SizedBox(height: AppSpacing.xs),
          Expanded(
            child: shown.isEmpty
                ? Center(child: Text(l10n.cfNone, style: muted))
                : ListView(children: [
                    for (final l in shown)
                      CheckboxListTile(
                        key: ValueKey('${widget.keyPrefix}-opt-$l'),
                        dense: true,
                        controlAffinity: ListTileControlAffinity.leading,
                        contentPadding: EdgeInsets.only(
                            left: q.isEmpty && l != unplacedCategory ? 18.0 * (categoryLevels(l).length - 1) : 0),
                        value: _on.contains(l),
                        title: Text(
                          l == unplacedCategory ? l10n.cfUnplaced : categoryLeaf(l),
                          style: categoryLevels(l).length == 1 ? const TextStyle(fontWeight: FontWeight.w700) : null,
                        ),
                        // Found by name: where it sits.
                        subtitle: q.isNotEmpty && categoryLevels(l).length > 1
                            ? Text(l.substring(0, l.lastIndexOf(' > ')), style: muted)
                            : null,
                        secondary: Text('${widget.counts[l] ?? 0}', style: muted),
                        onChanged: (v) => _set(v == true ? {..._on, l} : ({..._on}..remove(l))),
                      ),
                  ]),
          ),
        ]),
      ),
      actions: [
        TextButton(
          key: ValueKey('${widget.keyPrefix}-clear'),
          onPressed: _on.isEmpty ? null : () => _set({}),
          child: Text(l10n.cfClear),
        ),
        FilledButton(
          key: ValueKey('${widget.keyPrefix}-done'),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(MaterialLocalizations.of(context).okButtonLabel),
        ),
      ],
    );
  }
}
