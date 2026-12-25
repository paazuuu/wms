import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/core/export/xlsx.dart';
import 'package:wms_mobile/features/procurement/data/pc_export.dart';
import 'package:wms_mobile/features/procurement/domain/carton.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/procurement/domain/units.dart';
import 'package:wms_mobile/features/shipping/domain/house_pl.dart';
import 'package:wms_mobile/features/shipping/domain/own_pl.dart';
import 'package:wms_mobile/l10n/app_localizations_ja.dart';

void main() {
  final l = AppLocalizationsJa();
  final c = PcCase(
    id: 1,
    caseNo: 'PC-000001',
    status: PcStatus.delivered,
    supplierName: 'テスト商事',
    warehouseName: '東京倉庫',
    classCode: 'AB12',
    wishDate: DateTime(2026, 11, 13),
    lines: const [
      PcLine(id: 1, lineNo: 1, janCode: '4909999000014', name: '商品A', wished: 100, available: 'partial', availableQty: 80,
          confirmed: 80, delivered: 75, shipped: 20),
      PcLine(id: 2, lineNo: 2, janCode: '4909999000021', name: '商品B', wished: 10, available: 'yes', availableQty: 10,
          confirmed: 10, delivered: 10),
    ],
  );

  test('the inquiry names the case, the 識別コード and what is wished, JANs as text', () {
    final rows = readXlsx(buildInquiryXlsx(l, c));
    final flat = rows.map((r) => r.join('|')).join('\n');
    expect(flat, contains('PC-000001'));
    expect(flat, contains('AB12'));
    expect(flat, contains('2026/11/13'));
    expect(flat, contains('4909999000014'));
    // The order sheet's own columns, in its order, then what the supplier answers — nothing else.
    expect(rows.firstWhere((r) => r.contains('注番')), ['注番', 'メーカー', '品番', 'ジャパンコード', '発注数量', '在庫', '提供可能数', '備考']);
    expect(flat, isNot(contains('商品A'))); // the name is kept behind
  });

  test('the comparison carries every count and the gaps', () {
    final rows = readXlsx(buildComparisonXlsx(l, c));
    final a = rows.firstWhere((r) => r.contains('商品A'));
    expect(a, containsAllInOrder(['100', '一部', '80', '-20', '', '80', '75', '-5', '20', '55']));
  });

  const terms = PcInvoiceTerms(
    shipperName: 'Test Trading Co., Ltd.',
    shipperAddress: '1-2-3 Test-cho\nTokyo, Japan',
    shipperTel: '03-0000-0000',
    consigneeName: 'Test Consignee Ltd.',
    consigneeAddress: 'Test Road 1, Tianjin',
    portLoading: 'TOKYO',
    portDischarge: 'TIANJIN',
    mode: 'BY AIR',
    terms: 'FOB',
    invoiceNo: 'INV-001',
  );

  const facts = {
    'BP-1': PcCarton(pcs: 30, l: 56, w: 38, h: 33.5, tare: 0.5),
    'MK-1': PcCarton(pcs: 20, m3Pc: 0.001),
  };

  test('the packing list: a row to each carton, no pallets; ballpoint pens of oil and water ink apart; the totals', () {
    const s = PcShipment(
      id: 1,
      shipNo: 'SH-000003',
      status: 'planned',
      pallets: [PcPallet(no: 1, size: '1100x1100', weightKg: 12), PcPallet(no: 2)],
      lines: [
        PcPackLine(lineId: 1, pallet: 1, qty: 30, label: '商品A', nameEn: 'Ballpoint Pen', productCode: 'BP-1', unitWeightG: 250),
        PcPackLine(lineId: 2, pallet: 1, qty: 10, label: '商品B', productCode: 'ZZ-1'),
        PcPackLine(lineId: 1, pallet: 2, qty: 30, label: '商品A', nameEn: 'Ballpoint Pen', productCode: 'BP-1', unitWeightG: 250),
        PcPackLine(lineId: 3, pallet: 2, qty: 20, label: '商品C', nameEn: 'Ballpoint Pen', productCode: 'MK-1', unitWeightG: 10),
      ],
    );
    const inks = {'BP-1': PcPenInk(applies: true, need: true, ink: 'oil'), 'MK-1': PcPenInk(applies: true, need: true)};
    final pl = housePl(s.lines, facts);
    final bytes = buildPackingListXlsx(l, s, pl, terms: terms, inks: inks);
    final rows = readXlsx(bytes);
    final flat = rows.map((r) => r.join('|')).join('\n');
    expect(rows.first.first, 'PACKING LIST');
    for (final v in ['Test Trading Co., Ltd.', 'Test Consignee Ltd.', 'INV-001', 'SH-000003', 'TOKYO', 'TIANJIN', '3 CTNS + ?']) {
      expect(flat, contains(v));
    }
    expect(flat.toLowerCase(), isNot(contains('pallet')));
    final head = rows.indexWhere((r) => r.isNotEmpty && r.first == 'C/No.');
    expect(rows[head].sublist(1, 3), ['No. of\nCartons', 'Description of Goods']);
    // Two cartons of 30, whichever pallet they are on: 7.5 kg + the carton.
    expect(rows[head + 1], ['1', '1', 'Ballpoint Pen', 'BP-1', '30', 'PCS', '7.5', '8', '56×38×33.5', '0.07129', 'Oil-based']);
    expect(rows[head + 2].first, '2');
    expect(rows[head + 3].sublist(0, 7), ['?', '', '商品B', 'ZZ-1', '10', 'PCS', '']); // not counted, no English name: yellow
    // Its size not known: the volume by the like 品番s, yellow.
    expect(rows[head + 4].sublist(0, 10), ['3', '1', 'Ballpoint Pen', 'MK-1', '20', 'PCS', '0.2', '0.71', '', '0.02']);
    expect(rows[head + 5].sublist(0, 10), ['TOTAL', '3', '', '', '90', 'PCS', '15.2', '16.71', '', '0.193']);
    // Summed by description, the pens by their ink.
    final sum = rows.indexWhere((r) => r.length > 2 && r[2] == 'SUMMARY BY DESCRIPTION');
    expect([for (final r in rows.sublist(sum + 2, sum + 6)) (r[2], r[4])], [('Ballpoint Pen (Oil-based)', '60'), ('商品B', '10'), ('Ballpoint Pen', '20'), ('TOTAL', '90')]);
    // Read back as one of our own.
    final back = pcReadOwnPl(rows)!;
    expect((back.qty, back.rows.first.code), (90, 'BP-1'));
    // 社外用: the packing list alone; ours (every line with its Japanese
    // name) is the 社内確認, a file of its own.
    expect(readXlsxSheets(bytes, keepRowNumbers: false).length, 1);
    final check = readXlsxSheets(buildShipmentCheckXlsx(l, s, pl, terms: terms, inks: inks), keepRowNumbers: false);
    expect(check.map((x) => x.name), ['要確認', 'INVの明細', 'PLの明細']);
    // A line on two pallets is one row.
    expect(check[2].rows.where((r) => r.contains('商品A')).single, contains('60'));
    expect([for (final x in check) for (final r in x.rows) ...r].where((c) => c.contains('パレット')), isEmpty);
  });

  test('units: one English short form each; pieces and dozens never added together, on the PL and the INV', () {
    expect([for (final u in ['ﾎﾝ', '本', 'P', 'ｺ', 'ｻﾂ', 'ﾏｲ', 'ﾀﾞｲ', 'pcs', 'D', 'ダース', 'セット', 'ｸﾐ', '箱', 'box', 'パック', 'グロス', '足', 'ケース', 'ＰＣＳ', '束']) unitWord(u)],
        ['PCS', 'PCS', 'PCS', 'PCS', 'PCS', 'PCS', 'PCS', 'PCS', 'DOZ', 'DOZ', 'SET', 'SET', 'BOX', 'BOX', 'PK', 'GRS', 'PRS', 'CTN', 'PCS', '束']);
    const s = PcShipment(id: 1, shipNo: 'SH-000004', status: 'planned', pallets: [PcPallet(no: 1)], lines: [
      PcPackLine(lineId: 1, pallet: 1, qty: 30, label: '商品A', nameEn: 'Pencil', productCode: 'BP-1', unitWeightG: 70, unitPrice: 300, extra: {'単位': 'D'}),
      PcPackLine(lineId: 2, pallet: 1, qty: 30, label: '商品B', nameEn: 'Ballpoint Pen', productCode: 'BP-2', unitWeightG: 10, unitPrice: 49, extra: {'単位': 'ﾎﾝ'}),
      PcPackLine(lineId: 3, pallet: 1, qty: 10, label: '商品C', nameEn: 'Ballpoint Pen', productCode: 'BP-3', unitWeightG: 10, unitPrice: 49, extra: {'単位': 'P'}),
      PcPackLine(lineId: 4, pallet: 1, qty: 5, label: '商品D', nameEn: 'Pencil', productCode: 'BP-4', unitWeightG: 5, unitPrice: 30),
    ]);
    final pl = housePl(s.lines, {for (final (i, _) in s.lines.indexed) 'BP-${i + 1}': const PcCarton(pcs: 10, l: 40, w: 30, h: 20)});
    final rows = readXlsx(buildPackingListXlsx(l, s, pl, terms: terms));
    final head = rows.indexWhere((r) => r.isNotEmpty && r.first == 'C/No.');
    expect(rows[head].sublist(4, 6), ["Q'TY", 'Unit']);
    final total = rows.indexWhere((r) => r.isNotEmpty && r.first == 'TOTAL');
    expect({for (final r in rows.sublist(head + 1, total)) (r[3], r[5])}, {('BP-1', 'DOZ'), ('BP-2', 'PCS'), ('BP-3', 'PCS'), ('BP-4', 'PCS')});
    expect(rows[total].sublist(4, 6), ['', '']);
    final sum = rows.indexWhere((r) => r.length > 2 && r[2] == 'SUMMARY BY DESCRIPTION');
    expect([for (final r in rows.sublist(sum + 2, sum + 7)) (r[2], r[4], r[5])],
        [('Pencil', '30', 'DOZ'), ('Ballpoint Pen', '40', 'PCS'), ('Pencil', '5', 'PCS'), ('TOTAL', '45', 'PCS'), ('', '30', 'DOZ')]);
    expect(pcReadOwnPl(rows)!.qty, 75); // read back as it was

    final inv = readXlsx(buildShipmentInvoiceXlsx(l, s, pl, terms: terms));
    final at = inv.indexWhere((r) => r.isNotEmpty && r.first == 'No.');
    expect([for (final r in inv.sublist(at + 1, at + 4)) (r[1], r[3], r[4], r[6])], [('Pencil', '30', 'DOZ', '9000'), ('Ballpoint Pen', '40', 'PCS', '1960'), ('Pencil', '5', 'PCS', '150')]);
    expect(inv[at + 4].sublist(3, 7), ['', '', '', '11110']);
    expect(inv.any((r) => r.contains('45 PCS + 30 DOZ')), isTrue);
    expect(shipmentChecks(l, s, pl, terms: terms).map((c) => c.$2), contains(l.shcUnitOdd('1', 'DOZ')));
  });

  test('a size is read in cm, or in mm when it is marked or large', () {
    expect(cartonCm('56*38*33.5'), (56.0, 38.0, 33.5));
    expect(cartonCm('1100x1100x1500'), (110.0, 110.0, 150.0));
    expect(cartonCm('60×40×30cm'), (60.0, 40.0, 30.0));
    expect(cartonCm('200x100x50mm'), (20.0, 10.0, 5.0));
    expect(cartonCm('1100x1100'), (110.0, 110.0, null));
    expect(cartonCm(null), (null, null, null));
  });

  test('the invoice: parties, terms, the goods by English description, the total in figures and words', () {
    const s = PcShipment(
      id: 1,
      shipNo: 'SH-000002',
      status: 'planned',
      pallets: [PcPallet(no: 1, weightKg: 30), PcPallet(no: 2)],
      lines: [
        PcPackLine(lineId: 1, pallet: 1, qty: 30, label: '商品A', productCode: 'A', nameEn: 'Ballpoint Pen', unitPrice: 50, unitWeightG: 250),
        PcPackLine(lineId: 2, pallet: 2, qty: 10, label: '商品B', nameEn: 'ballpoint pen', unitPrice: 45, unitWeightG: 250),
        PcPackLine(lineId: 3, pallet: 2, qty: 4, label: '商品C', nameEn: 'File Folder', unitPrice: 69, extra: {'原産国': 'CHINA', '単位': 'PCS'}),
        PcPackLine(lineId: 4, pallet: 2, qty: 2, label: '商品D'),
      ],
    );
    final pl = housePl(s.lines, const {'A': PcCarton(pcs: 20, l: 40, w: 30, h: 20, tare: 0.5)});
    final bytes = buildShipmentInvoiceXlsx(l, s, pl, terms: terms);
    final rows = readXlsx(bytes);
    final flat = rows.map((r) => r.join('|')).join('\n');
    expect(rows.first.first, 'INVOICE');
    for (final v in ['SHIPPER / EXPORTER', 'Test Trading Co., Ltd.', 'CONSIGNEE', 'Test Consignee Ltd.', 'INV-001', 'FOB', 'BY AIR', 'TOKYO', 'TIANJIN']) {
      expect(flat, contains(v));
    }
    final head = rows.indexWhere((r) => r.isNotEmpty && r.first == 'No.');
    expect(rows[head][5], 'Unit Price (JPY)\n単価');
    // The two pens are one line: 40 at (1500 + 450) / 40 = 48.75.
    expect(rows[head + 1], ['1', 'Ballpoint Pen', 'JAPAN', '40', 'PCS', '48.75', '1950']);
    expect(rows[head + 2], ['2', 'File Folder', 'CHINA', '4', 'PCS', '69', '276']);
    expect(rows[head + 3], ['3', '商品D', 'JAPAN', '2', 'PCS', '', '']); // no English name, no price: yellow
    expect(rows[head + 4], ['TOTAL', '', '', '46', 'PCS', '', '2226']);
    expect(rows[head + 5].first, 'SAY TOTAL JAPANESE YEN TWO THOUSAND TWO HUNDRED TWENTY-SIX ONLY');
    String box(String k) => rows.firstWhere((r) => r.length > 2 && r[1] == k)[2];
    expect(box('Total Packages'), '2 CTNS + ?'); // as the packing list has them
    expect(box('Net Weight (N.W.)'), '10.00 KG');
    expect(box('Gross Weight (G.W.)'), '8.50 KG'); // the two cartons counted, no pallet
    expect(flat, contains('Authorized Signature'));
    // Ours (社内確認): per product, the Japanese name and what was kept behind.
    expect(readXlsxSheets(bytes, keepRowNumbers: false).length, 1);
    final detail = readXlsxSheets(buildShipmentCheckXlsx(l, s, pl, terms: terms), keepRowNumbers: false)[1];
    expect(detail.rows.firstWhere((r) => r.contains('商品C')).sublist(detail.rows.firstWhere((r) => r.contains('商品C')).length - 2), ['原産国: CHINA / 単位: PCS', '69']); // what was kept behind; what it was bought at (0313)
  });

  test('the invoice keeps a unit price as it is: 12.345 stays 12.345, shown with every decimal', () {
    const s = PcShipment(
      id: 2,
      shipNo: 'SH-000003',
      status: 'planned',
      pallets: [PcPallet(no: 1)],
      lines: [
        PcPackLine(lineId: 1, pallet: 1, qty: 3, label: '商品A', nameEn: 'Pencil Lead', unitPrice: 12.345),
        PcPackLine(lineId: 2, pallet: 1, qty: 200, label: '商品B', nameEn: 'Ballpoint Refill', unitPrice: 58.8),
        PcPackLine(lineId: 3, pallet: 1, qty: 100, label: '商品C', nameEn: 'ballpoint refill', unitPrice: 58.8),
      ],
    );
    final bytes = buildShipmentInvoiceXlsx(l, s, housePl(s.lines, const {}));
    final rows = readXlsx(bytes);
    final head = rows.indexWhere((r) => r.isNotEmpty && r.first == 'No.');
    expect(rows[head + 1].sublist(3, 7), ['3', 'PCS', '12.345', '37.035']);
    // Two lines of one price are one line at that price, not a rounded mean.
    expect(rows[head + 2].sublist(3, 6), ['300', 'PCS', '58.8']);
    final styles = utf8.decode(ZipDecoder().decodeBytes(bytes).findFile('xl/styles.xml')!.content as List<int>);
    expect(styles, contains('formatCode="#,##0.00##########"'));
    // 社内確認: the price there as it is, too.
    final detail = readXlsxSheets(buildShipmentCheckXlsx(l, s, housePl(s.lines, const {})), keepRowNumbers: false)[1];
    expect(detail.rows.firstWhere((r) => r.contains('商品A')), contains('12.345'));
  });

  test('amounts in English words', () {
    expect(numberWords(0), 'ZERO');
    expect(numberWords(21), 'TWENTY-ONE');
    expect(numberWords(100), 'ONE HUNDRED');
    expect(numberWords(1234567), 'ONE MILLION TWO HUNDRED THIRTY-FOUR THOUSAND FIVE HUNDRED SIXTY-SEVEN');
    expect(sayTotal(1950.5, 'usd'), 'SAY TOTAL US DOLLARS ONE THOUSAND NINE HUNDRED FIFTY AND CENTS FIFTY ONLY');
  });

  test('shipping papers named as they are kept, and what to put right before they go', () {
    const s = PcShipment(
      id: 1,
      shipNo: 'SH-000009',
      status: 'planned',
      pallets: [PcPallet(no: 1, size: '36.5*33*31', weightKg: 12.25)],
      lines: [
        PcPackLine(lineId: 1, pallet: 1, qty: 1000, caseNo: 'PC-1', label: '替芯', productCode: 'HRG10RPL5', nameEn: 'Pencil lead', unitPrice: 160,
            unitWeightG: 5),
        // On two pallets: one line to put right.
        PcPackLine(lineId: 2, pallet: 3, qty: 60, caseNo: 'PC-1', label: 'ボールペン', productCode: 'BAC30MFMG'),
        PcPackLine(lineId: 2, pallet: 1, qty: 40, caseNo: 'PC-1', label: 'ボールペン', productCode: 'BAC30MFMG'),
      ],
    );
    const terms = PcInvoiceTerms(consigneeName: '贝塔乐(天津)贸易有限公司\nNo.101', terms: 'FOB', mode: 'AVIATION', portLoading: 'KIX');
    expect(shipDocName(l, s, terms, 'INV', on: DateTime(2026, 12, 11)), '20261211_160,000_贝塔乐(天津)贸易有限公司_売上高_INV.xlsx');
    expect(shipDocName(l, s, const PcInvoiceTerms(), 'PL', on: DateTime(2026, 12, 11)), '20261211_160,000_SH-000009_売上高_PL.xlsx');
    final checks = shipmentChecks(l, s, housePl(s.lines, const {'HRG10RPL5': PcCarton(pcs: 500)}),
            terms: terms, inks: const {'BAC30MFMG': PcPenInk(applies: true, need: true)}).map((c) => '${c.$1 ? 'red' : 'yellow'} ${c.$2}').toList();
    expect(checks, [
      'red 英語名のない商品が 1 行あります（INVとPLの品名が空になります）',
      'red 単価のない商品が 1 行あります（INVの金額が出せません）',
      'yellow 重さの分からない商品が 1 行あります',
      'red 1箱の個数が分からず、箱数を数えられない商品が 1 件あります',
      'yellow 箱のサイズが分からない商品が 1 件あります（容積は似た品番か標準の箱からの見積もり）',
      'yellow 水性・油性が未確認のペンが 1 商品あります',
      'yellow 取引条件・輸送方法・積地・揚地のどれかが空です',
    ]);
    // Its carton weighed before: the PL has its weight, nothing to look at.
    final known = shipmentChecks(l, s, housePl(s.lines, const {
      'HRG10RPL5': PcCarton(pcs: 500),
      'BAC30MFMG': PcCarton(pcs: 100, l: 40, w: 30, h: 30, kg: 5),
    }), terms: terms).map((c) => c.$2);
    expect(known.where((x) => x.contains('重さの分からない')), isEmpty);
  });
}
