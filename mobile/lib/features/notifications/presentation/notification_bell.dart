import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/ui/local_prefs.dart';
import '../../../l10n/app_localizations.dart';
import '../application/notification_center.dart';
import '../application/system_notifier.dart';
import '../data/notification_repository.dart';
import '../domain/app_notification.dart';

/// The bell in the top bar (0230): a badge with the unread count, opening
/// the list. [onOpenFeature] opens what a notification is about (a
/// feature-catalog id); a notification tapped outside the app comes here too.
class NotificationBell extends ConsumerStatefulWidget {
  const NotificationBell({super.key, required this.onOpenFeature});

  final void Function(String featureId) onOpenFeature;

  @override
  ConsumerState<NotificationBell> createState() => _NotificationBellState();
}

class _NotificationBellState extends ConsumerState<NotificationBell> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The words for the browser / phone follow the language on screen.
    ref.read(notificationCenterProvider.notifier).describe = notificationWords(context);
    ref.read(systemNotifierProvider).onOpen = (link) {
      if (mounted) widget.onOpenFeature(link);
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final unread = ref.watch(notificationCenterProvider.select((f) => f.unread));
    return IconButton(
      key: const ValueKey('ntf-bell'),
      tooltip: l10n.ntfTitle,
      icon: Badge(
        isLabelVisible: unread > 0,
        label: Text(unread > 99 ? '99+' : '$unread'),
        child: Icon(unread > 0 ? Icons.notifications_active_outlined : Icons.notifications_none_outlined),
      ),
      onPressed: () => showNotificationPanel(context, onOpenFeature: widget.onOpenFeature),
    );
  }
}

/// The list, beside the bell (a sheet on a phone).
Future<void> showNotificationPanel(BuildContext context, {required void Function(String) onOpenFeature}) {
  final phone = MediaQuery.sizeOf(context).width < 600;
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black26,
    pageBuilder: (ctx, _, __) => SafeArea(
      child: Align(
        alignment: phone ? Alignment.topCenter : Alignment.topRight,
        child: Padding(
          padding: EdgeInsets.only(top: 64, right: phone ? 8 : 16, left: phone ? 8 : 0),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: phone ? 560 : 400, maxHeight: 560),
            child: _NotificationPanel(onOpenFeature: (id) {
              Navigator.of(ctx).pop();
              onOpenFeature(id);
            }),
          ),
        ),
      ),
    ),
  );
}

class _NotificationPanel extends ConsumerStatefulWidget {
  const _NotificationPanel({required this.onOpenFeature});

  final void Function(String) onOpenFeature;

  @override
  ConsumerState<_NotificationPanel> createState() => _NotificationPanelState();
}

class _NotificationPanelState extends ConsumerState<_NotificationPanel> {
  @override
  void initState() {
    super.initState();
    // Opened: the latest, not the last minute's.
    Future.microtask(() => ref.read(notificationCenterProvider.notifier).refresh());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final feed = ref.watch(notificationCenterProvider);
    final center = ref.read(notificationCenterProvider.notifier);
    return Material(
      key: const ValueKey('ntf-panel'),
      elevation: 8,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      color: theme.colorScheme.surface,
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.xs, AppSpacing.sm),
          child: Row(children: [
            Expanded(child: Text(l10n.ntfTitle, style: theme.textTheme.titleMedium)),
            if (feed.items.any((n) => n.unread))
              TextButton(
                key: const ValueKey('ntf-read-all'),
                onPressed: center.markAllRead,
                child: Text(l10n.ntfMarkAllRead),
              ),
            IconButton(
              key: const ValueKey('ntf-settings'),
              tooltip: l10n.ntfSettings,
              icon: const Icon(Icons.tune),
              onPressed: () => showNotificationSettings(context),
            ),
          ]),
        ),
        const Divider(height: 1),
        if (!feed.loaded)
          const Padding(padding: EdgeInsets.all(AppSpacing.xl), child: Center(child: CircularProgressIndicator()))
        else if (feed.items.isEmpty)
          Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Text(l10n.ntfEmpty,
                key: const ValueKey('ntf-empty'),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          )
        else
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: feed.items.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (ctx, i) {
                final n = feed.items[i];
                return _NotificationTile(
                  n: n,
                  onTap: () {
                    center.markRead([n.id]);
                    final link = n.link;
                    if (link != null && link.isNotEmpty) widget.onOpenFeature(link);
                  },
                );
              },
            ),
          ),
      ]),
    );
  }
}

