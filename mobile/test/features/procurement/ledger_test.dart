import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/core/export/xlsx.dart';
import 'package:wms_mobile/features/procurement/data/ledger.dart';
import 'package:wms_mobile/features/procurement/domain/order.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/procurement/presentation/ledger_screen.dart';
import 'package:wms_mobile/features/procurement/presentation/pc_ui.dart';
import 'package:wms_mobile/l10n/app_localizations_ja.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';
import '../../support/folds.dart';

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

PcOrderPer _per(int caseId, int lineId) => PcOrderPer(caseId: caseId, lineId: lineId);

// Supplier A (ordered, billed and paid) and B (asked, its answer came).
final _a = PcCase(
  id: 1,
  caseNo: 'PC-000050',
  supplierName: '新東光',
  status: PcStatus.confirmed,
  lines: const [
    PcLine(id: 11, lineNo: 1, productCode: 'TN-100B', wished: 100, available: 'yes', availableQty: 100, reply: 100, confirmed: 100,
        delivered: 100, shipped: 100, unitPrice: 10),
    PcLine(id: 13, lineNo: 3, productCode: 'TN-300B', wished: 7000, available: 'partial', availableQty: 1400, reply: 1400,
        confirmed: 1400, delivered: 1000, unitPrice: 2),
    PcLine(id: 14, lineNo: 4, productCode: 'TN-400B', wished: 30, available: 'no', availableQty: 0, confirmed: 0),
    PcLine(id: 15, lineNo: 5, productCode: 'TN-500B', wished: 20, available: 'yes', availableQty: 20, confirmed: 20, delivered: 25,
        planned: 30, unitPrice: 5),
    PcLine(id: 17, lineNo: 7, productCode: 'TN-700B', wished: 10, available: 'yes', availableQty: 10, confirmed: 0, cancelled: 10),
  ],
  invoices: [PcInvoice(id: 1, amount: 4290, invoicedAt: DateTime(2026, 12, 1), paidAmount: 4290, paidAt: DateTime(2026, 12, 2))],
);
const _b = PcCase(
  id: 2,
  caseNo: 'PC-000051',
  supplierName: '大阪玩具',
  status: PcStatus.answered,
  lines: [PcLine(id: 26, lineNo: 1, productCode: 'TN-600B', wished: 10)],
);

final ledgerOrder = PcOrder(
  id: 31,
  orderNo: 'OD-000031',
  lines: [
    PcOrderLine(id: 1, lineNo: 1, productCode: 'TN-100B', wished: 100, per: [_per(1, 11)]),
    const PcOrderLine(id: 2, lineNo: 2, productCode: 'TN-200B', wished: 50),
    PcOrderLine(id: 3, lineNo: 3, productCode: 'TN-300B', wished: 7000, per: [_per(1, 13)]),
    PcOrderLine(id: 4, lineNo: 4, productCode: 'TN-400B', wished: 30, per: [_per(1, 14)]),
    PcOrderLine(id: 5, lineNo: 5, productCode: 'TN-500B', wished: 20, per: [_per(1, 15)]),
    PcOrderLine(id: 6, lineNo: 6, productCode: 'TN-600B', wished: 10, per: [_per(2, 26)]),
    PcOrderLine(id: 7, lineNo: 7, productCode: 'TN-700B', wished: 10, per: [_per(1, 17)]),
  ],
  cases: [_a, _b],
);

