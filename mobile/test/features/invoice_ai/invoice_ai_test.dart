import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/core/api/api_result.dart';
import 'package:wms_mobile/core/export/xlsx.dart';
import 'package:wms_mobile/features/invoice_ai/data/invoice_ai_export.dart';
import 'package:wms_mobile/features/invoice_ai/data/invoice_ai_repository.dart';
import 'package:wms_mobile/features/invoice_ai/domain/invoice_ai.dart';
import 'package:wms_mobile/features/invoice_ai/presentation/invoice_ai_screen.dart';
import 'package:wms_mobile/features/packing_ai/data/packing_ai_repository.dart';
import 'package:wms_mobile/features/packing_ai/domain/packing_ai.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/l10n/app_localizations_ja.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

class _Picker extends FilePicker {
  final saved = <String, Uint8List>{};
  final toPick = <PlatformFile>[];

  @override
  Future<String?> saveFile({
    String? dialogTitle,
    String? fileName,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Uint8List? bytes,
    bool lockParentWindow = false,
  }) async {
    saved[fileName ?? ''] = bytes ?? Uint8List(0);
    return fileName;
  }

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

PlatformFile _file(String name) => PlatformFile(name: name, size: 3, bytes: Uint8List.fromList([1, 2, 3]));

IvProposal _proposal({String status = 'proposed', IvDiff? diff, PkReview? review, int? newRules}) => IvProposal(
      id: 8,
      title: 'SHP-001',
      status: status,
      shipmentId: 3,
      shipNo: 'SHP-001',
      header: const IvHeader({'currency': 'JPY', 'incoterms': 'FOB', 'consignee': 'テスト商事'}),
      lines: const [
        IvLine(lineNo: 1, code: 'TN-100B', name: 'テストペン 黒', descriptionEn: 'Ballpoint pen', hsCode: '9608.10', origin: 'JAPAN', qty: 6,
            unit: 'PCS', unitPrice: 120, amount: 720, netKg: 0.08, pallets: '1', reason: '過去のインボイス'),
        IvLine(lineNo: 2, code: 'TN-200', name: 'テストノート', descriptionEn: 'Notebook', qty: 40, unit: 'PCS', netKg: 10, pallets: '2'),
      ],
      warnings: const ['TN-200: HSコードがありません'],
      rationale: '同じ品番は過去のインボイスに合わせました。',
      rulesVersion: 1,
      exampleIds: const [4],
      diff: diff,
      review: review,
      newRulesVersion: newRules,
      changed: diff != null,
    );

class _FakeInvoice implements InvoiceAiRepository {
  IvProposal current = _proposal();
  IvInvoice invoiceRead = (header: const IvHeader(), lines: const <IvLine>[]);
  PkRules rulesNow = const PkRules(version: 1, bodyMd: '# インボイスの決まり\n\n- 英語の一般名称');

  final proposed = <(String, List<IvLine>, Map<String, Object?>, String?, int?)>[];
  final decided = <(int, bool, IvInvoice?, String?)>[];
  final savedExamples = <(String, List<IvLine>, IvInvoice, String?, String?)>[];

  @override
  Future<ApiResult<List<IvExample>>> examples({String? q}) async => const ApiSuccess([]);

  @override
  Future<ApiResult<int>> saveExample({
    required String title,
    String? note,
    PkFile? packingFile,
    PkFile? invoiceFile,
    required List<IvLine> sourceLines,
    required IvInvoice invoice,
  }) async {
    savedExamples.add((title, sourceLines, invoice, packingFile?.name, invoiceFile?.name));
    return const ApiSuccess(4);
  }

  @override
  Future<ApiResult<bool>> archiveExample(int id) async => const ApiSuccess(true);

  @override
  Future<ApiResult<IvInvoice>> readInvoice(String fileName, Uint8List bytes) async => ApiSuccess(invoiceRead);

  @override
  Future<ApiResult<List<IvProposal>>> proposals() async => ApiSuccess(proposed.isEmpty ? const [] : [current]);

  @override
  Future<ApiResult<IvProposal>> proposal(int id) async => ApiSuccess(current);

  @override
  Future<ApiResult<int>> propose({
    required String title,
    required List<IvLine> lines,
    Map<String, Object?> given = const {},
    String? constraints,
    int? shipmentId,
    PkFile? packingFile,
  }) async {
    proposed.add((title, lines, given, constraints, shipmentId));
    return const ApiSuccess(8);
  }

