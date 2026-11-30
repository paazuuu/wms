import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/core/ui/local_prefs.dart';
import 'package:wms_mobile/features/notifications/application/notification_center.dart';
import 'package:wms_mobile/features/notifications/application/system_notifier.dart';
import 'package:wms_mobile/features/notifications/data/notification_repository.dart';
import 'package:wms_mobile/features/notifications/domain/app_notification.dart';
import 'package:wms_mobile/features/notifications/presentation/notification_bell.dart';
import 'package:wms_mobile/l10n/app_localizations_ja.dart';

import '../../support/fake_notification_repository.dart';
import '../../support/harness.dart';

AppNotification _n(int id, String kind,
        {Map<String, dynamic> params = const {}, int times = 1, DateTime? at, bool read = false, String? link}) =>
    AppNotification(
      id: id,
      kind: kind,
      params: params,
      times: times,
      link: link,
      warehouseName: 'メイン倉庫',
      createdAt: at ?? DateTime(2026, 11, 30, 9, id),
      readAt: read ? DateTime(2026, 11, 30, 10) : null,
    );

void main() {
  final l10n = AppLocalizationsJa();

  tearDown(() => writeLocalPref(deviceNotifyPrefKey, null));

  group('domain', () {
    test('a row from the server', () {
      final n = AppNotification.fromJson(const {
        'id': 7,
        'kind': 'outbound_shipped',
        'params': {'destination': '大阪店', 'shipped': 12, 'short': 2},
        'link': 'outbound_file',
        'warehouse_name': 'メイン倉庫',
        'times': 1,
        'created_at': '2026-11-30T03:00:00Z',
        'read_at': null,
      });
      expect(n.unread, isTrue);
      expect(n.intParam('shipped'), 12);
      expect(n.link, 'outbound_file');
      final feed = NotificationFeed.fromJson(const {
        'unread': 1,
        'items': [
          {'id': 1, 'kind': 'app_error', 'created_at': '2026-11-30T03:00:00Z'}
        ]
      });
      expect(feed.loaded, isTrue);
      expect(feed.items.single.kind, 'app_error');
    });

    test('only what is new after the first answer goes outside the app', () {
      final first = NotificationFeed(items: [_n(1, 'inbound_plan')], unread: 1, loaded: true);
      expect(freshNotifications(const NotificationFeed(), first), isEmpty);
      final second = NotificationFeed(
        items: [_n(2, 'app_error'), _n(1, 'inbound_plan', times: 3, at: DateTime(2026, 11, 30, 9, 30))],
        unread: 2,
        loaded: true,
      );
      expect(freshNotifications(first, second).map((n) => n.id), [2, 1]);
      // Nothing changed: nothing new.
      expect(freshNotifications(second, second), isEmpty);
      // Read meanwhile: not shown.
      final read = NotificationFeed(items: [_n(3, 'app_error', read: true)], loaded: true);
      expect(freshNotifications(first, read), isEmpty);
    });

    test('words: a heading counting the rest, and the facts in one line', () {
      final n = _n(1, 'inbound_plan',
          times: 3, params: {'supplier': 'テスト商事', 'number': 'D-001', 'date': '2026-12-02'});
      expect(notificationTitle(l10n, n), '入荷予定が登録されました（他2件）');
      expect(notificationBody(l10n, n), 'テスト商事 · D-001 · 12/2 · メイン倉庫');
      final s = _n(2, 'outbound_shipped', params: {'destination': '大阪店', 'shipped': 12, 'short': 2});
      expect(notificationTitle(l10n, s), '出庫しました');
      expect(notificationBody(l10n, s), '大阪店 · 12点 · 不足2 · メイン倉庫');
      final e = _n(3, 'app_error', params: {'by': '山田', 'message': '保存できませんでした'});
      expect(notificationBody(l10n, e), '山田: 保存できませんでした · メイン倉庫');
    });
  });

  group('center', () {
    ProviderContainer make(FakeNotificationRepository repo, FakeSystemNotifier device) {
      final c = ProviderContainer(overrides: [
        notificationRepositoryProvider.overrideWithValue(repo),
        notificationPollIntervalProvider.overrideWithValue(Duration.zero),
        systemNotifierProvider.overrideWithValue(device),
      ]);
      addTearDown(c.dispose);
      return c;
    }

    test('loads, marks read, and shows what arrives on the device when asked', () async {
      final repo = FakeNotificationRepository([_n(1, 'inbound_plan', link: 'delivery')]);
      final device = FakeSystemNotifier(state: DeviceNotifyPermission.granted);
      final c = make(repo, device);
      final center = c.read(notificationCenterProvider.notifier);
      center.describe = (n) => (title: notificationTitle(l10n, n), body: notificationBody(l10n, n));
      await center.refresh();
      expect(c.read(notificationCenterProvider).unread, 1);
      expect(device.shown, isEmpty, reason: 'opening the app replays nothing');

      // Off on this device: the bell only.
      repo.items.add(_n(2, 'app_error', link: 'error_log'));
      await center.refresh();
      expect(device.shown, isEmpty);

      writeLocalPref(deviceNotifyPrefKey, '1');
      repo.items.add(_n(3, 'outbound_planned', link: 'outbound_file', params: {'destination': '大阪店'}));
      await center.refresh();
      expect(device.shown.single.title, '出庫予定が登録されました');
      expect(device.shown.single.link, 'outbound_file');
      expect(c.read(notificationCenterProvider).unread, 3);

      await center.markRead([3]);
      expect(c.read(notificationCenterProvider).unread, 2);
      expect(repo.marked.last, [3]);
      await center.markAllRead();
      expect(c.read(notificationCenterProvider).unread, 0);
      expect(repo.marked.last, isNull);
      expect(repo.items.every((n) => !n.unread), isTrue);
    });
  });

  group('bell', () {
    testWidgets('the badge counts the unread; a row opens what it is about', (tester) async {
      final repo = FakeNotificationRepository([
        _n(1, 'inbound_plan', link: 'delivery', params: {'supplier': 'テスト商事'}),
        _n(2, 'outbound_shipped', link: 'outbound_file', read: true),
      ]);
      final opened = <String>[];
      await pumpApp(
        tester,
        Scaffold(appBar: AppBar(actions: [NotificationBell(onOpenFeature: opened.add)])),
        overrides: [notificationRepositoryProvider.overrideWithValue(repo)],
      );
      expect(find.descendant(of: find.byKey(const ValueKey('ntf-bell')), matching: find.text('1')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('ntf-bell')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('ntf-panel')), findsOneWidget);
      expect(find.text('入荷予定が登録されました'), findsOneWidget);
      expect(find.text('出庫しました'), findsOneWidget);
      expect(find.byKey(const ValueKey('ntf-unread-1')), findsOneWidget);
      expect(find.byKey(const ValueKey('ntf-unread-2')), findsNothing);

      await tester.tap(find.byKey(const ValueKey('ntf-item-1')));
      await tester.pumpAndSettle();
      expect(opened, ['delivery']);
      expect(repo.marked.last, [1]);
      expect(find.byKey(const ValueKey('ntf-panel')), findsNothing);
      expect(find.descendant(of: find.byKey(const ValueKey('ntf-bell')), matching: find.text('1')), findsNothing);
    });

    testWidgets('nothing yet: said so; all read at once', (tester) async {
      final repo = FakeNotificationRepository([_n(1, 'app_error'), _n(2, 'app_error')]);
      await pumpApp(
        tester,
        Scaffold(appBar: AppBar(actions: [NotificationBell(onOpenFeature: (_) {})])),
        overrides: [notificationRepositoryProvider.overrideWithValue(repo)],
      );
      await tester.tap(find.byKey(const ValueKey('ntf-bell')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('ntf-read-all')));
      await tester.pumpAndSettle();
      expect(repo.marked.single, isNull);
      expect(find.byKey(const ValueKey('ntf-read-all')), findsNothing);
      expect(find.byKey(const ValueKey('ntf-unread-1')), findsNothing);
    });

    testWidgets('an empty list says so', (tester) async {
      await pumpApp(tester, Scaffold(appBar: AppBar(actions: [NotificationBell(onOpenFeature: (_) {})])));
      await tester.tap(find.byKey(const ValueKey('ntf-bell')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('ntf-empty')), findsOneWidget);
    });

    testWidgets('settings: kinds switched off on the server, the device asked first', (tester) async {
      final repo = FakeNotificationRepository();
      final device = FakeSystemNotifier();
      await pumpApp(
        tester,
        Scaffold(appBar: AppBar(actions: [NotificationBell(onOpenFeature: (_) {})])),
        overrides: [
          notificationRepositoryProvider.overrideWithValue(repo),
          systemNotifierProvider.overrideWithValue(device),
        ],
      );
      await tester.tap(find.byKey(const ValueKey('ntf-bell')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('ntf-settings')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('ntf-settings-dialog')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('ntf-kind-outbound_planned')));
      await tester.pumpAndSettle();
      expect(repo.off, {'outbound_planned'});

      await tester.tap(find.byKey(const ValueKey('ntf-device')));
      await tester.pumpAndSettle();
      expect(device.asked, 1);
      expect(readLocalPref(deviceNotifyPrefKey), '1');
      expect(tester.widget<SwitchListTile>(find.byKey(const ValueKey('ntf-device'))).value, isTrue);
    });

    testWidgets('settings: a blocked device says how to allow it', (tester) async {
      final device = FakeSystemNotifier(grant: false);
      await pumpApp(
        tester,
        Scaffold(appBar: AppBar(actions: [NotificationBell(onOpenFeature: (_) {})])),
        overrides: [systemNotifierProvider.overrideWithValue(device)],
      );
      await tester.tap(find.byKey(const ValueKey('ntf-bell')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('ntf-settings')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('ntf-device')));
      await tester.pumpAndSettle();
      expect(find.textContaining('ブロックされています'), findsOneWidget);
      expect(readLocalPref(deviceNotifyPrefKey), isNull);
    });
  });
}
