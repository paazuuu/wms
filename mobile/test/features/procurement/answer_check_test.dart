import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/procurement/presentation/step_screen.dart';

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

  testWidgets('a supplier\'s answer: set against the order by 品番 and JAN, 一部 where less than wished, 未回答 where the file says nothing',
      (tester) async {
    const c = PcCase(
      id: 1,
      caseNo: 'PC-000001',
      status: PcStatus.inquiry,
      lines: [
        PcLine(id: 11, lineNo: 1, janCode: '4909999000014', productCode: 'TN-100B', name: '商品A', wished: 7000),
        PcLine(id: 12, lineNo: 2, janCode: '4909999000021', productCode: 'TN-200B', name: '商品B', wished: 50),
        PcLine(id: 13, lineNo: 3, janCode: '4909999000038', productCode: 'TN-300B', name: '商品C', wished: 50),
      ],
    );
    final repo = FakeProcurementRepository(
      cases: [c],
      readResult: const PcRead(
        lines: [
          // Less than wished: 一部.
          PcLine(productCode: 'TN-100B', janCode: '4909999000014', availableQty: 1400, available: 'yes'),
          // All of it, but its JAN is not the order's.
          PcLine(productCode: 'TN-200B', janCode: '4909999000045', availableQty: 50, available: 'yes'),
        ],
        matchNos: [1, 2],
      ),
    );
    await pumpPc(
        tester,
        Builder(
          builder: (context) => Center(
            child: TextButton(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<bool>(builder: (_) => const StepScreen(pcCase: c, kind: PcStepKind.answer))),
              child: const Text('open'),
            ),
          ),
        ),
        repo,
        size: const Size(1900, 1400));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    picker.toPick.add(PlatformFile(name: '回答.pdf', size: 3, bytes: Uint8List.fromList([1, 2, 3])));
    await tapMenu(tester, 'step-read-menu', 'step-read');
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    // Nothing looked up on the web.
    expect(repo.findRounds, isEmpty);
    // 有無: 一部 for 1,400 of 7,000; あり for all of it; 未回答 for the line the file left out.
    expect(find.text('一部'), findsOneWidget);
    expect(find.text('あり'), findsOneWidget);
    expect(find.text('未回答'), findsOneWidget);
    // The JAN that is not the order's, and the product not answered.
    await openPanel(tester, 'order');
    expect(find.textContaining('発注 4909999000021 → ファイル 4909999000045'), findsOneWidget);
    expect(find.text('この注文の商品で、ファイルに載っていないもの：1 行'), findsOneWidget);
    // Typing all of it turns 一部 into あり.
    await tester.enterText(find.byKey(const ValueKey('pc-qty-0')), '7000');
    await tester.pump();
    expect(find.text('一部'), findsNothing);
    expect(find.text('あり'), findsNWidgets(2));
  });
}
