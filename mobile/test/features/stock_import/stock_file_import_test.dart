import 'dart:async';
import 'package:wms_mobile/features/stock_import/data/ai_job_steps_repository.dart';
import '../../support/fake_ai_job_steps_repository.dart';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/payments/data/payments_repository.dart' show paymentsRepositoryProvider;
import 'package:wms_mobile/core/api/api_result.dart';
import 'package:wms_mobile/core/export/xlsx.dart';
import 'package:wms_mobile/core/ui/open_window.dart';
import 'package:wms_mobile/features/auth/application/auth_controller.dart';
import 'package:wms_mobile/features/auth/domain/auth_user.dart';
import 'package:wms_mobile/features/master_import/data/master_import_repository.dart';
import 'package:wms_mobile/features/master_import/domain/master_import.dart';
import 'package:wms_mobile/features/price_book/application/price_book_providers.dart';
import 'package:wms_mobile/features/price_book/domain/price_book.dart';
import 'package:wms_mobile/features/product_library/application/product_library_providers.dart';
import 'package:wms_mobile/features/jan_catalog/data/jan_catalog_repository.dart';
import 'package:wms_mobile/features/product/data/market_names.dart';
import 'package:wms_mobile/features/evidence/domain/import_document.dart';
import 'package:wms_mobile/features/stock_import/data/marked_file_repository.dart';
import 'package:wms_mobile/features/stock_import/data/stock_import_repository.dart';
import 'package:wms_mobile/features/stock_import/domain/stock_file.dart';
import 'package:wms_mobile/features/stock_import/domain/stock_ledger.dart';
import 'package:wms_mobile/features/stock_import/presentation/reading_check_screen.dart';
import 'package:wms_mobile/features/stock_import/presentation/stock_file_import_screen.dart';
import 'package:wms_mobile/features/warehouse_context/application/warehouse_providers.dart';
import 'package:wms_mobile/features/warehouse_context/domain/warehouse.dart';

import '../../support/fake_jan_catalog_repository.dart';
import '../../support/fake_market_name_repository.dart';
import '../../support/fake_payments_repository.dart';
import '../../support/harness.dart';
import 'package:wms_mobile/features/requirements/requirements_repository.dart';
import 'package:wms_mobile/features/product/data/product_category_repository.dart' show productCategoryRepositoryProvider;
import 'package:wms_mobile/features/stock_import/data/jan_by_code_repository.dart' show janByCodeRepositoryProvider;
import '../../support/fake_requirements_repository.dart';
import '../../support/fake_product_category_repository.dart';
import '../../support/fake_jan_by_code_repository.dart';
import 'package:wms_mobile/features/reading_audit/data/reading_audit_repository.dart';
import '../../support/fake_reading_audit_repository.dart';
import 'package:wms_mobile/features/reading_audit/domain/reading_audit.dart';

// Synthetic JANs with a correct check digit.
const _jan1 = '4909999000014';
const _jan2 = '4909999000021';
const _jan3 = '4909999000038';

class _FakeStock implements StockImportRepository {
  _FakeStock(this.products, {this.stock = const {}, this.book = const {}, this.priceBook});

  final Map<String, String> products;
  final Map<String, int> stock;
  final Map<String, (int, String)> book;

  /// When given, what it registered counts as in 商品ライブラリー.
  final FakePriceBookRepository? priceBook;
  final notes = <(int, List<ReadRow>, bool, int?)>[];

  Map<String, String> get _library {
    final m = {...products};
    final pb = priceBook;
    if (pb == null) return m;
    final registered = {for (final ids in pb.toMaster) ...ids};
    for (final i in pb.items) {
      if (registered.contains(i.id) && i.janCode != null) m[i.janCode!] = i.name;
    }
    for (final imp in pb.imports) {
      for (var k = 0; k < imp.lines.length; k++) {
        if (registered.contains(1000 + k)) m['${imp.lines[k]['jan_code']}'] = '${imp.lines[k]['product_name']}';
      }
    }
    return m;
  }

  @override
  Future<ApiResult<bool>> note(int importId, List<ReadRow> read, {required bool byAi, int? documentId}) async {
    notes.add((importId, read, byAi, documentId));
    return const ApiSuccess(true);
  }

  /// What duplicates() answers; fingerprints and undos as asked.
  List<DuplicateImport> dupes = const [];
  final fingerprints = <(int, String?, String?)>[];
  final undone = <int>[];

  @override
  Future<ApiResult<List<DuplicateImport>>> duplicates({String? file, String? lines}) async => ApiSuccess(dupes);

  @override
  Future<ApiResult<bool>> fingerprint(int importId, {String? file, String? lines}) async {
    fingerprints.add((importId, file, lines));
    return const ApiSuccess(true);
  }

  @override
  Future<ApiResult<int>> undo(int importId) async {
    undone.add(importId);
    return const ApiSuccess(1);
  }
  final applied = <(int, StockFileMode, List<StockFileLine>)>[];
  final kept = <(int, String)>[];

  @override
  Future<ApiResult<Map<String, String>>> known(List<String> jans) async =>
      ApiSuccess({for (final j in jans) if (_library.containsKey(j)) j: _library[j]!});

  @override
  Future<ApiResult<Map<String, int>>> onHand(int warehouseId, List<String> jans) async =>
      ApiSuccess({for (final j in jans) if (stock.containsKey(j)) j: stock[j]!});

  @override
  Future<ApiResult<Map<String, (int, String)>>> inPriceBook(List<String> jans) async =>
      ApiSuccess({for (final j in jans) if (book.containsKey(j)) j: book[j]!});

  @override
  Future<ApiResult<StockFileResult>> apply(int warehouseId, StockFileMode mode, List<StockFileLine> lines,
      {String? fileName, String? fileType}) async {
    applied.add((warehouseId, mode, lines));
    return ApiSuccess(StockFileResult(importId: 12, lines: lines.length, change: lines.fold(0, (s, l) => s + l.quantity)));
  }

  @override
  Future<ApiResult<bool>> keepFile(int importId, String fileName, Uint8List bytes, String contentType) async {
    kept.add((importId, fileName));
    return const ApiSuccess(true);
  }

  /// Added stock is staged for inspection (0148): recorded with the others
  /// in [applied], and here.
  final staged = <int>[];

  @override
  Future<ApiResult<StockFileResult>> stage(int warehouseId, List<StockFileLine> lines, {String? fileName, String? fileType}) async {
    applied.add((warehouseId, StockFileMode.add, lines));
    staged.add(12);
    return ApiSuccess(StockFileResult(
        importId: 12, lines: lines.length, change: 0, awaiting: lines.fold<int>(0, (s, l) => s + l.quantity)));
  }

  /// What updateNotes() was given: the date, paid and the memo.
  final notesSet = <(int, DocumentDate?, bool?, String?)>[];

  @override
  Future<ApiResult<bool>> updateNotes(int importId, {DocumentDate? date, bool? paid, String? note}) async {
    notesSet.add((importId, date, paid, note));
    return const ApiSuccess(true);
  }

  @override
  Future<ApiResult<List<AwaitingImport>>> awaiting({int? warehouseId}) async => const ApiSuccess([]);

  @override
  Future<ApiResult<InspectionResult>> inspect(int importId, List<InspectedLine> lines) async =>
      const ApiSuccess(InspectionResult());

  @override
  Future<ApiResult<PendingInspection>> pendingInspection({int? warehouseId}) async =>
      const ApiSuccess(PendingInspection());

  @override
  Future<ApiResult<List<CalendarImport>>> calendar(DateTime from, DateTime to) async => const ApiSuccess([]);

  @override
  Future<ApiResult<bool>> uninspect(int importId, int lineNo) async => const ApiSuccess(true);

  @override
  Future<ApiResult<bool>> linkInspectionDocument(int importId, int documentId) async => const ApiSuccess(true);

  @override
  Future<ApiResult<List<ImportDocument>>> inspectionDocuments(int importId) async => const ApiSuccess([]);

  @override
  Future<ApiResult<List<InspectionDay>>> inspectionCalendar(DateTime from, DateTime to) async => const ApiSuccess([]);

  /// 0181: what unplanned receipts brought, and the lines tied to them.
  List<UnplannedLine> unplanned = const [];
  final covered = <(int, List<CoverPick>)>[];

  @override
  Future<ApiResult<StockFileResult>> unplannedStage(int warehouseId, List<StockFileLine> lines,
          {String? fileName, String? fileType, String? supplier, int? documentId, DateTime? documentDate}) async =>
      throw UnimplementedError();

  @override
  Future<ApiResult<List<String>>> registerProducts(List<StockFileLine> lines) async => throw UnimplementedError();

