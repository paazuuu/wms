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

  testWidgets('rows are checked by their JAN first; one neither JAN nor 品番 shows right is framed red, with its Excel row',
      (tester) async {
    final repo = FakeProcurementRepository(
      readResult: PcRead.fromJson({
        'lines': [
          {'product_code': 'TN-100B', 'jan_code': '4909999000014', 'wished_qty': 400, 'row_no': 2},
          {'product_code': 'TN-200B', 'jan_code': '4909999000021', 'wished_qty': 4, 'row_no': 6},
        ],
        'unread_rows': [9],
        'source': 'table',
      }),
    )..codes = {'4909999000014': const PcFoundCode(code: 'TN-100B', source: 'knowledge')};
    await pumpPc(tester, const OrderNewScreen(), repo, size: const Size(1700, 1600));
    picker.toPick.add(PlatformFile(name: '20261127注文_テスト.xlsx', size: 3, bytes: Uint8List.fromList([1, 2, 3])));
    await tester.tap(find.byKey(const ValueKey('start-read')));
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    // By the JAN first (both rows); then by the 品番 only for the one not shown right.
    expect(repo.codeRounds.first, ['4909999000014', '4909999000021']);
    expect(repo.findRounds.single, ['TN-200B']);
    // The confirmed row shows its 品番 from the JAN; the other is listed and framed.
    expect(find.byKey(const ValueKey('code-found-0')), findsOneWidget);
    expect(find.text('確認できなかった行：計 1 行'), findsOneWidget);
    expect(find.textContaining('Excel 6 行目 · TN-200B · 4909999000021'), findsOneWidget);
    expect(find.text('読み取れなかった Excel の行：計 1 行'), findsOneWidget);
    expect(find.textContaining('9 行目'), findsWidgets);
    // Saved, the 品番 found from the JAN goes with the line.
    await tester.tap(find.byKey(const ValueKey('order-supplier-add')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('テスト商事').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('order-save')));
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    final json = repo.createdOrders.single.toJson();
    final lines = (json['lines'] as List).cast<Map>();
    expect((lines[0]['code_found'], lines[0]['code_found_source']), ('TN-100B', 'knowledge'));
    expect(lines[1].containsKey('code_found'), isFalse);
  });
}
