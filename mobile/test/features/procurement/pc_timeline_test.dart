import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/procurement/presentation/pc_timeline.dart';
import 'package:wms_mobile/l10n/app_localizations_ja.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

final _now = DateTime(2026, 12, 9, 12, 20);

void main() {
  test('how long ago, in words', () {
    final l = AppLocalizationsJa();
    expect(pcAgo(l, _now.subtract(const Duration(seconds: 20)), _now), 'たった今');
    expect(pcAgo(l, _now.subtract(const Duration(minutes: 5)), _now), '5分前');
    expect(pcAgo(l, _now.subtract(const Duration(hours: 3)), _now), '3時間前');
    expect(pcAgo(l, _now.subtract(const Duration(days: 4)), _now), '4日前');
    expect(pcAgo(l, _now.subtract(const Duration(days: 65)), _now), '2か月前');
    expect(pcAgo(l, _now.subtract(const Duration(days: 800)), _now), '2年前');
  });

  testWidgets('newest first, how long ago above each, a link when it opens, the latest 5 and the rest behind すべて表示', (tester) async {
    var opened = 0;
    final events = [
      for (var d = 7; d >= 1; d--) PcEvent(_now.subtract(Duration(days: d)), Icons.flag_outlined, 'できごと$d'),
      PcEvent(_now.subtract(const Duration(hours: 2)), Icons.local_shipping_outlined, '出庫 SHP-1', onTap: () => opened++),
    ];
    await pumpPc(tester, Scaffold(body: SingleChildScrollView(child: PcTimeline(events, now: _now))), FakeProcurementRepository());
    expect(find.text('2時間前'), findsOneWidget);
    expect(find.text('1日前'), findsOneWidget);
    expect(find.text('できごと7'), findsNothing); // the oldest, behind すべて表示
    final y = [for (final s in ['出庫 SHP-1', 'できごと1', 'できごと4']) tester.getTopLeft(find.text(s)).dy];
    expect(y[0] < y[1] && y[1] < y[2], isTrue);
    await tester.tap(find.text('出庫 SHP-1'));
    expect(opened, 1);
    await tester.tap(find.byKey(const ValueKey('timeline-all')));
    await tester.pumpAndSettle();
    expect(find.text('できごと7'), findsOneWidget);
    expect(find.text('新しい5件だけ表示'), findsOneWidget);
  });
}
