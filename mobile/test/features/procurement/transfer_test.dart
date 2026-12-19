import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/catalog/data/pdf_text.dart';
import 'package:wms_mobile/features/procurement/domain/receipt.dart';
import 'package:wms_mobile/features/procurement/domain/transfer.dart';
import 'package:wms_mobile/features/procurement/presentation/bill_screen.dart';
import 'package:wms_mobile/features/procurement/presentation/transfer_read.dart';

class _Reader implements PdfTextReader {
  _Reader(this.runs);

  final List<List<Object>> runs;
  bool closed = false;

  @override
  Future<int> open(Uint8List bytes) async => 1;

  @override
  Future<List<List<Object>>> page(int n) async => runs;

  @override
  Future<PdfTextPage?> boxes(int n) async => null;

  @override
  Future<String> sha256(Uint8List bytes) async => '';

  @override
  Future<void> close() async => closed = true;
}

// A bank's transfer slip, as its text reads (the values made up).
const _slip = '''
作成日時：2026/11/25 17:47
振込受付書
出金口座 普通 1234567 テスト商事株式会社
お受取人 テスト銀行 本店 当座 7654321
種類 振込・振替
件数 1件
指定日 2026/11/25
振込金額 8,557,453円
振込手数料（税込） 99円
合計出金額 8,557,552円
受付日時 2026/11/25 17:46
''';

void main() {
  test('a transfer slip: the amount sent, not the fee nor the total taken; the day it was set for', () {
    final t = pcTransferFromText(_slip);
    expect((t.amount, t.day), (8557453.0, DateTime(2026, 11, 25)));
    // The value on the line under its label; full-width digits; the day taken in when no other.
    final u = pcTransferFromText('お振込金額\n￥１，２３４，５００\n受付日時 2026年12月1日 10:00');
    expect((u.amount, u.day), (1234500.0, DateTime(2026, 12, 1)));
    final none = pcTransferFromText('合計出金額 1,000円');
    expect((none.amount, none.day), (null, null));
  });

  test('a PDF page\'s runs put back into lines; read without the AI', () async {
    final lines = pcTextLines(const [
      [200.0, 100.2, 40.0, '8,557,453円'],
      [50.0, 100.0, 40.0, '振込金額'],
      [50.0, 80.0, 40.0, '指定日'],
      [200.0, 80.0, 40.0, '2026/11/25'],
    ]);
    expect(lines, ['指定日 2026/11/25', '振込金額 8,557,453円']);
    final reader = _Reader(const [
      [50.0, 80.0, 40.0, '指定日'],
      [200.0, 80.0, 40.0, '2026/11/25'],
      [50.0, 100.0, 40.0, '振込金額'],
      [200.0, 100.0, 40.0, '8,557,453円'],
      [50.0, 120.0, 40.0, '合計出金額'],
      [200.0, 120.0, 40.0, '8,557,552円'],
    ]);
    final got = await pcTransferFromPdf(Uint8List(3), reader: reader);
    expect((got?.amount, got?.day, reader.closed), (8557453.0, DateTime(2026, 11, 25), true));
    expect(await pcTransferFromPdf(Uint8List(3), reader: _Reader(const [])), isNull);
  });

  test('lines with a price add up; those with none are counted, a free one is priced', () {
    expect(pcLinesValue(const [(10, 100.0), (15, 0.0), (5, null), (0, null)]), (value: 1000.0, unpriced: 1));
    expect(pcLinesValue(const [(5, null)]), (value: null, unpriced: 1));
  });

  test('the other bills one transfer paid: those adding up to the rest, the fewest', () {
    expect(pcBillsAddingUp(3417073, const [(1, 1000), (2, 3417073), (3, 3416073)]), [2]);
    expect(pcBillsAddingUp(3000, const [(1, 1000), (2, 2000), (3, 500)]), [1, 2]);
    expect(pcBillsAddingUp(999999, const [(1, 1000)]), isEmpty);
  });
}
