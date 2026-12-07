import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/procurement/presentation/pc_ui.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

void main() {
  const config = {
    'document': {'title': 'SH-000001_パッキングリスト.xlsx', 'key': 'pcdoc-3-v1'},
    'token': 'x.y.z',
  };

  test('the editor page carries the server and the signed settings', () {
    final html = pcOfficeHtml('https://office.warakutrade.com', config);
    expect(html, contains('/web-apps/apps/api/documents/api.js'));
    expect(html, contains('DocsAPI.DocEditor'));
    expect(html, contains('SH-000001_パッキングリスト.xlsx · Chongko'));
    final b = RegExp(r'atob\("([^"]+)"\)').firstMatch(html)!.group(1)!;
    final back = jsonDecode(utf8.decode(base64Decode(b))) as Map;
    expect(back['server'], 'https://office.warakutrade.com');
    expect((back['config'] as Map)['token'], 'x.y.z');
  });

  test('the phone opens office.html on the web app with the settings after #', () {
    final url = pcOfficeUrl('https://office.warakutrade.com', config);
    expect(url, startsWith('https://wms.warakutrade.com/office.html#c='));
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
    expect(find.byKey(const ValueKey('doc-upload-3')), findsOneWidget);
  });
}
