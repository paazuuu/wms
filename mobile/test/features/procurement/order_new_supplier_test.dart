import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/procurement/data/procurement_repository.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/procurement/presentation/order_new_screen.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

class _Picker extends FilePicker {
  final toPick = <PlatformFile>[];

  @override
  Future<FilePickerResult?> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    bool allowCompression = true,
    int compressionQuality = 30,
    bool allowMultiple = false,
    bool withData = false,
    bool withReadStream = false,
    bool lockParentWindow = false,
    bool readSequential = false,
  }) async =>
      toPick.isEmpty ? null : FilePickerResult([toPick.removeAt(0)]);
}

const _name = '20261127注文_新東光.xlsx';

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

FakeProcurementRepository _repo(PcSupplierGuess guess) => FakeProcurementRepository(
      readResult: const PcRead(lines: [PcLine(productCode: 'TN-100B', janCode: '4909999000014', wished: 6)]),
    )..guess = guess;

Future<void> _readFile(WidgetTester tester, _Picker picker) async {
  picker.toPick.add(PlatformFile(name: _name, size: 3, bytes: Uint8List.fromList([1, 2, 3])));
  await tester.tap(find.byKey(const ValueKey('start-read')));
  await _settle(tester);
  // The supplier, the warehouse and the days: a part folded above the table.
  await openPanel(tester, 'head');
}