  @override
  Future<ApiResult<int>> closeLines(int importId, List<int> lineNos) async => throw UnimplementedError();

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);

  @override
  Future<ApiResult<List<UnplannedLine>>> unplannedOpenLines(List<String> jans, {int? warehouseId}) async =>
      ApiSuccess([for (final u in unplanned) if (jans.contains(u.janCode)) u]);

  @override
  Future<ApiResult<int>> coverLines(int importId, List<CoverPick> covers) async {
    covered.add((importId, covers));
    return ApiSuccess(covers.length);
  }
}

/// 読み取った内容を確認しました — nothing goes in without it.
Future<void> _tick(WidgetTester tester) async {
  await tester.ensureVisible(find.byKey(const ValueKey('sf-checked')));
  await tester.tap(find.byKey(const ValueKey('sf-checked')));
  await tester.pumpAndSettle();
}

Override _signedIn(List<String> permissions) => authControllerProvider.overrideWith((ref) =>
    fakeAuthControllerFor(AuthUser(id: 'u1', email: 'a@b.test', name: '倉庫', permissions: permissions)));


/// These files mostly carry no prices: the 仕入単価 rule (0212) is off here
/// unless a test asks for it ([priceRule]).
bool _priceRule = false;
Override _receiptPriceRule() =>
    requirementsRepositoryProvider.overrideWithValue(FakeRequirementsRepository(off: _priceRule ? const {} : {Req.receiptPrice}));

Future<_FakeStock> _pumpCsv(WidgetTester tester, String csv,
    {Map<String, String> products = const {}, Map<String, int> stock = const {}, List<String> perms = const ['inventory.adjust'],
    List<(String, Uint8List)>? saved, MasterImportRepository? reader, String name = 'a.csv',
    List<UnplannedLine> unplanned = const [], List<Override> extra = const [], bool settle = true}) async {
  await tester.binding.setSurfaceSize(const Size(1000, 2000));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final repo = _FakeStock(products, stock: stock)..unplanned = unplanned;
  await pumpApp(tester, const StockFileImportScreen(), overrides: [
    _receiptPriceRule(),
    _signedIn(perms),
    stockImportRepositoryProvider.overrideWithValue(repo),
    if (reader != null) masterImportRepositoryProvider.overrideWithValue(reader),
    stockFilePickerProvider.overrideWithValue(() async => (name: name, bytes: Uint8List.fromList(utf8.encode(csv)))),
    if (saved != null) stockTemplateSaverProvider.overrideWithValue((n, b) async => saved.add((n, b))),
    warehouseRepositoryProvider.overrideWithValue(FakeWarehouseRepository(const WarehouseOverview(
      warehouses: [Warehouse(id: 1, code: 'WH-01', name: '本社倉庫')],
      totals: WarehouseTotals(),
    ))),
    ...extra,
  ]);
  await tester.tap(find.byKey(const ValueKey('sf-pick')));
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump(const Duration(milliseconds: 300));
  }
  return repo;
}

/// A line going in, as the table shows it: the stock now, the change, after.
void _expectRow(WidgetTester tester, String jan, String before, String change, String after) {
  String text(String key) => tester.widget<Text>(find.byKey(ValueKey('$key-$jan'))).data!;
  expect([text('sf-before'), text('sf-change'), text('sf-calc')], [before, change, after]);
}

