import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/core/api/api_result.dart';
import 'package:wms_mobile/core/export/xlsx_pictures.dart';
import 'package:wms_mobile/core/ui/local_prefs.dart';
import 'package:wms_mobile/features/catalog/data/jan_photos.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/procurement/presentation/code_search_panel.dart';
import 'package:wms_mobile/features/procurement/presentation/pc_ui.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

final png = base64Decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==');

String _cell(String ref, String v) => '<c r="$ref" t="inlineStr"><is><t>$v</t></is></c>';

const _relNs = 'xmlns="http://schemas.openxmlformats.org/package/2006/relationships"';

String _anchor(int row, int off, int toRow, int toOff, String rid) => '<xdr:twoCellAnchor>'
    '<xdr:from><xdr:col>3</xdr:col><xdr:colOff>0</xdr:colOff><xdr:row>$row</xdr:row><xdr:rowOff>$off</xdr:rowOff></xdr:from>'
    '<xdr:to><xdr:col>4</xdr:col><xdr:colOff>0</xdr:colOff><xdr:row>$toRow</xdr:row><xdr:rowOff>$toOff</xdr:rowOff></xdr:to>'
    '<xdr:pic><xdr:blipFill><a:blip r:embed="$rid"/></xdr:blipFill></xdr:pic></xdr:twoCellAnchor>';

/// A sheet of four products: row 2's picture in its cell (WPS), row 3's laid
/// over it and a little over the next, a logo across rows 1–5, row 5 with
/// none; each picture a file of its own (its last byte tells which).
Uint8List workbook() {
  final a = Archive();
  void put(String name, String xml) => a.add(ArchiveFile.string(name, xml));
  put('xl/workbook.xml',
      '<workbook xmlns:r="r"><sheets><sheet name="注文" sheetId="1" r:id="rId1"/></sheets></workbook>');
  put('xl/_rels/workbook.xml.rels', '<Relationships $_relNs><Relationship Id="rId1" Target="worksheets/sheet1.xml"/></Relationships>');
  put(
      'xl/worksheets/sheet1.xml',
      '<worksheet><sheetFormatPr defaultRowHeight="60"/><sheetData>'
          '<row r="1">${_cell('A1', '品番')}${_cell('B1', 'JAN')}</row>'
          '<row r="2">${_cell('A2', 'TN-1')}${_cell('B2', '4909999000014')}'
          '<c r="C2" t="str"><f>_xlfn.DISPIMG("ID_A",1)</f><v>=DISPIMG("ID_A",1)</v></c></row>'
          '<row r="3">${_cell('A3', 'TN-2')}${_cell('B3', '4909999000021')}</row>'
          '<row r="4">${_cell('A4', 'TN-3')}${_cell('B4', '4909999000038')}</row>'
          '<row r="5">${_cell('A5', 'TN-4')}${_cell('B5', '4909999000099')}'
          '<c r="C5" t="str"><v>=DISPIMG("ID_A",1)</v></c></row>'
          '</sheetData></worksheet>');
  put('xl/worksheets/_rels/sheet1.xml.rels', '<Relationships $_relNs><Relationship Id="rId1" Target="../drawings/drawing1.xml"/></Relationships>');
  put(
      'xl/drawings/drawing1.xml',
      '<xdr:wsDr xmlns:xdr="x" xmlns:a="a" xmlns:r="r">'
          '${_anchor(2, 10000, 3, 50000, 'rId1')}${_anchor(0, 0, 4, 100, 'rId2')}</xdr:wsDr>');
  put('xl/drawings/_rels/drawing1.xml.rels',
      '<Relationships $_relNs><Relationship Id="rId1" Target="../media/image2.png"/><Relationship Id="rId2" Target="../media/logo.png"/></Relationships>');
  put(
      'xl/cellimages.xml',
      '<etc:cellImages xmlns:etc="e" xmlns:xdr="x" xmlns:a="a" xmlns:r="r"><etc:cellImage><xdr:pic><xdr:nvPicPr>'
          '<xdr:cNvPr id="2" name="ID_A"/></xdr:nvPicPr><xdr:blipFill><a:blip r:embed="rId1"/></xdr:blipFill></xdr:pic></etc:cellImage></etc:cellImages>');
  put('xl/_rels/cellimages.xml.rels', '<Relationships $_relNs><Relationship Id="rId1" Target="media/image1.png"/></Relationships>');
  for (final (i, n) in ['image1', 'image2', 'logo'].indexed) {
    a.add(ArchiveFile.bytes('xl/media/$n.png', [...png, i + 1]));
  }
  return ZipEncoder().encodeBytes(a);
}

