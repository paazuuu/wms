import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/procurement/presentation/order_memory.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';
import 'ledger_test.dart' show ledgerOrder;

void main() {
  test('the order\'s record for the memory: its suppliers, every product through the steps, what does not add up, the money', () {
    final t = pcOrderMemoryText(ledgerOrder);
    expect(t, startsWith('注文 OD-000031'));
    expect(t, contains('商品 7 件のうち完了 2 件・要修正 2 行・確認 3 行'));
    expect(t, contains('- 新東光（PC-000050）'));
    expect(t, contains('請求'));
    expect(t, contains('新東光: 正式発注 3,900 円（税抜）・請求 4,290 円（一致）・支払 4,290 円（一致）'));
    expect(t, contains('3. TN-300B／新東光: 希望 7,000・返信 一部 1,400・最終案 1,400・正式 1,400・納品 1,000・出庫 0・単価 2 '
        '→ 未納 400【確認: 正式発注が希望数より 5,600 少なく、ほかの仕入先にも出していません】'));
    expect(t, contains('6. TN-600B／大阪玩具: 希望 10・返信 未回答'));
    expect(t, contains('2. TN-200B／仕入先なし'));
    expect(pcOrderMemoryTags(ledgerOrder), ['supplier:新東光', 'supplier:大阪玩具']);
  });

  testWidgets('on the order: its record kept by itself, once; a question answered from the memory', (tester) async {
    final repo = FakeProcurementRepository();
    await pumpPc(tester, Scaffold(body: SingleChildScrollView(child: PcMemoryCard(ledgerOrder))), repo);
    await tester.pumpAndSettle();
    expect(repo.remembered.single.$2, 'OD-000031');
    // Updated by hand: sent again.
    await tester.tap(find.byKey(const ValueKey('memory-update')));
    await tester.pumpAndSettle();
    expect(repo.remembered.length, 2);
    await tester.enterText(find.byKey(const ValueKey('memory-q')), '未納はある？');
    await tester.tap(find.byKey(const ValueKey('memory-ask')));
    await tester.pumpAndSettle();
    expect(repo.asked.single, ('未納はある？', 'OD-000031'));
    expect(find.text('OD-000031 は 400 個が未納です。'), findsOneWidget);
    expect(find.text('・OD-000031: 未納 400'), findsOneWidget);
  });

  testWidgets('not set up on the server: said so, and nothing sent', (tester) async {
    final repo = FakeProcurementRepository()..memoryOn = false;
    await pumpPc(tester, Scaffold(body: SingleChildScrollView(child: PcMemoryCard(ledgerOrder))), repo);
    await tester.pumpAndSettle();
    expect(find.textContaining('AIの記憶（Hindsight）はまだ設定されていません'), findsOneWidget);
    expect(repo.remembered, isEmpty);
  });
}