void main() {
  final picker = _Picker();
  setUpAll(() => FilePicker.platform = picker);

  testWidgets('how to start: with a file, or finding by 品番; then one line says what is next', (tester) async {
    await pumpPc(tester, const OrderNewScreen(), _repo(const PcSupplierGuess()), size: const Size(1500, 1400));
    expect(find.text('発注の始め方'), findsOneWidget);
    expect(find.text('発注ファイルがある'), findsOneWidget);
    expect(find.text('ファイルがない・これから作る'), findsOneWidget);
    expect(find.text('品番で探して追加'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('start-row')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('start-file')), findsNothing);
    expect(find.text('次は：商品を追加してください（ファイルを読み込むか、品番で探す）'), findsOneWidget);
  });

  testWidgets('the supplier is picked from the file\'s name, and how is kept with the order', (tester) async {
    final repo = _repo(const PcSupplierGuess(
      names: [(name: '新東光', source: 'file_name')],
      matches: [(id: 43, name: '新東光通商株式会社', score: 95, via: 'alias', source: 'file_name', found: '新東光')],
      best: (id: 43, name: '新東光通商株式会社', score: 95, via: 'alias', source: 'file_name', found: '新東光'),
    ));
    await pumpPc(tester, const OrderNewScreen(), repo, size: const Size(1500, 1400));
    await _readFile(tester, picker);
    expect(repo.guessed.single, (_name, null));
    expect(find.text('新東光通商株式会社'), findsOneWidget);
    expect(find.byIcon(Icons.auto_awesome), findsWidgets);
    await tester.tap(find.byKey(const ValueKey('order-save')));
    // Rows not shown right: saved as they are, marked 未処理 (0276).
    await tester.pump(const Duration(milliseconds: 300));
    if (find.byKey(const ValueKey('unchecked-save')).evaluate().isNotEmpty) {
      await tester.tap(find.byKey(const ValueKey('unchecked-save')));
    }
    await _settle(tester);
    final d = repo.createdOrders.single;
    expect(d.suppliers.single.$1, 43);
    final picked = (d.supplierDetect!['picked'] as List).single as Map;
    expect((picked['how'], picked['found'], d.supplierDetect!['changed']), ('file_name', '新東光', false));
  });

  testWidgets('a name not yet a supplier: registered with its short name, or linked to one there is', (tester) async {
    const unknown = PcSupplierGuess(names: [(name: '新東光', source: 'file_name')], unknown: [(name: '新東光', source: 'file_name')]);
    final repo = _repo(unknown);
    await pumpPc(tester, const OrderNewScreen(), repo, size: const Size(1500, 1400));
    await _readFile(tester, picker);
    // Registered by itself on saving (0306) unless a person says not to.
    expect(find.byKey(const ValueKey('order-supplier-auto-card')), findsOneWidget);
    await tapMenu(tester, 'supplier-auto-more', 'supplier-no-auto');
    await tester.pumpAndSettle();
    expect(find.text('ファイル名に「新東光」とありますが、仕入先にまだ登録されていません。'), findsOneWidget);
    expect(find.text('次は：仕入先「新東光」を登録するか、登録済みの仕入先に結びつけてください'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('supplier-register')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('supplier-register-name')), '新東光通商株式会社');
    await tester.enterText(find.byKey(const ValueKey('supplier-register-alias')), '新東光');
    await tester.tap(find.byKey(const ValueKey('supplier-register-ok')));
    await tester.pumpAndSettle();
    expect(repo.addedSuppliers2.single, ('新東光通商株式会社', '新東光'));
    expect(find.text('新東光通商株式会社'), findsOneWidget);
    expect(find.byKey(const ValueKey('supplier-register')), findsNothing);

    // Another time: linked to a supplier there is, the name learnt.
    final repo2 = _repo(unknown);
    await pumpPc(tester, const OrderNewScreen(), repo2, size: const Size(1500, 1400));
    await _readFile(tester, picker);
    await tester.tap(find.byKey(const ValueKey('supplier-link')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('テスト商事').last);
    await tester.pumpAndSettle();
    expect(repo2.learnt.single, (5, '新東光'));
    expect(find.text('テスト商事'), findsOneWidget);
  });

  testWidgets('a name of no supplier is registered by itself on saving; saving does not stop to ask (0306)', (tester) async {
    final repo = _repo(const PcSupplierGuess(names: [(name: 'テスト玩具', source: 'file_name')], unknown: [(name: 'テスト玩具', source: 'file_name')]));
    await pumpPc(tester, const OrderNewScreen(), repo, size: const Size(1500, 1400));
    await _readFile(tester, picker);
    expect(repo.guessedCodes.single, ['TN-100B']);
    expect(find.text('テスト玩具（新しい仕入先・保存時に自動登録）'), findsOneWidget);
    expect(find.textContaining('保存するときに新しい仕入先として自動で登録します'), findsOneWidget);
    expect(repo.autoAdded, isEmpty);
    await tester.tap(find.byKey(const ValueKey('order-save')));
    await tester.pump(const Duration(milliseconds: 300));
    if (find.byKey(const ValueKey('unchecked-save')).evaluate().isNotEmpty) {
      await tester.tap(find.byKey(const ValueKey('unchecked-save')));
    }
    await _settle(tester);
    expect(repo.autoAdded.single, ('テスト玩具', null, _name));
    final d = repo.createdOrders.single;
    expect(d.suppliers.single.$1, 44);
    final picked = (d.supplierDetect!['picked'] as List).single as Map;
    expect((picked['how'], picked['found']), ('auto_new', 'テスト玩具'));
  });

  testWidgets('a new name whose file is like a supplier\'s orders: that supplier in one tap (0306)', (tester) async {
    final repo = _repo(const PcSupplierGuess(
      names: [(name: 'テスト玩具', source: 'file_name')],
      unknown: [(name: 'テスト玩具', source: 'file_name')],
      similar: [(id: 5, name: 'テスト商事', same: 3, total: 4)],
    ));
    await pumpPc(tester, const OrderNewScreen(), repo, size: const Size(1500, 1400));
    await _readFile(tester, picker);
    expect(find.text('テスト商事 の注文と同じ品番が 3/4 件 — テスト商事 にする'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('supplier-like-5')));
    await tester.pumpAndSettle();
    expect(repo.learnt.single, (5, 'テスト玩具'));
    expect(find.byKey(const ValueKey('order-supplier-auto-card')), findsNothing);
    expect(find.byKey(const ValueKey('order-supplier-5')), findsOneWidget);
  });

  testWidgets('a supplier picked from the file can be changed or removed by hand', (tester) async {
    final repo = _repo(const PcSupplierGuess(
      matches: [(id: 43, name: '新東光通商株式会社', score: 100, via: 'name', source: 'file_content', found: '新東光通商株式会社')],
      best: (id: 43, name: '新東光通商株式会社', score: 100, via: 'name', source: 'file_content', found: '新東光通商株式会社'),
    ));
    await pumpPc(tester, const OrderNewScreen(), repo, size: const Size(1500, 1400));
    await _readFile(tester, picker);
    await tester.tap(find.byKey(const ValueKey('order-supplier-43')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('テスト商事').last);
    await tester.pumpAndSettle();
    expect(find.text('新東光通商株式会社'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('order-save')));
    // Rows not shown right: saved as they are, marked 未処理 (0276).
    await tester.pump(const Duration(milliseconds: 300));
    if (find.byKey(const ValueKey('unchecked-save')).evaluate().isNotEmpty) {
      await tester.tap(find.byKey(const ValueKey('unchecked-save')));
    }
    await _settle(tester);
    final d = repo.createdOrders.single;
    expect((d.suppliers.single.$1, d.supplierDetect!['changed']), (5, true));
  });

  testWidgets('注文日: the file name\'s day over a date in the file, and where it came from is shown', (tester) async {
    final repo = FakeProcurementRepository(
        readResult: PcRead(lines: const [PcLine(productCode: 'TN-100B', wished: 6)], wishDate: DateTime(2026, 11, 30)));
    await pumpPc(tester, const OrderNewScreen(), repo, size: const Size(1500, 1400));
    await _readFile(tester, picker);
    expect(tester.widget<Text>(find.byKey(const ValueKey('order-wish'))).data, '2026/11/27');
    expect(find.text('ファイル名の日付から'), findsOneWidget);

    // No day in the name: the date in the file.
    final repo2 = FakeProcurementRepository(
        readResult: PcRead(lines: const [PcLine(productCode: 'TN-100B', wished: 6)], wishDate: DateTime(2026, 11, 30)));
    await pumpPc(tester, const OrderNewScreen(), repo2, size: const Size(1500, 1400));
    picker.toPick.add(PlatformFile(name: '注文_新東光.xlsx', size: 3, bytes: Uint8List.fromList([1, 2, 3])));
    await tester.tap(find.byKey(const ValueKey('start-read')));
    await _settle(tester);
    await openPanel(tester, 'head');
    expect(tester.widget<Text>(find.byKey(const ValueKey('order-wish'))).data, '2026/11/30');
    expect(find.text('ファイルの中の日付から（ファイル名に日付なし）'), findsOneWidget);
  });
}
