import 'dart:convert';
import 'dart:io' show ZLibEncoder;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/catalog/data/pdf_text.dart';
import 'package:wms_mobile/features/procurement/data/double_pay_pdf.dart';
import 'package:wms_mobile/features/procurement/domain/double_pay.dart';
import 'package:wms_mobile/features/procurement/domain/receipt.dart';
import 'package:wms_mobile/l10n/app_localizations_ja.dart';

// 二重払い (0298): a supplier's bill carried one already paid; the next was
// paid in full. Synthetic: テスト商事, ¥2,200 paid twice.

Map<String, dynamic> _brief(int id, String day, double amount,
        {double? carry, double? prev, double? received, String? paidOn, double? paid, String? file, String? payFile, String? role, List<Object>? marks}) =>
    {
      'id': id,
      'receipt_no': 'RC-00000$id',
      'supplier_name': 'テスト商事',
      'doc_date': day,
      'amount': amount,
      'carry_over': carry,
      'prev_amount': prev,
      'received': received,
      'paid_on': paidOn,
      'paid_amount': paid,
      'file_name': file,
      'storage_path': file == null ? null : 'w/$file',
      'payment_file_name': payFile,
      'payment_path': payFile == null ? null : 'w/$payFile',
      'marks': marks,
      'role': role,
    };

PcDoublePay _twice({bool refunded = true}) => PcDoublePay.fromJson({
      'state': refunded ? 'refunded' : 'twice',
      'supplier_id': 44,
      'supplier_name': 'テスト商事',
      'amount': 2200,
      'to_pay': 1100,
      'refunded': refunded ? 2200 : 0,
      'first': _brief(1, '2026-11-02', 2200,
          paidOn: '2026-11-02', paid: 2200, file: '20261102_2,200_テスト商事_仕入_請求書.pdf', payFile: '20261102_2,200_テスト商事_振込受付書.pdf'),
      'second': _brief(2, '2026-11-06', 3300,
          carry: 2200, prev: 2200, received: 0, paidOn: '2026-11-06', paid: 3300, file: '20261106_3,300_テスト商事_仕入_請求書.pdf',
          payFile: '20261106_3,300_テスト商事_振込受付書.pdf',
          marks: [
            {'field': 'carry_over', 'page': 1, 'box': [398, 235, 515, 295], 'value': 2200},
            {'field': 'received', 'page': 1, 'box': [168, 235, 285, 295], 'value': 0},
            {'field': 'amount', 'page': 1, 'box': [818, 232, 932, 296], 'value': 3300},
            {'field': 'doc_date', 'page': 2, 'box': [425, 108, 585, 145]},
          ]),
      'after': [
        _brief(3, '2026-11-07', -2200, carry: -2200, prev: 3300, received: 5500, file: '20261107_-2,200_テスト商事_返金_請求書.pdf', role: 'over',
            marks: [
              {'field': 'payment', 'page': 1, 'box': [45, 371, 945, 390], 'value': 3300},
              {'field': 'payment', 'page': 1, 'box': [45, 391, 945, 409], 'value': 2200},
              {'field': 'memo', 'page': 1, 'box': [850, 368, 945, 390], 'value': 3300, 'note': '11月6日入金分'},
              {'field': 'memo', 'page': 1, 'box': [850, 391, 945, 409], 'value': 2200, 'note': '11月2日入金分'},
            ]),
        if (refunded) _brief(4, '2026-11-09', 0, prev: -2200, received: -2200, file: '20261109_0_テスト商事_返金_請求書.png', role: 'refund'),
      ],
    });

