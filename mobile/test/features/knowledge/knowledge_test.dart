import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/core/api/api_result.dart';
import 'package:wms_mobile/core/export/xlsx.dart';
import 'package:wms_mobile/features/knowledge/data/knowledge_repository.dart';
import 'package:wms_mobile/features/knowledge/domain/knowledge.dart';
import 'package:wms_mobile/features/knowledge/presentation/knowledge_screen.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/procurement/presentation/lines_editor.dart';
import 'package:wms_mobile/features/procurement/presentation/order_fill.dart';
import 'package:wms_mobile/l10n/app_localizations_ja.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

class _FakeKnowledge implements KnowledgeRepository {
  _FakeKnowledge(this.page);

  KnowledgePage page;
  final saved = <KnowledgeEntry>[];
  final sources = <(String, String)>[];
  final synced = <String>[];
  final filters = <KnowledgeFilter>[];

  @override
  Future<ApiResult<KnowledgePage>> list(KnowledgeFilter f) async {
    filters.add(f);
    return ApiSuccess(page);
  }

  @override
  Future<ApiResult<int>> save(KnowledgeEntry e) async {
    saved.add(e);
    return const ApiSuccess(1);
  }

  @override
  Future<ApiResult<bool>> archive(int id) async => const ApiSuccess(true);

  @override
  Future<ApiResult<int>> addSource(String url, String kind, {String? maker, String? note, int? janCatalogId, int? catalogFileId}) async {
    sources.add((url, kind));
    return const ApiSuccess(1);
  }

  @override
  Future<ApiResult<int>> syncViewer(String url) async {
    synced.add(url);
    return const ApiSuccess(7);
  }

  @override
  Future<ApiResult<(int, String, String)>> fetchPdf(String url, {required int year, String? maker, String? name}) async =>
      const ApiFailure(message: 'not in tests');
}

const _rows = [
  KnowledgeEntry(id: 1, code: 'TN-100B', maker: 'テスト文具', jan: '4909999000014', name: 'テストペン 黒', weightG: 12.5, widthMm: 10,
      depthMm: 12, heightMm: 140, source: 'catalog', sources: {'jan': 'catalog', 'weight': 'web'}, catalog: 'テスト総合カタログ', page: '12'),
  KnowledgeEntry(id: 2, code: 'TN-200', maker: 'テスト文具', source: 'web', verified: true),
];

