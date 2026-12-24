import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/procurement/domain/order.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/procurement/presentation/lines_editor.dart';
import 'package:wms_mobile/features/procurement/presentation/order_detail_screen.dart';
import 'package:wms_mobile/features/procurement/presentation/order_new_screen.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';
import '../../support/folds.dart';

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

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

// One row shown right by its 品番, one nothing shows right (0276).
FakeProcurementRepository _repo() => FakeProcurementRepository(
      readResult: const PcRead(lines: [
        PcLine(productCode: 'TN-100B', janCode: '4909999000014', wished: 6),
        PcLine(productCode: 'ZZ-404', janCode: '4909999000021', wished: 2),
      ]),
    )..found = {'TN-100B': const PcFoundJan(jan: '4909999000014', source: 'knowledge')};

void main() {
  setUp(openAllFolds);
  final picker = _Picker();
  setUpAll(() => FilePicker.platform = picker);

  testWidgets('一時保存: the table kept as it is (a row not shown right with it), and brought back where it was left', (tester) async {
    final repo = _repo();
    await pumpPc(tester, const OrderNewScreen(), repo, size: const Size(1800, 1400));
    picker.toPick.add(PlatformFile(name: '20261127注文_テスト.xlsx', size: 3, bytes: Uint8List.fromList([1, 2, 3])));
    await tester.tap(find.byKey(const ValueKey('start-read')));
    await _settle(tester);
    await tester.tap(find.byKey(const ValueKey('order-wip')));
    await _settle(tester);
    expect(repo.startedOrders, hasLength(1));
    final wip = repo.wips[88]!;
    final rows = (wip['rows'] as List).cast<Map<String, dynamic>>();
    expect(rows.map((r) => r['code']), ['TN-100B', 'ZZ-404']);
    expect(rows[1]['checked'], isTrue);
    expect(repo.createdOrders, isEmpty);

    // Opened again from 作成中: the rows as they were, the one not shown right still red.
    final back = PcEditRow.fromWip(rows[1]);
    expect((back.code.text, back.unconfirmed, back.needsCheck), ('ZZ-404', true, true));
    final again = _repo()..orderList = [PcOrder(id: 88, orderNo: 'OD-000088', draft: true, wip: wip)];
    await pumpPc(tester, const OrderNewScreen(draftId: 88), again, size: const Size(1800, 1400));
    await _settle(tester);
    expect(find.byKey(const ValueKey('pc-code-1')), findsOneWidget);
    await openPanel(tester, 'check');
    expect(find.byKey(const ValueKey('unconfirmed-count')), findsOneWidget);
    await openPanel(tester, 'file');
    expect(find.text('20261127注文_テスト.xlsx'), findsNothing);
    expect(find.textContaining('20261127注文_テスト.xlsx'), findsWidgets);
  });

  testWidgets('saving with a row not put right asks first: kept for later, or saved marked 未処理', (tester) async {
    final repo = _repo();
    await pumpPc(tester, const OrderNewScreen(), repo, size: const Size(1800, 1400));
    picker.toPick.add(PlatformFile(name: '20261127注文_テスト.xlsx', size: 3, bytes: Uint8List.fromList([1, 2, 3])));
    await tester.tap(find.byKey(const ValueKey('start-read')));
    await _settle(tester);
    await tester.tap(find.byKey(const ValueKey('order-save')));
    await tester.pumpAndSettle();
    expect(find.text('確認できていない行が 1 行あります'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('unchecked-wip')));
    await _settle(tester);
    expect(repo.wips, contains(88));
    expect(repo.createdOrders, isEmpty);
  });

  testWidgets('the order shows 未処理 in red; a row is put right there, on the order and its cases', (tester) async {
    final repo = FakeProcurementRepository(orderList: [
      const PcOrder(id: 1, orderNo: 'OD-000001', lines: [
        PcOrderLine(id: 5, lineNo: 1, janCode: '4909999000014', productCode: 'TN-100B'),
        PcOrderLine(id: 6, lineNo: 2, janCode: '4909999000021', productCode: 'ZZ-404', checkState: 'unconfirmed'),
      ]),
    ]);
    await pumpPc(tester, const OrderDetailScreen(id: 1), repo, size: const Size(1800, 1600));
    await tester.pumpAndSettle();
    expect(find.text('未処理項目あり（1 行）'), findsOneWidget);
    expect(find.byKey(const ValueKey('next-work-hand')), findsOneWidget);
    expect(find.byKey(const ValueKey('flow-now')), findsOneWidget);
    await orderTab(tester, 'products');
    expect(find.byKey(const ValueKey('unchecked-row-6')), findsOneWidget);
    await orderTab(tester, 'todo');
    await tapMenu(tester, 'unchecked-menu', 'unchecked-list-6');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('oline-fix')), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('pc-code-0')), 'ZZ-405');
    await tester.tap(find.byKey(const ValueKey('oline-fix-save')));
    await tester.pumpAndSettle();
    final (id, line) = repo.fixedOrderLines.single;
    expect((id, line.productCode, line.fix?.kind, line.fix?.fileCode), (6, 'ZZ-405', PcFixKind.manual, 'ZZ-404'));
  });

  testWidgets('a draft opened from 作成中 says its table is back', (tester) async {
    final row = PcEditRow(const PcLine(productCode: 'ZZ-404', janCode: '4909999000021', wished: 2), count: 2, fromFile: true,
        read: const PcLine(productCode: 'ZZ-404', janCode: '4909999000021', wished: 2))
      ..checked = true;
    final repo = FakeProcurementRepository(orderList: [
      PcOrder(id: 88, orderNo: 'OD-000088', draft: true, wip: {'rows': [row.toWip()], 'file_name': 'テスト.xlsx'}),
    ]);
    await pumpPc(tester, const OrderNewScreen(draftId: 88), repo, size: const Size(1800, 1400));
    await _settle(tester);
    expect(find.textContaining('一時保存した表を開きました（1 行）'), findsOneWidget);
    await openPanel(tester, 'check');
    expect(find.byKey(const ValueKey('unconfirmed-count')), findsOneWidget);
  });
}
