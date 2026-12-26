import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/masters/data/masters_repository.dart';
import 'package:wms_mobile/features/procurement/domain/line_others.dart';
import 'package:wms_mobile/features/procurement/domain/order.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/procurement/domain/receipt.dart';
import 'package:wms_mobile/features/procurement/presentation/bill_screen.dart';
import 'package:wms_mobile/features/procurement/presentation/case_detail_screen.dart';
import 'package:wms_mobile/features/procurement/presentation/receipt_screen.dart';
import 'package:wms_mobile/features/procurement/presentation/step_screen.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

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
      FilePickerResult([PlatformFile(name: 'nohin.xlsx', size: 3, bytes: Uint8List.fromList([1, 2, 3]))]);
}

// その他の項目 (0329): what a file's rows say beside a step's own columns is
// kept with that step, and can be seen.

PcCase _case() => PcCase.fromJson(const {
      'id': 1, 'case_no': 'PC-000001', 'status': 'confirmed', 'supplier_name': 'テスト通商',
      'lines': [
        {'id': 11, 'line_no': 1, 'product_code': 'ABC-1', 'name': '商品A', 'wished_qty': 100, 'confirmed_qty': 90,
         'extra': {'単位': 'ダース', '色': '青'}},
        {'id': 12, 'line_no': 2, 'product_code': 'ABC-2', 'name': '商品B', 'wished_qty': 5, 'confirmed_qty': 5},
      ],
      'steps': [
        {'id': 1, 'kind': 'inquiry', 'happened_at': '2026-10-01T00:00:00Z',
         'snapshot': [{'line_id': 11, 'wished_qty': 100, 'extra': {'単位': '本'}}, {'line_id': 12, 'wished_qty': 5}]},
        {'id': 2, 'kind': 'answer', 'happened_at': '2026-10-05T00:00:00Z',
         'snapshot': [{'line_id': 11, 'available_qty': 90, 'extra': {'単位': 'ダース', '見積NO': 'Q-1'}}]},
      ],
    });

