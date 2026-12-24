import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/procurement/data/file_rows.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/procurement/presentation/step_screen.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

class _Picker extends FilePicker {
  List<String>? asked;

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
  }) async {
    asked = allowedExtensions;
    return FilePickerResult([PlatformFile(name: '返信.eml', size: 3, bytes: Uint8List.fromList([1, 2, 3]))]);
  }
}

Widget _over(Widget screen) => Builder(
      builder: (context) => Center(
        child: TextButton(
          onPressed: () => Navigator.of(context).push(MaterialPageRoute<bool>(builder: (_) => screen)),
          child: const Text('open'),
        ),
      ),
    );

Future<void> _open(WidgetTester tester) async {
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  final picker = _Picker();
  setUpAll(() => FilePicker.platform = picker);

  test('a mail is sent to the AI as a mail; its answer keeps the mail', () {
    expect(documentMime('Re_ 見積書.EML'), 'message/rfc822');
    final read = PcRead.fromJson({
      'lines': [
        {'match_no': 1, 'confirmed_qty': 0},
      ],
      'source': 'mail',
      'mail': {'subject': 'Re: 見積書', 'date': '2026-12-04T03:23:32.000Z', 'unmatched': ['XYZの件'], 'changed': 1},
    });
    expect(read.mail!.subject, 'Re: 見積書');
    expect(read.mail!.unmatched, ['XYZの件']);
    expect(PcRead.fromJson({'lines': []}).mail, isNull);
  });

  testWidgets('a Gmail mail read at 正式発注 becomes the final counts as it says', (tester) async {
    const c = PcCase(
      id: 1,
      caseNo: 'PC-000001',
      status: PcStatus.replied,
      lines: [
        PcLine(id: 11, lineNo: 1, productCode: 'ABC100', name: '商品A', wished: 600, reply: 600),
        PcLine(id: 12, lineNo: 2, productCode: 'DEF200', name: '商品B', wished: 50, reply: 50, note: '納期未定'),
      ],
    );
    final repo = FakeProcurementRepository(
      cases: [c],
      readResult: PcRead(
        lines: const [PcLine(confirmed: 0, note: 'メール: キャンセル 600（600 → 0）'), PcLine(confirmed: 50, note: 'メール: 注残として保留')],
        matchNos: const [1, 2],
        source: 'mail',
        mail: PcMail(subject: 'Re: 見積書', date: DateTime(2026, 12, 4, 12, 23), body: 'ABC100はキャンセルです', changed: 2),
      ),
    );
    await pumpPc(tester, _over(const StepScreen(pcCase: c, kind: PcStepKind.confirm)), repo, size: const Size(1600, 1800));
    await _open(tester);
    await tapMenu(tester, 'step-read-menu', 'step-read');
    await tester.pumpAndSettle();
    expect(picker.asked, contains('eml'));
    await openPanel(tester, 'mail');
    expect(find.byKey(const ValueKey('step-mail')), findsOneWidget);
    expect(find.text('ABC100はキャンセルです'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('step-save')));
    await tester.pumpAndSettle();
    final (_, kind, lines, at) = repo.steps.single;
    expect(kind, PcStepKind.confirm);
    expect([for (final x in lines) x.confirmed], [0, 50]);
    expect(lines.last.note, '納期未定 / メール: 注残として保留');
    expect(at, DateTime(2026, 12, 4, 12, 23));
    expect(repo.attached.single.$3, '返信.eml');
  });
}