IconData notificationIcon(String kind) => switch (kind) {
      'inbound_plan' => Icons.local_shipping_outlined,
      'inspection_waiting' => Icons.fact_check_outlined,
      'outbound_planned' => Icons.outbox_outlined,
      'outbound_shipped' => Icons.task_alt,
      'app_error' => Icons.error_outline,
      _ => Icons.notifications_none_outlined,
    };

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.n, required this.onTap});

  final AppNotification n;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final body = notificationBody(l10n, n);
    final when = DateFormat('M/d HH:mm').format(n.createdAt);
    return InkWell(
      key: ValueKey('ntf-item-${n.id}'),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(notificationIcon(n.kind), size: 20, color: n.kind == 'app_error' ? scheme.error : scheme.onSurfaceVariant),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(notificationTitle(l10n, n),
                  style: theme.textTheme.bodyMedium?.copyWith(fontWeight: n.unread ? FontWeight.w700 : FontWeight.w400)),
              if (body.isNotEmpty)
                Text(body,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
              Text(when, style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant)),
            ]),
          ),
          if (n.unread)
            Padding(
              padding: const EdgeInsets.only(top: 6, left: AppSpacing.xs),
              child: Container(
                key: ValueKey('ntf-unread-${n.id}'),
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: scheme.primary, shape: BoxShape.circle),
              ),
            ),
        ]),
      ),
    );
  }
}

/// Which kinds to hear of (kept on the server, per person) and whether to
/// show them outside the app on this device.
Future<void> showNotificationSettings(BuildContext context) => showDialog<void>(
      context: context,
      builder: (_) => const _NotificationSettingsDialog(),
    );

class _NotificationSettingsDialog extends ConsumerStatefulWidget {
  const _NotificationSettingsDialog();

  @override
  ConsumerState<_NotificationSettingsDialog> createState() => _NotificationSettingsDialogState();
}

class _NotificationSettingsDialogState extends ConsumerState<_NotificationSettingsDialog> {
  Set<String>? _off;
  bool _device = deviceNotifyOn();
  DeviceNotifyPermission? _permission;

  @override
  void initState() {
    super.initState();
    ref.read(systemNotifierProvider).permission().then((p) {
      if (mounted) setState(() => _permission = p);
    });
  }

  Future<void> _toggleKind(String kind, bool on) async {
    final off = {...?_off ?? ref.read(notificationOffKindsProvider).valueOrNull};
    on ? off.remove(kind) : off.add(kind);
    setState(() => _off = off);
    await ref.read(notificationRepositoryProvider).setOffKinds(off);
    ref.invalidate(notificationOffKindsProvider);
  }

  Future<void> _toggleDevice(bool on) async {
    if (on) {
      var p = await ref.read(systemNotifierProvider).permission();
      if (p == DeviceNotifyPermission.notAsked) p = await ref.read(systemNotifierProvider).request();
      if (!mounted) return;
      setState(() => _permission = p);
      if (p != DeviceNotifyPermission.granted) return;
    }
    writeLocalPref(deviceNotifyPrefKey, on ? '1' : null);
    setState(() => _device = on);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final off = _off ?? ref.watch(notificationOffKindsProvider).valueOrNull ?? const <String>{};
    String label(String k) => switch (k) {
          'inbound_plan' => l10n.ntfKindInboundPlan,
          'inspection_waiting' => l10n.ntfKindInspectionWaiting,
          'outbound_planned' => l10n.ntfKindOutboundPlanned,
          'outbound_shipped' => l10n.ntfKindOutboundShipped,
          'app_error' => l10n.ntfKindAppError,
          _ => k,
        };
    final p = _permission;
    final note = switch (p) {
      DeviceNotifyPermission.denied => l10n.ntfDeviceDenied,
      DeviceNotifyPermission.unsupported => l10n.ntfDeviceUnsupported,
      _ => null,
    };
    return AlertDialog(
      key: const ValueKey('ntf-settings-dialog'),
      title: Text(l10n.ntfSettings),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            SwitchListTile(
              key: const ValueKey('ntf-device'),
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.ntfDevice),
              subtitle: Text(l10n.ntfDeviceHelp),
              value: _device && p == DeviceNotifyPermission.granted,
              onChanged: p == null || p == DeviceNotifyPermission.unsupported ? null : _toggleDevice,
            ),
            if (note != null)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Text(note, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
              ),
            const Divider(),
            Text(l10n.ntfKindsHeading, style: theme.textTheme.titleSmall),
            for (final k in notificationKinds)
              SwitchListTile(
                key: ValueKey('ntf-kind-$k'),
                contentPadding: EdgeInsets.zero,
                secondary: Icon(notificationIcon(k)),
                title: Text(label(k)),
                value: !off.contains(k),
                onChanged: (v) => _toggleKind(k, v),
              ),
          ]),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(MaterialLocalizations.of(context).closeButtonLabel),
        ),
      ],
    );
  }
}
