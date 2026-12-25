import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/core/export/xlsx.dart';
import 'package:wms_mobile/features/ai_harness/domain/ai_harness.dart';
import 'package:wms_mobile/features/procurement/data/file_rows.dart';
import 'package:wms_mobile/features/procurement/domain/inbox.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/procurement/presentation/inbox_screen.dart' show pcFirstWords;
import 'package:wms_mobile/features/procurement/presentation/pc_file_read.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

// Which sheet of a workbook is read, and what a paper is by its columns
// (0328). The goods and names here are made up.

XlsxSheetRows _s(String name, List<List<String>> rows) => (name: name, rows: rows);
const _order = [
  ['No.', '品番', 'ジャパンコード', '発注数量'],
  ['1', 'AB-1', '4900000000016', '10'],
];
const _answer = [
  ['見積NO', '品番', 'JANコード', '数量', '見積単価'],
  ['1', 'AB-1', '4900000000016', '10', '339.2'],
];
const _pl = [
  ['箱番号', '数量', 'サイズ', '重量（kg）'],
  ['S1', '100', '30*20*10', '5'],
];
const _inv = [
  ['Invoice'],
  ['型番', '数量', '単価', '金額（円）'],
  ['AB-1', '100', '70', '7000'],
];

void main() {
  test('the sheet read is the one that holds what is wanted, not the first by its place', () {
    expect(pickSheet([_s('使い方', const []), _s('請求書', _inv)]), 1);
    expect(pickSheet([_s('使い方', const [['品番を書いてください', '数量']]), _s('請求書', _inv)]), 1);
    // The supplier's workbook: our own list, their working sheet, what they hand in.
    expect(pickSheet([_s('原本', _order), _s('入力用', _answer), _s('1009提出用', _answer)]), 2);
    expect(pickSheet([_s('原本', _order), _s('入力用', _answer), _s('テスト工業', _answer)], active: 1), 1);
    // A PL and its invoice in one book: by what is wanted.
    final book = [_s('INV', _inv), _s('収件', _pl)];
    expect(pickSheet(book, want: SheetWant.packing), 1);
    expect(pickSheet(book, want: SheetWant.invoice, active: 1), 0);
    expect(pickSheet([_s('Sheet1', const [])]), -1);
  });

  test('a workbook: its rows keep their numbers, the sheet named is read, nothing of an empty one', () {
    final bytes = buildXlsxBook([
      const XlsxSheet(name: '使い方', headers: [''], rows: []),
      const XlsxSheet(name: '一月', headers: ['品番', '数量'], rows: [['AB-1', 1]]),
      const XlsxSheet(name: '二月', headers: ['品番', '数量'], rows: [['AB-2', 2]]),
    ]);
    expect(readSheetRows('a.xlsx', bytes)![1].first, 'AB-1');
    expect(readSheetRows('a.xlsx', bytes, sheet: '二月')![1].first, 'AB-2');
    expect(readBook('a.xlsx', bytes)!.sheets.map((s) => s.name), ['一月', '二月']);
    expect(readBook('a.csv', bytes), isNull);
  });

  test('what a paper is, by its columns alone', () {
    String t(List<List<String>> rows) => rows.map((r) => r.join(' ')).join('\n');
    expect(pcInboxKindOfText(t(_order)), PcInboxKind.order);
    expect(pcInboxKindOfText(t(_answer)), PcInboxKind.answer);
    expect(pcInboxKindOfText('メーカー 品番 JANコード 注文数 CT数 在庫\nテスト玩具 A1 4900000000016 36 1 ×'), PcInboxKind.answer);
    expect(pcInboxKindOfText('注番 品番 発注数量 納品数量 備考'), PcInboxKind.answer);
    expect(pcInboxKindOfText('売上日 売上NO 商品 JANコード 売上数'), PcInboxKind.delivery);
    expect(pcInboxKindOfText('伝票番号 品番 数量 注文日'), PcInboxKind.delivery);
    expect(pcInboxKindOfText(t(_pl)), PcInboxKind.packing);
    expect(pcInboxKindOfText('<SEA/EXP> 1/3 代表統番 申告種別 区分 あて先税関'), PcInboxKind.permit);
  });

  test('a PL and its INV in one workbook is a PL', () async {
    final bytes = buildXlsxBook([
      XlsxSheet(name: 'INV', headers: _inv[1], rows: _inv.sublist(2)),
      XlsxSheet(name: '収件', headers: _pl.first, rows: _pl.sublist(1)),
    ]);
    expect(pcInboxKindOfText(await pcFirstWords('a.xlsx', bytes)), PcInboxKind.packing);
  });

  testWidgets('after a reading: what to look at, and another sheet to read instead', (tester) async {
    final asked = <String?>[];
    final repo = _Repo(asked);
    final bytes = buildXlsxBook([
      const XlsxSheet(name: '一月', headers: ['品番', '数量'], rows: [['AB-1', 1]]),
      const XlsxSheet(name: '二月', headers: ['品番', '数量'], rows: [['AB-2', 2]]),
    ]);
    PcPicked? got;
    await pumpPc(
        tester,
        Consumer(
          builder: (context, ref, _) => TextButton(
            onPressed: () async => got = await pcReadBytes(context, ref, PcStepKind.delivery, 'a.xlsx', bytes),
            child: const Text('read'),
          ),
        ),
        repo);
    await tester.tap(find.text('read'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('read-notes')), findsOneWidget);
    expect(find.text('合計が違います'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('read-sheet')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('二月').last);
    await tester.pumpAndSettle();
    expect(asked, ['一月', '二月']);
    expect(got, isNull); // still to be looked at
    await tester.tap(find.byKey(const ValueKey('read-notes-ok')));
    await tester.pumpAndSettle();
    expect(got, isNotNull);
  });
}

class _Repo extends FakeProcurementRepository {
  _Repo(this.asked)
      : super(readResult: const PcRead(harness: AiHarnessInfo(problems: [(severity: 'warn', message: '合計が違います')])));

  final List<String?> asked;

  @override
  read(kind, fileName, bytes, {expect = const [], job, sheet}) {
    asked.add(sheet);
    return super.read(kind, fileName, bytes, expect: expect, job: job, sheet: sheet);
  }
}
