import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/procurement/presentation/step_screen.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

// One product on several rows of a file: each row goes to its own line of the
// order, and none is written over another.

class _Picker extends FilePicker {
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
      FilePickerResult([PlatformFile(name: 'kaitou.xlsx', size: 3, bytes: Uint8List.fromList([1, 2, 3]))]);
}

PcLine _l(int id, int asked, {String code = 'ABC-1', String? cls}) => PcLine(id: id, lineNo: id, productCode: code, classCode: cls, wished: asked);
PcLine _r(int? n, {String code = 'ABC1', String? cls}) => PcLine(productCode: code, classCode: cls, availableQty: n);

List<(int, PcPlaceHow)?> _place(List<PcLine> lines, List<PcLine> rows, {List<int?> known = const []}) => [
      for (final p in pcPlaceRows(lines, rows, counts: [for (final r in rows) r.availableQty], asked: (l) => l.wished, known: known))
        p == null ? null : (p.lineId, p.how),
    ];

void main() {
  const own = PcPlaceHow.own, added = PcPlaceHow.added, held = PcPlaceHow.held;

  test('two rows of one product go to its two lines, in the order of the file', () {
    expect(_place([_l(1, 4000), _l(2, 900)], [_r(4000), _r(900)]), [(1, own), (2, own)]);
    // Fewer than asked: still the first is the first.
    expect(_place([_l(1, 4000), _l(2, 900)], [_r(900), _r(900)]), [(1, own), (2, own)]);
    // In the other order: by the count asked.
    expect(_place([_l(1, 4000), _l(2, 900)], [_r(900), _r(4000)]), [(2, own), (1, own)]);
  });

  test('the 識別コード says which', () {
    expect(_place([_l(1, 100, cls: 'BL'), _l(2, 100, cls: 'HL')], [_r(100, cls: 'HL'), _r(100, cls: 'BL')]), [(2, own), (1, own)]);
  });

  test('what the reading knew is taken once', () {
    expect(_place([_l(1, 100), _l(2, 50)], [_r(50), _r(20)], known: [1, 1]), [(1, own), (2, own)]);
  });

  test('more rows than lines: added while within what is asked, else held', () {
    expect(_place([_l(1, 100)], [_r(60), _r(40)]), [(1, own), (1, added)]);
    expect(_place([_l(1, 100)], [_r(100), _r(40)]), [(1, own), (1, held)]);
    expect(_place([_l(1, 100)], [_r(10), _r(1, code: 'ZZZ')]), [(1, own), null]);
  });

  Future<FakeProcurementRepository> answer(WidgetTester t, List<PcLine> lines, List<Map<String, dynamic>> rows) async {
    FilePicker.platform = _Picker();
    final repo = FakeProcurementRepository(readResult: PcRead.fromJson({'lines': rows}));
    final c = PcCase(id: 1, caseNo: 'PC-000001', status: PcStatus.inquiry, supplierName: 'テスト通商', lines: lines);
    await pumpPc(
        t,
        Builder(
            builder: (cx) => TextButton(
                onPressed: () => Navigator.of(cx).push(MaterialPageRoute<bool>(builder: (_) => StepScreen(pcCase: c, kind: PcStepKind.answer))),
                child: const Text('open'))),
        repo,
        size: const Size(1600, 1400));
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    await tapMenu(t, 'step-read-menu', 'step-read');
    await t.pumpAndSettle();
    return repo;
  }

  testWidgets('an answer with the product twice fills both lines', (t) async {
    final repo = await answer(t, [_l(1, 4000), _l(2, 900)], [
      {'product_code': 'ABC1', 'available_qty': 4000, 'extra': {'見積NO': 'Q-1'}, 'row_no': 2},
      {'product_code': 'ABC1', 'available_qty': 900, 'extra': {'見積NO': 'Q-2'}, 'row_no': 3},
    ]);
    expect(find.textContaining('同じ商品の行'), findsNothing);
    await t.tap(find.byKey(const ValueKey('step-save')).first);
    await t.pumpAndSettle();
    final sent = [for (final x in repo.steps.single.$3) x.toStepJson(PcStepKind.answer)];
    expect([for (final s in sent) (s['line_id'], s['available_qty'])], [(1, 4000), (2, 900)]);
    expect([for (final s in sent) (s['file_extra'] as Map)['見積NO']], ['Q-1', 'Q-2']);
  });

  testWidgets('a row past the order is not put in, and is said in red', (t) async {
    final repo = await answer(t, [_l(1, 100)], [
      {'product_code': 'ABC1', 'available_qty': 100, 'row_no': 2},
      {'product_code': 'ABC1', 'available_qty': 40, 'row_no': 9},
    ]);
    expect(find.textContaining('同じ商品の行が余っています 1 行'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('step-save')).first);
    await t.pumpAndSettle();
    expect(repo.steps.single.$3.single.availableQty, 100);
  });
}
