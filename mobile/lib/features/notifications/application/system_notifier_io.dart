import 'dart:io' show Platform;

import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'system_notifier.dart';

SystemNotifier createSystemNotifier() =>
    (Platform.isAndroid || Platform.isIOS) ? _PhoneNotifier() : _NoNotifier();

/// The phone's own notifications (flutter_local_notifications).
class _PhoneNotifier implements SystemNotifier {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;
  int _next = 1;

  @override
  void Function(String link)? onOpen;

  Future<void> _init() async {
    if (_ready) return;
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_stat_chongko'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (r) {
        final p = r.payload;
        if (p != null && p.isNotEmpty) onOpen?.call(p);
      },
    );
    _ready = true;
  }

  @override
  Future<DeviceNotifyPermission> permission() async {
    try {
      await _init();
      if (Platform.isAndroid) {
        final on = await _plugin
            .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
            ?.areNotificationsEnabled();
        return on == true ? DeviceNotifyPermission.granted : DeviceNotifyPermission.notAsked;
      }
      final o = await _plugin
          .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
          ?.checkPermissions();
      return o?.isEnabled == true ? DeviceNotifyPermission.granted : DeviceNotifyPermission.notAsked;
    } catch (_) {
      return DeviceNotifyPermission.unsupported;
    }
  }

  @override
  Future<DeviceNotifyPermission> request() async {
    try {
      await _init();
      final bool? ok;
      if (Platform.isAndroid) {
        ok = await _plugin
            .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
            ?.requestNotificationsPermission();
      } else {
        ok = await _plugin
            .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
            ?.requestPermissions(alert: true, badge: true, sound: true);
      }
      return ok == true ? DeviceNotifyPermission.granted : DeviceNotifyPermission.denied;
    } catch (_) {
      return DeviceNotifyPermission.unsupported;
    }
  }

  @override
  Future<void> show({required String title, required String body, String? link, String? tag}) async {
    try {
      await _init();
      await _plugin.show(
        id: _next++,
        title: title,
        body: body,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'chongko_events',
            'Chongko',
            channelDescription: '入荷予定・検品待ち・出庫・エラーのお知らせ',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        payload: link,
      );
    } catch (_) {
      // Not shown: the bell still has it.
    }
  }
}

/// Desktop builds and tests: nothing outside the app.
class _NoNotifier implements SystemNotifier {
  @override
  void Function(String link)? onOpen;

  @override
  Future<DeviceNotifyPermission> permission() async => DeviceNotifyPermission.unsupported;

  @override
  Future<DeviceNotifyPermission> request() async => DeviceNotifyPermission.unsupported;

  @override
  Future<void> show({required String title, required String body, String? link, String? tag}) async {}
}
