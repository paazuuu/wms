import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/core/export/xlsx.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/procurement/presentation/lines_editor.dart';
import 'package:wms_mobile/features/procurement/presentation/order_fill.dart';
import 'package:wms_mobile/features/procurement/presentation/order_new_screen.dart';
import 'package:wms_mobile/l10n/app_localizations_ja.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

class _Picker extends FilePicker {
  final saved = <String, Uint8List>{};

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
}

const _hb = PcCodeHit(
    code: 'TN-100B', jan: '4909999000014', maker: 'テスト文具', source: 'catalog', catalog: 'テスト文具総合カタログ2026', page: '12',
    snippet: '品番TN-100B JAN4909999000014', score: 80);

PcEditRow _row(String code, {String jan = '', String name = '', String maker = ''}) {
  final x = PcLine(productCode: code, janCode: jan.isEmpty ? null : jan, name: name.isEmpty ? null : name, maker: maker.isEmpty ? null : maker);
  return PcEditRow(x, count: 2, fromFile: true, read: x);
}

void main() {
  final l = AppLocalizationsJa();
  final picker = _Picker();
  setUpAll(() => FilePicker.platform = picker);

  test('only what is empty is filled, each with where it came from', () async {
    final repo = FakeProcurementRepository()
      ..codeKnown = {
        '4909999000014': const PcCodeHit(jan: '4909999000014', maker: 'テスト文具', name: 'テストペン 黒', source: 'library'),
        'TN-200': const PcCodeHit(jan: '4909999000021', maker: '別メーカー', name: 'ノート', source: 'history'),
      };
    final a = _row('TN-100B')..found = const PcFoundJan(jan: '4909999000014', source: 'catalog');
    final b = _row('TN-200', maker: 'テスト文具');
    final c = _row('TN-300')..found = const PcFoundJan(jan: '4909999000038', source: 'web', name: 'テスト消しゴム');
    final n = await pcFillMissing(repo, [a, b, c], l);
    expect([a.jan.text, a.maker.text, a.name.text], ['4909999000014', 'テスト文具', 'テストペン 黒']);
    expect(a.filled['jan'], 'メーカーカタログ');
    expect(a.filled['name'], '商品マスター');
    expect([b.jan.text, b.maker.text, b.name.text], ['4909999000021', 'テスト文具', 'ノート']); // its maker kept
    expect(b.filled.containsKey('maker'), isFalse);
    expect([c.jan.text, c.name.text], ['4909999000038', 'テスト消しゴム']);
    expect((n.jan, n.maker, n.name, n.rows), (3, 1, 3, 3));
  });

  test('the wish list completed: the empty JAN column filled; nothing else added (the name is kept behind)', () {
    final original = buildXlsxBook([
      const XlsxSheet(name: '発注', headers: ['品番', 'JAN', '数量'], rows: [
        ['TN-100B', '', 2],
        ['TN-200', '4909999000021', 5],
      ]),
    ]);
    final a = _row('TN-100B');
    pcFillRow(a, jan: '4909999000014', name: 'テストペン 黒', from: 'カタログ');
    final b = _row('TN-200', jan: '4909999000021');
    final out = readXlsx(pcCompleteWishXlsx(l, original, [a, b]));
    expect(out[0], ['品番', 'JAN', '数量']);
    expect(out[1], ['TN-100B', '4909999000014', '2']);
    expect(out[2].take(3).toList(), ['TN-200', '4909999000021', '5']);
    expect(out[2].length, 3); // nothing filled there
  });

  test('a sheet of our own for a CSV or typed rows, with what was filled', () {
    final a = _row('TN-100B');
    pcFillRow(a, jan: '4909999000014', maker: 'テスト文具', from: 'カタログ');
    final bytes = pcWishListXlsx(l, [a], classCode: 'AB12', orderedOn: DateTime(2026, 11, 27), supplier: '新東光');
    final out = readXlsx(bytes);
    // 発注日 and 仕入先 above the table (0270), then the order sheet's own columns.
    expect(out[0], ['作成日', '2026/11/27']);
    expect(out[1], ['仕入先', '新東光']);
    final head = out.indexWhere((r) => r.isNotEmpty && r.first == '注番');
    expect(out[head], ['注番', 'メーカー', '品番', 'ジャパンコード', '発注数量']);
    expect(out[head + 1], ['AB12', 'テスト文具', 'TN-100B', '4909999000014', '2']);
    // …and read back from there.
    final got = pcSheetHead(bytes);
    expect((got.orderedOn, got.supplier), (DateTime(2026, 11, 27), '新東光'));
  });

  test('a day written many ways', () {
    expect(pcParseDay('2026/11/27'), DateTime(2026, 11, 27));
    expect(pcParseDay('2026-11-7'), DateTime(2026, 11, 7));
    expect(pcParseDay('2026年11月27日'), DateTime(2026, 11, 27));
    expect(pcParseDay('20261127'), DateTime(2026, 11, 27));
    expect(pcParseDay('46353'), DateTime(2026, 11, 27));
    expect(pcParseDay('2026/02/30'), isNull);
    expect(pcParseDay('いつか'), isNull);
  });

  testWidgets('a 品番 typed in part shows candidates; the one picked becomes a line, filled', (tester) async {
    final repo = FakeProcurementRepository()
      ..codeHits = [_hb, const PcCodeHit(code: 'TN-100R', jan: '4909999000021', maker: 'テスト文具', source: 'catalog')]
      ..codeKnown = {'4909999000014': const PcCodeHit(name: 'テストペン 黒', source: 'library')};
    await pumpPc(tester, const OrderNewScreen(), repo, size: const Size(1500, 1400));
    await tester.enterText(find.byKey(const ValueKey('code-search')), 'tn100');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text('TN-100B  ·  テスト文具'), findsOneWidget);
    expect(find.textContaining('テスト文具総合カタログ2026 p.12'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('code-hit-add-0')));
    await tester.pumpAndSettle();
    final jan = tester.widget<TextField>(find.byKey(const ValueKey('pc-jan-0')));
    expect(jan.controller!.text, '4909999000014');
    expect(jan.decoration!.filled, isTrue);
    expect(tester.widget<TextField>(find.byKey(const ValueKey('pc-name-0'))).controller!.text, 'テストペン 黒');

    // The completed list, as a sheet of our own (no Excel came).
    await tester.tap(find.byKey(const ValueKey('order-save-completed')));
    await tester.pumpAndSettle();
    final saved = picker.saved.entries.last;
    expect(saved.key, endsWith('_補充済み.xlsx'));
    final rows = readXlsx(saved.value);
    final head = rows.indexWhere((r) => r.isNotEmpty && r.first == '注番');
    expect(rows[head + 1].sublist(1, 4), ['テスト文具', 'TN-100B', '4909999000014']);
  });

  testWidgets('足りない項目を補充 looks typed rows up and fills them', (tester) async {
    final repo = FakeProcurementRepository()
      ..found = {'TN-300': const PcFoundJan(jan: '4909999000038', source: 'web', name: 'テスト消しゴム')};
    await pumpPc(tester, const OrderNewScreen(), repo, size: const Size(1500, 1400));
    await tester.tap(find.byKey(const ValueKey('order-add-row')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('pc-code-0')), 'TN-300');
    await tester.tap(find.byKey(const ValueKey('order-fill')));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(find.byKey(const ValueKey('pc-jan-0'))).controller!.text, '4909999000038');
    expect(tester.widget<TextField>(find.byKey(const ValueKey('pc-name-0'))).controller!.text, 'テスト消しゴム');
    expect(find.text('補充しました: JAN 1件・メーカー 0件・品名 1件'), findsOneWidget);
  });
}
