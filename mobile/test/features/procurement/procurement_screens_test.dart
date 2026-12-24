import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/home/presentation/dashboard_screen.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/procurement/presentation/case_detail_screen.dart';
import 'package:wms_mobile/features/procurement/domain/order.dart';
import 'package:wms_mobile/features/procurement/presentation/orders_screen.dart';
import 'package:wms_mobile/features/procurement/presentation/invoice_screen.dart';
import 'package:wms_mobile/features/procurement/presentation/lines_editor.dart';
import 'package:wms_mobile/features/procurement/presentation/pc_ui.dart';
import 'package:wms_mobile/features/procurement/presentation/step_screen.dart';
import 'package:wms_mobile/l10n/app_localizations_ja.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

PcCase _case() => PcCase(
      id: 1,
      caseNo: 'PC-000001',
      status: PcStatus.answered,
      supplierName: 'テスト商事',
      warehouseName: '東京倉庫',
      classCode: 'AB12',
      wishDate: DateTime(2026, 11, 13),
      lines: const [
        PcLine(id: 11, lineNo: 1, janCode: '4909999000014', name: '商品A', wished: 100, available: 'partial', availableQty: 80),
        PcLine(id: 12, lineNo: 2, janCode: '4909999000021', name: '商品B', wished: 10, available: 'no', availableQty: 0),
        PcLine(id: 13, lineNo: 3, productCode: 'XY-9', name: '追加品', availableQty: 5, addedAtStep: 'answer'),
      ],
      steps: [
        PcStep(id: 1, kind: PcStepKind.inquiry, at: DateTime(2026, 11, 13, 9), fileName: '希望_20261113.xlsx', lines: 2),
        PcStep(id: 2, kind: PcStepKind.answer, at: DateTime(2026, 11, 16, 15, 30), lines: 3, by: '山田'),
      ],
    );

/// [screen] opened over a page (as the case screen opens it), so it can
/// close itself.
Widget _over(Widget screen) => Builder(
      builder: (context) => Center(
        child: TextButton(
          onPressed: () => Navigator.of(context).push(MaterialPageRoute<bool>(builder: (_) => screen)),
          child: const Text('open'),
        ),
      ),
    );

