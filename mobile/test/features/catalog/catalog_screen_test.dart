import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/core/api/api_result.dart';
import 'package:wms_mobile/features/catalog/data/catalog_repository.dart';
import 'package:wms_mobile/features/catalog/data/pdf_text.dart';
import 'package:wms_mobile/features/catalog/domain/catalog.dart';
import 'package:wms_mobile/features/catalog/presentation/catalog_screen.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

class _FakeCatalogs implements CatalogRepository {
  final filters = <CatalogFilter>[];
  final searched = <String>[];
  final hidden = <(int, bool)>[];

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
      web: const [WebCatalog(id: 5, kind: 'icata', name: 'Webカタログ', maker: 'テスト文具', entryCount: 900, url: 'https://e.example/c')],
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
}
