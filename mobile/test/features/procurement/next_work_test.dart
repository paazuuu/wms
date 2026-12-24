import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/core/export/xlsx.dart';
import 'package:wms_mobile/features/procurement/data/pc_export.dart';
import 'package:wms_mobile/features/procurement/domain/order.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/procurement/presentation/case_detail_screen.dart';
import 'package:wms_mobile/features/procurement/presentation/documents_screen.dart';
import 'package:wms_mobile/features/procurement/presentation/next_work.dart';
import 'package:wms_mobile/features/procurement/presentation/order_detail_screen.dart';
import 'package:wms_mobile/l10n/app_localizations_ja.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

PcCase _c(int id, PcStatus st, {List<PcInvoice> invoices = const [], List<PcLine>? lines}) => PcCase(
      id: id,
      caseNo: 'PC-00000$id',
      supplierName: '仕入先$id',
      status: st,
      orderId: 1,
      orderNo: 'OD-000001',
      lines: lines ??
          [PcLine(id: id * 10, lineNo: 1, productCode: 'TN-$id', name: '商品$id', wished: 10, availableQty: 8, reply: 8)],
      invoices: invoices,
    );

final _paid = [PcInvoice(id: 1, invoicedAt: DateTime(2026, 12, 1), paidAt: DateTime(2026, 12, 2))];

PcOrder _order() => PcOrder(
      id: 1,
      orderNo: 'OD-000001',
      classCode: 'AB12',
      lines: const [PcOrderLine(id: 1, lineNo: 1, name: '商品4', wished: 10, delivered: 6, shipped: 2)],
      cases: [
        _c(1, PcStatus.inquiry),
        _c(2, PcStatus.replied),
        _c(3, PcStatus.confirmed),
        _c(4, PcStatus.delivered, invoices: _paid),
      ],
    );

/// The save dialog, answered at once.
class _Picker extends FilePicker {
  final saved = <String>[];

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
    saved.add(fileName ?? '');
    return fileName;
  }
}