Future<void> _open(WidgetTester tester) async {
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the dashboard puts the lines 35 days past their wish first', (tester) async {
    final repo = FakeProcurementRepository(
      dash: const PcDashboard(alerts: 1, byStatus: {PcStatus.confirmed: 2}, stockLines: 3, plannedShipments: 1),
      alertList: [
        PcAlert(caseId: 1, caseNo: 'PC-000001', days: 40, label: '商品A', target: 80, shipped: 20, delivered: 75,
            supplierName: 'テスト商事', classCode: 'AB12', wishDate: DateTime(2026, 10, 28)),
      ],
    );
    await pumpPc(tester, const DashboardScreen(), repo);
    expect(find.text('発注日から35日以上出庫していない商品'), findsOneWidget);
    // One line: the days, what, which case and supplier; the numbers on hover.
    final line = find.textContaining('商品A', findRichText: true);
    expect(line, findsOneWidget);
    expect(find.textContaining('テスト商事', findRichText: true), findsOneWidget);
    expect(find.text('40日'), findsOneWidget);
    expect(find.byWidgetPredicate((w) => w is Tooltip && (w.message ?? '').contains('出庫 20 / 80')), findsOneWidget);
    await tester.tap(line);
    await tester.pumpAndSettle();
    expect(find.text('at /cases/1'), findsOneWidget);
  });

  testWidgets('the dashboard says when nothing is overdue', (tester) async {
    await pumpPc(tester, const DashboardScreen(), FakeProcurementRepository());
    expect(find.text('該当する商品はありません'), findsOneWidget);
  });

  testWidgets('a case shows the wish against what can be given, and its timeline', (tester) async {
    final repo = FakeProcurementRepository(cases: [_case()]);
    await pumpPc(tester, const CaseDetailScreen(id: 1), repo);
    expect(find.text('PC-000001'), findsOneWidget);
    expect(find.text('差(提供−希望)'), findsOneWidget);
    expect(find.text('-20'), findsWidgets);
    expect(find.text('なし'), findsOneWidget);
    expect(find.text('追加品'), findsOneWidget);
    // In the history, and under its step in the large flow at the top.
    expect(find.text('2026/11/16 15:30'), findsNWidgets(2));
    expect(find.text('+3日'), findsOneWidget);
    // The next step stands out.
    expect(find.widgetWithText(FilledButton, '最終案（数量の調整）を記録'), findsOneWidget);
  });

  testWidgets('recording a delivery: fill with the rest, change one, send only the filled', (tester) async {
    const c = PcCase(
      id: 1,
      caseNo: 'PC-000001',
      status: PcStatus.confirmed,
      lines: [
        PcLine(id: 11, lineNo: 1, janCode: '4909999000014', name: '商品A', wished: 100, confirmed: 80, delivered: 30),
        PcLine(id: 12, lineNo: 2, janCode: '4909999000021', name: '商品B', wished: 10, confirmed: 10),
      ],
    );
    final repo = FakeProcurementRepository(cases: [c]);
    await pumpPc(tester, _over(const StepScreen(pcCase: c, kind: PcStepKind.delivery)), repo);
    await _open(tester);
    await tester.tap(find.byKey(const ValueKey('step-fill')));
    await tester.pump();
    expect(find.widgetWithText(TextField, '50'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('pc-qty-1')), '');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('step-save')));
    await tester.pumpAndSettle();
    expect(repo.steps, hasLength(1));
    final (id, kind, lines, at) = repo.steps.single;
    expect(id, 1);
    expect(kind, PcStepKind.delivery);
    expect(lines.single.id, 11);
    expect(lines.single.toStepJson(PcStepKind.delivery)['delivered_qty'], 50);
    expect(at, isNotNull);
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('a reply shows the wish and the offer beside it, and the gap as typed', (tester) async {
    final c = _case();
    final repo = FakeProcurementRepository(cases: [c]);
    await pumpPc(tester, _over(StepScreen(pcCase: c, kind: PcStepKind.reply)), repo);
    await _open(tester);
    expect(find.text('希望'), findsOneWidget);
    expect(find.text('提供可能'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('pc-qty-0')), '70');
    await tester.pump();
    expect(find.text('-30'), findsOneWidget);
  });

  testWidgets('orders picked by 識別コード can all be re-ordered', (tester) async {
    final repo = FakeProcurementRepository(orderRows: [
      const PcOrderRow(id: 1, orderNo: 'OD-000001', classCode: 'AB12', lineCount: 2, wished: 10, confirmed: 8,
          suppliers: [(1, 'テスト商事', PcStatus.delivered, true, true)],
          reached: {PcStage.answer, PcStage.confirm, PcStage.invoice, PcStage.delivery}),
    ]);
    await pumpPc(tester, const OrdersScreen(), repo);
    expect(find.text('OD-000001'), findsOneWidget);
    expect(find.text('請求・支払'), findsOneWidget); // the furthest step reached
    expect(find.text('テスト商事'), findsOneWidget);
    expect(find.byKey(const ValueKey('orders-reorder')), findsNothing);
    await tester.enterText(find.byKey(const ValueKey('orders-class')), 'ab12');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(repo.listed.last.classCode, 'AB12');
    await tester.tap(find.byKey(const ValueKey('orders-reorder')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, '再注文'));
    await tester.pumpAndSettle();
    expect(repo.orderReorders, [1]);
  });

  testWidgets('an order with a bill not paid is red, one with goods and nothing recorded yellow; only the unpaid on a tap',
      (tester) async {
    final repo = FakeProcurementRepository(orderRows: [
      PcOrderRow.fromJson(const {
        'id': 1,
        'order_no': 'OD-000001',
        'suppliers': [
          {'case_id': 1, 'supplier_name': 'テスト通商', 'status': 'delivered', 'invoiced': true, 'unpaid': 330000, 'unpaid_bills': 1,
            'delivered': true, 'pay_recorded': true},
          {'case_id': 2, 'supplier_name': 'テスト玩具', 'status': 'delivered', 'unpaid_bills': 0, 'delivered': true, 'pay_recorded': true},
        ],
      }),
      PcOrderRow.fromJson(const {
        'id': 2,
        'order_no': 'OD-000002',
        'suppliers': [
          {'case_id': 3, 'supplier_name': 'テスト玩具', 'status': 'delivered', 'unpaid_bills': 0, 'delivered': true, 'pay_recorded': false},
        ],
      }),
      const PcOrderRow(id: 3, orderNo: 'OD-000003'),
    ]);
    await pumpPc(tester, const OrdersScreen(), repo);
    expect(find.text('未払い 330,000円（テスト通商）'), findsOneWidget);
    expect(find.byKey(const ValueKey('order-unpaid-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('order-unpaid-2')), findsNothing);
    expect(find.text('納品あり・請求と支払が未記録（テスト玩具）'), findsOneWidget);
    expect(find.byKey(const ValueKey('order-unrecorded-1')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('orders-unpaid')));
    await tester.pumpAndSettle();
    expect(find.text('OD-000001'), findsOneWidget);
    expect(find.text('OD-000002'), findsNothing);
    expect(find.text('OD-000003'), findsNothing);
  });

  testWidgets('a misread line corrected by hand: every field, and why', (tester) async {
    final repo = FakeProcurementRepository(cases: [_case()]);
    await pumpPc(tester, const CaseDetailScreen(id: 1), repo);
    await tester.tap(find.text('商品B'));
    await tester.pumpAndSettle();
    expect(find.text('2行目を修正'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('fix-name')), '商品B（正）');
    await tester.enterText(find.byKey(const ValueKey('fix-en')), 'Notebook');
    await tester.enterText(find.byKey(const ValueKey('fix-why')), '読み違い');
    await tester.tap(find.byKey(const ValueKey('fix-save')));
    await tester.pumpAndSettle();
    final (line, removed, why) = repo.savedLines.single;
    expect(line.id, 12);
    expect(line.name, '商品B（正）');
    expect(line.nameEn, 'Notebook');
    expect(line.wished, 10);
    expect(removed, isFalse);
    expect(why, '読み違い');
  });

  testWidgets('the timeline shows the invoice, the payment and a correction in time order, newest first', (tester) async {
    final c = _case();
    final withMore = PcCase(
      id: c.id, caseNo: c.caseNo, status: PcStatus.confirmed, lines: c.lines, steps: c.steps,
      invoices: [
        PcInvoice(id: 1, invoiceNo: 'INV-7', invoicedAt: DateTime(2026, 11, 20, 10), amount: 12000,
            invoiceFileName: '請求書.pdf', invoicePath: '1/inv.pdf', paidAt: DateTime(2026, 11, 25, 15), paidAmount: 12000),
      ],
      changes: [
        PcChange(id: 1, lineId: 12, at: DateTime(2026, 11, 17, 9), by: '山田', fields: const {'name': ('商品B', '商品B（正）')}),
      ],
    );
    await pumpPc(tester, CaseDetailScreen(id: withMore.id), FakeProcurementRepository(cases: [withMore]), size: const Size(1400, 2600));
    expect(find.text('請求書あり'), findsOneWidget);
    expect(find.text('支払済み'), findsOneWidget);
    final titles = ['仕入先の返信', '修正', '請求書を受領', '支払（振込）'];
    final ys = [for (final t in titles) tester.getTopLeft(find.text(t).last).dy];
    expect(ys, orderedEquals([...ys]..sort((a, b) => b.compareTo(a))));
    expect(find.text('請求書.pdf'), findsOneWidget);
    expect(find.textContaining('商品名 商品B → 商品B（正）'), findsOneWidget);
    // The invoice step is next once ordered and not yet paid… here paid, so delivery.
    expect(find.widgetWithText(FilledButton, '納品を記録'), findsOneWidget);
  });

  testWidgets('請求書・支払: number, amount, paid in full, unit prices', (tester) async {
    const c = PcCase(
      id: 1,
      caseNo: 'PC-000001',
      status: PcStatus.confirmed,
      lines: [PcLine(id: 11, lineNo: 1, name: '商品A', confirmed: 10), PcLine(id: 12, lineNo: 2, name: '商品B', confirmed: 5, unitPrice: 300)],
    );
    final repo = FakeProcurementRepository(cases: [c]);
    await pumpPc(tester, _over(const InvoiceScreen(pcCase: c)), repo);
    await _open(tester);
    await openPanel(tester, 'bill');
    await tester.enterText(find.byKey(const ValueKey('invoice-no')), 'INV-7');
    await tester.enterText(find.byKey(const ValueKey('invoice-amount')), '13,500');
    await tester.pump();
    await openPanel(tester, 'pay');
    await tester.tap(find.text('請求金額どおり支払'));
    await tester.enterText(find.byKey(const ValueKey('price-11')), '1200');
    await tester.pump();
    expect(find.text('請求書の照合 · 合計 13,500'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('invoice-save')));
    await tester.pumpAndSettle();
    final p = repo.invoices.single;
    expect(p['invoice_no'], 'INV-7');
    expect(p['amount'], 13500);
    expect(p['paid_amount'], 13500);
    expect(p['paid_at'], isNotNull);
    expect(p['invoiced_at'], isNotNull);
    expect(p['lines'], [{'line_id': 11, 'unit_price': 1200.0}]);
    expect(find.text('open'), findsOneWidget);
  });

  test("rows read from a file: each 品番's JAN found (in rounds), and a JAN not the 品番's marked", () async {
    final l = AppLocalizationsJa();
    final repo = FakeProcurementRepository()
      ..perRound = 2
      ..found = {
        'TN-1': const PcFoundJan(jan: '4909999000014', source: 'library'),
        'XY-9': const PcFoundJan(jan: '4909999000038', source: 'web', url: 'https://e.example/xy9'),
        'OK-1': const PcFoundJan(jan: '4909999000021', source: 'catalog'),
      };
    final rows = [
      // A line of the case, its JAN the 品番's, the file's JAN not the case's.
      PcEditRow(const PcLine(id: 11, lineNo: 1, janCode: '4909999000014', productCode: 'TN-1'),
          read: const PcLine(productCode: 'TN-1', janCode: '4909999000021')),
      // New, its JAN not the 品番's.
      PcEditRow(const PcLine(productCode: 'XY-9', janCode: '4909999000014'),
          fromFile: true, read: const PcLine(productCode: 'XY-9', janCode: '4909999000014')),
      // New, no JAN in the file: the 品番's is offered, nothing is wrong.
      PcEditRow(const PcLine(productCode: 'OK-1'), fromFile: true, read: const PcLine(productCode: 'OK-1')),
      // Typed by hand: not looked up.
      PcEditRow(const PcLine(productCode: 'HAND-1')),
    ];
    final rounds = <(int, int)>[];
    expect(await pcApplyFoundJans(repo, rows, l, progress: (a, b) => rounds.add((a, b))), 2);
    expect(repo.findRounds, [['TN-1', 'XY-9', 'OK-1'], ['OK-1']]);
    expect(rounds, [(2, 3), (3, 3)]);
    expect(rows[0].warning, contains('4909999000021'));
    expect(rows[1].warning, allOf(contains('4909999000014'), contains('4909999000038'), contains('AI検索')));
    expect(rows[1].janMismatch, isTrue);
    expect(rows[2].warning, isNull);
    expect(rows[2].found?.jan, '4909999000021');
    expect(rows[3].found, isNull);
    // What was found goes with the line.
    final sent = rows[1].toLine(PcStepKind.inquiry).toStepJson(PcStepKind.inquiry);
    expect([sent['jan_found'], sent['jan_found_source'], sent['jan_found_url']],
        ['4909999000038', 'web', 'https://e.example/xy9']);
    for (final r in rows) {
      r.dispose();
    }
  });

  testWidgets('the editor: the JAN found beside the file\'s, red when it differs, taken with one tap', (tester) async {
    final row = PcEditRow(const PcLine(productCode: 'XY-9', janCode: '4909999000014'), fromFile: true)
      ..found = const PcFoundJan(jan: '4909999000038', source: 'web');
    final ok = PcEditRow(const PcLine(productCode: 'TN-1', janCode: '4909999000021'), fromFile: true)
      ..found = const PcFoundJan(jan: '4909999000021', source: 'library');
    await pumpPc(
        tester,
        Scaffold(
          body: StatefulBuilder(
            builder: (_, set) => PcLinesEditor(rows: [row, ok], kind: PcStepKind.inquiry, onChanged: () => set(() {})),
          ),
        ),
        FakeProcurementRepository());
    expect(find.text('JAN（品番から）'), findsOneWidget);
    expect(find.text('AI検索（ネット）'), findsOneWidget);
    expect(find.byIcon(Icons.error), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    await tester.tap(find.byTooltip('このJANにする'));
    await tester.pump();
    expect(row.jan.text, '4909999000038');
    expect(row.janMismatch, isFalse);
    expect(find.byIcon(Icons.error), findsNothing);
  });

  testWidgets('a case: lines whose JAN is not their 品番\'s are red, and corrected to it', (tester) async {
    final repo = FakeProcurementRepository(cases: [
      const PcCase(id: 1, caseNo: 'PC-000001', status: PcStatus.answered, lines: [
        PcLine(id: 11, lineNo: 1, name: '商品A', productCode: 'TN-1', janCode: '4909999000014', janFound: '4909999000021',
            janFoundSource: 'web', wished: 10),
        PcLine(id: 12, lineNo: 2, name: '商品B', productCode: 'TN-2', janCode: '4909999000038', janFound: '4909999000038',
            janFoundSource: 'library', wished: 5),
      ]),
    ]);
    await pumpPc(tester, const CaseDetailScreen(id: 1), repo);
    expect(find.byKey(const ValueKey('jan-mismatch-banner')), findsOneWidget);
    expect(find.textContaining('1件あります'), findsOneWidget);
    await tester.tap(find.text('商品A'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('fix-take-found')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('fix-save')));
    await tester.pumpAndSettle();
    final (line, _, why) = repo.savedLines.single;
    expect(line.janCode, '4909999000021');
    expect(why, '品番から見つけたJANに修正');
    // Or all at once, from the banner.
    await tester.tap(find.byKey(const ValueKey('take-all-found')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, '品番のJANにそろえる'));
    await tester.pumpAndSettle();
    expect(repo.takenJans, [11]);
  });
}
