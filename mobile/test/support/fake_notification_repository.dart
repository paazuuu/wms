import 'package:wms_mobile/core/api/api_result.dart';
import 'package:wms_mobile/features/notifications/application/system_notifier.dart';
import 'package:wms_mobile/features/notifications/data/notification_repository.dart';
import 'package:wms_mobile/features/notifications/domain/app_notification.dart';

/// 通知 in memory (0230).
class FakeNotificationRepository implements NotificationRepository {
  FakeNotificationRepository([List<AppNotification> start = const []]) : items = List.of(start);

  final List<AppNotification> items;
  Set<String> off = {};
  final marked = <List<int>?>[];
  int lists = 0;

  @override
  Future<ApiResult<NotificationFeed>> list({int limit = 50}) async {
    lists++;
    final sorted = [...items]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return ApiSuccess(NotificationFeed(
      items: sorted.take(limit).toList(),
      unread: items.where((n) => n.unread).length,
      loaded: true,
    ));
  }

  @override
  Future<ApiResult<int>> markRead([List<int>? ids]) async {
    marked.add(ids);
    var n = 0;
    for (var i = 0; i < items.length; i++) {
      if (items[i].unread && (ids == null || ids.contains(items[i].id))) {
        items[i] = items[i].read();
        n++;
      }
    }
    return ApiSuccess(n);
  }

  @override
  Future<ApiResult<Set<String>>> offKinds() async => ApiSuccess({...off});

  @override
  Future<ApiResult<bool>> setOffKinds(Set<String> o) async {
    off = {...o};
    return const ApiSuccess(true);
  }
}

/// Notifications outside the app, recorded.
class FakeSystemNotifier implements SystemNotifier {
  FakeSystemNotifier({this.state = DeviceNotifyPermission.notAsked, this.grant = true});

  DeviceNotifyPermission state;
  final bool grant;
  final shown = <({String title, String body, String? link})>[];
  int asked = 0;

  @override
  void Function(String link)? onOpen;

  @override
  Future<DeviceNotifyPermission> permission() async => state;

  @override
  Future<DeviceNotifyPermission> request() async {
    asked++;
    return state = grant ? DeviceNotifyPermission.granted : DeviceNotifyPermission.denied;
  }

  @override
  Future<void> show({required String title, required String body, String? link, String? tag}) async =>
      shown.add((title: title, body: body, link: link));
}
