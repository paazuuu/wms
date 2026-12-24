import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/core/export/xlsx.dart';
import 'package:wms_mobile/core/ui/local_prefs.dart';
import 'package:wms_mobile/features/procurement/data/cancel_notice.dart';
import 'package:wms_mobile/l10n/app_localizations_ja.dart';
import 'package:wms_mobile/features/procurement/domain/order.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/procurement/presentation/order_complete.dart';
import 'package:wms_mobile/features/procurement/presentation/order_detail_screen.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

// 取引を最後まで (0266): what did not come cancelled, then the order completed.
PcOrder _order({required int confirmed, required int delivered, required int shipped, String shipment = 'planned', DateTime? wish}) =>
    PcOrder(
      id: 1,
      orderNo: 'OD-000001',
      wishDate: wish,
      cases: [
        PcCase(id: 11, caseNo: 'PC-000011', status: PcStatus.confirmed, supplierName: '仕入先A', lines: [
          PcLine(id: 101, lineNo: 1, productCode: 'ZZ-1', name: '商品A', confirmed: confirmed, delivered: delivered, shipped: shipped),
          const PcLine(id: 102, lineNo: 2, productCode: 'ZZ-2', name: '商品B', confirmed: 5, delivered: 5, shipped: 5),
        ]),
      ],
      shipments: [PcShipment(id: 7, shipNo: 'SH-000007', status: shipment)],
    );

class _Picker extends FilePicker {
  @override
  Future<String?> saveFile({
    String? dialogTitle,
    String? fileName,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Uint8List? bytes,
    bool lockParentWindow = false,
  }) async =>
      fileName;
}