/// A bank slip's first page: labels on the left, what they say to the right.
PdfTextPage _slip(String amount) => PdfTextPage(595, 842, [
      const PdfTextBox(109, 237, 41, 10, 'お受取人'),
      const PdfTextBox(220, 227, 58, 10, 'テスト銀行'),
      const PdfTextBox(220, 237, 40, 10, '当座 1234567'),
      const PdfTextBox(220, 248, 68, 10, 'テストショウジ'),
      const PdfTextBox(114, 340, 31, 10, '指定日'),
      const PdfTextBox(220, 340, 58, 10, '2026/11/02'),
      const PdfTextBox(109, 371, 41, 10, '振込金額'),
      PdfTextBox(220, 371, 56, 10, '$amount円'),
      const PdfTextBox(83, 402, 94, 10, '振込手数料（税込）'),
      const PdfTextBox(220, 402, 22, 10, '99円'),
      const PdfTextBox(109, 586, 41, 10, '手続状況'),
      const PdfTextBox(220, 586, 29, 10, '手続済'),
    ]);

/// A plain PNG of [w]×[h] (one colour), to stand for a paper's page.
Uint8List _png(int w, int h) {
  final crcTable = List<int>.generate(256, (n) {
    var c = n;
    for (var k = 0; k < 8; k++) {
      c = (c & 1) != 0 ? 0xEDB88320 ^ (c >> 1) : c >> 1;
    }
    return c;
  });
  int crc(List<int> b) {
    var c = 0xFFFFFFFF;
    for (final x in b) {
      c = crcTable[(c ^ x) & 0xFF] ^ (c >> 8);
    }
    return c ^ 0xFFFFFFFF;
  }

  List<int> u32(int v) => [(v >> 24) & 0xFF, (v >> 16) & 0xFF, (v >> 8) & 0xFF, v & 0xFF];
  List<int> chunk(String type, List<int> data) {
    final td = [...ascii.encode(type), ...data];
    return [...u32(data.length), ...td, ...u32(crc(td))];
  }

  final raw = <int>[];
  for (var y = 0; y < h; y++) {
    raw.add(0);
    for (var x = 0; x < w; x++) {
      raw.addAll([240, 244, 250]);
    }
  }
  return Uint8List.fromList([
    0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A,
    ...chunk('IHDR', [...u32(w), ...u32(h), 8, 2, 0, 0, 0]),
    ...chunk('IDAT', ZLibEncoder().convert(raw)),
    ...chunk('IEND', const []),
  ]);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a bill paid twice read: its bills, its papers in order, what each box is drawn in', () {
    final d = _twice();
    expect(d.state, PcDoublePayState.refunded);
    expect([d.amount, d.toPay, d.refunded], [2200, 1100, 2200]);
    expect([d.first.id, d.second.id, for (final a in d.after) a.id], [1, 2, 3, 4]);
    expect([d.involves(3), d.involves(9)], [true, false]);
    expect(d.refund?.id, 4);
    expect(d.second.goods, 1100);
    expect(d.second.marks.length, 4);
    expect(d.papers.map((p) => p.role), [
      PcPaperRole.firstBill, PcPaperRole.firstPayment, PcPaperRole.secondBill, PcPaperRole.secondPayment, PcPaperRole.over, PcPaperRole.refund,
    ]);
    final second = d.papers[2], over = d.papers[4];
    expect(d.papers[1].path, 'w/20261102_2,200_テスト商事_振込受付書.pdf');
    expect(d.papers[1].amount, 2200);
    expect([second.inkOf('carry_over', d), second.inkOf('purchase', d), second.inkOf('doc_date', d)], [PcInk.red, PcInk.blue, PcInk.yellow]);
    // On the supplier's paper, the payment made twice is red; the other blue.
    expect([over.inkOf('payment', d, value: 2200), over.inkOf('payment', d, value: 3300)], [PcInk.red, PcInk.blue]);
    expect(d.papers[0].values, {'amount': 2200});
    expect(second.values, {'amount': 3300, 'prev_amount': 2200, 'received': 0, 'carry_over': 2200});
    expect(PcMark.listOf([
      {'field': 'amount', 'box': [1, 2, 3, 4]},
      {'field': 'amount', 'box': [5, 5, 5, 9]},
      {'field': 'tax', 'box': [1, 2]},
      'x',
    ]), [const PcMark(field: 'amount', box: [1, 2, 3, 4])]);
  });

  test("the supplier's handwritten notes: the day each names, the payment it is, its colour", () {
    final d = _twice();
    final over = d.papers[4];
    const m = PcMark(field: 'memo', box: [1, 1, 2, 2], note: '11月2日入金分');
    expect(m.noteDay(DateTime(2026, 11, 7)), DateTime(2026, 11, 2));
    // A month after the paper's: the year before.
    expect(const PcMark(field: 'memo', box: [1, 1, 2, 2], note: '12/28 入金').noteDay(DateTime(2027, 1, 5)), DateTime(2026, 12, 28));
    expect(const PcMark(field: 'memo', box: [1, 1, 2, 2], note: '２０２６／１１／０６ 入金').noteDay(null), DateTime(2026, 11, 6));
    expect([const PcMark(field: 'memo', box: [1, 1, 2, 2], note: '済').noteDay(null), const PcMark(field: 'memo', box: [1, 1, 2, 2]).noteDay(null)],
        [null, null]);
    expect(const PcMark(field: 'memo', box: [1, 1, 2, 2], note: '2月30日').noteDay(DateTime(2026, 3, 1)), isNull);
    expect([d.paymentOf(day: DateTime(2026, 11, 2)), d.paymentOf(day: DateTime(2026, 11, 6)), d.paymentOf(day: DateTime(2026, 11, 3))], [1, 2, null]);
    expect([d.paymentOf(value: 2200), d.paymentOf(value: 3300), d.paymentOf(value: 10)], [1, 2, null]);
    // The day names it, whatever the amount beside.
    expect(over.inkOf('memo', d, value: 3300, day: DateTime(2026, 11, 2)), PcInk.red);
    expect([over.inkOf('memo', d, day: DateTime(2026, 11, 6)), over.inkOf('memo', d)], [PcInk.blue, PcInk.blue]);
    expect(over.inkOf('payment', d, value: 3300, day: DateTime(2026, 11, 2)), PcInk.red);
    expect(d.notes.map((n) => (n.note, n.amount, n.payment, n.paper.id)), [('11月6日入金分', 3300.0, 2, 3), ('11月2日入金分', 2200.0, 1, 3)]);
    final back = PcMark.listOf([m.toJson()]).single;
    expect([back.note, back], ['11月2日入金分', m]);
  });

  test('what is to pay: a bill without the 繰越 already paid; a bill of what was paid too much is not unpaid', () {
    final b = PcReceipt.fromJson(const {'id': 2, 'kind': 'invoice', 'amount': 3300, 'carry_over': 2200, 'carry_paid': 2200});
    expect([b.due, b.unpaid], [1100, true]);
    final paid = PcReceipt.fromJson(const {'id': 2, 'kind': 'invoice', 'amount': 3300, 'carry_paid': 2200, 'paid_on': '2026-11-06', 'paid_amount': 1100});
    expect(paid.unpaid, isFalse);
    expect(PcReceipt.fromJson(const {'id': 3, 'kind': 'invoice', 'amount': -2200}).unpaid, isFalse);
    expect(PcReceipt.fromJson(const {'id': 4, 'kind': 'invoice', 'amount': 0}).unpaid, isFalse);
    expect(PcReceipt.fromJson(const {'id': 5, 'kind': 'invoice', 'amount': 2200}).unpaid, isTrue);
  });

  test("a slip's own text: each label's row boxed, the payee's lines with it; numbers found where written", () {
    final marks = pcMarksFromText(_slip('2,200'), labels: pcSlipLabels, values: const {'amount': 2200});
    final by = {for (final m in marks) m.field: m};
    expect(by.keys.toSet(), {'payee', 'doc_date', 'amount', 'status'});
    // The payee: its three lines.
    expect(by['payee']!.box[1], lessThan(227 / 842 * 1000));
    expect(by['payee']!.box[3], greaterThan(258 / 842 * 1000));
    // The amount: its row only (not the fee's), the label to the value.
    final a = by['amount']!.box;
    expect(a[0], lessThan(109 / 595 * 1000));
    expect(a[2], greaterThan(276 / 595 * 1000));
    expect(a[3], lessThan(402 / 842 * 1000));
    // A number of a bill's own text (no labels).
    const bill = PdfTextPage(842, 595, [PdfTextBox(700, 160, 60, 10, '−2,200'), PdfTextBox(100, 160, 60, 10, '3,300')]);
    final got = pcMarksFromText(bill, values: const {'amount': -2200, 'carry_over': 9});
    expect(got.map((m) => (m.field, m.value)), [('amount', -2200.0)]);
    expect(pcMarksFromText(const PdfTextPage(0, 0, []), values: const {'amount': 1}), isEmpty);
  });

  test("a file's name: its day and its amount boxed", () {
    expect(pcNameParts('20261106_3,300_テスト商事_仕入_請求書.pdf', PcInk.blue), [
      ('20261106', PcInk.yellow), ('_', null), ('3,300', PcInk.blue), ('_テスト商事_仕入_請求書.pdf', null),
    ]);
    expect(pcNameParts('20261107_-2,200_テスト商事_20261106の返金_請求書.pdf', PcInk.red), [
      ('20261107', PcInk.yellow), ('_', null), ('-2,200', PcInk.red), ('_テスト商事_20261106の返金_請求書.pdf', null),
    ]);
    expect(pcNameParts('scan.pdf', PcInk.red), [('scan.pdf', null)]);
    expect(pcImageSize(_png(12, 7)), (12, 7));
  });

  test('the 資料: a summary, the flow, and each paper with its boxes, as a PDF', () async {
    final d = _twice();
    final files = {for (final p in d.papers) if (p.path != null) p.path!: Uint8List.fromList([1, 2, 3])};
    final imaged = <String>[];
    final texted = <int>[];
    final bytes = await buildDoublePayPdf(
      AppLocalizationsJa(),
      d,
      files: files,
      pageImage: (b, name) async {
        imaged.add(name);
        return name.contains('振込') ? _png(60, 85) : _png(85, 60);
      },
      pageText: (b) async {
        texted.add(b.length);
        return _slip('2,200');
      },
    );
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    expect(imaged.length, 6);
    // Only the PDFs with no marks of their own are read for their text.
    expect(texted.length, 3);
    final text = latin1.decode(bytes);
    expect(RegExp(r'/Type\s*/Page\b').allMatches(text).length, 8);

    // No files: still made, each paper said to have none.
    final bare = await buildDoublePayPdf(AppLocalizationsJa(), _twice(refunded: false), files: const {},
        pageImage: (b, n) async => null, pageText: (b) async => null);
    expect(RegExp(r'/Type\s*/Page\b').allMatches(latin1.decode(bare)).length, 7);
  });

  // 0303: the other checks, each with its own papers and boxes.
  PcDoublePay check(String kind, {String state = 'twice'}) => PcDoublePay.fromJson({
        'kind': kind,
        'state': state,
        'supplier_id': 44,
        'supplier_name': 'テスト商事',
        'amount': kind == 'over_paid' ? 500 : 3300,
        'to_pay': kind == 'over_paid' ? 2800 : 0,
        'refunded': 0,
        'first': kind == 'supplier_says'
            ? _brief(12, '2026-11-07', -3300, carry: -3300, prev: 3300, received: 6600, file: '20261107_-3,300_テスト商事_請求書.pdf')
            : _brief(7, '2026-11-02', 3300, paidOn: '2026-11-03', paid: kind == 'over_paid' ? 3300 : 3300,
                file: '20261102_3,300_テスト商事_仕入_請求書.pdf', payFile: '20261103_3,300_テスト商事_振込受付書.pdf'),
        'second': kind == 'supplier_says'
            ? _brief(12, '2026-11-07', -3300, carry: -3300, prev: 3300, received: 6600, file: '20261107_-3,300_テスト商事_請求書.pdf')
            : kind == 'over_paid'
                ? _brief(7, '2026-11-02', 3300, paidOn: '2026-11-03', paid: 3300,
                    file: '20261102_3,300_テスト商事_仕入_請求書.pdf', payFile: '20261103_3,300_テスト商事_振込受付書.pdf')
                : _brief(9, '2026-11-02', 3300,
                    paidOn: state == 'warn' ? null : '2026-11-10', paid: state == 'warn' ? null : 3300,
                    file: '20261102_3,300_テスト商事_仕入_請求書 (1).pdf', payFile: state == 'warn' ? null : '20261110_3,300_テスト商事_振込受付書.pdf'),
        'after': const [],
      });

  test('the other checks read: their kind, their papers, what each box is drawn in', () {
    final same = check('same_bill');
    expect((same.kind, same.kindName, same.ok), (PcPayCheckKind.sameBill, 'same_bill', false));
    expect(same.papers.map((p) => p.role),
        [PcPaperRole.firstBill, PcPaperRole.firstPayment, PcPaperRole.secondBill, PcPaperRole.secondPayment]);
    expect([for (final p in same.papers) p.inkOf('amount', same)], [PcInk.red, PcInk.red, PcInk.red, PcInk.red]);
    expect(same.papers[2].inkOf('purchase', same), isNull);
    // Not yet paid twice: the second bill with no payment.
    final warn = check('same_bill', state: 'warn');
    expect(warn.state, PcDoublePayState.warn);
    expect(warn.papers.map((p) => p.role), [PcPaperRole.firstBill, PcPaperRole.firstPayment, PcPaperRole.secondBill]);

    // Paid too much: one bill and its payment; what it asks blue, what was paid red.
    final over = check('over_paid');
    expect(over.papers.map((p) => p.role), [PcPaperRole.firstBill, PcPaperRole.firstPayment]);
    expect([over.papers[0].inkOf('amount', over), over.papers[1].inkOf('amount', over)], [PcInk.blue, PcInk.red]);
    expect(over.papers[0].inkOf('doc_date', over), PcInk.yellow);

    // The supplier's paper: itself only, what it says paid too much red.
    final says = check('supplier_says');
    expect(says.papers.map((p) => p.role), [PcPaperRole.over]);
    expect([says.papers[0].inkOf('received', says), says.papers[0].inkOf('prev_amount', says)], [PcInk.red, PcInk.blue]);

    // Before 0303 the server sent no kind: 繰越.
    expect(_twice().kind, PcPayCheckKind.carry);
    expect(PcDoublePay.fromJson(const {'kind': 'same_bill', 'ok': true, 'first': {'id': 1}, 'second': {'id': 2}}).ok, isTrue);
  });

  test('the 資料 of each other check, and of one not yet paid twice, as a PDF', () async {
    Future<int> pages(PcDoublePay d) async {
      final bytes = await buildDoublePayPdf(AppLocalizationsJa(), d,
          files: {for (final p in d.papers) if (p.path != null) p.path!: Uint8List.fromList([1, 2, 3])},
          pageImage: (b, n) async => _png(85, 60),
          pageText: (b) async => null);
      expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
      return RegExp(r'/Type\s*/Page\b').allMatches(latin1.decode(bytes)).length;
    }

    // A summary, the flow, then each paper.
    expect(await pages(check('same_bill')), 2 + 4);
    expect(await pages(check('same_bill', state: 'warn')), 2 + 3);
    expect(await pages(check('over_paid')), 2 + 2);
    expect(await pages(check('supplier_says')), 2 + 1);
    // 繰越 not yet paid: the first bill and payment, the second bill.
    final carryWarn = PcDoublePay.fromJson({
      'state': 'warn', 'supplier_id': 44, 'supplier_name': 'テスト商事', 'amount': 2200, 'to_pay': 1100, 'refunded': 0,
      'first': _brief(1, '2026-11-02', 2200, paidOn: '2026-11-02', paid: 2200, file: 'a.pdf', payFile: 'b.pdf'),
      'second': _brief(2, '2026-11-06', 3300, carry: 2200, file: 'c.pdf'),
      'after': const [],
    });
    expect(await pages(carryWarn), 2 + 3);
  });
}
