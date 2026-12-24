import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/procurement/domain/order.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/procurement/presentation/documents_screen.dart';
import 'package:wms_mobile/features/procurement/presentation/order_complete.dart';
import 'package:wms_mobile/features/procurement/presentation/order_detail_screen.dart';
import 'package:wms_mobile/features/procurement/presentation/pc_ui.dart';
import 'package:wms_mobile/features/procurement/presentation/undelivered_screen.dart';
import 'package:wms_mobile/features/settings/presentation/settings_screen.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

// 権限の三段 (0271): 現場（倉庫）, 発注・税務, システム管理者.
const _warehouse = PcRights(receive: true, ship: true);
const _manager = PcRights(edit: true, receive: true, ship: true);
const _admin = PcRights(edit: true, receive: true, ship: true, admin: true);

void main() {
  testWidgets('the warehouse sees an order (its products and dates) but not the export and tax documents', (tester) async {
    final repo = FakeProcurementRepository(orderList: [const PcOrder(id: 1, orderNo: 'OD-000001')]);
    await pumpPc(tester, const OrderDetailScreen(id: 1), repo, size: const Size(1600, 1400), rights: _warehouse);
    expect(find.text('OD-000001'), findsOneWidget);
    await orderTab(tester, 'ship');
    expect(find.byKey(const ValueKey('order-bundle')), findsNothing);
    expect(find.text('書類'), findsOneWidget);
  });

  testWidgets('the warehouse may leave a memo on what has not come, but not cancel it', (tester) async {
    final repo = FakeProcurementRepository()
      ..undeliveredLines = [
        PcUndeliveredLine(line: const PcLine(id: 101, productCode: 'A', confirmed: 5, delivered: 0), caseId: 11, caseNo: 'PC-11',
            supplierName: '仕入先A', due: DateTime.now().add(const Duration(days: 30))),
      ];
    await pumpPc(tester, const UndeliveredScreen(), repo, rights: _warehouse);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('undelivered-more-11')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('undelivered-ask-11')), findsOneWidget);
    expect(find.byKey(const ValueKey('undelivered-cancel-11')), findsNothing);
  });

  test('documents: prices, invoices, payments and export papers for 発注・税務 only', () {
    PcDocRow row(String kind, {String? sub}) => PcDocRow(
        PcDoc(id: 1, kind: kind, version: 1, fileName: 'x', path: 'p', at: DateTime(2026)), received: sub != null, sub: sub);
    final rows = [
      row('order_sheet'), row('packing_list'), row('invoice'), row('comparison'), row('other:export_permit'),
      row('received', sub: 'delivery'), row('received', sub: 'invoice_file'), row('received', sub: 'payment_file'),
    ];
    expect(pcDocsFor(_warehouse, rows).map((r) => r.sub ?? r.doc.kind), ['order_sheet', 'packing_list', 'delivery']);
    expect(pcDocsFor(_manager, rows).length, rows.length);
  });

  testWidgets('settings: the administrator sets the due days; others are told it is not theirs', (tester) async {
    final repo = FakeProcurementRepository();
    await pumpPc(tester, const SettingsScreen(), repo, rights: _manager);
    expect(find.text('この画面はシステム管理者だけが使えます'), findsOneWidget);
  });

  testWidgets('settings saved by the administrator', (tester) async {
    final repo = FakeProcurementRepository();
    await pumpPc(tester, const Scaffold(body: SettingsScreen()), repo, rights: _admin);
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(find.byKey(const ValueKey('set-due-days'))).controller!.text, '35');
    await tester.enterText(find.byKey(const ValueKey('set-due-days')), '40');
    await tester.enterText(find.byKey(const ValueKey('set-warn-days')), '5');
    await tester.tap(find.byKey(const ValueKey('set-save')));
    await tester.pumpAndSettle();
    expect(repo.settingsStored, (40, 5));
    expect(find.text('設定を保存しました'), findsOneWidget);
  });

  test('発注日 is the day of the formal order (確定); before it the 作成日; the due counts from it', () {
    final made = DateTime(2026, 11, 27);
    const none = PcCase(id: 1, caseNo: 'PC-1', status: PcStatus.confirmed);
    expect(pcOrderedOn(none, made), made);
    final confirmed = PcCase(id: 1, caseNo: 'PC-1', status: PcStatus.confirmed, steps: [
      PcStep(id: 1, kind: PcStepKind.confirm, at: DateTime(2026, 12, 2, 15)),
      PcStep(id: 2, kind: PcStepKind.confirm, at: DateTime(2026, 12, 1, 9), skipped: true),
    ]);
    expect(pcOrderedOn(confirmed, made), DateTime(2026, 12, 2));
    expect(pcDueOf(DateTime(2026, 12, 2), 40), DateTime(2027, 1, 11));
  });
}
