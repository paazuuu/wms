import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/core/ui/file_drop.dart';
import 'package:wms_mobile/features/masters/data/masters_repository.dart';
import 'package:wms_mobile/features/procurement/data/procurement_repository.dart';
import 'package:wms_mobile/features/procurement/domain/inbox.dart';
import 'package:wms_mobile/features/procurement/domain/order.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/procurement/presentation/inbox_screen.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

void main() {
  test('the kind a name says, and the words of a paper', () {
    expect({
      for (final n in [
        '20261127注文_テスト通商.xlsx', '20261127注文回答_テスト通商.xlsx', '20261127注文回答修正2_テスト通商.xlsx', '正式発注_テスト通商.xlsx',
        '20261110納品明細_テスト玩具.xlsx', '20261106_1,000_テスト通商株式会社_仕入_請求書.pdf', '20261106_1,000_テスト通商株式会社_仕入_振込受付書.pdf',
        '20261110請求書兼納品明細_テスト玩具.xlsx', '20260318_12,000_輸出許可通知書.pdf', 'TEST_PL.xlsx', 'TEST_INV.xlsx', 'scan001.pdf',
      ])
        n: pcInboxKindOfName(n)?.name,
    }.values, [
      'order', 'answer', 'reply', 'confirm', 'delivery', 'bill', 'transfer', 'bill', 'permit', 'packing', 'invoice', null,
    ]);
    // A bill names the account to pay to; that does not make it a slip.
    expect(pcInboxKindOfText('御 請 求 書\nお振込先 テスト銀行'), PcInboxKind.bill);
    expect(pcInboxKindOfText('振込受付書\n振込金額 1,000円'), PcInboxKind.transfer);
    expect(pcInboxKindOfText('Bill of Lading'), PcInboxKind.bl);
    expect(pcInboxKindOfText('こんにちは'), isNull);
  });

  PcOrderRow row(int id, DateTime wish, String supplier, PcStatus s) =>
      PcOrderRow(id: id, orderNo: 'OD-00000$id', wishDate: wish, suppliers: [(id * 10, supplier, s, false, false)]);
  final rows = [
    row(1, DateTime(2026, 11, 27), 'テスト商事', PcStatus.inquiry),
    row(2, DateTime(2026, 12, 4), 'テスト商事', PcStatus.inquiry),
    row(3, DateTime(2026, 12, 11), 'テスト商事', PcStatus.answered),
    row(4, DateTime(2026, 12, 18), 'テスト玩具', PcStatus.inquiry),
  ];

  test("the orders a paper may be for: the day in its name first, then those at its step, the newest", () {
    final byDay = pcInboxCases(rows, PcInboxKind.answer, supplier: 'テスト商事', dates: [DateTime(2026, 11, 27)]);
    expect([for (final c in byDay) c.orderId], [1, 2, 3]);
    expect(pcInboxSure(byDay), true);
    final guess = pcInboxCases(rows, PcInboxKind.answer, supplier: 'テスト商事');
    expect([for (final c in guess) c.orderId], [2, 1, 3]);
    expect(pcInboxSure(guess), false);
    expect(pcInboxCases(rows, PcInboxKind.reply, supplier: 'テスト商事').first.orderId, 3);
  });

  FakeProcurementRepository repoOf() => FakeProcurementRepository(
      orderRows: rows,
      shipmentList: const [PcShipment(id: 7, shipNo: 'SH-000007', status: 'planned')])
    ..guess = const PcSupplierGuess(best: (id: 5, name: 'テスト商事', score: 100, via: 'name', source: 'file_name', found: 'テスト商事'));

  Future<void> drop(WidgetTester tester, List<String> names) async {
    FileDropTarget.drop(tester.getCenter(find.byKey(const ValueKey('ibx-drop'))), [for (final n in names) (name: n, bytes: Uint8List.fromList([1, 2]))]);
    await tester.pumpAndSettle();
  }

  for (final (name, size) in [('PC', const Size(1300, 1600)), ('phone', const Size(390, 2600))]) {
    testWidgets('several files dropped at once on a $name: each with its place; nothing read or kept yet', (tester) async {
      final repo = repoOf();
      await pumpPc(tester, const InboxScreen(), repo, size: size);
      await drop(tester, ['20261127注文回答_テスト商事.xlsx', '20261201_9,000_テスト商事_請求書.pdf', 'TEST_輸出許可通知書.pdf', 'scan001.png', 'note.docx']);
      // The .docx is not a kind taken.
      expect(find.text('残り 4件'), findsOneWidget);
      expect(find.text('仕入先の回答'), findsOneWidget);
      expect(find.textContaining('OD-000001 2026'), findsOneWidget);
      expect(find.byKey(const ValueKey('ibx-guess-1')), findsNothing);
      expect(find.byKey(const ValueKey('ibx-nokind-4')), findsOneWidget);
      expect(tester.widget<FilledButton>(find.byKey(const ValueKey('ibx-go-4'))).onPressed, isNull);
      expect(repo.docs, isEmpty);
      expect(repo.savedBills, isEmpty);

      // The permit kept with the shipment: done, with the way to it.
      await tester.ensureVisible(find.byKey(const ValueKey('ibx-go-3')));
      await tester.tap(find.byKey(const ValueKey('ibx-go-3')));
      await tester.pumpAndSettle();
      expect((repo.docs.single.$1.shipmentId, repo.docs.single.$2), (7, 'other:export_permit'));
      expect(find.text('残り 3件'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('ibx-open-3')));
      await tester.pumpAndSettle();
      expect(find.text('at /shipments/7'), findsOneWidget);
    });
  }

  testWidgets('a bill handed to the bill screen with its supplier and file; saved, it comes back done', (tester) async {
    final repo = repoOf()..readResult = PcRead.fromJson(const {'header': {'amount': 9000, 'invoice_no': 'T-1'}});
    await pumpPc(tester, const InboxScreen(), repo, size: const Size(1300, 1600));
    await drop(tester, ['20261201_9,000_テスト商事_請求書.pdf']);
    await tester.tap(find.byKey(const ValueKey('ibx-go-1')));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextField, '9000'), findsOneWidget);
    final save = find.byKey(const ValueKey('bl-save'));
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect((repo.savedBills.single['supplier_id'], repo.savedBills.single['file_name']), (5, '20261201_9,000_テスト商事_請求書.pdf'));
    expect(find.byKey(const ValueKey('ibx-open-1')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('ibx-clear')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('ibx-item-1')), findsNothing);
  });

  testWidgets('a slip goes to the bills; cancelled, it stays to be done', (tester) async {
    final repo = repoOf();
    await pumpPc(tester, const InboxScreen(), repo, size: const Size(1300, 1600), overrides: [
      suppliersProvider.overrideWith((ref) async => const [Named(5, 'テスト商事')]),
    ]);
    await drop(tester, ['20261106_1,000_テスト商事_振込受付書.pdf']);
    expect(find.text('請求書と合わせる'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('ibx-go-1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('mf-dialog')), findsOneWidget);
    expect(find.widgetWithText(TextField, '1000'), findsOneWidget);
    await tester.tap(find.text('キャンセル'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('ibx-open-1')), findsNothing);
    expect(find.text('残り 1件'), findsOneWidget);
  });
}
