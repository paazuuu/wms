import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/procurement/domain/supplier_admin.dart';
import 'package:wms_mobile/features/procurement/presentation/pc_ui.dart';
import 'package:wms_mobile/features/procurement/presentation/suppliers_screen.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

FakeProcurementRepository _repo() => FakeProcurementRepository()
  ..supplierRows = const [
    PcSupplierRow(id: 5, name: 'テスト商事', cases: 3, orders: 2, bills: 1, aliases: ['テスト商事本店']),
    PcSupplierRow(
      id: 7,
      name: 'テスト商事株式会社東',
      autoFile: '20261220注文_テスト商事東.xlsx',
      autoFound: 'テスト商事東',
      cases: 1,
      orders: 1,
      alike: [(id: 5, name: 'テスト商事', sim: 0.8)],
    ),
    PcSupplierRow(id: 9, name: 'テスト玩具', active: false, mergedInto: 5, mergedIntoName: 'テスト商事'),
  ]
  ..supplierChanges = [
    PcSupplierChange(id: 2, split: false, fromId: 9, intoId: 5, fromName: 'テスト玩具', intoName: 'テスト商事', moved: 4, at: DateTime(2026, 12, 19)),
  ]
  ..supplierOrderRows = const [
    PcSupplierOrder(orderId: 31, orderNo: 'OD-000031', title: '20261117注文_アルファ', lines: 12, caseIds: [61], found: 'アルファ'),
    PcSupplierOrder(orderId: 32, orderNo: 'OD-000032', title: '20261120注文_テスト商事', lines: 5, caseIds: [62]),
  ];

void main() {
  testWidgets('the suppliers: those registered from a file marked, merged ones hidden until asked', (tester) async {
    await pumpPc(tester, const SuppliersScreen(), _repo(), size: const Size(1300, 1400));
    expect(find.byKey(const ValueKey('sua-row-5')), findsOneWidget);
    expect(find.byKey(const ValueKey('sua-auto-7')), findsOneWidget);
    expect(find.text('自動登録 1 件'), findsOneWidget);
    expect(find.text('注文 2 · 案件 3 · 請求書 1'), findsOneWidget);
    expect(find.byKey(const ValueKey('sua-row-9')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('sua-show-merged')));
    await tester.pumpAndSettle();
    expect(find.text('テスト商事 に統合済み'), findsOneWidget);
    expect(find.text('「テスト玩具」を「テスト商事」に統合'), findsOneWidget);
  });

  testWidgets('登録番号: 13 digits, full width too; fewer cannot be kept', (tester) async {
    final repo = _repo();
    await pumpPc(tester, const SuppliersScreen(), repo, size: const Size(1300, 1400));
    await tester.tap(find.byKey(const ValueKey('sua-menu-5')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('sua-reg-5')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('sua-reg-no')), 'T123');
    await tester.pump();
    expect(find.text('数字が13桁ではありません'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('sua-reg-ok')));
    await tester.pumpAndSettle();
    expect(repo.regNos, isEmpty);
    await tester.enterText(find.byKey(const ValueKey('sua-reg-no')), 'Ｔ１２３４-567890123');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('sua-reg-ok')));
    await tester.pumpAndSettle();
    expect(repo.regNos.single, (5, 'T1234567890123'));
  });

  testWidgets('統合: a name like another merged into it from its chip; 元に戻す from the history', (tester) async {
    final repo = _repo();
    await pumpPc(tester, const SuppliersScreen(), repo, size: const Size(1300, 1400));
    await tester.tap(find.byKey(const ValueKey('sua-alike-7-5')));
    await tester.pumpAndSettle();
    expect(find.textContaining('「テスト商事株式会社東」の注文・請求書・仕入値などをすべて「テスト商事」に移し'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('sua-merge-ok')));
    await tester.pumpAndSettle();
    expect(repo.merges.single, (7, 5));

    await tester.tap(find.byKey(const ValueKey('sua-undo-2')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('sua-undo-ok')));
    await tester.pumpAndSettle();
    expect(repo.undone.single, 2);
  });

  testWidgets('分離: orders chosen move to a new supplier, its name from the file', (tester) async {
    final repo = _repo();
    await pumpPc(tester, const SuppliersScreen(), repo, size: const Size(1300, 1400));
    await tester.tap(find.byKey(const ValueKey('sua-menu-5')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('sua-split-5')));
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(find.byKey(const ValueKey('sua-split-ok'))).onPressed, isNull);
    await tester.tap(find.byKey(const ValueKey('sua-split-order-0')));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextField, 'アルファ'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilterChip, 'テスト商事本店'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('sua-split-ok')));
    await tester.pumpAndSettle();
    final sp = repo.splits.single;
    expect((sp.$1, sp.$2), (5, 'アルファ'));
    expect(sp.$3, [31]);
    expect(sp.$4, ['テスト商事本店']);
  });

  testWidgets('without the right to manage orders: seen, not merged or split', (tester) async {
    await pumpPc(tester, const SuppliersScreen(), _repo(), size: const Size(1300, 1400), rights: const PcRights());
    expect(find.text('統合・分離は発注を管理できる人だけが行えます'), findsOneWidget);
    expect(find.byKey(const ValueKey('sua-menu-5')), findsNothing);
    expect(find.byKey(const ValueKey('sua-undo-2')), findsNothing);
  });
}
