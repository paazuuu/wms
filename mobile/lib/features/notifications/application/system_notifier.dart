import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'system_notifier_io.dart' if (dart.library.js_interop) 'system_notifier_web.dart' as impl;

/// Whether this browser / phone lets the app show a notification outside
/// its own screen.
enum DeviceNotifyPermission { granted, denied, notAsked, unsupported }

/// A notification shown outside the app: the browser's (Notification API) on
/// a PC, the phone's own (flutter_local_notifications) in the iPhone and
/// Android apps. Only while the app is running — a phone app that is closed
/// hears nothing until push (FCM / APNs) is set up.
abstract class SystemNotifier {
  Future<DeviceNotifyPermission> permission();

  /// Asks the person (the browser / phone shows its own question).
  Future<DeviceNotifyPermission> request();

  /// [link]: what to open when it is tapped (handed to [onOpen]).
  Future<void> show({required String title, required String body, String? link, String? tag});

  /// Called with a notification's link when it is tapped.
  void Function(String link)? onOpen;
}

final systemNotifierProvider = Provider<SystemNotifier>((ref) => impl.createSystemNotifier());
