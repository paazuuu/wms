import 'package:flutter/material.dart';

/// One thing to do in a menu.
class MenuAction {
  const MenuAction(this.label, this.onTap, {this.icon, this.key, this.color});

  final String label;

  /// Null: shown, and not to be chosen now.
  final VoidCallback? onTap;
  final IconData? icon;
  final Key? key;
  final Color? color;
}

/// Screens are kept to one main button: the ways to do one thing (Excel,
/// ONLYOFFICE, PDF; by hand, by the AI) are a pull-down with its [label],
/// and what is seldom done is behind ⋮ (no [label]).
class MenuButton extends StatelessWidget {
  const MenuButton({super.key, required this.actions, this.label, this.icon, this.filled = false, this.enabled = true, this.tooltip});

  final List<MenuAction?> actions;
  final String? label, tooltip;
  final IconData? icon;
  final bool filled, enabled;

  @override
  Widget build(BuildContext context) {
    final list = [for (final a in actions) if (a != null) a];
    if (list.isEmpty) return const SizedBox.shrink();
    return MenuAnchor(
      menuChildren: [
        for (final a in list)
          MenuItemButton(
            key: a.key,
            onPressed: a.onTap,
            leadingIcon: a.icon == null ? null : Icon(a.icon, size: 20, color: a.color),
            child: Text(a.label, style: a.color == null ? null : TextStyle(color: a.color)),
          ),
      ],
      builder: (context, menu, _) {
        final tap = enabled ? () => menu.isOpen ? menu.close() : menu.open() : null;
        if (label == null) {
          return IconButton(onPressed: tap, tooltip: tooltip ?? MaterialLocalizations.of(context).showMenuTooltip, icon: Icon(icon ?? Icons.more_vert));
        }
        final child = Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: 8)],
          Flexible(child: Text(label!, overflow: TextOverflow.ellipsis)),
          const Icon(Icons.arrow_drop_down),
        ]);
        return filled ? FilledButton.tonal(onPressed: tap, child: child) : OutlinedButton(onPressed: tap, child: child);
      },
    );
  }
}
