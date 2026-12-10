import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/core/export/xlsx.dart';
import 'package:wms_mobile/features/procurement/data/tax_bundle.dart';
import 'package:wms_mobile/features/procurement/domain/order.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/l10n/app_localizations_ja.dart';

// 書類一式（輸出・税務）.
final _order = PcOrder(
  id: 1,
  orderNo: 'OD-000001',
  title: '12月の発注',
  docs: [
    PcDoc(id: 1, kind: 'order_sheet', version: 1, fileName: '発注表.xlsx', path: 'o1/a.xlsx', at: DateTime(2026, 12, 1)),
    PcDoc(id: 2, kind: 'order_sheet', version: 2, fileName: '発注表.xlsx', path: 'o1/b.xlsx', at: DateTime(2026, 12, 2)),
  ],
  cases: [
    PcCase(
      id: 11,
      caseNo: 'PC-000011',
      status: PcStatus.delivered,
      supplierName: '仕入先A',
      lines: const [PcLine(id: 101, confirmed: 6, delivered: 6, shipped: 6)],
      steps: [PcStep(id: 5, kind: PcStepKind.confirm, at: DateTime(2026, 12, 3), fileName: '注文書.pdf', storagePath: '11/c.pdf')],
      invoices: [
        PcInvoice(id: 1, invoiceNo: 'A-100', invoicedAt: DateTime(2026, 12, 5), amount: 33000, invoicePath: '11/i.pdf',
            invoiceFileName: '請求書.pdf', paidAt: DateTime(2026, 12, 20), paidAmount: 33000, paymentPath: '11/p.pdf'),
      ],
    ),
    const PcCase(id: 12, caseNo: 'PC-000012', status: PcStatus.confirmed, supplierName: '仕入先B', lines: [PcLine(id: 102, confirmed: 3)]),
  ],
  shipments: [
    PcShipment(
      id: 7,
      shipNo: 'SH-000007',
      status: 'shipped',
      shippedOn: DateTime(2026, 12, 10),
      invoice: const PcInvoiceTerms(consigneeName: 'Buyer Ltd.', invoiceNo: 'INV-7'),
      lines: const [PcPackLine(lineId: 101, pallet: 1, qty: 6, label: '商品A', unitPrice: 500)],
      docs: [
        PcDoc(id: 9, kind: 'invoice', version: 1, fileName: 'SH-000007_invoice.xlsx', path: 's7/inv.xlsx', at: DateTime(2026, 12, 9)),
        PcDoc(id: 10, kind: 'other:export_permit', version: 1, fileName: '許可書.pdf', path: 's7/permit.pdf', at: DateTime(2026, 12, 10)),
      ],
    ),
  ],
);

void main() {
  final l = AppLocalizationsJa();

  test('what goes in: the newest of each document, what came from the suppliers, their invoices and payments, the export papers', () {
    final plan = pcBundlePlan(l, _order);
    final paths = plan.files.map((f) => f.path).toList();
    expect(paths, contains('30_発注/発注書_v2_発注表.xlsx'));
    expect(paths.where((p) => p.contains('_v1_発注表')), isEmpty);
    expect(paths, contains('10_仕入/PC-000011_仕入先A/正式発注_2026-12-03_注文書.pdf'));
    expect(paths, contains('10_仕入/PC-000011_仕入先A/仕入先の請求書_A-100_請求書.pdf'));
    expect(paths, contains('20_輸出/SH-000007/輸出許可通知書_v1_許可書.pdf'));
    final inv = plan.files.firstWhere((f) => f.doc.startsWith(l.pcDocInvoice) && f.group == '輸出');
    expect([inv.party, inv.amount, inv.number], ['Buyer Ltd.', 3000.0, 'INV-7']);
    // Missing: B's invoice (ordered, none), the shipment's packing list and B/L.
    expect(plan.missing, containsAll([('仕入先の請求書', 'PC-000012 仕入先B'), ('パッキングリスト', 'SH-000007'), ('B/L・AWB', 'SH-000007')]));
    expect(plan.missing.where((m) => m.$1 == '輸出許可通知書'), isEmpty);
  });

  test('the ZIP: the index first (findable by date, amount, counterparty), then the files; the changes kept', () async {
    final (zip, files, missing) = await pcBundleZip(l, _order, (p) async => Uint8List.fromList([1, 2, 3]), [
      {'at': '2026-12-02T01:00:00Z', 'by': '山田', 'what': 'pc_orders', 'row_id': 1, 'op': 'update',
        'before': {'title': '発注'}, 'after': {'title': '12月の発注'}},
    ]);
    final a = ZipDecoder().decodeBytes(zip);
    expect(a.files.first.name, '00_目録_OD-000001.xlsx');
    expect(a.files.length, files + 1);
    expect(missing, 3);
    final sheets = readXlsxSheets(Uint8List.fromList(a.files.first.content as List<int>), keepRowNumbers: false);
    expect(sheets.map((s) => s.name), ['目録', '要約', '足りない書類', '変更記録', '保存について']);
    final index = sheets.first.rows;
    expect(index.first, ['区分', '書類', '日付', '取引先', '金額', '番号', 'ファイル']);
    expect(index.any((r) => r.contains('仕入先の請求書') && r.contains('2026-12-05') && r.contains('仕入先A') && r.contains('33000')), isTrue);
    expect(sheets[3].rows[1].sublist(1, 6), ['山田', 'pc_orders #1', 'title', '発注', '12月の発注']);
  });
}
