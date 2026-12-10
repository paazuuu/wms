import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/procurement/data/procurement_repository.dart';
import 'package:wms_mobile/features/procurement/domain/order.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/procurement/presentation/order_new_screen.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

// 注文をインスタンスとして先に作る (0265).
void main() {
  testWidgets('the order is made first: its number at once, its 発注表 its own and opened in ONLYOFFICE', (tester) async {
    final repo = FakeProcurementRepository();
    await pumpPc(tester, const OrderNewScreen(), repo, size: const Size(1400, 1600));
    expect(find.byKey(const ValueKey('order-instance-no')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('order-start-sheet')));
    await tester.pumpAndSettle();
    expect(repo.startedOrders.length, 1);
    expect(find.text('OD-000088'), findsOneWidget);
    final (owner, kind, name) = repo.docs.single;
    expect(owner.orderId, 88);
    expect(kind, 'order_sheet');
    expect(name, contains('OD-000088'));
    expect(repo.officeAsked.single, 901);
  });

  testWidgets('an order 作成中 is continued: its newest 発注表 shown; it can be put away', (tester) async {
    final repo = FakeProcurementRepository(orderList: [
      PcOrder(id: 88, orderNo: 'OD-000088', draft: true, title: '12月の発注', docs: [
        PcDoc(id: 5, kind: 'order_sheet', version: 1, fileName: '発注表_OD-000088.xlsx', path: 'o88/a.xlsx', at: DateTime(2026, 12, 10, 9)),
        PcDoc(id: 6, kind: 'order_sheet', version: 2, fileName: '発注表_OD-000088.xlsx', path: 'o88/b.xlsx', at: DateTime(2026, 12, 10, 10)),
      ]),
    ]);
    await pumpPc(tester, const OrderNewScreen(draftId: 88), repo, size: const Size(1400, 1600));
    await tester.pumpAndSettle();
    expect(find.text('OD-000088'), findsOneWidget);
    expect(find.textContaining('発注表 v2'), findsOneWidget);
    expect(find.byKey(const ValueKey('order-read-sheet')), findsOneWidget);
    expect(tester.widget<TextField>(find.widgetWithText(TextField, '12月の発注')).controller!.text, '12月の発注');
    await tester.tap(find.byKey(const ValueKey('order-draft-close')));
    await tester.pumpAndSettle();
    expect(repo.closedDrafts, [88]);
  });

  test('saving fills the order made first', () {
    const d = PcOrderDraft(lines: [PcLine(productCode: 'ZZ-1')], suppliers: [(null, 'テスト商事', null)], orderId: 88);
    expect(d.toJson()['order_id'], 88);
    expect(const PcOrderDraft(lines: [], suppliers: []).toJson().containsKey('order_id'), isFalse);
    expect(PcOrderRow.fromJson(const {'id': 1, 'order_no': 'OD-1', 'draft': true}).draft, isTrue);
  });
}
