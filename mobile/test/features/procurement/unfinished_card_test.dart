import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/procurement/presentation/lines_editor.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

void main() {
  testWidgets('every row the table shows red is listed, in three kinds, with what the lookup gave', (tester) async {
    PcEditRow row(String code, String jan) => PcEditRow(PcLine(productCode: code, janCode: jan), read: PcLine(productCode: code, janCode: jan))
      ..checked = true;
    // The file's JAN is not the one its 品番 has (even though the JAN, looked
    // up, names the file's 品番 — the two lookups disagree).
    final mismatch = row('ZZ-404-WR', '4909999000021')
      ..found = const PcFoundJan(jan: '4909999000038', source: 'web')
      ..foundCode = const PcFoundCode(code: 'ZZ-404-WR', source: 'web', match: 'same')
      ..warning = 'JANが違う';
    // The JAN belongs to another 品番.
    final codeDiff = row('ZZ-500', '4909999000045')..foundCode = const PcFoundCode(code: 'QQ-1', source: 'web', match: 'different');
    // Found by neither.
    final none = row('ZZ-600', '4909999000014');
    // Shown right: not listed.
    final ok = row('ZZ-700', '4909999000014')..found = const PcFoundJan(jan: '4909999000014', source: 'web');
    final rows = [ok, mismatch, codeDiff, none];
    final shown = <int>[];
    await pumpPc(tester, Scaffold(body: PcUnfinishedCard(rows: rows, onShow: shown.add)), FakeProcurementRepository());
    await tester.pumpAndSettle();
    expect(rows.where((r) => r.needsCheck).length, 3);
    expect(find.text('確認が必要な行：計 3 行'), findsOneWidget);
    expect(find.text('JANが品番から調べたJANと違う：1 行'), findsOneWidget);
    expect(find.text('JANから調べた品番がファイルの品番と違う：1 行'), findsOneWidget);
    expect(find.text('品番からもJANからも見つからない：1 行'), findsOneWidget);
    expect(find.textContaining('→ 4909999000038'), findsOneWidget);
    expect(find.textContaining('→ QQ-1'), findsOneWidget);
    expect(find.byKey(const ValueKey('unconfirmed-0')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('unconfirmed-1')));
    expect(shown, [1]);
  });
}