class FakePhotos implements JanPhotoRepository {
  final have = <String, JanPhoto>{};

  /// What the web would give.
  final onWeb = <String>{};
  final asked = <(List<String>, bool)>[];
  final kept = <(List<String>, bool, String?)>[];

  @override
  Future<ApiResult<List<JanPhoto>>> photos(List<String> jans, {bool look = false}) async {
    asked.add((jans, look));
    if (look) {
      for (final j in jans) {
        have[j] ??= JanPhoto(jan: j, looked: true, source: 'web', url: onWeb.contains(j) ? 'https://p.example/$j.png' : null);
      }
    }
    return ApiSuccess([for (final j in jans) have[j] ?? JanPhoto(jan: j)]);
  }

  @override
  Future<ApiResult<int>> keep(Map<String, Uint8List> photos, {required bool hand, String? fromName}) async {
    kept.add((photos.keys.toList(), hand, fromName));
    for (final j in photos.keys) {
      have[j] = JanPhoto(jan: j, looked: true, source: hand ? 'hand' : 'file', url: 'https://p.example/$j.png');
    }
    return ApiSuccess(photos.length);
  }
}

const _pen = PcCodeHit(code: 'TN-100B', jan: '4909999000014', maker: 'テスト文具', name: 'テストペン 黒', source: 'library');
const _red = PcCodeHit(code: 'TN-100R', jan: '4909999000021', maker: 'テスト文具', source: 'history');