void main() {
  test('what kind of address a URL is', () {
    expect(knowledgeUrlKind('https://ecole-rg.meclib.jp/zebra2026/book/'), 'viewer');
    expect(knowledgeUrlKind('https://abc.mediapress-net.com/iportal/cv.do?c=1'), 'viewer');
    expect(knowledgeUrlKind('https://maker.example/pdf/catalog2026.PDF'), 'pdf');
    expect(knowledgeUrlKind('https://maker.example/products/tn-100'), 'site');
    expect(knowledgeUrlKind('nonsense'), 'bad');
  });

  test('the weight and size the knowledge has go into the completed file', () {
    final l = AppLocalizationsJa();
    final original = buildXlsxBook([
      const XlsxSheet(name: '発注', headers: ['品番', '数量'], rows: [
        ['TN-100B', 2],
      ]),
    ]);
    const x = PcLine(productCode: 'TN-100B');
    final r = PcEditRow(x, count: 2, fromFile: true, read: x)
      ..found = const PcFoundJan(jan: '4909999000014', source: 'catalog', weightG: 12.5, widthMm: 10, depthMm: 12, heightMm: 140,
          sources: {'jan': 'catalog', 'weight': 'web', 'size': 'catalog'});
    pcFillRow(r, jan: '4909999000014', from: 'メーカーカタログ');
    final out = readXlsx(pcCompleteWishXlsx(l, original, [r]));
    expect(out[0], ['品番', '数量', 'JAN（補充）', '重量(g)（補充）', 'サイズ(mm)（補充）', '補充元']);
    expect(out[1].sublist(2, 5), ['4909999000014', '12.5', '10×12×140mm']);
    expect(out[1][5], contains('重量: AI検索（ネット）'));
  });

  testWidgets('the knowledge lists what was learned, filters what is missing, and is set by hand', (tester) async {
    final kn = _FakeKnowledge(const KnowledgePage(rows: _rows, total: 2, noJan: 1, noWeight: 1, noSize: 1));
    await pumpPc(tester, const KnowledgeScreen(), FakeProcurementRepository(), overrides: [
      knowledgeRepositoryProvider.overrideWithValue(kn),
    ]);
    expect(find.text('TN-100B'), findsOneWidget);
    expect(find.text('12.5'), findsOneWidget);
    expect(find.text('10×12×140mm'), findsOneWidget);
    expect(find.text('メーカーカタログ テスト総合カタログ p.12'), findsOneWidget);
    expect(find.byIcon(Icons.verified), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('kn-filter-weight')));
    await tester.pumpAndSettle();
    expect(kn.filters.last.missing, 'weight');

    // A row put right by hand.
    await tester.tap(find.text('TN-200'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('kn-edit-jan')), '4909999000021');
    await tester.enterText(find.byKey(const ValueKey('kn-edit-weight')), '30');
    await tester.tap(find.byKey(const ValueKey('kn-edit-save')));
    await tester.pumpAndSettle();
    expect((kn.saved.single.id, kn.saved.single.jan, kn.saved.single.weightG), (2, '4909999000021', 30.0));
  });

  testWidgets('what an invoice taken taught (English name, HS code, origin) shows, and a person can set it', (tester) async {
    final kn = _FakeKnowledge(const KnowledgePage(rows: [
      KnowledgeEntry(id: 3, code: 'TN-888Y', jan: '4909999000021', nameEn: 'Notebook', hsCode: '4820.10', origin: 'JAPAN', source: 'order',
          sources: {'name_en': 'invoice', 'hs': 'invoice', 'origin': 'invoice'}),
    ], total: 1));
    await pumpPc(tester, const KnowledgeScreen(), FakeProcurementRepository(), overrides: [
      knowledgeRepositoryProvider.overrideWithValue(kn),
    ]);
    expect(find.text('Notebook'), findsOneWidget);
    expect(find.text('4820.10'), findsOneWidget);
    expect(find.text('JAPAN'), findsOneWidget);
    expect(find.byWidgetPredicate((w) => w is Tooltip && w.message == 'インボイス（採用）'), findsNWidgets(3));

    await tester.tap(find.text('TN-888Y'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('kn-edit-hs')), '4820.20');
    await tester.tap(find.byKey(const ValueKey('kn-edit-save')));
    await tester.pumpAndSettle();
    expect((kn.saved.single.hsCode, kn.saved.single.origin, kn.saved.single.toJson()['hs_code']), ('4820.20', 'JAPAN', '4820.20'));
  });

  testWidgets('a catalog or a site is taught by its URL', (tester) async {
    final kn = _FakeKnowledge(const KnowledgePage());
    await pumpPc(tester, const KnowledgeScreen(), FakeProcurementRepository(), overrides: [
      knowledgeRepositoryProvider.overrideWithValue(kn),
    ]);
    await tester.tap(find.byKey(const ValueKey('kn-teach')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('kn-teach-url')), 'https://ecole-rg.meclib.jp/zebra2026/book/');
    await tester.pumpAndSettle();
    expect(find.text('電子カタログ（システムが順にページを読み取ります）'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('kn-teach-go')));
    await tester.pumpAndSettle();
    expect(kn.synced.single, 'https://ecole-rg.meclib.jp/zebra2026/book/');
    expect(kn.sources.single.$2, 'viewer');

    await tester.tap(find.byKey(const ValueKey('kn-teach')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('kn-teach-url')), 'https://maker.example/products');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('kn-teach-go')));
    await tester.pumpAndSettle();
    expect(kn.sources.last, ('https://maker.example/products', 'site'));
  });

  testWidgets('品番から調べる looks a list up, a few at a time, and says what was found', (tester) async {
    final repo = FakeProcurementRepository()
      ..perRound = 1
      ..found = {
        'AW-165HB-E': const PcFoundJan(jan: '4962069085519', source: 'catalog', weightG: 40),
        'SBS-1500M': const PcFoundJan(jan: '4962069015035', source: 'web'),
      };
    final kn = _FakeKnowledge(const KnowledgePage());
    await pumpPc(tester, const KnowledgeScreen(), repo, overrides: [knowledgeRepositoryProvider.overrideWithValue(kn)]);
    await tester.tap(find.byKey(const ValueKey('kn-lookup')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('kn-lookup-codes')), 'AW-165HB-E\n長谷川刃物,SBS-1500M\n');
    await tester.tap(find.byKey(const ValueKey('kn-lookup-go')));
    await tester.pumpAndSettle();
    expect(repo.findRounds, [
      ['AW-165HB-E', 'SBS-1500M'],
      ['SBS-1500M'],
    ]);
    expect(find.text('2件を調べました（JAN 2件・重量 1件）'), findsOneWidget);
  });
}
