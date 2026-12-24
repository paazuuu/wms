import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/procurement/domain/order.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/procurement/presentation/order_detail_screen.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';
import '../../support/folds.dart';

PcStep _s(int id, PcStepKind k, DateTime at) => PcStep(id: id, kind: k, at: at);

/// Supplier A: answered, ordered, invoiced and paid, all delivered.
/// Supplier B: answered only, then let go (closed).
PcOrder _order({List<PcShipment> shipments = const []}) => PcOrder(
      id: 1,
      orderNo: 'OD-000001',
      classCode: 'AB12',
      wishDate: DateTime(2026, 10, 1),
      createdAt: DateTime(2026, 10, 1, 9),
      lines: const [
        PcOrderLine(id: 101, lineNo: 1, productCode: 'TN-1', name: '商品A', wished: 100, availableQty: 60, confirmed: 60,
            delivered: 60, per: [
              PcOrderPer(caseId: 11, lineId: 1, supplierName: '仕入先A', availableQty: 60, confirmed: 60, delivered: 60),
              PcOrderPer(caseId: 12, lineId: 2, supplierName: '仕入先B', availableQty: 40, available: 'partial'),
            ]),
      ],
      cases: [
        PcCase(
          id: 11,
          caseNo: 'PC-000011',
          supplierName: '仕入先A',
          status: PcStatus.delivered,
          lines: const [PcLine(id: 1, lineNo: 1, name: '商品A', wished: 100, availableQty: 60, confirmed: 60, delivered: 60)],
          steps: [
            _s(1, PcStepKind.inquiry, DateTime(2026, 10, 1, 9)),
            _s(2, PcStepKind.answer, DateTime(2026, 10, 3, 10)),
            _s(3, PcStepKind.confirm, DateTime(2026, 10, 6, 11)),
            _s(4, PcStepKind.delivery, DateTime(2026, 10, 20, 15)),
          ],
          invoices: [PcInvoice(id: 1, invoicedAt: DateTime(2026, 10, 8, 9), paidAt: DateTime(2026, 10, 10, 9))],
        ),
        PcCase(
          id: 12,
          caseNo: 'PC-000012',
          supplierName: '仕入先B',
          status: PcStatus.closed,
          lines: const [PcLine(id: 2, lineNo: 1, name: '商品A', wished: 100, availableQty: 40)],
          steps: [_s(5, PcStepKind.inquiry, DateTime(2026, 10, 1, 9)), _s(6, PcStepKind.answer, DateTime(2026, 10, 4, 10))],
        ),
      ],
      shipments: shipments,
    );