void main() {
  setUp(openAllFolds);
  final picker = _Picker();
  setUpAll(() => FilePicker.platform = picker);

  test('every product followed to where it ended, and what does not add up', () {
    final g = pcLedger(ledgerOrder);
    final byNo = {for (final r in g.rows) r.line.lineNo: r};
    expect(byNo[1]!.state, PcLedgerState.shipped);
    expect(byNo[1]!.issues, isEmpty);
    expect(byNo[1]!.closed, isTrue);
    // Asked of no one: left out.
    expect(byNo[2]!.state, PcLedgerState.nowhere);
    expect(byNo[2]!.issues, [const PcLedgerIssue(PcLedgerIssueKind.notAsked)]);
    // 一部: 400 still to come, and 5,600 of the wish with no one.
    expect(byNo[3]!.state, PcLedgerState.waiting);
    expect(byNo[3]!.owed, 400);
    expect(byNo[3]!.issues, [const PcLedgerIssue(PcLedgerIssueKind.short, 5600)]);
    // なし, and no one else asked.
    expect(byNo[4]!.state, PcLedgerState.notOrdered);
    expect(byNo[4]!.issues, [const PcLedgerIssue(PcLedgerIssueKind.short, 30)]);
    // 5 too many came; 30 on pallets of the 25 that came.
    expect(byNo[5]!.issues, [
      const PcLedgerIssue(PcLedgerIssueKind.overDelivered, 5),
      const PcLedgerIssue(PcLedgerIssueKind.overShipped, 5),
    ]);
    expect(byNo[5]!.level, PcLedgerLevel.red);
    // The answer came and said nothing of it.
    expect(byNo[6]!.state, PcLedgerState.asking);
    expect(byNo[6]!.issues, [const PcLedgerIssue(PcLedgerIssueKind.noAnswer)]);
    // Cancelled whole: ended, nothing short.
    expect(byNo[7]!.state, PcLedgerState.cancelled);
    expect(byNo[7]!.closed, isTrue);
    expect((g.products, g.closedProducts, g.red, g.yellow), (7, 2, 2, 3));
    // A: ordered 3,900 before tax, billed 4,290 (10%), paid as billed.
    final m = g.money.single;
    expect((m.ordered, m.billMatches, m.paidOff), (3900.0, true, false));
  });

  test('a bill that is not the order, and a payment twice', () {
    final c = PcCase(
      id: 1,
      caseNo: 'PC-1',
      status: PcStatus.confirmed,
      lines: const [PcLine(id: 1, confirmed: 10, unitPrice: 100)],
      invoices: [
        PcInvoice(id: 1, amount: 1500, paidAmount: 1500, paidAt: DateTime(2026, 12, 1)),
        PcInvoice(id: 2, paidAmount: 1500, paidAt: DateTime(2026, 12, 2)),
      ],
    );
    final m = pcLedger(PcOrder(id: 1, orderNo: 'OD-1', cases: [c])).money.single;
    expect(m.billMatches, isFalse);
    expect(m.paidOff, isTrue);
  });

  test('the ledger as Excel: what to check first, every line, the totals and the money', () {
    final l = AppLocalizationsJa();
    final sheets = readXlsxSheets(pcLedgerXlsx(l, ledgerOrder), keepRowNumbers: false);
    expect(sheets.map((s) => s.name), ['要確認', '全明細', '合計と金額', '変更履歴']);
    final issues = sheets[0].rows.map((r) => r.join('|')).toList();
    expect(issues.any((r) => r.contains('TN-200B') && r.contains('要修正') && r.contains('どの仕入先にも出していません')), isTrue);
    expect(issues.any((r) => r.contains('TN-500B') && r.contains('正式発注より 5 多く納品されています')), isTrue);
    final all = sheets[1].rows.map((r) => r.join('|')).toList();
    expect(all.any((r) => r.contains('TN-300B') && r.contains('未納 400')), isTrue);
    expect(sheets[2].rows.map((r) => r.join('|')).any((r) => r.startsWith('新東光|3900') && r.contains('一致')), isTrue);
    expect(pcLedgerFileName(l, ledgerOrder, DateTime(2026, 12, 16)), '【社内確認】20261216_OD-000031_商品台帳.xlsx');
  });

  testWidgets('on the order: the count of what to look at, and the Excel kept as an internal document', (tester) async {
    final repo = FakeProcurementRepository();
    await pumpPc(tester, Scaffold(body: SingleChildScrollView(child: PcLedgerCard(ledgerOrder))), repo, size: const Size(1400, 1000));
    expect(find.text('商品 7 件のうち完了 2 件・要修正 2 行・確認 3 行'), findsOneWidget);
    expect(find.textContaining('どの仕入先にも出していません'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('ledger-xlsx')));
    await tester.pumpAndSettle();
    expect(repo.docs.single.$2, 'comparison');
    expect(repo.docs.single.$3, matches(RegExp(r'^【社内確認】\d{8}_OD-000031_商品台帳\.xlsx$')));
    expect(repo.docSlots.single, pcLedgerSlot);
    // Saved under its number in the order (0284).
    expect(picker.saved.last, 'OD-000001-001_${repo.docs.single.$3}');
    // The whole ledger, and only what to look at.
    await tester.tap(find.byKey(const ValueKey('ledger-open')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('ledger-screen')), findsOneWidget);
    final table = find.byType(DataTable).first;
    expect(find.descendant(of: table, matching: find.text('TN-100B')), findsWidgets);
    await tester.tap(find.byKey(const ValueKey('ledger-only-issues')));
    await tester.pumpAndSettle();
    expect(find.descendant(of: table, matching: find.text('TN-100B')), findsNothing);
    expect(find.descendant(of: table, matching: find.text('TN-200B')), findsWidgets);
  });

  test('who a document is for: what goes out, what is ours, what came in', () {
    expect(pcDocAudience('order_sheet'), PcAudience.outward);
    expect(pcDocAudience('packing_list'), PcAudience.outward);
    expect(pcDocAudience('invoice'), PcAudience.outward);
    expect(pcDocAudience('other:cancel_notice'), PcAudience.outward);
    expect(pcDocAudience('comparison'), PcAudience.inward);
    expect(pcDocAudience('other:export_permit'), PcAudience.received);
    expect(pcDocAudience('order_sheet', received: true), PcAudience.received);
  });
}
