import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/procurement/domain/order.dart';
import 'package:wms_mobile/l10n/app_localizations.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/procurement/presentation/lines_editor.dart';
import 'package:wms_mobile/features/procurement/presentation/order_detail_screen.dart';
import 'package:wms_mobile/features/procurement/presentation/pc_ui.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';
import '../../support/folds.dart';

// A row read from a file whose JAN and 品番 disagree, settled by a person (0272).
PcEditRow _row() {
  const read = PcLine(productCode: 'J3J2-BL', maker: 'ZEBRA', janCode: '4909999000014', wished: 100);
  return PcEditRow(read, count: 100, fromFile: true, read: read)
    ..rowNo = 31
    ..found = const PcFoundJan(jan: '4909999000021', source: 'web', name: 'サラサ3 青', weightG: 14)
    ..foundCode = const PcFoundCode(code: 'J3J2-WR', name: 'サラサ3 ワインレッド', source: 'web', match: 'different')
    ..checked = true;
}

void main() {
  setUp(openAllFolds);
  test('品番を優先: the JAN found for the 品番 written over the one read, with its name; marked 手動 and kept on the line', () {
    final r = _row();
    expect(r.confirmed, isFalse);
    r.preferCode();
    expect((r.jan.text, r.name.text), ('4909999000021', 'サラサ3 青'));
    expect(r.confirmed, isTrue);
    expect(r.foundCode, isNull);
    final line = r.toLine(PcStepKind.inquiry);
    expect(line.janCode, '4909999000021');
    expect(line.fix?.kind, PcFixKind.code);
    expect(line.toStepJson(PcStepKind.inquiry)['fix'], containsPair('file_jan', '4909999000014'));
    expect(line.toStepJson(PcStepKind.inquiry)['fix'], containsPair('file_code', 'J3J2-BL'));
    // Back to what was read.
    r.undoFix();
    expect((r.jan.text, r.fix, r.foundCode?.code), ('4909999000014', null, 'J3J2-WR'));
  });

  test('JAN を優先: the 品番 found for the JAN taken; typed by hand and confirmed', () {
    final r = _row()..preferJan();
    expect((r.code.text, r.name.text, r.fix?.kind, r.found), ('J3J2-WR', 'サラサ3 ワインレッド', PcFixKind.jan, null));
    final m = _row();
    m.jan.text = '4909999000038';
    m.confirmManual();
    expect((m.fix?.kind, m.fix?.fileJan, m.confirmed), (PcFixKind.manual, '4909999000014', true));
    expect(PcLineFix.fromJson(m.fix!.toJson()), PcLineFix(PcFixKind.manual, fileJan: '4909999000014', fileCode: 'J3J2-BL', at: m.fix!.at));
  });

  testWidgets('この行を直す: 品番を優先 from the row\'s menu, then the row asked of the AI again with its log', (tester) async {
    final repo = FakeProcurementRepository()
      ..strongFound = {'J3J2-BL': const PcFoundJan(jan: '4909999000014', source: 'web', name: 'サラサ3 青')}
      ..strongCodes = {'4909999000014': const PcFoundCode(code: 'J3J2-BL', source: 'web')};
    final rows = [_row()];
    await pumpPc(
        tester,
        Scaffold(
          body: StatefulBuilder(
            builder: (context, set) => PcLinesEditor(
                rows: rows,
                kind: PcStepKind.inquiry,
                onChanged: () => set(() {}),
                onRecheck: (r) => pcRecheckRow(context, repo, rows, r)),
          ),
        ),
        repo,
        size: const Size(1800, 1000));
    await tester.tap(find.byKey(const ValueKey('row-fix-0')));
    await tester.pumpAndSettle();
    expect(find.text('品番を優先（JAN を 4909999000021 に書き換え）'), findsOneWidget);
    expect(find.text('JAN を優先（品番を J3J2-WR に書き換え）'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('fix-code-0')));
    await tester.pumpAndSettle();
    expect(rows[0].jan.text, '4909999000021');
    expect(find.byKey(const ValueKey('fix-mark-0')), findsOneWidget);
    expect(find.text('手動'), findsOneWidget);

    // Back, and asked of the AI again: the window shows what it does, and stays to be read.
    await tester.tap(find.byKey(const ValueKey('row-fix-0')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('fix-undo-0')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('row-fix-0')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('fix-ai-0')));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byKey(const ValueKey('ai-work-log')), findsOneWidget);
    expect(find.textContaining('行 31（品番 J3J2-BL・JAN 4909999000014）を調べ直します'), findsOneWidget);
    expect(find.textContaining('品番から JAN 4909999000014 が見つかりました'), findsOneWidget);
    expect(find.textContaining('JAN から品番 J3J2-BL が見つかりました'), findsOneWidget);
    expect(find.textContaining('品番と JAN が合っています'), findsOneWidget);
    expect(repo.strongFindRounds.single, ['J3J2-BL']);
    await tester.tap(find.byKey(const ValueKey('ai-work-close')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('ai-work-log')), findsNothing);
    expect((rows[0].confirmed, rows[0].warning), (true, null));
  });

  testWidgets('the order keeps the mark: 手動 beside the JAN, what was read in its tooltip', (tester) async {
    final repo = FakeProcurementRepository(orderList: [
      const PcOrder(id: 1, orderNo: 'OD-000001', lines: [
        PcOrderLine(id: 5, lineNo: 1, janCode: '4909999000021', productCode: 'J3J2-BL', janFound: '4909999000021',
            fix: PcLineFix(PcFixKind.code, fileJan: '4909999000014', fileCode: 'J3J2-BL')),
      ]),
    ]);
    await pumpPc(tester, const OrderDetailScreen(id: 1), repo, size: const Size(1800, 1400));
    await orderTab(tester, 'products');
    expect(find.byKey(const ValueKey('order-fix-5')), findsOneWidget);
    expect(pcFixText(lookupAppLocalizations(const Locale('ja')), const PcLineFix(PcFixKind.code, fileJan: '4909999000014', fileCode: 'J3J2-BL')),
        '手動で更新: 品番を優先\n読み取った値: JAN 4909999000014・品番 J3J2-BL');
  });

  testWidgets('a row with no 品番 (the file had only a wholesaler\'s code) takes the 品番 its JAN belongs to, and is not asked of the stronger AI', (tester) async {
    final repo = FakeProcurementRepository()
      ..codes = {'4909999000014': const PcFoundCode(code: 'J3J2-BK', name: 'サラサ3 黒', source: 'knowledge')};
    const read = PcLine(janCode: '4909999000014', wished: 100, extra: {'商品コード': '550721'});
    final rows = [PcEditRow(read, count: 100, fromFile: true, read: read)..rowNo = 3];
    await pumpPc(
        tester,
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
                key: const ValueKey('go'), onPressed: () => pcVerifyWithProgress(context, repo, rows), child: const Text('go')),
          ),
        ),
        repo);
    await tester.tap(find.byKey(const ValueKey('go')));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    final r = rows.single;
    expect((r.code.text, r.filled['code'], r.confirmed), ('J3J2-BK', 'ナレッジ', true));
    expect(repo.findRounds, isEmpty);
    expect(repo.strongFindRounds, isEmpty);
    expect(repo.strongCodeRounds, isEmpty);
    expect(r.toLine(PcStepKind.inquiry).extra, {'商品コード': '550721'});
  });
}