void main() {
  final l = AppLocalizationsJa();
  final picker = _Picker();
  setUpAll(() => FilePicker.platform = picker);

  test('each case waits for the step after where it stands, with the paper to send', () {
    expect(pcNextStep(_c(1, PcStatus.inquiry)), PcStepKind.answer);
    expect(pcNextStep(_c(1, PcStatus.answered)), PcStepKind.reply);
    // ③ is the order (0293): one left at 返答 goes on as ordered.
    expect(pcNextStep(_c(1, PcStatus.replied)), PcStepKind.delivery);
    // The bill comes with the goods or after them (0315).
    expect(pcNextStep(_c(1, PcStatus.confirmed)), PcStepKind.delivery);
    expect(pcNextStep(_c(1, PcStatus.confirmed, invoices: _paid)), PcStepKind.delivery);
    expect(pcNextStep(_c(1, PcStatus.delivered)), PcStepKind.invoice);
    expect(pcNextStep(_c(1, PcStatus.delivered, invoices: _paid)), isNull);
    expect(pcNextStep(_c(1, PcStatus.closed)), isNull);
    expect(pcSendDoc(_c(1, PcStatus.inquiry)), PcSendDoc.orderSheet);
    expect(pcSendDoc(_c(1, PcStatus.answered)), PcSendDoc.comparison);
    expect(pcSendDoc(_c(1, PcStatus.replied)), PcSendDoc.finalOffer);
    expect(pcSendDoc(_c(1, PcStatus.confirmed)), PcSendDoc.purchaseOrder);
    expect(pcSendDoc(_c(1, PcStatus.confirmed, invoices: _paid)), isNull);
  });

  test('the final offer and the purchase order carry the counts asked for now', () {
    final c = _c(1, PcStatus.confirmed, lines: const [
      PcLine(id: 1, lineNo: 1, janCode: '4909999000014', productCode: 'TN-1', name: '商品A', wished: 10, availableQty: 8, reply: 7,
          confirmed: 7),
      PcLine(id: 2, lineNo: 2, janCode: '4909999000021', productCode: 'TN-2', name: '商品B', wished: 5, availableQty: 0, reply: 0),
    ]);
    final offer = readXlsx(buildOrderSheetXlsx(l, c, PcStepKind.reply)).map((r) => r.join('|')).join('\n');
    expect(offer, contains('最終案（数量の調整）'));
    expect(offer, contains('OD-000001'));
    expect(offer, contains('TN-2')); // every line, even the one at 0
    final po = readXlsx(buildOrderSheetXlsx(l, c, PcStepKind.confirm));
    final flat = po.map((r) => r.join('|')).join('\n');
    expect(flat, contains('正式発注書'));
    expect(flat, contains('4909999000014'));
    expect(flat, isNot(contains('TN-2'))); // nothing ordered of it
  });

  testWidgets('the order says what each supplier waits for, and the step opens right there', (tester) async {
    final repo = FakeProcurementRepository(orderList: [_order()], cases: _order().cases);
    await pumpPc(tester, const OrderDetailScreen(id: 1), repo, size: const Size(1600, 1400));
    final next = find.byKey(const ValueKey('order-next-work'));
    expect(find.descendant(of: next, matching: find.text('発注書（Excel①）を出力')), findsOneWidget);
    expect(find.descendant(of: next, matching: find.text('最終案を出力')), findsOneWidget);
    expect(find.descendant(of: next, matching: find.text('正式発注書を出力')), findsOneWidget);
    // Delivered and paid: nothing waits, but any step can still be recorded again.
    expect(find.byKey(const ValueKey('next-step-4')), findsNothing);
    expect(find.descendant(of: find.byKey(const ValueKey('next-4')), matching: find.text('この仕入先の段階はすべて済んでいます')),
        findsOneWidget);
    expect(find.byKey(const ValueKey('next-more-4')), findsOneWidget);
    expect(find.descendant(of: next, matching: find.text('納品済みで未出庫 4 点')), findsOneWidget);

    // The final offer goes out and is kept as a version of the 発注書.
    await tester.tap(find.byKey(const ValueKey('next-send-2')));
    await tester.pumpAndSettle();
    expect(repo.docs.single.$2, 'order_sheet');
    expect(repo.docs.single.$1.caseId, 2);
    expect(repo.docs.single.$3, 'PC-000002_最終案（数量の調整）.xlsx');

    // 返信 recorded from the order itself.
    await tester.tap(find.byKey(const ValueKey('next-step-1')));
    await tester.pumpAndSettle();
    expect(find.text('PC-000001 · 仕入先の返信'), findsOneWidget);
    expect(picker.saved, contains('OD-000001-001_PC-000002_最終案（数量の調整）.xlsx'));
  });

  testWidgets('packing starts from the order with its 識別コード', (tester) async {
    final repo = FakeProcurementRepository(orderList: [_order()]);
    await pumpPc(tester, const OrderDetailScreen(id: 1), repo, size: const Size(1600, 1400));
    await tester.tap(find.byKey(const ValueKey('next-go-packing')));
    await tester.pumpAndSettle();
    expect(find.text('at /shipments/new?class=AB12&ai=1'), findsOneWidget);
  });

  testWidgets('a case shows 今 and the step to record, the rest below', (tester) async {
    final c = _c(2, PcStatus.replied);
    await pumpPc(tester, CaseDetailScreen(id: c.id), FakeProcurementRepository(cases: [c]));
    final card = find.byKey(const ValueKey('case-next-work'));
    // ③ is the order (0293): a case left at 返答 goes on to the delivery (0315).
    expect(find.descendant(of: card, matching: find.text('今: 納品')), findsOneWidget);
    expect(find.descendant(of: card, matching: find.byKey(const ValueKey('send-finalOffer'))), findsOneWidget);
    // 最終案のまま is the main one; the step in the heading is beside it, the others in the pull-down.
    expect(tester.widget(find.byKey(const ValueKey('step-delivery'))), isA<OutlinedButton>());
    expect(find.descendant(of: card, matching: find.byKey(const ValueKey('step-delivery'))), findsOneWidget);
    expect(find.byKey(const ValueKey('step-invoice')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('step-others')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('step-confirm')), findsOneWidget);
    expect(find.byKey(const ValueKey('step-invoice')), findsOneWidget);
  });

  testWidgets('書類 lists what came from the suppliers too, only to download', (tester) async {
    final repo = FakeProcurementRepository()
      ..docRows = [
        PcDocRow(PcDoc(id: 0, kind: 'received', version: 1, fileName: 'kaishin.xlsx', path: '3/9/kaishin.xlsx',
                at: DateTime(2026, 12, 3), caseId: 3, orderId: 1),
            orderNo: 'OD-000001', caseNo: 'PC-000003', supplierName: '仕入先3', received: true, sub: 'answer'),
        PcDocRow(PcDoc(id: 0, kind: 'received', version: 1, fileName: 'furikomi.pdf', path: '3/inv1_payment/f.pdf',
                at: DateTime(2026, 12, 4), caseId: 3),
            received: true, sub: 'payment_file'),
      ];
    await pumpPc(tester, const DocumentsScreen(), repo);
    expect(find.text('仕入先の返信'), findsOneWidget);
    expect(find.text('振込控え'), findsOneWidget);
    expect(find.byKey(const ValueKey('doc-office-0')), findsNothing);
    expect(find.byKey(const ValueKey('doc-more-0')), findsNothing);
    expect(find.byTooltip('ダウンロード'), findsNWidgets(2));
    await tapMenu(tester, 'docs-kind', 'docs-kind-received');
    await tester.pumpAndSettle();
    expect(repo.docsAsked.last.$1, 'received');
  });
}