void main() {
  setUp(() => writeLocalPref('search.pictures', null));
  tearDown(() => writeLocalPref('search.pictures', null));

  test("an Excel's pictures: in a cell, over a row, and a logo over many rows left out", () {
    final p = readXlsxRowPictures(workbook());
    expect([for (final x in p) (x.cells[1], x.media)], [
      ('4909999000014', 'xl/media/image1.png'),
      ('4909999000099', 'xl/media/image1.png'),
      ('4909999000021', 'xl/media/image2.png'),
    ]);
    // A JAN with a wrong check digit takes no picture.
    final j = sheetJanPhotos(workbook());
    expect(j.keys, ['4909999000014', '4909999000021']);
    expect(j['4909999000021']!.last, 2);
    expect(readXlsxRowPictures(Uint8List.fromList([1, 2, 3])), isEmpty);
    expect(goodJan('4909999000014'), isTrue);
    expect(goodJan('4909999000015'), isFalse);
  });

  test("an Excel's pictures are kept only where a person's or a file's is not there", () async {
    final photos = FakePhotos()
      ..have['4909999000014'] = const JanPhoto(jan: '4909999000014', url: 'u', source: 'hand')
      ..have['4909999000021'] = const JanPhoto(jan: '4909999000021', url: 'u', source: 'web');
    expect(await keepSheetPhotos(() => photos, '注文.xlsx', workbook()), 1);
    expect(photos.kept.single.$1, ['4909999000021']);
    expect(photos.kept.single.$2, isFalse);
    expect(photos.kept.single.$3, '注文.xlsx');
    expect(await keepSheetPhotos(() => throw StateError('not asked'), '注文.pdf', workbook()), 0);
  });

  Future<List<PcCodeHit>> open(WidgetTester tester, FakeProcurementRepository repo, FakePhotos photos, {bool edit = true}) async {
    final picked = <PcCodeHit>[];
    await pumpPc(tester, Scaffold(body: SingleChildScrollView(child: PcCodeSearchPanel(onPick: picked.add))), repo,
        rights: PcRights(edit: edit), overrides: [janPhotoRepositoryProvider.overrideWithValue(photos)]);
    return picked;
  }

  Future<void> type(WidgetTester tester, String q) async {
    await tester.enterText(find.byKey(const ValueKey('code-search')), q);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
  }

  testWidgets('画像なし stays as it was; 画像あり shows the same candidates as pictures, and is remembered', (tester) async {
    final repo = FakeProcurementRepository()..codeHits = [_pen, _red];
    final photos = FakePhotos()..have[_pen.jan!] = JanPhoto(jan: _pen.jan!, url: 'https://p.example/a.png', source: 'file', looked: true);
    final picked = await open(tester, repo, photos);
    await type(tester, 'tn100');
    expect(find.byKey(const ValueKey('code-hits')), findsOneWidget);
    expect(find.byKey(const ValueKey('picture-grid')), findsNothing);
    expect(photos.asked, isEmpty);

    await tester.tap(find.text('画像あり（試験中）'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('code-hits')), findsNothing);
    expect(find.byKey(const ValueKey('picture-grid')), findsOneWidget);
    expect(find.text('JAN 4909999000014'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    expect(readLocalPref('search.pictures'), '1');
    // The web is not asked by itself.
    expect(photos.asked.every((a) => !a.$2), isTrue);

    await tester.tap(find.byKey(const ValueKey('picture-1')));
    expect(picked, [_red]);

    await tester.tap(find.byKey(const ValueKey('picture-only')));
    await tester.pumpAndSettle();
    expect(find.text('TN-100B'), findsOneWidget);
    expect(find.text('TN-100R'), findsNothing);

    await tester.tap(find.text('画像なし'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('code-hits')), findsOneWidget);
    expect(readLocalPref('search.pictures'), isNull);
  });

  testWidgets('pictures looked for on the web when asked, each JAN once', (tester) async {
    writeLocalPref('search.pictures', '1');
    final photos = FakePhotos()..onWeb.add(_pen.jan!);
    await open(tester, FakeProcurementRepository()..codeHits = [_pen, _red], photos);
    await type(tester, 'tn100');
    expect(find.text('写真をWebで探す（2）'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('picture-look')));
    await tester.pumpAndSettle();
    expect(photos.asked.last.$2, isTrue);
    expect(find.text('Webで1件の写真が見つかりました'), findsOneWidget);
    expect(find.byKey(const ValueKey('picture-look')), findsNothing);
  });

  testWidgets('nothing typed: the products with a picture; the kept Excels read for more', (tester) async {
    writeLocalPref('search.pictures', '1');
    final repo = FakeProcurementRepository()
      ..gallery = [_pen]
      ..files['o/1.xlsx'] = workbook()
      ..docRows = [
        PcDocRow(PcDoc.fromJson(const {'id': 1, 'kind': 'order_sheet', 'file_name': '注文.xlsx', 'storage_path': 'o/1.xlsx'})),
        PcDocRow(PcDoc.fromJson(const {'id': 2, 'kind': 'packing_list', 'file_name': 'PL.xlsx', 'storage_path': 'o/2.xlsx'})),
      ];
    final photos = FakePhotos();
    final picked = await open(tester, repo, photos);
    expect(find.text('TN-100B'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('picture-collect')));
    await tester.pumpAndSettle();
    expect(repo.bytesAsked, ['o/1.xlsx']);
    expect(photos.kept.single.$1, ['4909999000014', '4909999000021']);
    expect(find.text('Excel 1件を確認し、2件の写真を登録しました'), findsOneWidget);
    // The one on show has its picture now.
    expect(find.byType(Image), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('picture-0')));
    expect(picked, [_pen]);
  });

  testWidgets('without the right to edit: pictures seen, none put in', (tester) async {
    writeLocalPref('search.pictures', '1');
    await open(tester, FakeProcurementRepository()..codeHits = [_pen], FakePhotos(), edit: false);
    await type(tester, 'tn100');
    expect(find.byKey(const ValueKey('picture-0')), findsOneWidget);
    for (final k in ['picture-look', 'picture-collect', 'picture-add-0']) {
      expect(find.byKey(ValueKey(k)), findsNothing);
    }
  });
}
