import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

import 'system_notifier.dart';

SystemNotifier createSystemNotifier() => _BrowserNotifier();

/// The browser's Notification API.
class _BrowserNotifier implements SystemNotifier {
  @override
  void Function(String link)? onOpen;

  bool get _supported => globalContext.has('Notification');

  DeviceNotifyPermission _read(String p) => switch (p) {
        'granted' => DeviceNotifyPermission.granted,
        'denied' => DeviceNotifyPermission.denied,
        _ => DeviceNotifyPermission.notAsked,
      };

  @override
  Future<DeviceNotifyPermission> permission() async =>
      _supported ? _read(web.Notification.permission) : DeviceNotifyPermission.unsupported;

  @override
  Future<DeviceNotifyPermission> request() async {
    if (!_supported) return DeviceNotifyPermission.unsupported;
    try {
      final r = await web.Notification.requestPermission().toDart;
      return _read(r.toDart);
    } catch (_) {
      return permission();
    }
  }

  @override
  Future<void> show({required String title, required String body, String? link, String? tag}) async {
    if (!_supported || web.Notification.permission != 'granted') return;
    try {
      final n = web.Notification(
        title,
        web.NotificationOptions(body: body, icon: 'icons/Icon-192.png', tag: tag ?? ''),
      );
      n.onclick = ((web.Event _) {
        web.window.focus();
        if (link != null && link.isNotEmpty) onOpen?.call(link);
        n.close();
      }).toJS;
    } catch (_) {
      // A browser that will not show one from a page (some phones): the bell still has it.
    }
  }
}