void main() {
  setUp(() => FilePicker.platform = _Picker());

  test('each step keeps its own; what no step has is said to be from before', () {
    final c = _case();
    final all = pcOthersOf(c, c.lines.first);
    expect([for (final g in all) (g.kind, g.values.toString())], [
      (PcStepKind.inquiry, {'単位': '本'}.toString()),
      (PcStepKind.answer, {'単位': 'ダース', '見積NO': 'Q-1'}.toString()),
      (null, {'色': '青'}.toString()),
    ]);
    expect(pcOthersOf(c, c.lines.last), isEmpty);
  });

  test('a row: its 金額, 入数, 注文日 and 備考 with its other columns', () {
    final x = PcLine.fromJson(const {
      'product_code': 'ABC-1', 'amount': 900.5, 'pack_qty': 12, 'order_date': '2026-10-01', 'note': '分納', 'extra': {'納品書番号': 'N-1'},
    });
    expect(x.others, {'納品書番号': 'N-1', '金額': '900.5', '入数': '12', '注文日': '2026-10-01', '備考': '分納'});
    expect(x.paperOthers.keys, ['納品書番号', '金額', '入数']);
    // The file's own heading is not written over.
    expect(PcLine.fromJson(const {'amount': 5, 'extra': {'金額': '5円'}}).others, {'金額': '5円'});
  });

  testWidgets('a case and an order: a mark on the row that has any, opened by a tap', (tester) async {
    await pumpPc(tester, const CaseDetailScreen(id: 1), FakeProcurementRepository(cases: [_case()]), size: const Size(2400, 1600));
    await tester.pumpAndSettle();
    expect(find.descendant(of: find.byKey(const ValueKey('case-others-12')), matching: find.byType(InkWell)), findsNothing);
    await tester.tap(find.byKey(const ValueKey('case-others-11')));
    await tester.pumpAndSettle();
    final box = find.byType(AlertDialog);
    for (final t in ['見積NO  Q-1', '単位  本', '単位  ダース', '色  青']) {
      expect(find.descendant(of: box, matching: find.text(t, findRichText: true)), findsOneWidget, reason: t);
    }
    expect(find.text('以前に読み取った項目（どのステップかの記録なし）'), findsOneWidget);
  });

  test('an order: every supplier asked, the wish once', () {
    final c = _case();
    PcCase of(int id, String who) => PcCase(id: id, caseNo: 'PC-$id', status: c.status, supplierName: who, lines: c.lines, steps: c.steps);
    final o = PcOrder(id: 1, orderNo: 'OD-000001', cases: [of(1, 'テスト通商'), of(2, 'テスト玩具')], lines: const [
      PcOrderLine(id: 5, lineNo: 1, per: [PcOrderPer(caseId: 1, lineId: 11), PcOrderPer(caseId: 2, lineId: 11)]),
    ]);
    final all = pcOrderOthersOf(o, o.lines.single);
    expect(all.where((g) => g.kind == PcStepKind.inquiry).single.who, isNull);
    expect([for (final g in all) if (g.kind == PcStepKind.answer) g.who], ['テスト通商', 'テスト玩具']);
  });

  testWidgets('a step: what the file says of a row goes with the step, a 欠品 with no count too', (tester) async {
    final repo = FakeProcurementRepository(
      readResult: PcRead.fromJson(const {
        'lines': [
          {'product_code': 'ABC-1', 'delivered_qty': 90, 'amount': 900, 'extra': {'納品書番号': 'N-1'}},
          {'product_code': 'ABC-2', 'delivered_qty': null, 'note': '欠品'},
        ],
      }),
    );
    await pumpPc(
        tester,
        Builder(
            builder: (context) => TextButton(
                onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<bool>(builder: (_) => StepScreen(pcCase: _case(), kind: PcStepKind.delivery))),
                child: const Text('open'))),
        repo,
        size: const Size(1800, 1400));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tapMenu(tester, 'step-read-menu', 'step-read');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.byKey(const ValueKey('row-others-0')));
    await tester.pumpAndSettle();
    expect(find.text('納品書番号  N-1', findRichText: true), findsOneWidget);
    await tester.tap(find.text('閉じる'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('step-save')));
    await tester.pumpAndSettle();
    final sent = [for (final x in repo.steps.single.$3) x.toStepJson(PcStepKind.delivery)];
    expect([for (final x in sent) (x['line_id'], x['delivered_qty'], '${x['file_extra']}')], [
      (11, 90, {'納品書番号': 'N-1', '金額': '900'}.toString()),
      (12, null, {'備考': '欠品'}.toString()),
    ]);
  });

  testWidgets('a delivery note: 備考, other columns and what reading found, seen and kept', (tester) async {
    final repo = FakeProcurementRepository(
      readResult: PcRead.fromJson(const {
        'lines': [
          {'product_code': 'ABC-1', 'delivered_qty': 90, 'amount': 900, 'pack_qty': 10, 'note': '分納', 'extra': {'納品書番号': 'N-1'},
           'content': ['JANの桁が合いません']},
          {'product_code': 'ABC-2', 'delivered_qty': 0, 'note': '欠品'},
          {'product_code': 'ABC-3', 'delivered_qty': 0},
        ],
      }),
    );
    await pumpPc(tester, const ReceiptNewScreen(), repo,
        size: const Size(1400, 1400), overrides: [suppliersProvider.overrideWith((ref) async => const [Named(3, 'テスト通商')])]);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('rv-supplier')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('テスト通商').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('rv-file')));
    await tester.pumpAndSettle();
    expect(find.text('JANの桁が合いません'), findsOneWidget);
    expect(find.text('備考  分納'), findsOneWidget);
    expect(find.text('納品書番号  N-1', findRichText: true), findsNothing);
    await tester.tap(find.text('その他の項目 3'));
    await tester.pumpAndSettle();
    expect(find.text('納品書番号  N-1', findRichText: true), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('rv-save')));
    await tester.pumpAndSettle();
    final lines = [for (final x in repo.savedReceipts.single['lines'] as List) x as Map];
    expect([for (final x in lines) (x['qty'], x['note'])], [(90, '分納'), (0, '欠品')]);
    expect(lines.first['extra'], {'納品書番号': 'N-1', '金額': '900', '入数': '10'});
  });

  testWidgets('a paper kept shows them', (tester) async {
    PcReceipt of(String kind) => PcReceipt.fromJson({
          'id': 7, 'receipt_no': 'RC-000007', 'kind': kind, 'supplier_id': 3, 'supplier_name': 'テスト通商',
          'lines': const [
            {'id': 21, 'product_code': 'ABC-1', 'qty': 90, 'over': 0, 'note': '分納', 'extra': {'納品書番号': 'N-1'}},
          ],
        });
    for (final (kind, screen) in [('delivery', const ReceiptScreen(id: 7) as Widget), ('invoice', const BillScreen(id: 7))]) {
      await pumpPc(tester, screen, FakeProcurementRepository()..receiptDetail = of(kind), size: const Size(1400, 1200));
      await tester.pumpAndSettle();
      expect(find.text('備考  分納'), findsOneWidget, reason: kind);
      await tester.ensureVisible(find.text('その他の項目 1'));
      await tester.tap(find.text('その他の項目 1'));
      await tester.pumpAndSettle();
      expect(find.text('納品書番号  N-1', findRichText: true), findsOneWidget, reason: kind);
      await tester.pumpWidget(const SizedBox());
    }
  });
}
