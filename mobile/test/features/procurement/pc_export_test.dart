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

  test('the packing list: per pallet, with a subtotal, and the whole', () {
    const s = PcShipment(
      id: 1,
      shipNo: 'SH-000001',
      status: 'planned',
      destination: '大阪センター',
      classCode: 'AB12',
      pallets: [PcPallet(no: 1, size: '1100x1100', weightKg: 320), PcPallet(no: 2)],
      lines: [
        PcPackLine(lineId: 1, pallet: 1, qty: 30, caseNo: 'PC-000001', label: '商品A', janCode: '4909999000014'),
        PcPackLine(lineId: 2, pallet: 1, qty: 10, caseNo: 'PC-000001', label: '商品B'),
        PcPackLine(lineId: 1, pallet: 2, qty: 25, caseNo: 'PC-000001', label: '商品A'),
      ],
    );
    final rows = readXlsx(buildPackingListXlsx(l, s));
    final flat = rows.map((r) => r.join('|')).join('\n');
    expect(flat, contains('SH-000001'));
    expect(flat, contains('大阪センター'));
    expect(rows.any((r) => r.contains('パレット 1 小計') && r.contains('40')), isTrue);
    expect(rows.any((r) => r.contains('パレット 2 小計') && r.contains('25')), isTrue);
    expect(rows.any((r) => r.contains('合計') && r.contains('65')), isTrue);
    expect(rows.any((r) => r.contains('1100x1100')), isTrue);
  });

  test('the packing list weighs each line, each pallet and the whole; a line not known is marked', () {
    const s = PcShipment(
      id: 1,
      shipNo: 'SH-000003',
      status: 'planned',
      pallets: [PcPallet(no: 1, weightKg: 20), PcPallet(no: 2)],
      lines: [
        PcPackLine(lineId: 1, pallet: 1, qty: 30, label: '商品A', unitWeightG: 250),
        PcPackLine(lineId: 2, pallet: 1, qty: 10, label: '商品B'),
        PcPackLine(lineId: 1, pallet: 2, qty: 40, label: '商品A', unitWeightG: 250),
      ],
    );
    expect((s.palletGoodsKg(1), s.palletGoodsKg(2), s.goodsKg, s.unweighed), (7.5, 10.0, 17.5, 1));
    expect(s.palletsKg, 30.0); // 20 as entered + 10 worked out
    final rows = readXlsx(buildPackingListXlsx(l, s));
    expect(rows.firstWhere((r) => r.isNotEmpty && r.first == '商品重量 合計'), ['商品重量 合計', '17.5']);
    expect(rows.firstWhere((r) => r.isNotEmpty && r.first == 'パレット重量 合計'), ['パレット重量 合計', '30']);
    expect(rows.firstWhere((r) => r.isNotEmpty && r.first == '重量不明の行'), ['重量不明の行', '1']);
    final head = rows.firstWhere((r) => r.contains('単位重量(g)'));
    final unit = head.indexOf('単位重量(g)'), kg = unit + 1;
    final a = rows.firstWhere((r) => r.length > kg && r[1] == '商品A' && r[6] == '30');
    expect([a[unit], a[kg]], ['250', '7.5']);
    expect(rows.firstWhere((r) => r.contains('パレット 1 小計'))[kg], '7.5');
    expect(rows.firstWhere((r) => r.contains('パレット 2 小計'))[kg], '10');
    expect(rows.last[kg], '17.5');
  });

  test('the invoice for delivery: one row a product, English name first, amounts, gaps yellow', () {
    const s = PcShipment(
      id: 1,
      shipNo: 'SH-000002',
      status: 'planned',
      lines: [
        PcPackLine(lineId: 1, pallet: 1, qty: 30, caseNo: 'PC-000001', label: '商品A', nameEn: 'Hair dryer', unitPrice: 1200),
        PcPackLine(lineId: 1, pallet: 2, qty: 25, caseNo: 'PC-000001', label: '商品A', nameEn: 'Hair dryer', unitPrice: 1200),
        PcPackLine(lineId: 2, pallet: 2, qty: 10, caseNo: 'PC-000001', label: '商品B'),
      ],
    );
    final rows = readXlsx(buildShipmentInvoiceXlsx(l, s));
    final a = rows.firstWhere((r) => r.contains('Hair dryer'));
    expect(a, containsAllInOrder(['Hair dryer', '商品A', '55', '1200', '66000', '1, 2']));
    expect(rows.any((r) => r.contains('商品B')), isTrue);
    expect(rows.any((r) => r.contains('合計') && r.contains('65') && r.contains('66000')), isTrue);
  });

  test("the invoice gives each product's weight and the net and gross weight of the whole", () {
    const s = PcShipment(
      id: 1,
      shipNo: 'SH-000004',
      status: 'planned',
      pallets: [PcPallet(no: 1, weightKg: 30), PcPallet(no: 2)],
      lines: [
        PcPackLine(lineId: 1, pallet: 1, qty: 30, label: '商品A', nameEn: 'Pen', unitPrice: 100, unitWeightG: 250),
        PcPackLine(lineId: 1, pallet: 2, qty: 10, label: '商品A', nameEn: 'Pen', unitPrice: 100, unitWeightG: 250),
        PcPackLine(lineId: 2, pallet: 2, qty: 4, label: '商品B', nameEn: 'Notebook', unitPrice: 50),
      ],
    );
    final rows = readXlsx(buildShipmentInvoiceXlsx(l, s));
    String top(String k) => rows.firstWhere((r) => r.isNotEmpty && r.first == k)[1];
    expect(top('正味重量(kg)'), '10');
    expect(top('総重量(kg)'), '32.5'); // pallet 1 as entered (30) + pallet 2's goods (2.5)
    expect(top('重量不明の行'), '1');
    final head = rows.firstWhere((r) => r.contains('単位重量(g)'));
    final unit = head.indexOf('単位重量(g)'), net = head.indexOf('正味重量(kg)');
    final pen = rows.firstWhere((r) => r.contains('Pen'));
    expect([pen[5], pen[unit], pen[net]], ['40', '250', '10']);
    expect(rows.firstWhere((r) => r.contains('Notebook'))[unit], '');
    expect(rows.last[net], '10');
  });
}
