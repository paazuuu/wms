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

  testWidgets('a delivery note is read against the case\'s own products: matched by the AI, set against the order, nothing looked up',
      (tester) async {
    const c = PcCase(
      id: 1,
      caseNo: 'PC-000001',
      status: PcStatus.confirmed,
      lines: [
        PcLine(id: 11, lineNo: 1, janCode: '4909999000014', productCode: 'TN-100B', name: '商品A', wished: 10, confirmed: 10),
        PcLine(id: 12, lineNo: 2, janCode: '4909999000021', productCode: 'TN-200B', name: '商品B', wished: 5, confirmed: 5),
      ],
    );
    final repo = FakeProcurementRepository(
      cases: [c],
      // The supplier writes its own short code: only the AI's match ties it to line 2.
      readResult: const PcRead(
        lines: [PcLine(productCode: 'T200', delivered: 4), PcLine(productCode: 'ZZ-9', name: '発注外の品', delivered: 1)],
        matchNos: [2, null],
      ),
    );
    await pumpPc(
        tester,
        Builder(
          builder: (context) => Center(
            child: TextButton(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<bool>(builder: (_) => const StepScreen(pcCase: c, kind: PcStepKind.delivery))),
              child: const Text('open'),
            ),
          ),
        ),
        repo,
        size: const Size(1500, 1200));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    picker.toPick.add(PlatformFile(name: '納品書.pdf', size: 3, bytes: Uint8List.fromList([1, 2, 3])));
    await tapMenu(tester, 'step-read-menu', 'step-read');
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(repo.expected.single.map((x) => x.lineNo), [1, 2]);
    // Line 2 got the count; the unordered one is a new row. Nothing is looked
    // up on the web (0279): the file is set against the order instead.
    expect(tester.widget<TextField>(find.byKey(const ValueKey('pc-qty-1'))).controller!.text, '4');
    expect(repo.findRounds, isEmpty);
    await openPanel(tester, 'order');
    expect(find.byKey(const ValueKey('order-check-card')), findsOneWidget);
    // The supplier's T200 is not the order's TN-200B; ZZ-9 was not ordered;
    // line 1 is not in the file.
    expect(find.textContaining('発注 TN-200B → ファイル T200'), findsOneWidget);
    expect(find.byKey(const ValueKey('order-check-extra')), findsOneWidget);
    expect(find.text('この注文の商品で、ファイルに載っていないもの：1 行'), findsOneWidget);
  });
}