  @override
  Future<ApiResult<IvDecision>> decide(int id, {required bool adopt, IvInvoice? taken, PkFile? takenFile}) async {
    decided.add((id, adopt, taken, takenFile?.name));
    if (!adopt || taken == null) {
      current = _proposal(status: adopt ? 'adopted' : 'rejected');
      return const ApiSuccess((diff: null, review: null, rulesVersion: null));
    }
    const diff = IvDiff(changes: [
      IvChange(kind: 'field', label: 'TN-200', field: 'hs_code', taken: '4820.10'),
      IvChange(kind: 'header', label: 'currency', field: 'currency', proposed: 'JPY', taken: 'USD'),
    ], same: 1, linesProposed: 2, linesTaken: 2);
    const review = PkReview(summary: 'ノートのHSコードと通貨を直した', lessons: ['テスト商事向けはUSD建てにする']);
    current = _proposal(status: 'adopted', diff: diff, review: review, newRules: 2);
    return const ApiSuccess((diff: diff, review: review, rulesVersion: 2));
  }

  @override
  Future<ApiResult<PkRules>> rules() async => ApiSuccess(rulesNow);

  @override
  Future<ApiResult<List<PkRules>>> rulesHistory() async => ApiSuccess([rulesNow]);

  @override
  Future<ApiResult<int>> saveRules(String bodyMd, {String? note}) async {
    rulesNow = PkRules(version: rulesNow.version + 1, bodyMd: bodyMd, note: note);
    return ApiSuccess(rulesNow.version);
  }

  @override
  Future<ApiResult<Uint8List>> fileBytes(String path) async => ApiSuccess(Uint8List.fromList([1]));
}

class _FakePacking implements PackingAiRepository {
  PkPacking read = (pallets: const <PkPallet>[], lines: const <PkLine>[]);

