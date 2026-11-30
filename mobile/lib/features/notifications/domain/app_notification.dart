import 'package:equatable/equatable.dart';

/// The kinds of 通知 (0230), in the order the settings list them.
const notificationKinds = [
  'inbound_plan',
  'inspection_waiting',
  'outbound_planned',
  'outbound_shipped',
  'app_error',
];

/// One notification under the bell (0230). The server keeps the kind and
/// its facts ([params]); the words are the app's, in the reader's language.
class AppNotification extends Equatable {
  const AppNotification({
    required this.id,
    required this.kind,
    required this.createdAt,
    this.params = const {},
    this.link,
    this.warehouseName,
    this.times = 1,
    this.readAt,
  });

  final int id;
  final String kind;
  final Map<String, dynamic> params;

  /// The feature to open (a feature-catalog id: 'delivery', 'error_log' …).
  final String? link;
  final String? warehouseName;

  /// The same kind, unread, counted on this one (a file of fifty plans).
  final int times;
  final DateTime createdAt;
  final DateTime? readAt;

  bool get unread => readAt == null;

  String? param(String key) {
    final v = params[key];
    if (v == null) return null;
    final s = '$v'.trim();
    return s.isEmpty ? null : s;
  }

  int? intParam(String key) => (params[key] is num) ? (params[key] as num).toInt() : int.tryParse('${params[key] ?? ''}');

  factory AppNotification.fromJson(Map<String, dynamic> j) {
    DateTime? at(Object? v) => v == null ? null : DateTime.tryParse('$v')?.toLocal();
    return AppNotification(
      id: (j['id'] as num?)?.toInt() ?? 0,
      kind: '${j['kind'] ?? ''}',
      params: (j['params'] is Map) ? (j['params'] as Map).cast<String, dynamic>() : const {},
      link: j['link']?.toString(),
      warehouseName: j['warehouse_name']?.toString(),
      times: (j['times'] as num?)?.toInt() ?? 1,
      createdAt: at(j['created_at']) ?? DateTime.fromMillisecondsSinceEpoch(0),
      readAt: at(j['read_at']),
    );
  }

  AppNotification read([DateTime? at]) => AppNotification(
        id: id,
        kind: kind,
        params: params,
        link: link,
        warehouseName: warehouseName,
        times: times,
        createdAt: createdAt,
        readAt: readAt ?? at ?? DateTime.now(),
      );

  @override
  List<Object?> get props => [id, kind, params, link, warehouseName, times, createdAt, readAt];
}

/// What the bell shows: the last 30 days, newest first, and how many are
/// unread.
class NotificationFeed extends Equatable {
  const NotificationFeed({this.items = const [], this.unread = 0, this.loaded = false});

  final List<AppNotification> items;
  final int unread;

  /// False until the first answer came.
  final bool loaded;

  factory NotificationFeed.fromJson(Map<String, dynamic> j) => NotificationFeed(
        items: [
          for (final e in (j['items'] is List ? j['items'] as List : const []).whereType<Map>())
            AppNotification.fromJson(e.cast<String, dynamic>()),
        ],
        unread: (j['unread'] as num?)?.toInt() ?? 0,
        loaded: true,
      );

  @override
  List<Object?> get props => [items, unread, loaded];
}

/// Those in [now] that are new since [before] — arrived, or counted again,
/// unread — to show outside the app. Nothing on the first answer: opening
/// the app does not replay what is already under the bell.
List<AppNotification> freshNotifications(NotificationFeed before, NotificationFeed now) {
  if (!before.loaded) return const [];
  final seen = {for (final n in before.items) n.id: n};
  return [
    for (final n in now.items)
      if (n.unread && (seen[n.id] == null || seen[n.id]!.times < n.times || seen[n.id]!.createdAt.isBefore(n.createdAt)))
        n,
  ];
}
