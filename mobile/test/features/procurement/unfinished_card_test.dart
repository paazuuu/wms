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
    // The file's own JAN cannot be one (中身の判定): listed first, until the
    // JAN is typed right.
    final content = PcEditRow(const PcLine(productCode: 'ZZ-800', janCode: '4909999000015'),
        read: const PcLine(productCode: 'ZZ-800', janCode: '4909999000015', contentNotes: ['JANのチェック桁が合わない（4909999000015）']));
    final rows = [ok, mismatch, codeDiff, none, content];
    final shown = <int>[];
    await pumpPc(tester, Scaffold(body: PcUnfinishedCard(rows: rows, onShow: shown.add)), FakeProcurementRepository());
    await tester.pumpAndSettle();
    expect(rows.where((r) => r.needsCheck).length, 4);
    expect(find.text('確認が必要な行：計 4 行'), findsOneWidget);
    expect(find.text('ファイルの中身がおかしい（JANの桁・重なり）：1 行'), findsOneWidget);
    expect(find.textContaining('チェック桁が合わない'), findsOneWidget);
    expect(find.text('JANが品番から調べたJANと違う：1 行'), findsOneWidget);
    expect(find.text('JANから調べた品番がファイルの品番と違う：1 行'), findsOneWidget);
    expect(find.text('品番からもJANからも見つからない：1 行'), findsOneWidget);
    expect(find.textContaining('→ 4909999000038'), findsOneWidget);
    expect(find.textContaining('→ QQ-1'), findsOneWidget);
    expect(find.byKey(const ValueKey('unconfirmed-0')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('unconfirmed-1')));
    expect(shown, [1]);
    content.jan.text = '4909999000014';
    expect(content.needsCheck, isFalse);
  });

  testWidgets('rows whose name was not found are listed for reference (blue), not as errors', (tester) async {
    final named = PcEditRow(const PcLine(productCode: 'ZZ-1', janCode: '4909999000014', name: 'テスト商品'));
    final noName = PcEditRow(const PcLine(productCode: 'BZN200SLA', janCode: '4909999000021'));
    final blank = PcEditRow(const PcLine());
    final shown = <int>[];
    await pumpPc(tester, Scaffold(body: PcNoNameCard(rows: [named, noName, blank], onShow: shown.add)), FakeProcurementRepository());
    await tester.pumpAndSettle();
    expect(find.text('商品名が見つからなかった行（参考）：1 行'), findsOneWidget);
    expect(find.textContaining('BZN200SLA'), findsOneWidget);
    expect(find.byKey(const ValueKey('no-name-0')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('no-name-1')));
    expect(shown, [1]);
    // Not a row to check: saving is not held up by it.
    expect(noName.needsCheck, isFalse);
    noName.name.text = 'ボールペン';
    expect(pcNoName(noName), isFalse);
  });
}
