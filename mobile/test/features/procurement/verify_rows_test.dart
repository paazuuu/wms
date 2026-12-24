import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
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

void main() {
  final picker = _Picker();
  setUpAll(() => FilePicker.platform = picker);

  test('what the reading gives back: each line\'s Excel row, the rows left out, how it was read', () {
    final r = PcRead.fromJson({
      'lines': [
        {'product_code': 'TN-100B', 'row_no': 2},
        {'product_code': 'TN-200B'},
      ],
      'unread_rows': [7, 9],
      'source': 'table',
    });
    expect([r.rowOf(0), r.rowOf(1), r.rowOf(5)], [2, null, null]);
    expect(r.unreadRows, [7, 9]);
    expect(r.source, 'table');
  });

  testWidgets(
      'rows are checked by their 品番 first, by their JAN only where that did not show them right, then once more by a stronger AI; '
      'one nothing shows right is framed red, with its Excel row', (tester) async {
    final repo = FakeProcurementRepository(
      readResult: PcRead.fromJson({
        'lines': [
          {'product_code': 'TN-100B', 'jan_code': '4909999000014', 'wished_qty': 400, 'row_no': 2},
          {'product_code': 'TN-200B', 'jan_code': '4909999000021', 'wished_qty': 4, 'row_no': 6},
          {'product_code': 'TN-300B', 'jan_code': '4909999000038', 'wished_qty': 5, 'row_no': 7},
          {'product_code': 'TN-400B', 'jan_code': '4909999000045', 'wished_qty': 6, 'row_no': 9},
        ],
        'unread_rows': [11],
        'source': 'table',
      }),
    )
      ..found = {'TN-100B': const PcFoundJan(jan: '4909999000014', source: 'knowledge')}
      ..codes = {'4909999000021': const PcFoundCode(code: 'TN-200B', source: 'knowledge')}
      ..strongFound = {'TN-300B': const PcFoundJan(jan: '4909999000038', source: 'web')};
    await pumpPc(tester, const OrderNewScreen(), repo, size: const Size(1700, 1600));
    picker.toPick.add(PlatformFile(name: '20261127注文_テスト.xlsx', size: 3, bytes: Uint8List.fromList([1, 2, 3])));
    await tester.tap(find.byKey(const ValueKey('start-read')));
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    // By the 品番 first (every row); by the JAN only for the three it did not show right.
    expect(repo.findRounds.single, ['TN-100B', 'TN-200B', 'TN-300B', 'TN-400B']);
    expect(repo.codeRounds.single, ['4909999000021', '4909999000038', '4909999000045']);
    // The two still not shown right, asked of the stronger model: by the 品番, then by the JAN for the one left.
    expect(repo.strongFindRounds.single, ['TN-300B', 'TN-400B']);
    expect(repo.strongCodeRounds.single, ['4909999000045']);
    // The row shown right by its JAN shows its 品番 from the JAN; the last is listed and framed.
    expect(find.byKey(const ValueKey('code-found-1')), findsOneWidget);
    await openPanel(tester, 'check');
    expect(find.text('確認が必要な行：計 1 行'), findsOneWidget);
    expect(find.textContaining('Excel 9 行目 · TN-400B · 4909999000045'), findsOneWidget);
    expect(find.text('読み取れなかった Excel の行：計 1 行'), findsOneWidget);
    expect(find.textContaining('11 行目'), findsWidgets);
    // Saved, the 品番 found from the JAN goes with the line.
    await openPanel(tester, 'head');
    await tester.tap(find.byKey(const ValueKey('order-supplier-add')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('テスト商事').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('order-save')));
    // Rows not shown right: saved as they are, marked 未処理 (0276).
    await tester.pump(const Duration(milliseconds: 300));
    if (find.byKey(const ValueKey('unchecked-save')).evaluate().isNotEmpty) {
      await tester.tap(find.byKey(const ValueKey('unchecked-save')));
    }
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    final json = repo.createdOrders.single.toJson();
    final lines = (json['lines'] as List).cast<Map>();
    expect((lines[1]['code_found'], lines[1]['code_found_source']), ('TN-200B', 'knowledge'));
    expect(lines[0].containsKey('code_found'), isFalse);
    // The rows no one put right go marked 未処理, to show red on the order.
    expect(lines.where((x) => x['check'] == 'unconfirmed'), isNotEmpty);
  });

  testWidgets('a sheet kept in 書類 (made or edited in ONLYOFFICE) is chosen and read like a file', (tester) async {
    final at = DateTime(2026, 12, 1, 10);
    final repo = FakeProcurementRepository(
      readResult: PcRead.fromJson({
        'lines': [
          {'product_code': 'TN-100B', 'jan_code': '4909999000014', 'wished_qty': 3, 'row_no': 2},
        ],
        'source': 'table',
      }),
    )
      ..found = {'TN-100B': const PcFoundJan(jan: '4909999000014', source: 'shop')}
      ..docRows = [
        PcDocRow(PcDoc(id: 7, kind: 'order_sheet', version: 3, fileName: '20261201注文_テスト.xlsx', path: 'o1/order_sheet/v3.xlsx', at: at),
            orderNo: 'PO-1'),
        PcDocRow(PcDoc(id: 8, kind: 'other', version: 1, fileName: 'memo.docx', path: 'o1/other/v1.docx', at: at)),
      ];
    await pumpPc(tester, const OrderNewScreen(), repo, size: const Size(1700, 1600));
    await tester.tap(find.byKey(const ValueKey('start-read-doc')));
    await tester.pumpAndSettle();
    // Only what can be read is offered (not the Word file).
    expect(find.byKey(const ValueKey('doc-pick-7')), findsOneWidget);
    expect(find.byKey(const ValueKey('doc-pick-8')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('doc-pick-7')));
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(repo.bytesAsked, ['o1/order_sheet/v3.xlsx']);
    expect(repo.readNames, ['20261201注文_テスト.xlsx']);
    expect(repo.findRounds.single, ['TN-100B']);
    expect(find.text('確認が必要な行：計 1 行'), findsNothing);
  });

  testWidgets('a new 発注表 made from the 書類 window goes to ONLYOFFICE and is then in the list to read', (tester) async {
    final repo = FakeProcurementRepository();
    await pumpPc(tester, const OrderNewScreen(), repo, size: const Size(1700, 1600));
    await tester.tap(find.byKey(const ValueKey('start-read-doc')));
    await tester.pumpAndSettle();
    expect(find.textContaining('まだ読み込める書類'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('doc-new-sheet')));
    await tester.pumpAndSettle();
    expect(repo.workDocs.single.$1, startsWith('発注表_'));
    expect(repo.workDocs.single.$2, 'order_sheet');
    expect(find.byKey(const ValueKey('doc-pick-951')), findsOneWidget);
  });
}