  @override
  Future<ApiResult<PkPacking>> readPacking(String fileName, Uint8List bytes) async => ApiSuccess(read);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _shipment = PcShipment(id: 3, shipNo: 'SHP-001', status: 'planned', destination: 'テスト商事', lines: [
  PcPackLine(lineId: 11, pallet: 1, qty: 4, label: 'テストペン 黒', productCode: 'TN-100B', janCode: '4909999000014', unitPrice: 100,
      unitWeightG: 12.5),
  PcPackLine(lineId: 11, pallet: 2, qty: 2, label: 'テストペン 黒', productCode: 'TN-100B', janCode: '4909999000014', unitPrice: 100,
      unitWeightG: 12.5),
  PcPackLine(lineId: 12, pallet: 2, qty: 40, label: 'テストノート', productCode: 'TN-200', nameEn: 'Notebook'),
]);

void main() {
  final picker = _Picker();
  setUpAll(() => FilePicker.platform = picker);
  setUp(() {
    picker.saved.clear();
    picker.toPick.clear();
  });

  test('a shipment becomes one invoice line per product: its quantity over all pallets, price, weight, English name', () {
    final ls = ivLinesFromShipment(_shipment);
    expect([for (final x in ls) (x.lineNo, x.code, x.qty, x.pallets, x.unitPrice, x.weightG, x.nameEn)], [
      (1, 'TN-100B', 6.0, '1, 2', 100.0, 12.5, null),
      (2, 'TN-200', 40.0, '2', null, null, 'Notebook'),
    ]);
  });

  test('a proposal as the server keeps it, and its file: terms above, lines, totals, missing in yellow', () {
    final p = IvProposal.fromJson(const {
      'id': 8,
      'title': 'SHP-001',
      'status': 'adopted',
      'proposal': {
        'header': {'currency': 'USD', 'incoterms': 'FOB'},
        'lines': [
          {'line_no': 1, 'product_code': 'TN-100B', 'description_en': 'Ballpoint pen', 'qty': 6, 'unit_price': 1.2, 'amount': 7.2},
        ],
        'warnings': ['x'],
      },
      'final': {
        'header': {'currency': 'USD'},
        'lines': [
          {'product_code': 'TN-100B', 'description_en': 'Ballpoint pen (plastic)', 'qty': 6},
        ],
      },
      'diff': {
        'changes': [
          {'kind': 'field', 'label': 'TN-100B', 'field': 'description_en', 'proposed': 'Ballpoint pen', 'final': 'Ballpoint pen (plastic)'},
        ],
        'same': 0,
        'lines_proposed': 1,
        'lines_final': 1,
      },
      'review': {'summary': 's', 'lessons': ['l']},
    });
    expect((p.header.currency, p.total, p.takenHeader!.currency, p.takenLines.single.descriptionEn), ('USD', 7.2, 'USD', 'Ballpoint pen (plastic)'));
    expect((p.diff!.changes.single.field, p.diff!.changes.single.taken, p.changed), ('description_en', 'Ballpoint pen (plastic)', true));

    final rows = readXlsx(buildInvoiceProposalXlsx(AppLocalizationsJa(), _proposal()));
    final top = rows.takeWhile((r) => r.isEmpty || r.first != 'No').expand((r) => r).join(' ');
    expect(top, contains('貿易条件 FOB'));
    expect(top, contains('直したファイルで採用'));
    final head = rows.indexWhere((r) => r.length > 5 && r[5] == 'HSコード');
    expect(head, greaterThan(0));
    expect(rows[head + 1].sublist(1, 7), ['Ballpoint pen', 'テストペン 黒', 'TN-100B', '', '9608.10', 'JAPAN']);
    expect(rows[head + 3][10], '720');
  });

  testWidgets('from the shipment screen: the shipment chosen at once, its lines and terms go to the AI, the proposal opens', (tester) async {
    final iv = _FakeInvoice();
    await pumpPc(tester, const InvoiceAiScreen(shipmentId: 3), FakeProcurementRepository(shipmentList: const [_shipment]),
        overrides: [invoiceAiRepositoryProvider.overrideWithValue(iv)]);
    expect(find.text('2行・合計46個'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('iva-constraints')), 'USD建て');
    await tester.tap(find.byKey(const ValueKey('iva-propose')));
    await tester.pumpAndSettle();
    final (title, lines, given, constraints, shipmentId) = iv.proposed.single;
    expect((title, constraints, shipmentId, lines.length), ('SHP-001', 'USD建て', 3, 2));
    expect((given['ship_no'], given['destination'], given['pallet_count']), ('SHP-001', 'テスト商事', 2));

    expect(find.text('同じ品番は過去のインボイスに合わせました。'), findsOneWidget);
    expect(find.text('・TN-200: HSコードがありません'), findsOneWidget);
    expect(find.byKey(const ValueKey('iva-h-incoterms')), findsOneWidget);
    expect(find.text('Ballpoint pen'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('iva-save-xlsx')));
    await tester.pumpAndSettle();
    expect(picker.saved.keys.single, 'SHP-001_AI提案インボイス.xlsx');
  });

  testWidgets('from a packing list file: one line per product over its pallets', (tester) async {
    final iv = _FakeInvoice();
    final pk = _FakePacking()
      ..read = (
        pallets: const [PkPallet(no: 1), PkPallet(no: 2)],
        lines: const [
          PkLine(palletNo: 1, code: 'TN-100B', qty: 4),
          PkLine(palletNo: 2, code: 'TN-100B', qty: 2),
          PkLine(palletNo: 2, code: 'TN-200', qty: 40),
        ],
      );
    await pumpPc(tester, const InvoiceAiScreen(), FakeProcurementRepository(), overrides: [
      invoiceAiRepositoryProvider.overrideWithValue(iv),
      packingAiRepositoryProvider.overrideWithValue(pk),
    ]);
    await tester.tap(find.byKey(const ValueKey('iva-new')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('パッキングリストのファイルから'));
    await tester.pumpAndSettle();
    picker.toPick.add(_file('パッキング_SHP.xlsx'));
    await tester.tap(find.byKey(const ValueKey('iva-packing-file')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('iva-propose')));
    await tester.pumpAndSettle();
    final (title, lines, _, _, shipmentId) = iv.proposed.single;
    expect((title, shipmentId), ('パッキング_SHP', null));
    expect([for (final x in lines) (x.code, x.qty, x.pallets)], [('TN-100B', 6.0, '1, 2'), ('TN-200', 40.0, '2')]);
  });

  testWidgets('taken as a person changed it: the differences and what the AI learned shown', (tester) async {
    final iv = _FakeInvoice()
      ..invoiceRead = (
        header: const IvHeader({'currency': 'USD'}),
        lines: const [IvLine(code: 'TN-100B', qty: 6), IvLine(code: 'TN-200', hsCode: '4820.10', qty: 40)],
      );
    await pumpPc(tester, const IvProposalScreen(id: 8), FakeProcurementRepository(),
        overrides: [invoiceAiRepositoryProvider.overrideWithValue(iv)]);
    picker.toPick.add(_file('直したインボイス.xlsx'));
    await tester.tap(find.byKey(const ValueKey('iva-adopt-changed')));
    await tester.pumpAndSettle();
    final (id, adopt, taken, name) = iv.decided.single;
    expect((id, adopt, taken!.header.currency, name), (8, true, 'USD', '直したインボイス.xlsx'));
    expect(find.byKey(const ValueKey('iva-diff')), findsOneWidget);
    expect(find.text('行数 提案2→採用2・同じ1品・違い2件'), findsOneWidget);
    expect(find.text('4820.10'), findsOneWidget);
    expect(find.text('条件を変更'), findsOneWidget);
    expect(find.text('・テスト商事向けはUSD建てにする'), findsOneWidget);
    expect(find.byKey(const ValueKey('iva-adopt')), findsNothing);
  });

  testWidgets('an invoice taken says how many products went into the product knowledge', (tester) async {
    final iv = _FakeInvoice()..current = IvProposal.fromJson(const {'id': 8, 'title': 'SHP-001', 'status': 'adopted', 'knowledge_count': 2});
    await pumpPc(tester, const IvProposalScreen(id: 8), FakeProcurementRepository(),
        overrides: [invoiceAiRepositoryProvider.overrideWithValue(iv)]);
    expect(find.text('商品ナレッジに2品の英語品名・HSコード・原産国を反映しました'), findsOneWidget);
    expect(find.byKey(const ValueKey('iva-adopt')), findsNothing);
  });

  testWidgets('an example is kept from a packing list and its invoice', (tester) async {
    final iv = _FakeInvoice()
      ..invoiceRead = (header: const IvHeader({'currency': 'USD'}), lines: const [IvLine(code: 'TN-100B', descriptionEn: 'Pen', qty: 6)]);
    final pk = _FakePacking()..read = (pallets: const [PkPallet(no: 1)], lines: const [PkLine(palletNo: 1, code: 'TN-100B', qty: 6)]);
    await pumpPc(tester, const InvoiceAiScreen(), FakeProcurementRepository(), overrides: [
      invoiceAiRepositoryProvider.overrideWithValue(iv),
      packingAiRepositoryProvider.overrideWithValue(pk),
    ]);
    await tester.tap(find.byKey(const ValueKey('iva-tab-examples')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('iva-add-example')));
    await tester.pumpAndSettle();
    picker.toPick.addAll([_file('パッキング.xlsx'), _file('インボイス.xlsx')]);
    await tester.tap(find.byKey(const ValueKey('iva-example-packing')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('iva-example-invoice')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('iva-example-save')));
    await tester.pumpAndSettle();
    final (title, source, invoice, packingName, invoiceName) = iv.savedExamples.single;
    expect((title, packingName, invoiceName, source.single.code, invoice.header.currency), ('インボイス.xlsx', 'パッキング.xlsx', 'インボイス.xlsx', 'TN-100B', 'USD'));
    expect(find.text('事例を登録しました（パッキング1行・インボイス1行）'), findsOneWidget);
  });

  testWidgets('the invoice rules (MD) have their own versions', (tester) async {
    final iv = _FakeInvoice();
    await pumpPc(tester, const InvoiceAiScreen(), FakeProcurementRepository(), overrides: [invoiceAiRepositoryProvider.overrideWithValue(iv)]);
    await tester.tap(find.byKey(const ValueKey('iva-tab-rules')));
    await tester.pumpAndSettle();
    expect(find.text('v1'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('iva-rules-md')));
    await tester.pumpAndSettle();
    expect(picker.saved.keys.single, 'invoice_rules_v1.md');
    await tester.tap(find.byKey(const ValueKey('iva-rules-edit')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('iva-rules-text')), '# インボイスの決まり\n\n- 通貨はUSD');
    await tester.tap(find.byKey(const ValueKey('iva-rules-save')));
    await tester.pumpAndSettle();
    expect(find.text('v2'), findsOneWidget);
  });
}
