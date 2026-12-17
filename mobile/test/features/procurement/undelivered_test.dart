import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/procurement/presentation/undelivered_screen.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

class _Picker extends FilePicker {
  @override
  Future<String?> saveFile({
    String? dialogTitle,
    String? fileName,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Uint8List? bytes,
    bool lockParentWindow = false,
  }) async =>
      fileName;
}

// 未納品（期日つき）(0269).
void main() {
  setUpAll(() => FilePicker.platform = _Picker());

  PcUndeliveredLine line(int id, String code, int confirmed, int delivered, {PcAlertAction? asked}) => PcUndeliveredLine(
        line: PcLine(id: id, productCode: code, name: '商品$code', confirmed: confirmed, delivered: delivered),
        caseId: 11,
        caseNo: 'PC-000011',
        supplierName: '仕入先A',
        orderId: 1,
        orderNo: 'OD-000001',
        classCode: 'HL',
        orderedOn: DateTime.now().subtract(const Duration(days: 38)),
        due: DateTime.now().subtract(const Duration(days: 3)),
        asked: asked,
      );

  testWidgets('past due (35 days from the order), red; a memo kept; what will not come cancelled', (tester) async {
    final repo = FakeProcurementRepository()..undeliveredLines = [line(101, 'A', 5, 0), line(102, 'B', 4, 1)];
    await pumpPc(tester, const UndeliveredScreen(), repo, size: const Size(1400, 1200));
    await tester.pumpAndSettle();
    expect(find.text('仕入先A'), findsOneWidget);
    expect(find.textContaining('3 日超過'), findsOneWidget);
    expect(find.textContaining('[全数未納]'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('undelivered-ask-11')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('ask-note')), '廃番で入荷なし');
    await tester.tap(find.byKey(const ValueKey('ask-save')));
    await tester.pumpAndSettle();
    // A memo, nothing more (most is said face to face).
    final (items, action, until, note) = repo.alertActs.single;
    expect([items.map((a) => a.lineId).toList(), action, until, note], [[101, 102], 'note', null, '廃番で入荷なし']);
    await tester.tap(find.byKey(const ValueKey('undelivered-cancel-11')));
    await tester.pumpAndSettle();
    // Past its 期日 (未納): the list comes with all of it chosen; one taken
    // out, then all again.
    expect(find.textContaining('期日を過ぎた未納品をすべて選んでいます'), findsOneWidget);
    expect(find.text('選んだ商品 2 / 2'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('cancel-check-102')));
    await tester.pump();
    expect(find.text('選んだ商品 1 / 2'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('cancel-all')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('cancel-go')));
    await tester.pumpAndSettle();
    final (caseId, lines, _) = repo.cancelled.single;
    expect([caseId, ...lines], [11, (101, 5), (102, 3)]);
    expect(repo.docs.single.$2, 'other:cancel_notice');
  });

  testWidgets('the last word from the supplier is shown', (tester) async {
    final repo = FakeProcurementRepository()
      ..undeliveredLines = [
        line(101, 'A', 5, 0, asked: PcAlertAction(action: 'remind', at: DateTime(2026, 12, 8), by: '山田', note: '12/20 入荷予定')),
      ];
    await pumpPc(tester, const UndeliveredScreen(), repo, size: const Size(1400, 1200));
    await tester.pumpAndSettle();
    expect(find.textContaining('12/20 入荷予定'), findsOneWidget);
    expect(find.textContaining('山田'), findsOneWidget);
  });
}
