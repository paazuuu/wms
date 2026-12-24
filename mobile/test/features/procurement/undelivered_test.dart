import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/procurement/presentation/undelivered_screen.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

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

// 納品の確認（未納を探す）(0269, 0316).
void main() {
  setUpAll(() => FilePicker.platform = _Picker());

  PcUndeliveredLine line(int id, String code, int confirmed, int delivered,
          {PcAlertAction? asked,
          PcCameState state = PcCameState.open,
          int? cancelled,
          List<({DateTime? at, int qty})> deliveries = const []}) =>
      PcUndeliveredLine(
        state: state,
        deliveries: deliveries,
        line: PcLine(id: id, productCode: code, name: '商品$code', confirmed: confirmed, delivered: delivered, cancelled: cancelled),
        caseId: 11,
        caseNo: 'PC-000011',
        supplierName: '仕入先A',
        orderId: 1,
        orderNo: 'OD-000001',
        classCode: 'HL',
        orderedOn: DateTime.now().subtract(const Duration(days: 38)),
        due: DateTime.now().subtract(const Duration(days: 3)),
        asked: asked,
      );

  testWidgets('past due (35 days from the order), red; a memo kept; what will not come cancelled', (tester) async {
    final repo = FakeProcurementRepository()..undeliveredLines = [line(101, 'A', 5, 0), line(102, 'B', 4, 1)];
    await pumpPc(tester, const UndeliveredScreen(), repo, size: const Size(1400, 1200));
    await tester.pumpAndSettle();
    expect(find.text('仕入先A'), findsOneWidget);
    expect(find.textContaining('3 日超過'), findsOneWidget);
    expect(find.descendant(of: find.byKey(const ValueKey('delivery-line-101')), matching: find.text('まだ届いていない')), findsOneWidget);
    expect(find.descendant(of: find.byKey(const ValueKey('delivery-line-102')), matching: find.text('一部だけ届いた')), findsOneWidget);
    await tapMenu(tester, 'undelivered-more-11', 'undelivered-ask-11');
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('ask-note')), '廃番で入荷なし');
    await tester.tap(find.byKey(const ValueKey('ask-save')));
    await tester.pumpAndSettle();
    // A memo, nothing more (most is said face to face).
    final (items, action, until, note) = repo.alertActs.single;
    expect([items.map((a) => a.lineId).toList(), action, until, note], [[101, 102], 'note', null, '廃番で入荷なし']);
    await tapMenu(tester, 'undelivered-more-11', 'undelivered-cancel-11');
    await tester.pumpAndSettle();
    // Past our day to ask: the list comes with all of it chosen; one taken
    // out, then all again.
    expect(find.textContaining('目安日を過ぎても届いていない商品をすべて選んでいます'), findsOneWidget);
    expect(find.text('選んだ商品 2 / 2'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('cancel-check-102')));
    await tester.pump();
    expect(find.text('選んだ商品 1 / 2'), findsOneWidget);
    await tapMenu(tester, 'cancel-select', 'cancel-all');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('cancel-go')));
    await tester.pumpAndSettle();
    final (caseId, lines, _) = repo.cancelled.single;
    expect([caseId, ...lines], [11, (101, 5), (102, 3)]);
    expect(repo.docs.single.$2, 'other:cancel_notice');
  });

  testWidgets('the last word from the supplier is shown', (tester) async {
    final repo = FakeProcurementRepository()
      ..undeliveredLines = [
        line(101, 'A', 5, 0, asked: PcAlertAction(action: 'remind', at: DateTime(2026, 12, 8), by: '山田', note: '12/20 入荷予定')),
      ];
    await pumpPc(tester, const UndeliveredScreen(), repo, size: const Size(1400, 1200));
    await tester.pumpAndSettle();
    expect(find.textContaining('12/20 入荷予定'), findsOneWidget);
    expect(find.textContaining('山田'), findsOneWidget);
  });

  testWidgets('a product that came later is found by its code: each filter says its rule and how many it has', (tester) async {
    final repo = FakeProcurementRepository()
      ..undeliveredLines = [
        line(101, 'TEST-A', 5, 0),
        line(102, 'TEST-B', 20, 20,
            state: PcCameState.later, deliveries: [(at: DateTime(2026, 12, 5, 12), qty: 5), (at: DateTime(2026, 12, 15, 12), qty: 15)]),
        line(103, 'TEST-C', 0, 0, state: PcCameState.cancelled, cancelled: 30),
      ];
    await pumpPc(tester, const UndeliveredScreen(), repo, size: const Size(1400, 1200));
    await tester.pumpAndSettle();
    expect(find.text('まだ届いていない  1'), findsOneWidget);
    expect(find.text('あとから届いた  1'), findsOneWidget);
    expect(find.text('すべて  3'), findsOneWidget);
    expect(find.textContaining('納品の数が、正式発注の数（確定）より少ない商品です'), findsOneWidget);
    // Looked for among what is not here: none there, one under another state.
    await tester.enterText(find.byKey(const ValueKey('delivery-search')), 'TEST-B');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text('当てはまる商品はありません'), findsOneWidget);
    expect(find.text('ほかの状態には 1 件あります'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('delivery-show-all')));
    await tester.pumpAndSettle();
    expect(repo.deliverySearches.last, ('TEST-B', PcDeliveryFilter.all));
    Finder inLine(String t) => find.descendant(of: find.byKey(const ValueKey('delivery-line-102')), matching: find.text(t));
    expect(inLine('20'), findsNWidgets(2));
    expect(inLine('0'), findsOneWidget);
    expect(find.text('2026/12/05 に 5、2026/12/15 に 15'), findsOneWidget);
    // All here: nothing to remind of or cancel, and no day to ask by.
    expect(find.byKey(const ValueKey('undelivered-more-11')), findsNothing);
    expect(find.textContaining('確認の目安日'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('delivery-search-clear')));
    await tester.tap(find.byKey(const ValueKey('delivery-filter-cancelled')));
    await tester.pumpAndSettle();
    expect(find.textContaining('キャンセル 30'), findsOneWidget);
    expect(find.byKey(const ValueKey('delivery-line-102')), findsNothing);
  });

  testWidgets('many orders: their headings only, each opened by a tap', (tester) async {
    final repo = FakeProcurementRepository()
      ..undeliveredLines = [
        for (var i = 1; i <= 5; i++)
          PcUndeliveredLine(
              line: PcLine(id: 100 + i, productCode: 'TEST-$i', confirmed: 5, delivered: 0),
              caseId: i, caseNo: 'PC-$i', supplierName: 'テスト商事$i', orderId: i, orderNo: 'OD-$i'),
      ];
    await pumpPc(tester, const UndeliveredScreen(), repo, size: const Size(1280, 680));
    await tester.pumpAndSettle();
    expect(find.textContaining('1 品目・残り 5'), findsNWidgets(5));
    expect(find.byKey(const ValueKey('delivery-line-103')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('case-fold-3')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('delivery-line-103')), findsOneWidget);
    expect(find.byKey(const ValueKey('delivery-line-104')), findsNothing);
  });

  test('what the database gives: the state, the days of delivery and the counts', () {
    final d = PcDeliverySearch.fromJson(const {
      'counts': {'open': 2, 'past': 1, 'later': 1, 'cancelled': 0, 'all': 9},
      'rows': [
        {'id': 1, 'case_id': 3, 'case_no': 'PC-000003', 'confirmed_qty': 20, 'delivered_qty': 20, 'state': 'later',
          'deliveries': [{'at': '2026-12-05T03:00:00Z', 'qty': 5}, {'at': '2026-12-15T03:00:00Z', 'qty': 15}]},
      ],
    });
    expect([d.count(PcDeliveryFilter.all), d.count(PcDeliveryFilter.past)], [9, 1]);
    expect(d.rows.single.state, PcCameState.later);
    expect([for (final e in d.rows.single.deliveries) e.qty], [5, 15]);
  });
}
