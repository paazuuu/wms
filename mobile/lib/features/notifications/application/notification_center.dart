import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/api/api_result.dart';
import '../../../core/ui/local_prefs.dart';
import '../../../l10n/app_localizations.dart';
import '../data/notification_repository.dart';
import '../domain/app_notification.dart';
import 'system_notifier.dart';

/// How often the bell asks for news (0 or less: only when asked). Tests
/// set it to zero.
final notificationPollIntervalProvider = Provider<Duration>((ref) => const Duration(seconds: 60));

/// Whether new notifications also go outside the app (kept on this device).
const deviceNotifyPrefKey = 'chongko.notify.device';

bool deviceNotifyOn() => readLocalPref(deviceNotifyPrefKey) == '1';

/// The bell's feed: fetched now, then every [notificationPollIntervalProvider];
/// what arrives after the first answer is also shown outside the app when
/// the person asked for that ([deviceNotifyOn]).
class NotificationCenter extends StateNotifier<NotificationFeed> {
  NotificationCenter(this._ref) : super(const NotificationFeed()) {
    final every = _ref.read(notificationPollIntervalProvider);
    refresh();
    if (every > Duration.zero) {
      _timer = Timer.periodic(every, (_) => refresh());
    }
  }

  final Ref _ref;
  Timer? _timer;
  bool _busy = false;

  /// Turns a notification into words for the browser / phone; set by the
  /// bell (it has the language).
  ({String title, String body}) Function(AppNotification n)? describe;

  NotificationRepository get _repo => _ref.read(notificationRepositoryProvider);

  Future<void> refresh() async {
    if (_busy) return;
    _busy = true;
    try {
      final r = await _repo.list();
      if (!mounted) return;
      if (r case ApiSuccess(:final data)) {
        final fresh = freshNotifications(state, data);
        state = data;
        if (fresh.isNotEmpty && deviceNotifyOn() && describe != null) {
          final notifier = _ref.read(systemNotifierProvider);
          for (final n in fresh.take(3)) {
            final w = describe!(n);
            unawaited(notifier.show(title: w.title, body: w.body, link: n.link, tag: 'chongko-${n.id}'));
          }
        }
      }
    } finally {
      _busy = false;
    }
  }

  Future<void> markRead(List<int> ids) async {
    if (ids.isEmpty) return;
    final now = DateTime.now();
    final cleared = state.items.where((n) => n.unread && ids.contains(n.id)).length;
    state = NotificationFeed(
      loaded: state.loaded,
      items: [for (final n in state.items) ids.contains(n.id) ? n.read(now) : n],
      unread: (state.unread - cleared).clamp(0, 1 << 30),
    );
    await _repo.markRead(ids);
  }

  Future<void> markAllRead() async {
    final now = DateTime.now();
    state = NotificationFeed(loaded: state.loaded, items: [for (final n in state.items) n.read(now)]);
    await _repo.markRead();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

final notificationCenterProvider =
    StateNotifierProvider<NotificationCenter, NotificationFeed>((ref) => NotificationCenter(ref));

/// The heading of [n] in the reader's language (and "+N more" when it
/// counts several).
String notificationTitle(AppLocalizations l10n, AppNotification n) {
  final t = switch (n.kind) {
    'inbound_plan' => l10n.ntfInboundPlanTitle,
    'inspection_waiting' => l10n.ntfInspectionWaitingTitle,
    'outbound_planned' => l10n.ntfOutboundPlannedTitle,
    'outbound_shipped' => l10n.ntfOutboundShippedTitle,
    'app_error' => l10n.ntfAppErrorTitle,
    _ => l10n.ntfTitle,
  };
  return n.times > 1 ? '$t（${l10n.ntfMore(n.times - 1)}）' : t;
}

/// Its facts, in one line: who, which file, how many, which warehouse.
String notificationBody(AppLocalizations l10n, AppNotification n) {
  final date = DateTime.tryParse(n.param('date') ?? '');
  final day = date == null ? null : DateFormat('M/d').format(date);
  final parts = <String?>[
    switch (n.kind) {
      'inbound_plan' => n.param('supplier'),
      'inspection_waiting' => n.param('supplier') ?? n.param('file'),
      'outbound_planned' || 'outbound_shipped' => n.param('destination') ?? n.param('file'),
      'app_error' => [n.param('by'), n.param('message')].whereType<String>().join(': '),
      _ => null,
    },
    if (n.kind == 'inbound_plan') n.param('number'),
    if (n.kind == 'inspection_waiting' && n.param('supplier') != null) n.param('file'),
    if (n.kind == 'inspection_waiting' && n.intParam('lines') != null) l10n.ntfLines(n.intParam('lines')!),
    if (n.kind == 'outbound_planned' && n.intParam('quantity') != null) l10n.ntfUnits(n.intParam('quantity')!),
    if (n.kind == 'outbound_shipped' && n.intParam('shipped') != null) l10n.ntfUnits(n.intParam('shipped')!),
    if (n.kind == 'outbound_shipped' && n.intParam('short') != null) l10n.ntfShort(n.intParam('short')!),
    if (n.kind != 'app_error') day,
    n.warehouseName,
  ];
  return parts.whereType<String>().where((s) => s.trim().isNotEmpty).join(' · ');
}

/// [notificationTitle] and [notificationBody] for [context]'s language.
({String title, String body}) Function(AppNotification) notificationWords(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return (n) => (title: notificationTitle(l10n, n), body: notificationBody(l10n, n));
}
