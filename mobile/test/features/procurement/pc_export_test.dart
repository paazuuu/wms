import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/core/export/xlsx.dart';
import 'package:wms_mobile/features/procurement/data/pc_export.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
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

  test('the packing list: per carton, its weights, size, CBM, volume and chargeable weight, and the totals', () {
    const s = PcShipment(
      id: 1,
      shipNo: 'SH-000003',
      status: 'planned',
      pallets: [PcPallet(no: 1, size: '56*38*33.5', weightKg: 12), PcPallet(no: 2, size: '600x400x300')],
      lines: [
        PcPackLine(lineId: 1, pallet: 1, qty: 30, label: '商品A', nameEn: 'Ballpoint Pen', productCode: 'BP-1', unitWeightG: 250),
        PcPackLine(lineId: 2, pallet: 1, qty: 10, label: '商品B'),
        PcPackLine(lineId: 1, pallet: 2, qty: 40, label: '商品A', nameEn: 'Ballpoint Pen', productCode: 'BP-1', unitWeightG: 250),
      ],
    );
    final bytes = buildPackingListXlsx(l, s, terms: terms);
    final rows = readXlsx(bytes);
    final flat = rows.map((r) => r.join('|')).join('\n');
    expect(rows.first.first, 'PACKING LIST');
    for (final v in ['Test Trading Co., Ltd.', 'Test Consignee Ltd.', 'INV-001', 'SH-000003', 'TOKYO', 'TIANJIN', '2 PKGS']) {
      expect(flat, contains(v));
    }
    final head = rows.indexWhere((r) => r.isNotEmpty && r.first == 'C/No.');
    // Carton 1: 56 × 38 × 33.5 cm, 12 kg as weighed; the line not weighed has no N.W.
    expect(rows[head + 1], ['1', 'Ballpoint Pen', 'BP-1', '30', '7.5', '12', '56', '38', '33.5', '0.071', '14.26', '14.26']);
    expect(rows[head + 2].sublist(0, 5), ['', '商品B', '', '10', '']); // no English name: the Japanese, yellow
    // Carton 2: 600 × 400 × 300 mm → 60 × 40 × 30 cm; not weighed → the goods' 10 kg.
    expect(rows[head + 3], ['2', 'Ballpoint Pen', 'BP-1', '40', '10', '10', '60', '40', '30', '0.072', '14.4', '14.4']);
    expect(rows[head + 4], ['TOTAL', '', '', '80', '17.5', '22', '2 PKGS', '', '', '0.143', '28.66', '28.66']);
    final pen = rows.firstWhere((r) => r.length > 4 && r[1] == 'Ballpoint Pen' && r[0] == '');
    expect(pen.sublist(1, 5), ['Ballpoint Pen', '', '70', '17.5']); // summed by description
    expect(rows.firstWhere((r) => r.length > 2 && r[1] == 'Chargeable Weight').sublist(1, 4), ['Chargeable Weight', '28.66', 'KG']);
    // 社外用: the packing list alone; ours (every line with its Japanese
    // name) is the 社内確認, a file of its own.
    expect(readXlsxSheets(bytes, keepRowNumbers: false).length, 1);
    final check = readXlsxSheets(buildShipmentCheckXlsx(l, s, terms: terms), keepRowNumbers: false);
    expect(check.map((x) => x.name), ['要確認', 'INVの明細', 'PLの明細']);
    expect(check[2].rows.where((r) => r.contains('商品A')).length, 2);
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
        PcPackLine(lineId: 1, pallet: 1, qty: 30, label: '商品A', nameEn: 'Ballpoint Pen', unitPrice: 50, unitWeightG: 250),
        PcPackLine(lineId: 2, pallet: 2, qty: 10, label: '商品B', nameEn: 'ballpoint pen', unitPrice: 45, unitWeightG: 250),
        PcPackLine(lineId: 3, pallet: 2, qty: 4, label: '商品C', nameEn: 'File Folder', unitPrice: 69, extra: {'原産国': 'CHINA', '単位': 'PCS'}),
        PcPackLine(lineId: 4, pallet: 2, qty: 2, label: '商品D'),
      ],
    );
    final bytes = buildShipmentInvoiceXlsx(l, s, terms: terms);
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
    expect(box('Total Packages'), '2 PKGS');
    expect(box('Net Weight (N.W.)'), '10.00 KG');
    expect(box('Gross Weight (G.W.)'), '32.50 KG'); // pallet 1 as weighed (30) + pallet 2's goods (2.5)
    expect(flat, contains('Authorized Signature'));
    // Ours (社内確認): per product, the Japanese name and what was kept behind.
    expect(readXlsxSheets(bytes, keepRowNumbers: false).length, 1);
    final detail = readXlsxSheets(buildShipmentCheckXlsx(l, s, terms: terms), keepRowNumbers: false)[1];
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
    final bytes = buildShipmentInvoiceXlsx(l, s);
    final rows = readXlsx(bytes);
    final head = rows.indexWhere((r) => r.isNotEmpty && r.first == 'No.');
    expect(rows[head + 1].sublist(3, 7), ['3', 'PCS', '12.345', '37.035']);
    // Two lines of one price are one line at that price, not a rounded mean.
    expect(rows[head + 2].sublist(3, 6), ['300', 'PCS', '58.8']);
    final styles = utf8.decode(ZipDecoder().decodeBytes(bytes).findFile('xl/styles.xml')!.content as List<int>);
    expect(styles, contains('formatCode="#,##0.00##########"'));
    // 社内確認: the price there as it is, too.
    final detail = readXlsxSheets(buildShipmentCheckXlsx(l, s), keepRowNumbers: false)[1];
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
        PcPackLine(lineId: 2, pallet: 3, qty: 100, caseNo: 'PC-1', label: 'ボールペン', productCode: 'BAC30MFMG'),
      ],
    );
    const terms = PcInvoiceTerms(consigneeName: '贝塔乐(天津)贸易有限公司\nNo.101', terms: 'FOB', mode: 'AVIATION', portLoading: 'KIX');
    expect(shipDocName(l, s, terms, 'INV', on: DateTime(2026, 12, 11)), '20261211_160,000_贝塔乐(天津)贸易有限公司_売上高_INV.xlsx');
    expect(shipDocName(l, s, const PcInvoiceTerms(), 'PL', on: DateTime(2026, 12, 11)), '20261211_160,000_SH-000009_売上高_PL.xlsx');
    final checks = shipmentChecks(l, s, terms: terms).map((c) => '${c.$1 ? 'red' : 'yellow'} ${c.$2}').toList();
    expect(checks, [
      'red 英語名のない商品が 1 行あります（INVとPLの品名が空になります）',
      'red 単価のない商品が 1 行あります（INVの金額が出せません）',
      'yellow 重さの分からない商品が 1 行あります',
      'yellow サイズ（縦×横×高さ）か重さのない箱が 1 個あります',
      'yellow 箱番号が飛んでいます（2 がありません）',
      'yellow 取引条件・輸送方法・積地・揚地のどれかが空です',
    ]);
  });
}
