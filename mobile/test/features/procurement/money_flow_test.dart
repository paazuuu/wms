import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/procurement/domain/money_flow.dart';
import 'package:wms_mobile/features/procurement/presentation/money_screen.dart';
import 'package:wms_mobile/features/procurement/presentation/pc_ui.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

Map<String, dynamic> bill(int id, double? amount,
        {int supplier = 5, String name = 'テスト商事', String day = '2026-11-01', String? paidOn, double? paid, double? carry, double carryPaid = 0,
        List<Map<String, dynamic>>? orders, double? value, int unsure = 0, int over = 0, String? due}) =>
    {
      'id': id, 'doc_no': 'T-$id', 'supplier_id': supplier, 'supplier_name': name, 'day': day, 'amount': amount, 'due_on': due,
      'paid_on': paidOn, 'paid_amount': paid, 'carry_over': carry, 'carry_paid': carryPaid, 'value': value, 'unsure': unsure, 'over': over,
      'orders': orders ?? [{'case_id': id, 'order_id': id, 'order_no': 'OD-00000$id', 'ordered_on': '2026-10-01', 'amount': amount, 'short': 0}],
    };

PcMoneyFlow flowOf({List<Map<String, dynamic>> bills = const [], List<Map<String, dynamic>> transfers = const [], List<Map<String, dynamic>> invoices = const []}) =>
    PcMoneyFlow.fromJson({'bills': bills, 'transfers': transfers, 'invoices': invoices});

