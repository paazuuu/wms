import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/knowledge/data/knowledge_repository.dart';
import 'package:wms_mobile/features/knowledge/presentation/knowledge_screen.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/procurement/presentation/lines_editor.dart';
import 'package:wms_mobile/features/procurement/presentation/pc_ui.dart';
import 'package:wms_mobile/features/procurement/presentation/price_panel.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

// 0275: what each supplier asks for a product, its 掛率 before.
const _price = PcSupplierPrice(supplierName: 'テスト卸', jan: '4909999000014', code: 'AB34-BK', maker: 'テスト', name: 'テストペン', total: 3, history: [
  PcPricePoint(unitPrice: 208, listPrice: 400, rate: 0.52, unit: 'ﾎﾝ', source: 'answer', fileName: '回答_3.xlsx'),
  PcPricePoint(unitPrice: 200, listPrice: 400, rate: 0.5, unit: 'ﾎﾝ', source: 'invoice', fileName: '請求_2.pdf'),
  PcPricePoint(unitPrice: 196, listPrice: 400, rate: 0.49, unit: 'ﾎﾝ', source: 'answer', fileName: '回答_1.xlsx'),
]);

void main() {
  test('rates as people write them', () {
    expect([pcRateText(0.49), pcRateText(0.5111), pcRateText(null)], ['49%', '51.1%', '—']);
  });

  testWidgets('a product searched in the knowledge: each supplier\'s newest 掛率, and 前回・前々回 when wanted', (tester) async {
    final repo = FakeProcurementRepository()..prices = [_price];
    await pumpPc(tester, const Scaffold(body: SingleChildScrollView(child: PcPricePanel(q: 'AB34'))), repo, size: const Size(1600, 1000));
    await tester.pumpAndSettle();
    expect(repo.priceQueries.single, ('AB34', 2));
    expect(find.text('52%'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_upward), findsOneWidget);
    expect(find.text('49%'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('pr-more-0')));
    await tester.pumpAndSettle();
    expect(find.text('前回'), findsOneWidget);
    expect(find.text('前々回'), findsOneWidget);
    expect(find.text('49%'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('pr-all')));
    await tester.pumpAndSettle();
    expect(repo.priceQueries.last, ('AB34', 50));
  });

  testWidgets('prices are money: the warehouse does not see them in the knowledge', (tester) async {
    await pumpPc(tester, const KnowledgeScreen(), FakeProcurementRepository(),
        rights: const PcRights(receive: true, ship: true), overrides: [knowledgeRepositoryProvider.overrideWithValue(_NoKnowledge())]);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('kn-prices')), findsNothing);
  });

  test('saving a file a supplier sent keeps what it asks: 単価, 定価, 掛率, 単位 — not its own 商品コード', () async {
    final repo = FakeProcurementRepository();
    const read = PcLine(productCode: 'AB34-BK', janCode: '4909999000014', maker: 'テスト', unitPrice: 196, wished: 100,
        priceInfo: {'list_price': '400', 'rate': '0.49', 'unit': 'ﾎﾝ'}, extra: {'商品コード': '550721'});
    const none = PcLine(productCode: 'CD56', janCode: '4909999000021', wished: 5);
    final rows = [PcEditRow(read, count: 100, fromFile: true, read: read), PcEditRow(none, count: 5, fromFile: true, read: none)];
    final n = await pcKeepPrices(repo, rows, supplierId: 7, supplierName: 'テスト卸', source: 'answer', caseId: 3, fileName: '回答.xlsx');
    expect(n, 1);
    final p = repo.recordedPrices.single;
    expect((p['supplier_id'], p['source'], p['case_id']), (7, 'answer', 3));
    expect(p['lines'], [
      {'jan': '4909999000014', 'code': 'AB34-BK', 'maker': 'テスト', 'name': null, 'qty': 100, 'unit_price': 196.0, 'list_price': '400', 'rate': '0.49', 'unit': 'ﾎﾝ'},
    ]);
    // No supplier to keep them for: nothing.
    expect(await pcKeepPrices(repo, rows, source: 'order'), 0);
  });
}

class _NoKnowledge extends Fake implements KnowledgeRepository {}
