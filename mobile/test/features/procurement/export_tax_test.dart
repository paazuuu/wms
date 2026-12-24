import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/core/export/xlsx.dart';
import 'package:wms_mobile/features/procurement/data/export_tax.dart';
import 'package:wms_mobile/features/procurement/presentation/pc_ui.dart' show PcRights;
import 'package:wms_mobile/features/procurement/data/tax_bundle.dart';
import 'package:wms_mobile/features/procurement/domain/order.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/shipping/presentation/shipments_screen.dart';
import 'package:wms_mobile/l10n/app_localizations_ja.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

// One export holding the goods of two orders; a bill the two share.
PcInvoice _bill(int id) => PcInvoice(
    id: id, invoiceNo: 'T-9', invoicedAt: DateTime(2026, 11, 20), amount: 9999, invoicePath: 'bills/9.pdf', invoiceFileName: '請求書.pdf');

final _orders = [
  PcOrder(
    id: 1,
    orderNo: 'OD-000001',
    docs: [PcDoc(id: 1, kind: 'order_sheet', version: 1, fileName: '発注表.xlsx', path: 'o1/a.xlsx', at: DateTime(2026, 11, 1))],
    cases: [
      PcCase(id: 11, caseNo: 'PC-000011', status: PcStatus.delivered, supplierName: 'テスト通商',
          lines: const [PcLine(id: 101, confirmed: 6)], invoices: [_bill(1)]),
      // Not in this export: none of its papers.
      const PcCase(id: 12, caseNo: 'PC-000012', status: PcStatus.confirmed, supplierName: 'テスト商事', lines: [PcLine(id: 102, confirmed: 3)]),
    ],
  ),
  PcOrder(
    id: 2,
    orderNo: 'OD-000002',
    docs: [PcDoc(id: 2, kind: 'order_sheet', version: 1, fileName: '発注表.xlsx', path: 'o2/a.xlsx', at: DateTime(2026, 11, 2))],
    cases: [
      PcCase(id: 21, caseNo: 'PC-000021', status: PcStatus.delivered, supplierName: 'テスト通商',
          lines: const [PcLine(id: 201, confirmed: 4)], invoices: [_bill(2)]),
      const PcCase(id: 22, caseNo: 'PC-000022', status: PcStatus.delivered, supplierName: 'テスト玩具', lines: [PcLine(id: 202, confirmed: 5)]),
    ],
  ),
];

PcShipment _shipment({String permit = '20261210_3252_輸出許可通知書.pdf'}) => PcShipment(
      id: 7,
      shipNo: 'SH-000007',
      status: 'shipped',
      shippedOn: DateTime(2026, 12, 10),
      invoice: const PcInvoiceTerms(consigneeName: '天津テスト貿易有限公司', invoiceNo: 'INV-7'),
      orders: const [(1, 'OD-000001'), (2, 'OD-000002')],
      lines: const [
        PcPackLine(lineId: 101, pallet: 1, qty: 6, label: '商品A', productCode: 'A-1', nameEn: 'Metal Toy', unitPrice: 340.5),
        PcPackLine(lineId: 201, pallet: 1, qty: 4, label: '商品B', productCode: 'B-1', nameEn: 'Metal Toy', unitPrice: 77.25),
        PcPackLine(lineId: 202, pallet: 2, qty: 5, label: '商品C', productCode: 'C-1', unitPrice: 180),
      ],
      docs: [
        PcDoc(id: 9, kind: 'invoice', version: 1, fileName: 'INV.xlsx', path: 's7/inv.xlsx', at: DateTime(2026, 12, 9)),
        PcDoc(id: 10, kind: 'other:export_permit', version: 1, fileName: permit, path: 's7/permit.pdf', at: DateTime(2026, 12, 10)),
      ],
    );

Map<String, List<List<String>>> _sheets(Uint8List b) =>
    {for (final s in readXlsxSheets(b, keepRowNumbers: false)) s.name: s.rows};

