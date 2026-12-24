import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/core/api/api_result.dart';
import 'package:wms_mobile/core/ui/local_prefs.dart';
import 'package:wms_mobile/features/catalog/data/catalog_repository.dart';
import 'package:wms_mobile/features/catalog/data/jan_photos.dart';
import 'package:wms_mobile/features/catalog/data/pdf_text.dart';
import 'package:wms_mobile/features/catalog/domain/catalog.dart';
import 'package:wms_mobile/features/catalog/presentation/catalog_screen.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';
import 'jan_pictures_test.dart' show FakePhotos;

class _FakeCatalogs implements CatalogRepository {
  final filters = <CatalogFilter>[];
  final searched = <String>[];
  final hidden = <(int, bool)>[];
  final searchedBy = <(String, CatalogField, String?, int?)>[];
  final sitesSaved = <(int?, String, String?, String?)>[];
  final sitesHidden = <(int, bool)>[];
  final webEdits = <(int, String?, String?, bool?)>[];
  final webRemoved = <int>[];
  final viewers = <String>[];
  final pdfs = <(String, int, String?)>[];
  int linkChecks = 0;

  /// The web catalogs and sites the shelf gives.
  List<WebCatalog> web = const [WebCatalog(id: 5, kind: 'icata', name: 'Webカタログ', maker: 'テスト文具', entryCount: 900, url: 'https://e.example/c')];
  List<CatalogSite> sites = const [];

  static final files = [
    const CatalogFile(id: 1, year: 2026, name: '総合カタログ2026', fileName: 'sogo2026.pdf', path: '2026/a.pdf', maker: 'テスト文具',
        size: 12 * 1024 * 1024, janCatalogId: 9, entryCount: 4321),
    const CatalogFile(id: 2, year: 2026, name: '価格表', fileName: 'price.xlsx', path: '2026/b.xlsx', maker: 'テスト文具', size: 40000),
    const CatalogFile(id: 3, year: 2025, name: '総合カタログ2025', fileName: 'sogo2025.pdf', path: '2025/c.pdf', maker: 'テスト文具'),
  ];

  @override
  Future<ApiResult<CatalogShelf>> list(CatalogFilter filter) async {
    filters.add(filter);
    return ApiSuccess(CatalogShelf(
      files: [for (final f in files) if (filter.year == null || f.year == filter.year) f],
      web: web,
      sites: sites,
      years: const [2026, 2025],
      makers: const ['テスト文具'],
    ));
  }

  @override
  Future<ApiResult<List<CatalogHit>>> search(String q) async {
    searched.add(q);
    return const ApiSuccess([
      CatalogHit(jan: '4909999000014', catalog: '総合カタログ2026', codeHint: 'TN-1', lineText: 'TN-1 ボールペン 黒', page: '12',
          filePath: '2026/a.pdf', year: 2026),
    ]);
  }

  @override
  Future<ApiResult<List<CatalogHit>>> searchBy(String q, {CatalogField field = CatalogField.all, String? maker, int? catalogId}) async {
    searchedBy.add((q, field, maker, catalogId));
    return search(q);
  }

  @override
  Future<ApiResult<int>> saveSite({int? id, required String url, String? maker, String? note}) async {
    sitesSaved.add((id, url, maker, note));
    return ApiSuccess(id ?? 70);
  }

  @override
  Future<ApiResult<bool>> hideSite(int id, bool h) async {
    sitesHidden.add((id, h));
    return const ApiSuccess(true);
  }

  @override
  Future<ApiResult<bool>> editWeb(int id, {String? name, String? maker, bool? hidden}) async {
    webEdits.add((id, name, maker, hidden));
    return const ApiSuccess(true);
  }

  @override
  Future<ApiResult<bool>> removeWeb(int id) async {
    webRemoved.add(id);
    return const ApiSuccess(true);
  }

  @override
  Future<ApiResult<bool>> addWebViewer(String url) async {
    viewers.add(url);
    return const ApiSuccess(true);
  }

  @override
  Future<ApiResult<CatalogFile>> fetchPdf(String url, {required int year, String? maker, String? name}) async {
    pdfs.add((url, year, maker));
    return ApiSuccess(CatalogFile(id: 80, year: year, name: name ?? 'web', fileName: 'web.pdf', path: '$year/web.pdf', maker: maker));
  }