void main() {
  setUp(openAllFolds);
  test('the eight steps (④ merged into ③, 0293): done, under way, not begun — and when', () {
    final st = pcOrderStages(_order());
    expect([for (final s in st) s.state], [
      PcStageState.done, // 発注
      PcStageState.done, // 返信 (B, let go, no longer counts)
      PcStageState.done, // 最終案＝正式発注: A went past it
      PcStageState.done, // 納品: all A was ordered came
      PcStageState.done, // 請求・支払: A paid
      PcStageState.none, // 在庫整理
      PcStageState.none, // 出庫
      PcStageState.none, // インボイス
    ]);
    expect(st[1].first, DateTime(2026, 10, 3, 10));
    expect(st[1].last, DateTime(2026, 10, 4, 10));
    expect(st[4].state, PcStageState.done);
    expect(st[5].state, PcStageState.none);

    final packed = pcOrderStages(_order(shipments: [
      PcShipment(id: 5, shipNo: 'SH-000005', status: 'planned', orderQty: 40, createdAt: DateTime(2026, 10, 22)),
    ]));
    expect(packed[5].state, PcStageState.partial);
    final shipped = pcOrderStages(_order(shipments: [
      PcShipment(id: 5, shipNo: 'SH-000005', status: 'shipped', orderQty: 60, createdAt: DateTime(2026, 10, 22),
          shippedAt: DateTime(2026, 10, 25)),
    ]));
    expect(shipped[5].state, PcStageState.done);
    expect(shipped[7].state, PcStageState.none);
  });

  test('a supplier still in play holds a step back', () {
    final o = _order();
    final open = PcOrder(
      id: o.id,
      orderNo: o.orderNo,
      cases: [
        o.cases.first,
        PcCase(id: 13, caseNo: 'PC-000013', supplierName: '仕入先C', status: PcStatus.inquiry,
            steps: [_s(7, PcStepKind.inquiry, DateTime(2026, 10, 1, 9))]),
      ],
    );
    final st = pcOrderStages(open);
    expect(st[1].state, PcStageState.partial); // C has not answered
    expect(st[2].state, PcStageState.partial); // 最終案＝正式発注: C not yet
  });

  test('the list row: the furthest step reached', () {
    final r = PcOrderRow.fromJson(const {
      'id': 1, 'order_no': 'OD-000001', 'suppliers': [{'case_id': 1, 'supplier_name': 'A', 'status': 'confirmed', 'paid': true}],
      'reached': {'answer': true, 'confirm': true, 'invoice': true, 'delivery': false},
    });
    expect(r.furthest, PcStage.invoice);
    expect(r.suppliers.single.$5, isTrue);
  });

  testWidgets('an order: its steps, its suppliers side by side, its products and timeline', (tester) async {
    final repo = FakeProcurementRepository(orderList: [_order()]);
    await pumpPc(tester, const OrderDetailScreen(id: 1), repo, size: const Size(1600, 2200));
    expect(find.text('OD-000001'), findsOneWidget);
    expect(find.text('1. 発注'), findsOneWidget);
    expect(find.text('8. インボイス作成'), findsOneWidget);
    await orderTab(tester, 'suppliers');
    expect(find.byKey(const ValueKey('order-suppliers')), findsOneWidget);
    expect(find.text('仕入先A'), findsWidgets);
    expect(find.text('仕入先B'), findsWidgets);
    // Per supplier: 提供可能 / 正式発注.
    await orderTab(tester, 'products');
    expect(find.text('60 / 60'), findsOneWidget);
    expect(find.text('40'), findsWidgets);
    expect(find.text('-40'), findsWidgets);
    // The timeline names the supplier of each step.
    await orderTab(tester, 'log');
    expect(find.text('請求書を受領'), findsOneWidget);
    await orderTab(tester, 'suppliers');
    await tester.tap(find.text('PC-000011'));
    await tester.pumpAndSettle();
    expect(find.text('at /cases/11'), findsOneWidget);
  });

  testWidgets('another supplier asked for some of the lines', (tester) async {
    final repo = FakeProcurementRepository(orderList: [
      const PcOrder(id: 1, orderNo: 'OD-000001', lines: [
        PcOrderLine(id: 101, lineNo: 1, name: '商品A', wished: 10),
        PcOrderLine(id: 102, lineNo: 2, name: '商品B', wished: 5),
      ]),
    ]);
    await pumpPc(tester, const OrderDetailScreen(id: 1), repo);
    await orderTab(tester, 'suppliers');
    await tester.tap(find.byKey(const ValueKey('order-add-supplier')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('add-supplier-pick')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('テスト商事').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('2. 商品B'));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('add-supplier-save')));
    await tester.pumpAndSettle();
    final (order, supplier, name, lines) = repo.addedSuppliers.single;
    expect((order, supplier, name), (1, 5, 'テスト商事'));
    expect(lines, [101]);
  });

  testWidgets('an order fits a phone', (tester) async {
    final repo = FakeProcurementRepository(orderList: [_order()]);
    await pumpPc(tester, const OrderDetailScreen(id: 1), repo, size: const Size(390, 844));
    expect(tester.takeException(), isNull);
    for (final tab in ['todo', 'products', 'suppliers', 'ship', 'log']) {
      await tester.ensureVisible(find.byKey(ValueKey('order-tab-$tab')));
      await tester.pumpAndSettle();
      await orderTab(tester, tab);
      await tester.drag(find.byType(ListView).first, const Offset(0, -2000));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: tab);
    }
  });
}