void main() {
  setUpAll(() => FilePicker.platform = _Picker());
  // What one test opened is folded again for the next.
  setUp(() => writeLocalPref('fold.order-undelivered-waiting', '0'));

  test('the lines still waited for, and when the order can be completed', () {
    final waiting = _order(confirmed: 10, delivered: 6, shipped: 6);
    expect(pcUndelivered(waiting).single.$2.map((x) => x.id), [101]);
    expect(pcOrderCompletable(waiting), isFalse);
    // The 4 that did not come cancelled (確定 10 → 6): all shipped once the shipment goes.
    expect(pcUndelivered(_order(confirmed: 6, delivered: 6, shipped: 6)), isEmpty);
    expect(pcOrderCompletable(_order(confirmed: 6, delivered: 6, shipped: 6)), isFalse);
    expect(pcOrderCompletable(_order(confirmed: 6, delivered: 6, shipped: 6, shipment: 'shipped')), isTrue);
  });

  testWidgets('what did not come is cancelled from the order (its rest at first, with why)', (tester) async {
    final repo = FakeProcurementRepository(orderList: [_order(confirmed: 10, delivered: 6, shipped: 6)]);
    await pumpPc(tester, const OrderDetailScreen(id: 1), repo, size: const Size(1600, 1400));
    expect(find.byKey(const ValueKey('order-undelivered')), findsOneWidget);
    // Not past due: folded, and opened to see.
    await tester.tap(find.byKey(const ValueKey('fold-order-undelivered-waiting')));
    await tester.pumpAndSettle();
    expect(find.textContaining('確定 10・納品 6・残り 4'), findsOneWidget);
    expect(find.byKey(const ValueKey('order-completable')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('order-cancel-rest-11')));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(find.byKey(const ValueKey('cancel-qty-101'))).controller!.text, '4');
    await tester.enterText(find.byKey(const ValueKey('cancel-note')), '期限内に納品できず');
    await tester.tap(find.byKey(const ValueKey('cancel-go')));
    await tester.pumpAndSettle();
    final (caseId, lines, note) = repo.cancelled.single;
    expect([caseId, ...lines, note], [11, (101, 4), '期限内に納品できず']);
    // キャンセルのご連絡, kept with the supplier's case.
    final (owner, kind, name) = repo.docs.single;
    expect([owner.caseId, kind, name], [11, 'other:cancel_notice', 'PC-000011_キャンセルのご連絡.xlsx']);
  });

  test("キャンセルのご連絡: the order sheet's columns, the counts, 全数未納 when nothing came", () {
    final c = _order(confirmed: 10, delivered: 0, shipped: 0).cases.single;
    final rows = readXlsx(buildCancelNoticeXlsx(AppLocalizationsJa(), c, [(c.lines.first, 10)],
        orderNo: 'OD-000001', reason: '欠品', at: DateTime(2026, 12, 10)));
    final flat = rows.map((r) => r.join('|')).join('\n');
    for (final v in ['キャンセルのご連絡', '仕入先A 御中', 'OD-000001 / PC-000011', '欠品', '2026/12/10']) {
      expect(flat, contains(v));
    }
    final head = rows.indexWhere((r) => r.isNotEmpty && r.first == '注番');
    expect(rows[head], ['注番', 'メーカー', '品番', 'ジャパンコード', '確定数', '納品数', 'キャンセル数', '備考']);
    expect(rows[head + 1].sublist(2), ['ZZ-1', '', '10', '0', '10', '全数未納']);
  });

  test('an order none of which came, all cancelled, can be completed with nothing shipped', () {
    const o = PcOrder(id: 1, orderNo: 'OD-1', cases: [
      PcCase(id: 11, caseNo: 'PC-11', status: PcStatus.delivered, lines: [PcLine(id: 101, confirmed: 0, delivered: 0, cancelled: 10)]),
    ]);
    expect(pcUndelivered(o), isEmpty);
    expect(pcOrderCompletable(o), isTrue);
  });

  testWidgets('all shipped or cancelled: the order is completed with one press', (tester) async {
    final repo = FakeProcurementRepository(orderList: [_order(confirmed: 6, delivered: 6, shipped: 6, shipment: 'shipped')]);
    await pumpPc(tester, const OrderDetailScreen(id: 1), repo, size: const Size(1600, 1400));
    expect(find.byKey(const ValueKey('order-undelivered')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('order-complete')));
    await tester.pumpAndSettle();
    expect(find.text('この取引を完了にしました'), findsOneWidget);
  });

  test('due 35 days from the order date', () {
    expect(pcDueOf(DateTime(2026, 11, 27)), DateTime(2027, 1, 1));
  });

  test('the due day is counted from the first wish: before it waiting, from it 未納', () {
    final now = DateTime(2026, 12, 18);
    final c = _order(confirmed: 10, delivered: 6, shipped: 6).cases.single;
    final early = _order(confirmed: 10, delivered: 6, shipped: 6, wish: DateTime(2026, 12, 1));
    final late = _order(confirmed: 10, delivered: 6, shipped: 6, wish: DateTime(2026, 11, 13));
    expect(pcFirstWish(early, c), DateTime(2026, 12, 1));
    expect(pcPastDue(early, c, 35, today: now), isFalse);
    expect(pcPastDue(late, c, 35, today: now), isTrue); // 11/13 + 35 = 12/18
    expect(pcPastDue(_order(confirmed: 10, delivered: 6, shipped: 6), c, 35, today: now), isNull);
  });

  testWidgets('the order says waiting before the due day and 未納 after; the cancel list is chosen only when 未納', (tester) async {
    final now = DateTime.now();
    final repo = FakeProcurementRepository(
        orderList: [_order(confirmed: 10, delivered: 6, shipped: 6, wish: DateTime(now.year, now.month, now.day - 3))]);
    await pumpPc(tester, const OrderDetailScreen(id: 1), repo, size: const Size(1600, 1400));
    // Not past due: folded, and opened to see.
    await tester.tap(find.byKey(const ValueKey('fold-order-undelivered-waiting')));
    await tester.pumpAndSettle();
    expect(find.textContaining('まだ届いていない（次の入荷日は未定）'), findsOneWidget);
    expect(find.text('目安日前にキャンセル'), findsOneWidget);
  });

  testWidgets('past its due day the outstanding list is open', (tester) async {
    final now = DateTime.now();
    final repo = FakeProcurementRepository(
        orderList: [_order(confirmed: 10, delivered: 6, shipped: 6, wish: DateTime(now.year, now.month, now.day - 60))]);
    await pumpPc(tester, const OrderDetailScreen(id: 1), repo, size: const Size(1600, 1400));
    expect(find.textContaining('確定 10・納品 6・残り 4'), findsOneWidget);
  });
}