  @override
  Future<ApiResult<(int, int)>> checkLinks() async {
    linkChecks++;
    return const ApiSuccess((30, 2));
  }

  @override
  Future<ApiResult<int>> keep({required int year, required String fileName, required Uint8List bytes, String? maker, String? name,
          String? note}) async =>
      const ApiSuccess(10);

  @override
  Future<ApiResult<int>> update(int id, {int? year, String? maker, String? name, String? note, int? janCatalogId}) async =>
      ApiSuccess(id);

  @override
  Future<ApiResult<bool>> hide(int id, bool h) async {
    hidden.add((id, h));
    return const ApiSuccess(true);
  }

  @override
  Future<ApiResult<Uint8List>> bytes(String path) async => ApiSuccess(Uint8List(0));

  @override
  Future<ApiResult<int>> readJans(CatalogFile file, Uint8List bytes, PdfTextReader reader,
          {void Function(CatalogReadProgress)? onProgress}) async =>
      const ApiSuccess(0);
}

void main() {
  testWidgets('catalogs by year, with what their reading found; the web ones; search inside', (tester) async {
    final cats = _FakeCatalogs();
    await pumpPc(tester, const CatalogScreen(), FakeProcurementRepository(), overrides: [
      catalogRepositoryProvider.overrideWithValue(cats),
      catalogCanEditProvider.overrideWithValue(true),
    ]);
    expect(find.text('2026年  (2)'), findsOneWidget);
    expect(find.text('2025年  (1)'), findsOneWidget);
    expect(find.textContaining('JAN 4321件'), findsOneWidget);
    expect(find.textContaining('12.0 MB'), findsOneWidget);
    expect(find.textContaining('JAN未読み取り'), findsOneWidget); // the 2025 PDF
    expect(find.text('メーカーのWebカタログ（1件）'), findsOneWidget);
    expect(find.byKey(const ValueKey('catalog-upload')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('year-2025')));
    await tester.pumpAndSettle();
    expect(cats.filters.last.year, 2025);
    expect(find.text('総合カタログ2026'), findsNothing);

    await tester.enterText(find.byKey(const ValueKey('catalog-find')), 'tn1');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(cats.searched, ['tn1']);
    expect(cats.searchedBy.single, ('tn1', CatalogField.all, null, null));
    expect(find.text('TN-1  4909999000014'), findsOneWidget);
    expect(find.textContaining('12ページ'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('catalog-menu-3')));
    await tester.pumpAndSettle();
    expect(find.text('JANを読み取る'), findsOneWidget);
    await tester.tap(find.text('しまう（一覧から外す）'));
    await tester.pumpAndSettle();
    expect(cats.hidden, [(3, true)]);
  });

  testWidgets('those who may not keep catalogs see them, without the add button', (tester) async {
    await pumpPc(tester, const CatalogScreen(), FakeProcurementRepository(), overrides: [
      catalogRepositoryProvider.overrideWithValue(_FakeCatalogs()),
      catalogCanEditProvider.overrideWithValue(false),
    ]);
    expect(find.text('総合カタログ2026'), findsOneWidget);
    expect(find.byKey(const ValueKey('catalog-upload')), findsNothing);
  });

  test('sizes as shown', () {
    expect(fmtSize(1536), '2 KB');
    expect(fmtSize(5 * 1024 * 1024), '5.0 MB');
    expect(fmtSize(null), '');
  });

  testWidgets('addresses that are gone are shown at the top; links checked; sites and web catalogs kept by hand', (tester) async {
    final cats = _FakeCatalogs()
      ..web = [
        const WebCatalog(id: 5, kind: 'meclib', name: 'Webカタログ', maker: 'テスト文具', entryCount: 900, url: 'https://e.example/c'),
        const WebCatalog(id: 27, kind: 'meclib', url: 'https://ecole.example/old', syncError: 'Error: HTTP 404'),
      ]
      ..sites = const [
        CatalogSite(id: 3, url: 'https://maker.example/products/', maker: 'テスト文具（TEST）', note: 'ボールペン', lastStatus: 200),
        CatalogSite(id: 4, url: 'https://gone.example/items/', maker: 'ゼロ文具', lastStatus: 404),
      ];
    await pumpPc(tester, const CatalogScreen(), FakeProcurementRepository(), size: const Size(1400, 2400), overrides: [
      catalogRepositoryProvider.overrideWithValue(cats),
      catalogCanEditProvider.overrideWithValue(true),
    ]);
    // The alert: both that are gone, with their addresses.
    expect(find.byKey(const ValueKey('catalog-gone')), findsOneWidget);
    expect(find.text('アクセスできないカタログ・サイトが 2 件あります（ページが見つかりません：404）'), findsOneWidget);
    expect(find.byKey(const ValueKey('gone-27')), findsOneWidget);
    expect(find.byKey(const ValueKey('gone-site-4')), findsOneWidget);
    // Links checked.
    await tester.tap(find.byKey(const ValueKey('catalog-check-links')));
    await tester.pumpAndSettle();
    expect(cats.linkChecks, 1);
    expect(find.text('30 件を確認しました（ページがないもの 2 件）'), findsOneWidget);
    // The gone web catalog removed (asked first).
    await tester.tap(find.byKey(const ValueKey('web-menu-27-gone')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('削除').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('web-remove-ok')));
    await tester.pumpAndSettle();
    expect(cats.webRemoved, [27]);
    // The gone site put away.
    await tester.tap(find.byKey(const ValueKey('site-menu-4-gone')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('しまう（一覧から外す）').last);
    await tester.pumpAndSettle();
    expect(cats.sitesHidden, [(4, true)]);
    // By URL: a site, a viewer, a PDF — each kept as what it is.
    for (final (url, kind) in [
      ('https://www.maker.example/products/', 'メーカーの公式サイト・製品一覧として登録します（AIの検索で優先）'),
      ('https://ecole-rg.meclib.jp/sample/book/', 'Webカタログ（閲覧ページ）として登録し、JANを読み取ります（毎月読み直し）'),
    ]) {
      await tester.tap(find.byKey(const ValueKey('catalog-add-url')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('url-url')), url);
      await tester.pump();
      expect(find.text(kind), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('url-save')));
      await tester.pumpAndSettle();
    }
    expect(cats.sitesSaved.single.$2, 'https://www.maker.example/products/');
    expect(cats.viewers, ['https://ecole-rg.meclib.jp/sample/book/']);
    // A bad address is refused.
    await tester.tap(find.byKey(const ValueKey('catalog-add-url')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('url-url')), 'maker');
    await tester.tap(find.byKey(const ValueKey('url-save')));
    await tester.pump();
    expect(find.text('https:// で始まるURLを入れてください'), findsOneWidget);
  });

  testWidgets('the search narrowed to 品名 and a maker', (tester) async {
    final cats = _FakeCatalogs();
    await pumpPc(tester, const CatalogScreen(), FakeProcurementRepository(), overrides: [
      catalogRepositoryProvider.overrideWithValue(cats),
      catalogCanEditProvider.overrideWithValue(false),
    ]);
    await tester.tap(find.byKey(const ValueKey('find-field-name')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('find-maker')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('テスト文具').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('catalog-find')), 'ボールペン 黒');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(cats.searchedBy.last, ('ボールペン 黒', CatalogField.name, 'テスト文具', null));
  });

  testWidgets('the search with pictures, and back to the list', (tester) async {
    addTearDown(() => writeLocalPref('search.pictures', null));
    await pumpPc(tester, const CatalogScreen(), FakeProcurementRepository(), overrides: [
      catalogRepositoryProvider.overrideWithValue(_FakeCatalogs()),
      catalogCanEditProvider.overrideWithValue(false),
      janPhotoRepositoryProvider.overrideWithValue(FakePhotos()),
    ]);
    await tester.enterText(find.byKey(const ValueKey('catalog-find')), 'TN-1');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('picture-grid')), findsNothing);
    await tester.tap(find.text('画像あり（試験中）'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('picture-grid')), findsOneWidget);
    expect(find.text('JAN 4909999000014'), findsOneWidget);
    await tester.tap(find.text('画像なし'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('picture-grid')), findsNothing);
  });

  test('what an address added by URL is kept as', () {
    expect(catUrlKind('https://dcs.mediapress-net.com/iportal/cv.do?c=1'), CatUrlKind.viewer);
    expect(catUrlKind('https://ecole-rg.meclib.jp/a/book/'), CatUrlKind.viewer);
    expect(catUrlKind('https://maker.example/catalog/2026.PDF'), CatUrlKind.pdf);
    expect(catUrlKind('https://www.zebra.co.jp/pro/'), CatUrlKind.site);
  });
}
