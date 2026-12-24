import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/procurement/presentation/pc_ui.dart';

import 'package:wms_mobile/features/procurement/data/procurement_repository.dart';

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

void main() {
  setUpAll(() => FilePicker.platform = _Picker());
  const config = {
    'document': {'title': 'SH-000001_パッキングリスト.xlsx', 'key': 'pcdoc-3-v1'},
    'token': 'x.y.z',
  };

  test('the editor page carries the server and the signed settings', () {
    final html = pcOfficeHtml('https://office.aitelin.com', config);
    expect(html, contains('/web-apps/apps/api/documents/api.js'));
    expect(html, contains('DocsAPI.DocEditor'));
    expect(html, contains('SH-000001_パッキングリスト.xlsx · Chongko'));
    final b = RegExp(r'atob\("([^"]+)"\)').firstMatch(html)!.group(1)!;
    final back = jsonDecode(utf8.decode(base64Decode(b))) as Map;
    expect(back['server'], 'https://office.aitelin.com');
    expect((back['config'] as Map)['token'], 'x.y.z');
  });

  test('the phone opens office.html on the web app with the settings after #', () {
    final url = pcOfficeUrl('https://office.aitelin.com', config);
    expect(url, startsWith('https://wms.aitelin.com/office.html#c='));
    final b = url.split('#c=').last;
    final back = jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(b)))) as Map;
    expect((back['config'] as Map)['document'], isA<Map>());
  });

  testWidgets('a document: open in ONLYOFFICE (told when it is not set up), and a new version uploaded', (tester) async {
    final repo = FakeProcurementRepository();
    final doc = PcDoc(id: 3, kind: 'packing_list', version: 1, fileName: 'SH-000001_パッキングリスト.xlsx', path: 's1/x.xlsx',
        at: DateTime(2026, 11, 1, 10), shipmentId: 1);
    await pumpPc(tester, Scaffold(body: PcDocTile(doc)), repo);
    expect(find.text('パッキングリスト  v1'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('doc-office-3')));
    await tester.pumpAndSettle();
    expect(repo.officeAsked, [3]);
    expect(find.text('ONLYOFFICEがまだ設定されていません（サーバーの場所と合言葉）'), findsOneWidget);
    // Download and a new version are behind ⋮.
    await tester.tap(find.byKey(const ValueKey('doc-more-3')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('doc-download-3')), findsOneWidget);
    expect(find.byKey(const ValueKey('doc-upload-3')), findsOneWidget);
  });

  test('the editor page says, above the editor, which document it is and that closing it brings a new version back', () {
    const bar = (title: 'パッキングリスト v1', note: 'このタブを閉じると新しい版として戻ります', back: 'Chongko に戻る');
    final html = pcOfficeHtml('https://office.aitelin.com', config, bar: bar);
    expect(html, contains('Chongko WMS'));
    expect(html, contains('パッキングリスト v1'));
    expect(html, contains('window.close()'));
    final url = pcOfficeUrl('https://office.aitelin.com', config, bar: bar);
    final back = jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(url.split('#c=').last)))) as Map;
    expect((back['bar'] as Map)['title'], 'パッキングリスト v1');
  });

  testWidgets('each document says, in words, that it is edited in ONLYOFFICE', (tester) async {
    final doc = PcDoc(id: 4, kind: 'invoice', version: 2, fileName: 'SH-1_invoice.xlsx', path: 's1/y.xlsx', at: DateTime(2026, 12, 1));
    final pdf = PcDoc(id: 5, kind: 'packing_list', version: 1, fileName: 'SH-1_packing.pdf', path: 's1/z.pdf', at: DateTime(2026, 12, 1));
    await pumpPc(tester, Scaffold(body: Column(children: [PcDocTile(doc), PcDocTile(pdf)])), FakeProcurementRepository());
    expect(find.widgetWithText(FilledButton, 'ONLYOFFICEで編集'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'ONLYOFFICEで見る'), findsOneWidget); // a PDF is only looked at
  });

  testWidgets('the panel says whether the editing server answers', (tester) async {
    for (final (PcOfficeStatus st, String text) in [
      ((configured: true, server: 'https://office.aitelin.com', ok: true), 'つながっています（office.aitelin.com）'),
      ((configured: true, server: 'https://office.aitelin.com', ok: false), '編集サーバー（office.aitelin.com）につながりません'),
      ((configured: false, server: null, ok: false), '編集サーバーがまだ設定されていません'),
    ]) {
      final repo = FakeProcurementRepository()..officeState = st;
      await pumpPc(tester, const Scaffold(body: PcOfficePanel()), repo);
      expect(find.text(text), findsOneWidget);
      expect(find.text('書類の編集（ONLYOFFICE）'), findsOneWidget);
    }
  });

  testWidgets('a document just made can be edited at once', (tester) async {
    final repo = FakeProcurementRepository();
    await pumpPc(
        tester,
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => pcKeepDoc(context, repo, const PcDocOwner.order(7), 'comparison', 'OD-1_比較表.xlsx', Uint8List(3)),
              child: const Text('make'),
            ),
          ),
        ),
        repo);
    await tester.tap(find.text('make'));
    await tester.pumpAndSettle();
    expect(find.text('比較表 v1 を書類に保存しました。このまま編集できます'), findsOneWidget);
    await tester.tap(find.widgetWithText(SnackBarAction, 'ONLYOFFICEで編集'));
    await tester.pumpAndSettle();
    expect(repo.officeAsked, [901]);
  });
}