void main() {
  final l = AppLocalizationsJa();

  test('the files: the export once, only the suppliers in it, a shared bill once, each order apart', () {
    final plan = pcExportPlan(l, _shipment(), _orders);
    final paths = plan.files.map((f) => f.path).toList();
    expect(paths.where((p) => p.startsWith('20_輸出/SH-000007/')).length, 2);
    expect(plan.files.where((f) => f.storagePath == 'bills/9.pdf').length, 1);
    expect(paths.any((p) => p.contains('PC-000012')), isFalse);
    expect(paths, containsAll(['30_発注/OD-000001/発注書_v1_発注表.xlsx', '30_発注/OD-000002/発注書_v1_発注表.xlsx']));
    expect(plan.missing, containsAll([('仕入先の請求書', 'PC-000022 テスト玩具'), ('パッキングリスト', 'SH-000007'), ('B/L・AWB', 'SH-000007')]));
    expect(plan.missing.any((m) => m.$2.contains('PC-000012')), isFalse);
  });

  test('goods whose order is not found are said, not left out', () {
    final plan = pcExportPlan(l, _shipment(), [_orders.first]);
    expect(plan.missing, containsAll([(l.etNoOrigin, 'B-1'), (l.etNoOrigin, 'C-1')]));
  });

  test('the ZIP: the trace first; each line with its order, supplier and bill, prices as they are', () async {
    final (zip, files, _) = await pcExportZip(l, _shipment(), _orders, (p) async => Uint8List.fromList([1]));
    final a = ZipDecoder().decodeBytes(zip);
    expect(a.files.first.name, '00_対応表_SH-000007.xlsx');
    expect(a.files.length, files + 1);
    final s = _sheets(Uint8List.fromList(a.files.first.content as List<int>));
    final trace = s['対応表']!;
    expect(trace[1].sublist(0, 9), ['Metal Toy', 'A-1', '', '商品A', '6', 'OD-000001', 'PC-000011', 'テスト通商', 'T-9']);
    expect(trace[1].sublist(11, 13), ['340.5', '2043']);
    expect(trace[2].sublist(11, 13), ['77.25', '309']);
    expect(trace.last.first, '合計');
    expect(trace.last.last, '3252');
    expect(s['注文ごと']!.skip(1), [['OD-000001', '1', '6', '2043'], ['OD-000002', '2', '9', '1209']]);
    expect(s['仕入先ごと']![1].take(4), ['テスト通商', '2', '10', '2352']);
    expect(s['輸出の概要']!.any((r) => r.contains(l.etPermitLow)), isFalse);
  });

  test('a permit for less than what the goods cost is said', () {
    final s = _shipment(permit: '20261210_2000_輸出許可通知書.pdf');
    final b = _sheets(pcExportTraceXlsx(l, s, _orders, pcExportPlan(l, s, _orders)));
    expect(b['輸出の概要']!.any((r) => r.contains(l.etPermitLow)), isTrue);
  });

  test('the period: its exports and purchases, summed by who, largest first, and what is missing', () {
    final b = _sheets(pcTaxPeriodXlsx(l, DateTime(2026, 10), DateTime(2026, 12, 10), [
      _shipment(permit: '20261210_2000_輸出許可通知書.pdf'),
      PcShipment(id: 8, shipNo: 'SH-000008', status: 'planned', shippedOn: DateTime(2026, 11, 1)),
      PcShipment(id: 9, shipNo: 'SH-000009', status: 'shipped', shippedOn: DateTime(2026, 12, 11)),
    ], [
      PcTaxPurchase(supplier: 'テスト玩具', no: 'G-1', day: DateTime(2026, 10, 2), amount: 1100, hasFile: true, regNo: 'T1234567890123'),
      PcTaxPurchase(supplier: 'テスト通商', no: 'T-9', day: DateTime(2026, 11, 20), amount: 9999, orders: 'OD-000001・OD-000002', hasFile: true),
      const PcTaxPurchase(supplier: 'テスト通商', orders: 'OD-000003'),
    ]));
    final ex = b['輸出の一覧']!;
    expect(ex.length, 3);
    expect(ex[1].sublist(0, 6), ['2026-12-10', 'INV-7', '天津テスト貿易有限公司', '3252', '2000', 'OD-000001・OD-000002']);
    expect(b['仕入先ごとの合計']!.skip(1), [['テスト通商', '2', '9999'], ['テスト玩具', '1', '1100']]);
    final missing = b['足りない書類']!;
    expect(missing, containsAll([
      [l.etPermitDiffers, 'SH-000007'],
      ['パッキングリスト', 'SH-000007'],
      [l.etNoRegNo, 'テスト通商 T-9'],
      [l.etNoDay, 'テスト通商 OD-000003'],
      ['仕入先の請求書', 'テスト通商 OD-000003'],
    ]));
    expect(missing.any((r) => r.last.contains('G-1')), isFalse);
  });

  test("an order's own bundle says the export holds other orders' goods", () {
    final o = PcOrder(id: 1, orderNo: 'OD-000001', shipments: [_shipment()]);
    final b = _sheets(pcBundleIndexXlsx(l, o, pcBundlePlan(l, o), const []));
    expect(b['要約']!.any((r) => r.contains(l.etAlsoOrders) && r.contains('OD-000002')), isTrue);
  });

  testWidgets('the shipments page: the refund list asks the period, then its bills', (tester) async {
    final repo = FakeProcurementRepository();
    await pumpPc(tester, const ShipmentsScreen(), repo);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('tax-period')));
    await tester.pumpAndSettle();
    expect(find.text(l.etPeriodPick), findsOneWidget);
    expect(repo.taxAsked, isNull);
  });

  testWidgets('the refund list is not for the warehouse', (tester) async {
    await pumpPc(tester, const ShipmentsScreen(), FakeProcurementRepository(), rights: const PcRights(ship: true));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('tax-period')), findsNothing);
  });
}
