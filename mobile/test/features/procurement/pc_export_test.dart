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
    expect(rows.any((r) => r.contains('有無') && r.contains('提供可能')), isTrue);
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
}