void main() {
  final today = DateTime(2026, 12, 1);

  test('every set of one supplier\'s bills that comes to a transfer: the fewest first, then the nearest day', () {
    final f = flowOf(bills: [
      bill(1, 100, day: '2026-11-01'), bill(2, 200, day: '2026-11-02'), bill(3, 300, day: '2026-10-01'), bill(4, 300, day: '2026-11-03'),
      bill(5, 200, supplier: 6, name: 'テスト玩具'), bill(6, 100, supplier: 6, name: 'テスト玩具'),
    ]);
    List<List<int>> ids(List<List<PcFlowBill>> s) => [for (final x in s) [for (final b in x) b.id]..sort()];
    expect(ids(pcTransferFits(300, f.open, day: DateTime(2026, 11, 3))), [[4], [3], [1, 2], [5, 6]]);
    expect(ids(pcTransferFits(300, f.open, supplierId: 6)), [[5, 6]]);
    expect(pcTransferFits(9999, f.open), isEmpty);
  });

  test('a transfer spread: each bill up to what is left on it, the oldest first; what is over stays on none', () {
    final f = flowOf(bills: [bill(1, 500, day: '2026-11-02', paidOn: '2026-11-05', paid: 200), bill(2, 100, day: '2026-11-01')]);
    expect([for (final (b, a) in pcSpread(350, f.open)) (b.id, a)], [(2, 100), (1, 250)]);
    expect([for (final (b, a) in pcSpread(1000, f.open)) (b.id, a)], [(2, 100), (1, 300)]);
  });

  test('a bill whose rest is on the next bill (繰越) is not to be paid by itself', () {
    final f = flowOf(bills: [bill(1, 1000, day: '2026-10-31'), bill(2, 1500, day: '2026-11-30', carry: 1000)]);
    expect([for (final b in f.open) b.id], [2]);
    expect(f.openTotal, 1500);
  });

  test('the table: a transfer with a rest first, together paid ones, the bills to pay, those paid with no slip', () {
    final f = flowOf(bills: [
      bill(1, 200, paidOn: '2026-11-06', paid: 200),
      bill(2, 100, paidOn: '2026-11-06', paid: 60),
      bill(3, 50, due: '2026-11-20'),
      bill(4, 70, paidOn: '2026-11-07', paid: 70),
      bill(5, 110, paidOn: '2026-11-08', paid: 120, value: 40, over: 3),
    ], transfers: [
      {'id': 1, 'paid_on': '2026-11-06', 'amount': 260, 'items': [{'bill_id': 1, 'amount': 200}, {'bill_id': 2, 'amount': 60}]},
      {'id': 2, 'paid_on': '2026-11-05', 'amount': 999, 'items': []},
    ]);
    final g = f.groups(today: today);
    expect([for (final x in g) (x.transfer?.id, [for (final (b, _) in x.bills) b.id].join(','), x.level)], [
      (2, '', PcFlowLevel.red),
      (1, '1,2', PcFlowLevel.yellow),
      (null, '3', PcFlowLevel.red),
      (null, '4', PcFlowLevel.blue),
      (null, '5', PcFlowLevel.red),
    ]);
    expect([for (final (_, n) in f.notes(f.bills[4], today: today)) n], [PcFlowNote.overPaid, PcFlowNote.taxOff, PcFlowNote.stray]);
    expect([for (final (_, n) in f.notes(f.bills[2], today: today)) n], [PcFlowNote.late, PcFlowNote.rest]);
    expect(f.same(260, DateTime(2026, 11, 6))?.id, 1);
    expect(f.same(260, DateTime(2026, 11, 7)), isNull);
  });

  final flow = flowOf(bills: [
    bill(1, 200, paidOn: '2026-11-06', paid: 200),
    bill(2, 100, paidOn: '2026-11-06', paid: 100),
    bill(3, 300, day: '2026-11-10'),
    bill(4, 100, day: '2026-11-11'),
    bill(6, 200, day: '2026-11-12'),
  ], transfers: [
    {'id': 1, 'supplier_name': 'テスト商事', 'supplier_id': 5, 'paid_on': '2026-11-06', 'amount': 300, 'file_name': 'furikomi.pdf', 'path': 'p/x.pdf',
     'items': [{'bill_id': 1, 'amount': 200}, {'bill_id': 2, 'amount': 100}]},
  ], invoices: [
    {'id': 9, 'no': 'K-9', 'supplier_name': 'テスト玩具', 'supplier_id': 6, 'amount': 5000, 'day': '2026-11-01',
     'orders': [{'case_id': 45, 'order_id': 36, 'order_no': 'OD-000036', 'amount': 5000, 'short': 4}]},
  ]);

  for (final (name, size) in [('PC', const Size(1300, 1600)), ('phone', const Size(390, 3600))]) {
    testWidgets('お金の流れ on a $name: two bills paid together under one transfer, filters, search, undo', (tester) async {
      final repo = FakeProcurementRepository()..flow = flow;
      await pumpPc(tester, const MoneyScreen(), repo, size: size);
      expect(find.text('2件の請求書をまとめて支払い'), findsOneWidget);
      expect(find.byKey(const ValueKey('mf-order-b1-1')), findsOneWidget);
      expect(find.byKey(const ValueKey('mf-order-b2-2')), findsOneWidget);
      expect(find.byKey(const ValueKey('mf-note-b1-fine')), findsOneWidget);
      expect(find.text('請求済みで未納 4点'), findsOneWidget);
      expect(find.text('未払い合計 ¥5,600'), findsOneWidget);
      await tester.tap(find.text('未払い 4'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('mf-row-t1')), findsNothing);
      expect(find.byKey(const ValueKey('mf-row-b3')), findsOneWidget);
      await tester.tap(find.text('すべて'));
      await tester.enterText(find.byKey(const ValueKey('mf-search')), 'OD-000036');
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('mf-row-i9')), findsOneWidget);
      expect(find.byKey(const ValueKey('mf-row-t1')), findsNothing);
      await tester.enterText(find.byKey(const ValueKey('mf-search')), 'furikomi');
      await tester.pumpAndSettle();
      await tapMenu(tester, 'mf-more-1', 'mf-void-1');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('mf-void-yes')));
      await tester.pumpAndSettle();
      expect(repo.voidedTransfers, [1]);
    });
  }

  testWidgets('a slip in: several sets of bills fit, none chosen by itself; the one chosen is kept', (tester) async {
    final repo = FakeProcurementRepository()..flow = flow;
    await pumpPc(tester, const MoneyScreen(), repo, size: const Size(1300, 1600));
    await tester.tap(find.byKey(const ValueKey('mf-add')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('mf-amount')), '300');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('mf-many-fits')), findsOneWidget);
    expect(find.text('候補が複数あります（2通り）。合っているものを選んでください'), findsOneWidget);
    expect(find.text('請求書なしで残す'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('mf-fit-1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('mf-left')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('mf-save')));
    await tester.pumpAndSettle();
    final sent = repo.savedTransfers.single;
    expect((sent['amount'], sent['supplier_id']), (300.0, 5));
    expect(sent['items'], [{'bill_id': 4, 'amount': 100.0}, {'bill_id': 6, 'amount': 200.0}]);
  });

  testWidgets('one set fits: chosen; no set: kept without a bill, its whole sum said to be left', (tester) async {
    final repo = FakeProcurementRepository()..flow = flow;
    await pumpPc(tester, const MoneyScreen(), repo, size: const Size(1300, 1600));
    await tester.tap(find.byKey(const ValueKey('mf-add')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('mf-amount')), '5000');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('mf-one-fit')), findsOneWidget);
    expect(find.byKey(const ValueKey('mf-part-i9')), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('mf-amount')), '777');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('mf-no-fit')), findsOneWidget);
    expect(find.text('請求書が決まっていない残り ¥777'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('mf-save')));
    await tester.pumpAndSettle();
    expect(repo.savedTransfers.single['items'], isEmpty);
  });

  testWidgets("a transfer's bills chosen again: what it paid can be chosen, and is", (tester) async {
    final repo = FakeProcurementRepository()..flow = flow;
    await pumpPc(tester, const MoneyScreen(), repo, size: const Size(1300, 1600));
    await tapMenu(tester, 'mf-more-1', 'mf-again-1');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('mf-part-b1')), findsOneWidget);
    expect(find.byKey(const ValueKey('mf-part-b2')), findsOneWidget);
    await tester.tap(find.textContaining('T-3 ¥300'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('mf-save')));
    await tester.pumpAndSettle();
    final (id, items) = repo.transferItemsSet.single;
    expect(id, 1);
    expect(items, [{'bill_id': 3, 'amount': 300.0}]);
  });

  testWidgets('no right to edit: the table only', (tester) async {
    final repo = FakeProcurementRepository()..flow = flow;
    await pumpPc(tester, const MoneyScreen(), repo, rights: const PcRights());
    expect(find.byKey(const ValueKey('mf-add')), findsNothing);
    expect(find.byKey(const ValueKey('mf-row-t1')), findsOneWidget);
  });
}