void main() {
  group('reading a stock sheet', () {

  test('headings the app does not know are filled from what the server judged (0163)', () {
    final rows = [
      ['JANコード', '商品名称', 'メーカー品番', '数量', '規格'],
      [_jan1, 'テストペン 黒', 'TP-1', '3', '0.5mm'],
    ];
    final first = parseStockRows(rows);
    expect(first.unplaced, [1, 2, 4]);
    expect(first.lines.single.name, isNull);
    expect(first.samplesFrom(rows), [rows[1]]);
    final again = parseStockRows(rows, meanings: const [
      HeadingMeaning(index: 1, header: '商品名称', field: 'product_name'),
      HeadingMeaning(index: 2, header: 'メーカー品番', field: 'product_code', source: 'partner'),
      HeadingMeaning(index: 4, header: '規格', field: 'spec'),
      // Never over a column the app already placed.
      HeadingMeaning(index: 3, header: '数量', field: 'product_name'),
    ]);
    final l = again.lines.single;
    expect((l.name, l.code, l.quantity), ('テストペン 黒', 'TP-1', 3));
    expect(again.usedMeanings.map((m) => m.header), ['商品名称', 'メーカー品番', '数量']);
    expect(again.unusedMeanings.map((m) => m.header), ['規格']);
    expect(again.unplaced, [4]);
  });

  testWidgets('unknown headings are asked about once, and what they were taken for is shown', (tester) async {
    final reader = FakeMasterImportRepository()
      ..meanings = const [
        HeadingMeaning(index: 1, header: '商品名称', field: 'product_name'),
        HeadingMeaning(index: 3, header: '規格', field: 'spec'),
      ];
    await _pumpCsv(tester, 'JANコード,商品名称,数量,規格\n$_jan1,テストペン 黒,3,0.5mm\n',
        products: {_jan1: 'テストペン'}, reader: reader);
    expect(reader.askedHeadings, [
      ['JANコード', '商品名称', '数量', '規格'],
    ]);
    expect(reader.reads, 0); // the sheet itself is still read here, not by the AI
    expect(find.byKey(const ValueKey('sf-headings')), findsOneWidget);
    expect(find.text('「商品名称」→ 商品名（AIが判定）'), findsOneWidget);
    expect(find.text('「規格」→ 規格（AIが判定）　在庫の読み込みでは使いません'), findsOneWidget);
  });

  testWidgets('a sheet whose headings are all known asks nothing', (tester) async {
    final reader = FakeMasterImportRepository();
    await _pumpCsv(tester, 'JANコード,商品名,数量\n$_jan1,テストペン 黒,3\n', products: {_jan1: 'テストペン'}, reader: reader);
    expect(reader.askedHeadings, isEmpty);
    expect(find.byKey(const ValueKey('sf-headings')), findsNothing);
  });

  testWidgets('without an answer about the headings, the sheet stands as read', (tester) async {
    final reader = FakeMasterImportRepository()..meaningsFail = true;
    await _pumpCsv(tester, 'JANコード,商品名称,数量\n$_jan1,テストペン 黒,3\n', products: {_jan1: 'テストペン'}, reader: reader);
    expect(reader.askedHeadings, hasLength(1));
    expect(find.byKey(const ValueKey('sf-headings')), findsNothing);
    expect(find.textContaining('1商品・合計3個'), findsOneWidget);
  });
    test('finds the JAN and quantity columns under a title, and adds up the same JAN', () {
      final s = parseStockRows([
        ['在庫表 10月'],
        ['No', 'JANコード', '商品名', '在庫数'],
        ['1', _jan1, 'テストペン', '10'],
        ['2', '４９０９９９９００００２１', 'テストノート', '1,200'],
        ['3', _jan1, 'テストペン', '5'],
        ['', '', '', ''],
        ['4', 'なし', 'メモ', '3'],
        ['5', _jan3, 'テスト消しゴム', '-2'],
      ]);
      expect(s.header, isTrue);
      expect(s.lines, [
        const StockFileLine(lineNo: 3, janCode: _jan1, quantity: 15, name: 'テストペン', merged: 2),
        const StockFileLine(lineNo: 4, janCode: _jan2, quantity: 1200, name: 'テストノート'),
      ]);
      expect(s.problems, [
        const StockFileProblem(7, 'no_jan', value: 'なし'),
        const StockFileProblem(8, 'bad_quantity', value: '-2'),
      ]);
    });

    test('a sheet without the two headings is said to be one', () {
      expect(parseStockRows([
        ['品番', '数'],
        ['A-1', '3'],
      ]).header, isFalse);
    });

    test('reads Excel, and CSV with quotes and a BOM', () {
      final xlsx = buildXlsx(sheetName: 's', headers: const ['JAN', '数量'], rows: const [
        [_jan1, 4],
      ]);
      expect(parseStockRows(readStockFile('a.xlsx', xlsx)).lines.single.quantity, 4);
      final csv = Uint8List.fromList(utf8.encode('﻿JANコード,商品名,数量\r\n$_jan2,"ノート, A罫",7\r\n'));
      final s = parseStockRows(readStockFile('a.csv', csv));
      expect(s.lines.single, const StockFileLine(lineNo: 2, janCode: _jan2, quantity: 7, name: 'ノート, A罫'));
      expect(() => readStockFile('a.pdf', csv), throwsFormatException);
    });
  });

  testWidgets('added stock waits for inspection, filed under the date the sheet prints, with payment and a memo', (tester) async {
    final repo = await _pumpCsv(
      tester,
      '入金依頼書\n発行日,2026/08/19\nJANコード,数量\n$_jan1,500\n$_jan2,100\n',
      products: {_jan1: 'テストペン 青', _jan2: 'テストノート'},
    );
    // Said before anything goes in: added stock waits for the inspector.
    expect(find.byKey(const ValueKey('sf-inspection-hint')), findsOneWidget);
    expect(find.text('書類の日付: 2026/08/19（ファイルに書かれた日付）'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('sf-paid')));
    await tester.tap(find.byKey(const ValueKey('sf-paid')));
    await tester.enterText(find.byKey(const ValueKey('sf-note')), '8/21 振込予定');
    await tester.pumpAndSettle();
    await _tick(tester);
    expect(find.text('検品待ちとして登録（2商品）'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('sf-apply')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('sf-confirm-stage')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('sf-confirm')));
    await tester.pumpAndSettle();

    expect(repo.staged, [12]);
    final (id, date, paid, note) = repo.notesSet.single;
    expect(id, 12);
    expect(date, DocumentDate(DateTime(2026, 8, 19), DocumentDateSource.content));
    expect(paid, isTrue);
    expect(note, '8/21 振込予定');
    expect(find.text('取込 #12: 2商品を検品待ちにしました（合計 600個）。検品が済むと在庫に入ります。'), findsOneWidget);
    expect(find.byKey(const ValueKey('sf-go-inspect')), findsOneWidget);
  });

  testWidgets('goods received before as 予定外の入荷 are tied to the invoice, not added again (0181)', (tester) async {
    final repo = await _pumpCsv(
      tester,
      '請求書\n発行日,2026/08/31\nJANコード,数量\n$_jan1,500\n$_jan2,100\n',
      products: {_jan1: 'テストペン 青', _jan2: 'テストノート'},
      unplanned: [
        UnplannedLine.fromJson(const {
          'import_id': 7, 'line_no': 1, 'jan_code': _jan2, 'quantity': 90, 'name': 'テストノート',
          'received_at': '2026-08-20T01:00:00Z',
        }),
      ],
    );
    // Said, with the counts: received 90, this invoice 100.
    expect(find.byKey(const ValueKey('sf-unplanned')), findsOneWidget);
    expect(find.textContaining('予定外の入荷 #7（2026/08/20）90個 で 計90個 入庫済み ／ この請求書 100個'), findsOneWidget);
    expect(find.byKey(const ValueKey('sf-unplanned-differs')), findsOneWidget);
    await _tick(tester);
    await tester.tap(find.byKey(const ValueKey('sf-apply')));
    await tester.pumpAndSettle();
    expect(find.text('うち 1行は予定外の入荷で入庫済みのため、在庫は増やしません。'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('sf-confirm')));
    await tester.pumpAndSettle();
    // The notebook line (row 5 of the sheet, as it was staged) tied to the receipt's line.
    final (id, covers) = repo.covered.single;
    expect(id, 12);
    expect([for (final c in covers) (c.lineNo, c.from.importId, c.from.lineNo)], [(5, 7, 1)]);
    expect(find.text('予定外の入荷と紐付けた行: 1行'), findsOneWidget);
  });

  testWidgets('one invoice line for two unplanned receipts ties both (0183)', (tester) async {
    final repo = await _pumpCsv(
      tester,
      'JANコード,数量\n$_jan1,30\n',
      products: {_jan1: 'テストペン 青'},
      unplanned: [
        UnplannedLine.fromJson(const {'import_id': 7, 'line_no': 1, 'jan_code': _jan1, 'quantity': 20, 'received_at': '2026-11-01T01:00:00Z'}),
        UnplannedLine.fromJson(const {'import_id': 8, 'line_no': 1, 'jan_code': _jan1, 'quantity': 10, 'received_at': '2026-11-05T01:00:00Z'}),
      ],
    );
    expect(find.textContaining('#7（2026/11/01）20個、#8（2026/11/05）10個 で 計30個 入庫済み ／ この請求書 30個'), findsOneWidget);
    expect(find.byKey(const ValueKey('sf-unplanned-differs')), findsNothing);
    await _tick(tester);
    await tester.tap(find.byKey(const ValueKey('sf-apply')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('sf-confirm')));
    await tester.pumpAndSettle();
    final (_, covers) = repo.covered.single;
    expect([for (final c in covers) (c.lineNo, c.from.importId)], [(2, 7), (2, 8)]);
  });

  testWidgets('untied by hand, the invoice goes in as any other', (tester) async {
    final repo = await _pumpCsv(
      tester,
      'JANコード,数量\n$_jan2,100\n',
      products: {_jan2: 'テストノート'},
      unplanned: [UnplannedLine.fromJson(const {'import_id': 7, 'line_no': 1, 'jan_code': _jan2, 'quantity': 100})],
    );
    expect(find.byKey(const ValueKey('sf-unplanned-differs')), findsNothing);
    await tester.ensureVisible(find.byKey(const ValueKey('sf-unplanned-tie')));
    await tester.tap(find.byKey(const ValueKey('sf-unplanned-tie')));
    await tester.pumpAndSettle();
    await _tick(tester);
    await tester.tap(find.byKey(const ValueKey('sf-apply')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('sf-confirm-covered')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('sf-confirm')));
    await tester.pumpAndSettle();
    expect(repo.covered, isEmpty);
  });

  testWidgets('without a date in the file, the import is filed under the upload day; setting the stock is not staged',
      (tester) async {
    final repo = await _pumpCsv(tester, 'JANコード,数量\n$_jan1,5\n', products: {_jan1: 'テストペン 青'});
    final today = DateTime.now();
    expect(find.textContaining('（アップロード日）'), findsOneWidget);
    await tester.tap(find.text('在庫をこの数にする'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('sf-inspection-hint')), findsOneWidget);
    await _tick(tester);
    await tester.tap(find.byKey(const ValueKey('sf-apply')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('sf-confirm')));
    await tester.pumpAndSettle();
    expect(repo.staged, isEmpty);
    expect(repo.applied.single.$2, StockFileMode.set);
    final (_, date, paid, note) = repo.notesSet.single;
    expect(date, DocumentDate(DateTime(today.year, today.month, today.day), DocumentDateSource.uploaded));
    expect(paid, isNull);
    expect(note, isNull);
  });

  testWidgets('the file handed back marked: a sheet with the rows filled red and why; a PDF framed', (tester) async {
    final saved = <(String, Uint8List)>[];
    await _pumpCsv(tester, 'JANコード,品番,数量\n$_jan1,TP-1,10\n,XB-1,200\n$_jan2,TP-2,x\n',
        products: {_jan1: 'テストペン 青', _jan2: 'テストノート'}, saved: saved, name: '到着.csv');
    await tester.ensureVisible(find.byKey(const ValueKey('sf-marked-original')));
    await tester.tap(find.byKey(const ValueKey('sf-marked-original')));
    await tester.pumpAndSettle();
    expect(saved.single.$1, '到着_読めなかった行.xlsx');
    final rows = readXlsx(saved.single.$2);
    expect(rows.first, ['JANコード', '品番', '数量', '取り込めなかった理由']);
    expect(rows[1].length, 3, reason: 'a row read is left as it was');
    expect(rows[2], ['', 'XB-1', '200', '3行目: JANがありません（品番 XB-1 · 数量 200）']);
    expect(rows[3].last, '4行目: 数量が読めません（x）');
    expect(find.textContaining('到着_読めなかった行.xlsx を保存しました'), findsOneWidget);
  });

  testWidgets('a wrong file: the AI reading is cancelled, and what it brings back later is let go', (tester) async {
    final gate = Completer<void>();
    final reader = FakeMasterImportRepository(
      readResult: const MasterRead(lines: [MasterLine(lineNo: 1, janCode: _jan1, supplierName: 'ﾃｽﾄﾍﾟﾝ', quantity: '10')]),
    )..readGate = gate;
    final steps = FakeAiJobStepsRepository([
      AiJobStep(id: 1, at: DateTime.now(), step: 'received', detail: const {'name': '違う.pdf', 'kb': 3}),
      AiJobStep(id: 2, at: DateTime.now(), step: 'extract_start'),
    ]);
    await _pumpCsv(tester, '%PDF', products: {_jan1: 'テストペン 青'}, reader: reader, name: '違う.pdf', settle: false,
        extra: [aiJobStepsRepositoryProvider.overrideWithValue(steps)]);
    expect(find.byKey(const ValueKey('sf-ai-reading')), findsOneWidget);
    // The work log (0231): what is sent, then the server's steps as they come.
    expect(find.byKey(const ValueKey('ai-work-log')), findsOneWidget);
    expect(find.textContaining('ファイルを送信しています'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.textContaining('サーバーがファイルを受け取りました：違う.pdf'), findsOneWidget);
    expect(find.textContaining('AI（1回目）：明細を読み取っています'), findsOneWidget);
    expect(steps.asked.first, reader.readJob);
    expect(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$').hasMatch(reader.readJob!), isTrue);
    await tester.tap(find.byKey(const ValueKey('sf-cancel-reading')));
    await tester.pump();
    expect(find.byKey(const ValueKey('reading-swarm')), findsNothing);
    expect(find.byKey(const ValueKey('sf-cancel-reading')), findsNothing);
    expect(find.textContaining('読み取りを取り消しました'), findsOneWidget);
    // The reading comes back after all: nothing of it is shown.
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('rc-ok')), findsNothing);
    expect(find.text('違う.pdf'), findsNothing);
    // A file can be chosen again.
    expect(tester.widget<ButtonStyleButton>(find.byKey(const ValueKey('sf-pick'))).onPressed, isNotNull);
  });

  testWidgets('an invoice with only maker and 品番: the check table finds the 商品名 on the web and the category', (tester) async {
    final names = FakeMarketNameRepository(names: {_jan1: 'ゲルインクボールペン 0.5 赤'});
    final cats = FakeProductCategoryRepository(paths: {
      _jan1: ['文房具', '筆記具', 'ボールペン'],
    });
    final reader = FakeMasterImportRepository(
      readResult: const MasterRead(lines: [
        MasterLine(lineNo: 1, janCode: _jan1, supplierName: '', maker: 'テスト文具', productCode: 'BP1-RD', quantity: '20'),
        MasterLine(lineNo: 2, janCode: _jan2, supplierName: 'ノート A5', maker: 'テスト文具', productCode: 'NB-A5', quantity: '5'),
      ]),
    );
    await _pumpCsv(tester, '%PDF', reader: reader, name: '請求書.pdf', perms: const ['inventory.adjust', 'product.manage'], extra: [
      marketNameRepositoryProvider.overrideWithValue(names),
      productCategoryRepositoryProvider.overrideWithValue(cats),
      productLibraryCanManageProvider.overrideWithValue(true),
    ]);
    // Only the row with no name was looked up, and its name put in, marked Web.
    expect(names.asked.single.map((a) => (a.jan, a.maker, a.code)), [(_jan1, 'テスト文具', 'BP1-RD')]);
    expect(tester.widget<TextField>(find.byKey(const ValueKey('rc-1-name'))).controller!.text, 'ゲルインクボールペン 0.5 赤');
    expect(find.byKey(const ValueKey('rc-1-name-web')), findsOneWidget);
    expect(find.byKey(const ValueKey('rc-2-name-web')), findsNothing);
    // Then each row placed in the tree, the name found helping: 上位 › 下位.
    expect(cats.asked.firstWhere((a) => a.jan == _jan1).name, 'ゲルインクボールペン 0.5 赤');
    expect(find.descendant(of: find.byKey(const ValueKey('rc-1-category')), matching: find.textContaining('文房具 › ボールペン', findRichText: true)),
        findsOneWidget);
    expect(find.descendant(of: find.byKey(const ValueKey('rc-2-category')), matching: find.text('—')), findsOneWidget);
    // A name found is not a change by a person (not blue), until one is written.
    await tester.enterText(find.byKey(const ValueKey('rc-1-name')), 'ボールペン 赤');
    await tester.pump();
    expect(find.byKey(const ValueKey('rc-1-name-web')), findsNothing);
  });

  testWidgets('a PDF: the rows not read are sent to be framed, the result opened in a tab', (tester) async {
    final marker = _FakeMarker();
    final tab = _Tab();
    final reader = FakeMasterImportRepository(
      readResult: const MasterRead(lines: [
        MasterLine(lineNo: 1, janCode: _jan1, supplierName: 'ﾃｽﾄﾍﾟﾝ', quantity: '10'),
        MasterLine(lineNo: 2, janCode: '', supplierName: 'ノート', productCode: 'JJ15-BK', quantity: '11000'),
      ]),
    );
    await _pumpCsv(tester, '%PDF', products: {_jan1: 'テストペン 青'}, reader: reader, name: '納品書.pdf', extra: [
      markedFileRepositoryProvider.overrideWithValue(marker),
      stockTabOpenerProvider.overrideWithValue(() => tab),
    ]);
    // The reading checked as it is: the rows left out are listed.
    await tester.tap(find.byKey(const ValueKey('rc-ok')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('sf-marked-original')));
    await tester.tap(find.byKey(const ValueKey('sf-marked-original')));
    await tester.pumpAndSettle();
    expect(marker.asked.single.$1, '納品書.pdf');
    expect(marker.asked.single.$2.single.i, 2);
    expect(marker.asked.single.$2.single.texts, containsAll(['JJ15-BK', 'ノート', '11000']));
    expect(tab.shown.single, 'application/pdf');
    expect(find.textContaining('1行を赤い枠で囲みました'), findsOneWidget);
  });

  testWidgets('a row with no JAN is left out saying what it holds, with the original a tap away', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1400, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final repo = _FakeStock({_jan1: 'テストペン 青'});
    final csv = Uint8List.fromList(utf8.encode('JANコード,品番,メーカー,数量\n$_jan1,TP-1,テスト文具,10\n,XB-1,テスト文具,200\n'));
    await pumpApp(tester, const StockFileImportScreen(), overrides: [
    _receiptPriceRule(),
      _signedIn(['inventory.adjust']),
      stockImportRepositoryProvider.overrideWithValue(repo),
      stockFilePickerProvider.overrideWithValue(() async => (name: '到着.csv', bytes: csv)),
      warehouseRepositoryProvider.overrideWithValue(FakeWarehouseRepository(const WarehouseOverview(
        warehouses: [Warehouse(id: 1, code: 'WH-01', name: '本社倉庫')],
        totals: WarehouseTotals(),
      ))),
    ]);
    await tester.tap(find.byKey(const ValueKey('sf-pick')));
    await tester.pumpAndSettle();
    expect(find.text('3行目: JANがありません（品番 XB-1 · テスト文具 · 数量 200）'), findsOneWidget);
    expect(find.byKey(const ValueKey('sf-left-out-open')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('sf-left-out-open')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('rc-original')), findsOneWidget, reason: 'the original beside the reading');
    // The row not taken in is marked where it is in the original.
    expect(find.byKey(const ValueKey('iv-left-out-3')), findsOneWidget);
    expect(find.byKey(const ValueKey('iv-left-out-2')), findsNothing);
  });

  testWidgets('a file is read, a JAN not in the library is left out, and the rest go into the warehouse', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1000, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final repo = _FakeStock({_jan1: 'テストペン 青', _jan2: 'テストノート'}, stock: {_jan1: 4});
    final csv = Uint8List.fromList(utf8.encode('JANコード,数量\n$_jan1,10\n$_jan2,3\n$_jan3,8\nx,1\n'));
    await pumpApp(tester, const StockFileImportScreen(), overrides: [
    _receiptPriceRule(),
      _signedIn(['inventory.adjust']),
      stockImportRepositoryProvider.overrideWithValue(repo),
      stockFilePickerProvider.overrideWithValue(() async => (name: '在庫.csv', bytes: csv)),
      warehouseRepositoryProvider.overrideWithValue(FakeWarehouseRepository(const WarehouseOverview(
        warehouses: [Warehouse(id: 1, code: 'WH-01', name: '本社倉庫'), Warehouse(id: 2, code: 'WH-02', name: '第二倉庫')],
        totals: WarehouseTotals(),
      ))),
    ]);

    await tester.tap(find.byKey(const ValueKey('sf-mode')).last);
    await tester.tap(find.text('在庫をこの数にする'));
    await tester.tap(find.byKey(const ValueKey('sf-pick')));
    await tester.pumpAndSettle();

    expect(find.text('在庫.csv: 3商品・合計21個'), findsOneWidget);
    // Every row that will not go in is listed, with why.
    expect(find.byKey(const ValueKey('sf-problem-5')), findsOneWidget);
    expect(find.byKey(const ValueKey('sf-out-$_jan3')), findsOneWidget);
    expect(find.byKey(const ValueKey('sf-unknown')), findsOneWidget);
    expect(find.text('テストペン 青'), findsOneWidget);
    expect(find.byKey(const ValueKey('sf-line-$_jan3')), findsNothing);
    // Set: said plainly, with what each becomes.
    expect(find.byKey(const ValueKey('sf-set-warning')), findsOneWidget);
    _expectRow(tester, _jan1, '4', '+6', '10');

    await _tick(tester);
    await tester.tap(find.byKey(const ValueKey('sf-apply')));
    await tester.pumpAndSettle();
    expect(find.text('本社倉庫の在庫に反映しますか？'), findsOneWidget);
    expect(find.text('在庫の合計: 4 → 13'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('sf-confirm')));
    await tester.pumpAndSettle();

    final (wh, mode, lines) = repo.applied.single;
    expect(wh, 1);
    expect(mode, StockFileMode.set);
    expect(lines.map((l) => l.janCode), [_jan1, _jan2]);
    expect(repo.kept.single, (12, '在庫.csv'));
    expect(find.byKey(const ValueKey('sf-done')), findsOneWidget);
  });

  testWidgets('仕入単価 required (0212): a line without one stops the receipt; with one it goes in, priced', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1000, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    _priceRule = true;
    addTearDown(() => _priceRule = false);
    Future<_FakeStock> run(String csv) async {
      final repo = _FakeStock({_jan1: 'テストペン 青'}, stock: {_jan1: 40});
      await pumpApp(tester, const StockFileImportScreen(), overrides: [
        _receiptPriceRule(),
        _signedIn(['inventory.adjust']),
        stockImportRepositoryProvider.overrideWithValue(repo),
        stockFilePickerProvider.overrideWithValue(() async => (name: '入荷.csv', bytes: Uint8List.fromList(utf8.encode(csv)))),
        warehouseRepositoryProvider.overrideWithValue(FakeWarehouseRepository(const WarehouseOverview(
          warehouses: [Warehouse(id: 1, code: 'WH-01', name: '本社倉庫')],
          totals: WarehouseTotals(),
        ))),
      ]);
      await tester.tap(find.byKey(const ValueKey('sf-pick')));
      await tester.pumpAndSettle();
      await _tick(tester);
      await tester.tap(find.byKey(const ValueKey('sf-apply')));
      await tester.pumpAndSettle();
      return repo;
    }

    var repo = await run('JANコード,商品名,数量\n$_jan1,テストペン,10\n');
    expect(find.textContaining('仕入単価がない行があります（2行目）'), findsOneWidget);
    // Listed before 反映 too, each with its row.
    expect(find.byKey(const ValueKey('sf-no-price')), findsOneWidget);
    expect(find.byKey(const ValueKey('sf-no-price-2')), findsOneWidget);
    expect(find.byKey(const ValueKey('sf-confirm')), findsNothing);
    expect(repo.applied, isEmpty);

    repo = await run('JANコード,商品名,数量,単価\n$_jan1,テストペン,10,80\n');
    await tester.tap(find.byKey(const ValueKey('sf-confirm')));
    await tester.pumpAndSettle();
    expect(repo.applied.single.$3.single.unitPrice, 80);
    expect(repo.applied.single.$3.single.toJson()['unit_price'], 80);
  });

  testWidgets('a file adds to the stock there is; its own name for a product does not matter, the JAN does', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1000, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final repo = _FakeStock({_jan1: 'テストペン 青'}, stock: {_jan1: 40});
    // The supplier calls it something else, twice.
    final csv = Uint8List.fromList(utf8.encode('JANコード,商品名,数量\n$_jan1,ﾃｽﾄﾍﾟﾝ ｱｵ,10\n$_jan1,テストペン(青),5\n'));
    await pumpApp(tester, const StockFileImportScreen(), overrides: [
    _receiptPriceRule(),
      _signedIn(['inventory.adjust']),
      stockImportRepositoryProvider.overrideWithValue(repo),
      stockFilePickerProvider.overrideWithValue(() async => (name: '入荷.csv', bytes: csv)),
      warehouseRepositoryProvider.overrideWithValue(FakeWarehouseRepository(const WarehouseOverview(
        warehouses: [Warehouse(id: 1, code: 'WH-01', name: '本社倉庫')],
        totals: WarehouseTotals(),
      ))),
    ]);
    await tester.tap(find.byKey(const ValueKey('sf-pick')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('sf-set-warning')), findsNothing);
    expect(find.text('テストペン 青'), findsOneWidget);
    expect(find.textContaining('ファイルでの表記: ﾃｽﾄﾍﾟﾝ ｱｵ'), findsOneWidget);
    expect(find.textContaining('同じJANの2行を合計'), findsOneWidget);
    _expectRow(tester, _jan1, '40', '+15', '55');

    await _tick(tester);
    await tester.tap(find.byKey(const ValueKey('sf-apply')));
    await tester.pumpAndSettle();
    expect(find.text('在庫の合計: 40 → 55'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('sf-confirm')));
    await tester.pumpAndSettle();
    final (_, mode, lines) = repo.applied.single;
    expect(mode, StockFileMode.add);
    expect(lines.single.quantity, 15);
  });

  testWidgets('the whole file lands: products the library lacks are registered, then their stock goes in', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1000, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final book = FakePriceBookRepository(items: const [PriceBookItem(id: 7, name: 'テストノート A罫', janCode: _jan2)]);
    final repo = _FakeStock({_jan1: 'テストペン 青'}, stock: {_jan1: 4}, book: {_jan2: (7, 'テストノート A罫')}, priceBook: book);
    // jan1 is in the library, jan2 only in the price book, jan3 nowhere but named.
    final csv = Uint8List.fromList(utf8.encode('JAN,品名,メーカー,数量\n$_jan1,ペン,テスト文具,10\n$_jan2,ノート,,6\n$_jan3,テスト消しゴム,テスト文具,2\n'));
    final payments = FakePaymentsRepository();
    await pumpApp(tester, const StockFileImportScreen(), overrides: [
    _receiptPriceRule(),
      _signedIn(['inventory.adjust', 'product.manage']),
      stockImportRepositoryProvider.overrideWithValue(repo),
      priceBookRepositoryProvider.overrideWithValue(book),
      paymentsRepositoryProvider.overrideWithValue(payments),
      stockFilePickerProvider.overrideWithValue(() async => (name: 'a.csv', bytes: csv)),
      warehouseRepositoryProvider.overrideWithValue(FakeWarehouseRepository(const WarehouseOverview(
        warehouses: [Warehouse(id: 1, code: 'WH-01', name: '本社倉庫')],
        totals: WarehouseTotals(),
      ))),
    ]);
    // Where the order stands: nothing yet but the file to take in.
    expect(tester.widget<Text>(find.byKey(const ValueKey('sf-flow-now'))).data, '今: アップロード');
    await tester.tap(find.byKey(const ValueKey('sf-pick')));
    await tester.pumpAndSettle();
    // The file is in; its reading is to be checked.
    expect(tester.widget<Text>(find.byKey(const ValueKey('sf-flow-now'))).data, '今: 内容チェック');

    expect(find.text('商品ライブラリーにない商品 2件'), findsOneWidget);
    expect(tester.widget<CheckboxListTile>(find.byKey(const ValueKey('sf-register-new'))).value, isTrue);
    expect(find.text('検品待ちとして登録（3商品）'), findsOneWidget);

    await _tick(tester);
    await tester.tap(find.byKey(const ValueKey('sf-apply')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('sf-confirm-register')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('sf-confirm')));
    await tester.pumpAndSettle();

    // The new one went into the price book under the file's name and maker…
    expect(book.imports.single.lines.single, {'jan_code': _jan3, 'product_name': 'テスト消しゴム', 'maker': 'テスト文具'});
    // …and both into the library: the price book's item, and the new one.
    expect(book.toMaster.single.toSet(), {7, 1000});
    final (_, _, lines) = repo.applied.single;
    expect(lines.map((l) => (l.janCode, l.quantity)).toSet(), {(_jan1, 10), (_jan2, 6), (_jan3, 2)});
    // What the file was read as is kept with the import.
    expect(repo.notes.single.$2.map((r) => r.name), ['ペン', 'ノート', 'テスト消しゴム']);
    expect(repo.notes.single.$3, isFalse);
    expect(find.byKey(const ValueKey('iv-open-12')), findsOneWidget);
    // Once the AI has done the products: the order's 振込先 and amount (0172).
    await tester.pumpAndSettle();
    expect(payments.askedPayee, [12]);
    // In stock to inspect: what is left is shown, and the order opens in
    // the tab beside (0173).
    expect(tester.widget<Text>(find.byKey(const ValueKey('sf-flow-now'))).data, '今: 商品名・重量');
    await tester.tap(find.byKey(const ValueKey('sf-see-order')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('pay-open')), findsOneWidget);
  });

  testWidgets('the 商品名 column: the name from the web or the catalog page, blank when none is known — never the 品番 (0164)',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(1400, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final book = FakePriceBookRepository();
    final repo = _FakeStock({_jan1: 'テストペン 青'}, priceBook: book);
    // jan2 found on the web; jan3 in a catalog but nowhere named.
    final names = FakeMarketNameRepository(names: {_jan2: 'テストノート A罫 B5'});
    // 商品カテゴリー (0218): placed by the AI after the check.
    final cats = FakeProductCategoryRepository(paths: {
      _jan1: ['文房具', '筆記具', 'ボールペン'],
      _jan2: ['文房具', 'ノート'],
      _jan3: ['文房具', '消しゴム'],
    });
    final catalog = FakeJanCatalogRepository(hits: {
      _jan3: const JanCatalogHit(
          jan: _jan3, found: true, covered: true, catalogName: 'テスト総合カタログ', pageNumber: '67',
          pageUrl: 'https://catalog.example/67'),
    });
    final csv = Uint8List.fromList(utf8.encode('JAN,品番,品名,メーカー,数量\n$_jan1,TP-1,ペン,テスト文具,1\n'
        '$_jan2,TN-1,,テスト文具,2\n$_jan3,TE-1,,テスト文具,3\n'));
    await pumpApp(tester, const StockFileImportScreen(), overrides: [
    _receiptPriceRule(),
      _signedIn(['inventory.adjust', 'product.manage']),
      stockImportRepositoryProvider.overrideWithValue(repo),
      priceBookRepositoryProvider.overrideWithValue(book),
      marketNameRepositoryProvider.overrideWithValue(names),
      productCategoryRepositoryProvider.overrideWithValue(cats),
      janCatalogRepositoryProvider.overrideWithValue(catalog),
      productLibraryCanManageProvider.overrideWithValue(true),
      stockFilePickerProvider.overrideWithValue(() async => (name: 'a.csv', bytes: csv)),
      warehouseRepositoryProvider.overrideWithValue(FakeWarehouseRepository(const WarehouseOverview(
        warehouses: [Warehouse(id: 1, code: 'WH-01', name: '本社倉庫')],
        totals: WarehouseTotals(),
      ))),
    ]);
    await tester.tap(find.byKey(const ValueKey('sf-pick')));
    await tester.pumpAndSettle();

    expect(find.text('商品名'), findsWidgets);
    String nameOf(String jan) => tester.widget<Text>(find.byKey(ValueKey('sf-name-$jan'))).data!;
    expect(nameOf(_jan1), 'テストペン 青');
    expect(nameOf(_jan2), 'テストノート A罫 B5');
    expect(nameOf(_jan3), ''); // blank, not TE-1
    expect(find.descendant(of: find.byKey(const ValueKey('sf-where-$_jan3')), matching: find.text('テスト総合カタログ p.67')),
        findsOneWidget);
    // The library's product is not asked about; the two new ones are, once.
    expect(names.asked.single.map((a) => a.jan), [_jan2, _jan3]);
    // Every line placed in the tree at the same time, with what is known of it.
    expect(cats.asked.map((a) => a.jan), [_jan1, _jan2, _jan3]);
    expect(cats.asked[1].name, 'テストノート A罫 B5');
    expect(cats.applied, hasLength(3));

    await _tick(tester);
    await tester.tap(find.byKey(const ValueKey('sf-apply')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('sf-confirm')));
    await tester.pumpAndSettle();
    // Registered under the name found; the unnamed one under its 品番 (the
    // library then says 未登録), and not asked about again.
    expect(book.imports.single.lines.map((l) => l['product_name']), ['テストノート A罫 B5', 'TE-1']);
    expect(names.asked, hasLength(1));
    // The products just registered take their category too, without asking again.
    await tester.pumpAndSettle();
    expect(cats.asked, hasLength(3));
    expect(cats.applied.skip(3).map((e) => (e.$1.jan, e.$2.last)), [(_jan2, 'ノート'), (_jan3, '消しゴム')]);
  });

  testWidgets('unticked, only what the library has goes in', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1000, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final book = FakePriceBookRepository();
    final repo = _FakeStock({_jan1: 'テストペン 青'}, priceBook: book);
    final csv = Uint8List.fromList(utf8.encode('JAN,品名,数量\n$_jan1,ペン,10\n$_jan3,消しゴム,2\n'));
    await pumpApp(tester, const StockFileImportScreen(), overrides: [
    _receiptPriceRule(),
      _signedIn(['inventory.adjust', 'product.manage']),
      stockImportRepositoryProvider.overrideWithValue(repo),
      priceBookRepositoryProvider.overrideWithValue(book),
      stockFilePickerProvider.overrideWithValue(() async => (name: 'a.csv', bytes: csv)),
      warehouseRepositoryProvider.overrideWithValue(FakeWarehouseRepository(const WarehouseOverview(
        warehouses: [Warehouse(id: 1, code: 'WH-01', name: '本社倉庫')],
        totals: WarehouseTotals(),
      ))),
    ]);
    await tester.tap(find.byKey(const ValueKey('sf-pick')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('sf-register-new')));
    await tester.pumpAndSettle();
    await _tick(tester);
    await tester.tap(find.byKey(const ValueKey('sf-apply')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('sf-confirm-register')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('sf-confirm')));
    await tester.pumpAndSettle();
    expect(book.imports, isEmpty);
    expect(repo.applied.single.$3.map((l) => l.janCode), [_jan1]);
  });

  test('what the AI read becomes a stock sheet: JANs checked, the same JAN summed, doubts kept', () {
    final s = stockSheetFromRead(const [
      ReadRow(lineNo: 1, jan: _jan1, name: 'テストペン', quantity: '10'),
      ReadRow(lineNo: 2, jan: _jan1, name: 'ﾃｽﾄﾍﾟﾝ', quantity: '2', flags: ['ai_disagree']),
      ReadRow(lineNo: 3, name: 'メモ帳', quantity: '4'),
      ReadRow(lineNo: 4, jan: _jan2, name: 'テストノート', flags: ['no_maker']),
    ]);
    expect(s.byAi, isTrue);
    expect(s.lines.single, const StockFileLine(lineNo: 1, janCode: _jan1, quantity: 12, name: 'テストペン', merged: 2, doubtful: true));
    expect(s.problems.map((p) => p.code), ['no_jan', 'bad_quantity']);
    // Every row is kept as read, for the viewer.
    expect(s.read.length, 4);
    expect(readsLocally('a.PDF'), isFalse);
    expect(readsLocally('a.xlsx'), isTrue);
  });

  testWidgets('a PDF is read by the AI; its lines are checked in a table beside the original, then counted', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1000, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final repo = _FakeStock({_jan1: 'テストペン 青', _jan2: 'テストノート'}, stock: {_jan1: 40});
    final reader = FakeMasterImportRepository(
      readResult: const MasterRead(lines: [
        MasterLine(
          lineNo: 1, janCode: _jan1, supplierName: 'ﾃｽﾄﾍﾟﾝ ｱｵ', quantity: '100', flags: ['ai_disagree:planned_quantity'],
          ledger: {'unit_price': 88, 'amount': 880},
        ),
        MasterLine(lineNo: 2, janCode: _jan2, supplierName: 'ノート', quantity: '30'),
      ]),
    );
    await pumpApp(tester, const StockFileImportScreen(), overrides: [
    _receiptPriceRule(),
      _signedIn(['inventory.adjust']),
      stockImportRepositoryProvider.overrideWithValue(repo),
      masterImportRepositoryProvider.overrideWithValue(reader),
      stockFilePickerProvider.overrideWithValue(() async => (name: '納品書.pdf', bytes: Uint8List.fromList([37, 80, 68, 70]))),
      warehouseRepositoryProvider.overrideWithValue(FakeWarehouseRepository(const WarehouseOverview(
        warehouses: [Warehouse(id: 1, code: 'WH-01', name: '本社倉庫')],
        totals: WarehouseTotals(),
      ))),
    ]);
    await tester.tap(find.byKey(const ValueKey('sf-pick')));
    await tester.pumpAndSettle();

    expect(reader.reads, 1);
    // Row by row, so a ledger keeps each 注番 (0150).
    expect(reader.readKeptRows, isTrue);
    // First the table: every row, its doubt marked, 数量 × 単価 against 金額.
    expect(find.text('読み取り結果の確認'), findsOneWidget);
    expect(find.byKey(const ValueKey('rc-doubt-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('rc-mismatch')), findsOneWidget);
    expect(find.text('2行・数量合計 130・金額合計 880'), findsOneWidget);
    // The doubtful one was 10, not 100: now it adds up.
    await tester.enterText(find.byKey(const ValueKey('rc-1-quantity')), '10');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('rc-mismatch')), findsNothing);
    // The other is left out (the table scrolled sideways to the 数量 typed in).
    await tester.ensureVisible(find.byKey(const ValueKey('rc-remove-2')));
    await tester.pumpAndSettle();
    // A tick a row, as in 出荷手配: unticked, the row is left out.
    expect(tester.widget<Checkbox>(find.byKey(const ValueKey('rc-remove-2'))).value, isTrue);
    await tester.tap(find.byKey(const ValueKey('rc-remove-2')));
    await tester.pumpAndSettle();
    expect(tester.widget<Checkbox>(find.byKey(const ValueKey('rc-remove-2'))).value, isFalse);
    expect(tester.widget<Checkbox>(find.byKey(const ValueKey('rc-include-all'))).value, isNull);
    expect(find.text('1行・数量合計 10・金額合計 880'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('rc-ok')));
    await tester.pumpAndSettle();

    // Then the stock: what the person left, checked, no longer in doubt.
    expect(find.byKey(const ValueKey('sf-table-checked')), findsOneWidget);
    expect(find.text('元のファイルと照合済み（直した行 1・外した行 1）'), findsOneWidget);
    _expectRow(tester, _jan1, '40', '+10', '50');
    expect(find.byKey(const ValueKey('sf-doubt-$_jan1')), findsNothing);
    expect(find.byKey(const ValueKey('sf-line-$_jan2')), findsNothing);

    await _tick(tester);
    await tester.tap(find.byKey(const ValueKey('sf-apply')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('sf-confirm')));
    await tester.pumpAndSettle();
    final (_, mode, lines) = repo.applied.single;
    expect(mode, StockFileMode.add);
    expect(lines.map((l) => (l.janCode, l.quantity)), [(_jan1, 10)]);
    expect(repo.kept.single.$2, '納品書.pdf');
    // The reading is kept as the person left it: what the AI had beside it.
    final read = repo.notes.single.$2;
    expect(read.first.quantity, '10');
    expect(read.first.aiQuantity, '100');
    expect(read.first.flags, containsAll(['human_checked', 'human_corrected']));
    expect(read.last.humanRemoved, isTrue);
  });

  testWidgets('read by the AI, nothing is counted until the table is checked; it can be opened again', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1000, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final reader = FakeMasterImportRepository(
      readResult: const MasterRead(lines: [MasterLine(lineNo: 1, janCode: _jan1, supplierName: 'ペン', quantity: '5')]),
    );
    await pumpApp(tester, const StockFileImportScreen(), overrides: [
    _receiptPriceRule(),
      _signedIn(['inventory.adjust']),
      stockImportRepositoryProvider.overrideWithValue(_FakeStock({_jan1: 'テストペン 青'})),
      masterImportRepositoryProvider.overrideWithValue(reader),
      stockFilePickerProvider.overrideWithValue(() async => (name: 'scan.jpg', bytes: Uint8List.fromList([1, 2, 3]))),
      warehouseRepositoryProvider.overrideWithValue(FakeWarehouseRepository(const WarehouseOverview(
        warehouses: [Warehouse(id: 1, code: 'WH-01', name: '本社倉庫')],
        totals: WarehouseTotals(),
      ))),
    ]);
    await tester.tap(find.byKey(const ValueKey('sf-pick')));
    await tester.pumpAndSettle();
    // Gone back without it: the stock is not worked out, and the table waits.
    Navigator.of(tester.element(find.byType(ReadingCheckScreen))).pop();
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('sf-table-needed')), findsOneWidget);
    expect(find.byKey(const ValueKey('sf-apply')), findsNothing);
    expect(find.byKey(const ValueKey('sf-line-$_jan1')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('sf-open-table')));
    await tester.pumpAndSettle();
    // A row the AI missed, added by hand.
    await tester.tap(find.byKey(const ValueKey('rc-add')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('rc-2-jan')), _jan2);
    await tester.enterText(find.byKey(const ValueKey('rc-2-quantity')), '3');
    await tester.tap(find.byKey(const ValueKey('rc-ok')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('sf-table-needed')), findsNothing);
    expect(find.byKey(const ValueKey('sf-line-$_jan1')), findsOneWidget);
    expect(find.byKey(const ValueKey('sf-apply')), findsOneWidget);
    expect(find.textContaining(_jan2), findsWidgets);
  });

  testWidgets('when the AI cannot be used, it says why', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1000, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpApp(tester, const StockFileImportScreen(), overrides: [
    _receiptPriceRule(),
      _signedIn(['inventory.adjust']),
      stockImportRepositoryProvider.overrideWithValue(_FakeStock({})),
      masterImportRepositoryProvider.overrideWithValue(
          FakeMasterImportRepository(readResult: const MasterRead(lines: [], aiFailure: 'quota'))),
      stockFilePickerProvider.overrideWithValue(() async => (name: 'scan.jpg', bytes: Uint8List.fromList([1, 2, 3]))),
      warehouseRepositoryProvider.overrideWithValue(FakeWarehouseRepository(const WarehouseOverview(
        warehouses: [Warehouse(id: 1, code: 'WH-01', name: '本社倉庫')],
        totals: WarehouseTotals(),
      ))),
    ]);
    await tester.tap(find.byKey(const ValueKey('sf-pick')));
    await tester.pumpAndSettle();
    expect(find.textContaining('AIの利用残高'), findsOneWidget);
  });

  testWidgets('nothing goes in until the reading is checked', (tester) async {
    await _pumpCsv(tester, 'JAN,数量\n$_jan1,10\n', products: {_jan1: 'テストペン 青'});
    ButtonStyleButton apply() => tester.widget<ButtonStyleButton>(find.byKey(const ValueKey('sf-apply')));
    expect(apply().onPressed, isNull);
    await _tick(tester);
    expect(apply().onPressed, isNotNull);
    // A change to a line asks for the look again.
    await tester.tap(find.byKey(const ValueKey('sf-line-$_jan1')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('sf-edit-qty')), '12');
    await tester.tap(find.byKey(const ValueKey('sf-edit-ok')));
    await tester.pumpAndSettle();
    expect(apply().onPressed, isNull);
  });

  testWidgets('the same lines already in: asked first, and nothing goes in on cancel', (tester) async {
    final repo = await _pumpCsv(tester, 'JAN,数量\n$_jan1,10\n', products: {_jan1: 'テストペン 青'});
    repo.dupes = [DuplicateImport(importId: 9, at: DateTime(2026, 10, 22, 14), fileName: '在庫.csv', lines: 1, change: 10)];
    await _tick(tester);
    await tester.tap(find.byKey(const ValueKey('sf-apply')));
    await tester.pumpAndSettle();
    expect(find.text('同じ内容がすでに反映されています'), findsOneWidget);
    expect(find.byKey(const ValueKey('sf-dup-9')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('sf-dup-cancel')));
    await tester.pumpAndSettle();
    expect(repo.applied, isEmpty);

    await tester.tap(find.byKey(const ValueKey('sf-apply')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('sf-dup-go')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('sf-confirm')));
    await tester.pumpAndSettle();
    expect(repo.applied, hasLength(1));
    // Fingerprinted, so the next time is caught too.
    final (id, file, lines) = repo.fingerprints.single;
    expect(id, 12);
    expect(file, startsWith('f:'));
    expect(lines, linesFingerprint(const [StockFileLine(lineNo: 2, janCode: _jan1, quantity: 10)]));
  });

  testWidgets('every row is shown; rows that are not products are counted apart; a huge quantity is asked about', (tester) async {
    await _pumpCsv(
      tester,
      'JAN,商品名,数量\n$_jan1,ペン,4909999000014\n,船場支店,\n,,\n$_jan2,ノート,3\n',
      products: {_jan1: 'テストペン 青', _jan2: 'テストノート'},
    );
    expect(find.byKey(const ValueKey('sf-line-$_jan1')), findsOneWidget);
    expect(find.byKey(const ValueKey('sf-line-$_jan2')), findsOneWidget);
    expect(find.byKey(const ValueKey('sf-doubt-$_jan1')), findsOneWidget);
    expect(find.textContaining('数量が大きすぎます'), findsWidgets);
    // 船場支店 and the blank row are not products, and not errors either.
    expect(find.textContaining('商品ではない行 1'), findsOneWidget);
    expect(find.byKey(const ValueKey('sf-left-out')), findsNothing);
  });

  testWidgets('an invoice with 品番 and no JAN: found in the catalog, then by the AI on the web, each marked; the rest left out (0221/0223)',
      (tester) async {
    final reader = FakeMasterImportRepository(
      readResult: const MasterRead(lines: [
        MasterLine(lineNo: 1, maker: '三菱鉛筆', productCode: 'UB150.15', supplierName: '水性BP UB-150 赤', quantity: '200'),
        MasterLine(lineNo: 2, maker: '三菱鉛筆', productCode: 'UMNS05.14', supplierName: 'ユニボールワン', quantity: '600'),
        MasterLine(lineNo: 3, maker: 'パイロット', productCode: 'HRG-10R-B5', supplierName: 'シャープレックスグリップ', quantity: '1300'),
      ]),
    );
    final byCode = FakeJanByCodeRepository(const {'UB150.15': (jan: _jan1, source: 'catalog')}, const {'UMNS05.14': _jan2});
    await _pumpCsv(tester, '%PDF', products: {_jan1: 'テスト水性BP 赤', _jan2: 'テストユニボールワン'}, reader: reader,
        name: '請求書.pdf', extra: [janByCodeRepositoryProvider.overrideWithValue(byCode)]);
    // What we hold first, by 品番 and maker; then the web for the two still without one.
    expect(byCode.asked.single.map((r) => (r.code, r.maker)),
        [('UB150.15', '三菱鉛筆'), ('UMNS05.14', '三菱鉛筆'), ('HRG-10R-B5', 'パイロット')]);
    expect(byCode.askedOnWeb.single.map((r) => r.code), ['UMNS05.14', 'HRG-10R-B5']);
    // In the check: each JAN filled in, marked where it came from.
    String jan(int no) => tester.widget<TextField>(find.byKey(ValueKey('rc-$no-jan'))).controller!.text;
    expect([jan(1), jan(2), jan(3)], [_jan1, _jan2, '']);
    expect(find.byKey(const ValueKey('jan-source-catalog')), findsOneWidget);
    expect(find.byKey(const ValueKey('jan-source-web')), findsOneWidget);
    // Written over by a person, the mark goes.
    await tester.enterText(find.byKey(const ValueKey('rc-2-jan')), _jan3);
    await tester.pump();
    expect(find.byKey(const ValueKey('jan-source-web')), findsNothing);
    await tester.enterText(find.byKey(const ValueKey('rc-2-jan')), _jan2);
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('rc-ok')));
    await tester.pumpAndSettle();
    // Two go in, still marked; the third is left out for want of a JAN.
    expect(find.byKey(const ValueKey('sf-left-out')), findsOneWidget);
    expect(find.byKey(const ValueKey('sf-name-$_jan1')), findsOneWidget);
    expect(find.byKey(const ValueKey('jan-source-catalog')), findsOneWidget);
    expect(find.byKey(const ValueKey('jan-source-web')), findsOneWidget);
  });

  testWidgets('読み取り検査: what the reading missed, misread, read two ways and covered is kept, as checked', (tester) async {
    final reader = FakeMasterImportRepository(
      readResult: const MasterRead(supplierName: 'テスト商事', lines: [
        MasterLine(lineNo: 1, janCode: _jan1, supplierName: 'テストペン', quantity: '100',
            flags: ['ai_disagree:planned_quantity'], alternatives: {'planned_quantity': '10'}),
        MasterLine(lineNo: 2, maker: '三菱鉛筆', productCode: 'UB150.15', supplierName: '水性BP', quantity: '5'),
        MasterLine(lineNo: 3, supplierName: 'ノート', quantity: '3', flags: ['no_jan']),
      ]),
    );
    final byCode = FakeJanByCodeRepository(const {'UB150.15': (jan: _jan2, source: 'catalog')});
    await _pumpCsv(tester, '%PDF', products: {_jan1: 'テストペン 青', _jan2: 'テスト水性BP'}, reader: reader,
        name: '請求書.pdf', extra: [janByCodeRepositoryProvider.overrideWithValue(byCode)]);
    final container = ProviderScope.containerOf(tester.element(find.byType(StockFileImportScreen, skipOffstage: false)));
    // Kept as soon as it is read, before any check.
    var audit = (container.read(readingAuditRepositoryProvider) as FakeReadingAuditRepository).kept.single;
    expect((audit.fileName, audit.source, audit.byAi, audit.supplier, audit.lineCount),
        ('請求書.pdf', AuditSource.stockFile, true, 'テスト商事', 3));
    expect(audit.count(AuditKind.misread), 0);

    // A person takes the other reading of the quantity.
    await tester.enterText(find.byKey(const ValueKey('rc-1-quantity')), '10');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('rc-ok')));
    await tester.pumpAndSettle();
    final all = (container.read(readingAuditRepositoryProvider) as FakeReadingAuditRepository).kept;
    expect(all, hasLength(1), reason: 'the same reading, kept once');
    // Kept on the server with the file read, uploaded once.
    final repo = container.read(readingAuditRepositoryProvider) as FakeReadingAuditRepository;
    expect(repo.files.values.single.$1, '請求書.pdf');
    expect(all.single.filePath, isNotNull);
    audit = all.single;
    String texts(AuditKind k) => [for (final i in audit.issues) if (i.kind == k) '${i.lineNo} ${i.field} ${i.detail} ${i.remedy ?? ''}'].join('\n');
    expect(texts(AuditKind.ambiguous), allOf(contains('1 数量'), contains('「100」'), contains('「10」')));
    expect(texts(AuditKind.misread), contains('読み取り「100」→ 人が「10」に修正'));
    expect(texts(AuditKind.remedied), allOf(contains('2 JAN'), contains(_jan2)));
    expect(texts(AuditKind.missing), contains('3 JAN'));
    expect(texts(AuditKind.unresolved), contains('3 JAN'));
  });

  testWidgets('the 確認用Excel has every row; corrected and chosen again, the corrections are known', (tester) async {
    final saved = <(String, Uint8List)>[];
    final reader = FakeMasterImportRepository(
      readResult: const MasterRead(lines: [
        MasterLine(lineNo: 1, janCode: _jan1, supplierName: 'ﾃｽﾄﾍﾟﾝ', quantity: '100', flags: ['ai_disagree']),
        MasterLine(lineNo: 2, janCode: '', supplierName: 'ノート', quantity: '3'),
      ]),
    );
    await _pumpCsv(tester, '%PDF', products: {_jan1: 'テストペン 青'}, saved: saved, reader: reader, name: '納品書.pdf');
    // The table opens first; the 確認用Excel is there too, behind it.
    Navigator.of(tester.element(find.byType(ReadingCheckScreen))).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('sf-review-xlsx')));
    await tester.pumpAndSettle();
    expect(saved.single.$1, '在庫登録_確認用_納品書.xlsx');
    final rows = readXlsx(saved.single.$2);
    final head = rows.indexWhere((r) => r.contains('JANコード'));
    expect(rows[head].take(6), ['元の行', 'JANコード', '商品名', 'メーカー', '品番', '数量']);
    expect(rows[head + 1][6], '反映できる・要確認');
    expect(rows[head + 2][6], 'JANが読めない（直してください）');

    // A person corrects it: 100 → 10, and fills in the missing JAN.
    final fixed = [for (final r in rows) [...r]];
    fixed[head + 1][5] = '10';
    fixed[head + 2][1] = _jan2;
    final again = parseStockRows(fixed);
    expect(again.lines.map((l) => (l.janCode, l.quantity)), [(_jan1, 10), (_jan2, 3)]);
    expect(again.read.where((r) => r.corrected).length, 2);
    expect(again.read.first.flags, ['human_corrected']);
  });

  testWidgets('the lines going in are a table on a PC, field by field, and a list on a phone', (tester) async {
    await _pumpCsv(tester, 'JAN,商品名,数量\n$_jan1,ペン,4\n', products: {_jan1: 'テストペン 青'});
    expect(find.byKey(const ValueKey('sf-going-table')), findsOneWidget);
    expect(find.text('反映後'), findsOneWidget);
    _expectRow(tester, _jan1, '0', '+4', '4');

    await tester.binding.setSurfaceSize(const Size(600, 1600));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('sf-going-table')), findsNothing);
    expect(find.text('現在庫 0 ＋ 4 ＝ 4'), findsOneWidget);
  });

  testWidgets('the file chosen can be looked at; the 確認用Excel is beside it', (tester) async {
    await _pumpCsv(tester, 'JAN,商品名,数量\n$_jan1,ペン,4\n', products: {_jan1: 'テストペン 青'});
    expect(find.byKey(const ValueKey('sf-review-xlsx')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('sf-view-original')));
    await tester.pumpAndSettle();
    // The sheet's own cells, as they are.
    expect(find.byKey(const ValueKey('iv-sheet')), findsOneWidget);
    expect(find.text('ペン'), findsOneWidget);
  });

  testWidgets('a PDF too long for the AI says what to do instead', (tester) async {
    await _pumpCsv(tester, '%PDF',
        reader: FakeMasterImportRepository(readFailure: 'Request idle timeout limit (150s) reached'), name: 'long.pdf');
    expect(find.textContaining('時間内に終わりませんでした'), findsOneWidget);
  });

  testWidgets('without the stock permission the file is read but not put in', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1000, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final repo = _FakeStock({_jan1: 'テストペン 青'});
    final csv = Uint8List.fromList(utf8.encode('JAN,数量\n$_jan1,10\n'));
    await pumpApp(tester, const StockFileImportScreen(), overrides: [
    _receiptPriceRule(),
      _signedIn(['inventory.view']),
      stockImportRepositoryProvider.overrideWithValue(repo),
      stockFilePickerProvider.overrideWithValue(() async => (name: 'a.csv', bytes: csv)),
      warehouseRepositoryProvider.overrideWithValue(FakeWarehouseRepository(const WarehouseOverview(
        warehouses: [Warehouse(id: 1, code: 'WH-01', name: '本社倉庫')],
        totals: WarehouseTotals(),
      ))),
    ]);
    await tester.tap(find.byKey(const ValueKey('sf-pick')));
    await tester.pumpAndSettle();
    expect(tester.widget<ButtonStyleButton>(find.byKey(const ValueKey('sf-apply'))).onPressed, isNull);
    expect(find.text('在庫を反映するには「在庫調整」の権限が必要です。'), findsOneWidget);
  });
}

class _FakeMarker implements MarkedFileRepository {
  final asked = <(String, List<PdfMark>)>[];

  @override
  Future<ApiResult<({Uint8List bytes, int marked, int missing})>> markPdf(
      String fileName, Uint8List bytes, List<PdfMark> marks) async {
    asked.add((fileName, marks));
    return ApiSuccess((bytes: Uint8List.fromList([37, 80, 68, 70]), marked: marks.length, missing: 0));
  }
}

class _Tab implements HtmlTab {
  final shown = <String>[];

  @override
  void show(String html) {}

  @override
  void close() {}

  @override
  void showBytes(List<int> bytes, String contentType) => shown.add(contentType);
}
