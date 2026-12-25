import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/core/export/xlsx.dart';
import 'package:wms_mobile/core/ui/local_prefs.dart';
import 'package:wms_mobile/features/procurement/data/shipment_docs.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/shipping/domain/house_pl.dart';
import 'package:wms_mobile/features/shipping/domain/invoice_prices.dart';
import 'package:wms_mobile/features/shipping/presentation/shipment_screen.dart';
import 'package:wms_mobile/l10n/app_localizations_ja.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

// インボイス単価: what it was bought at, unless set by hand (0313).
PcShipment _shipment({Map<int, double> prices = const {}, List<PcDoc> docs = const []}) => PcShipment(
      id: 7,
      shipNo: 'SH-000007',
      status: 'shipped',
      shippedOn: DateTime(2026, 12, 10),
      invoicePrices: prices,
      docs: docs,
      lines: const [
        PcPackLine(lineId: 1, pallet: 1, qty: 10, label: '商品A', productCode: 'AB-01', janCode: '4900000000001', nameEn: 'Pen', unitPrice: 49),
        PcPackLine(lineId: 1, pallet: 2, qty: 5, label: '商品A', productCode: 'AB-01', janCode: '4900000000001', nameEn: 'Pen', unitPrice: 49),
        PcPackLine(lineId: 2, pallet: 1, qty: 4, label: '商品B', productCode: 'AB-02', nameEn: 'Pen', unitPrice: 83.3),
        PcPackLine(lineId: 3, pallet: 1, qty: 2, label: '商品C', productCode: 'C 3', nameEn: 'Metal Toy', unitPrice: 340),
      ],
    );

List<List<String>> _inv(PcShipment s) {
  final rows = readXlsxSheets(buildShipmentInvoiceXlsx(AppLocalizationsJa(), s, housePl(s.lines, const {})), keepRowNumbers: false).first.rows;
  final at = rows.indexWhere((r) => r.isNotEmpty && r.first == 'No.');
  return [for (final r in rows.skip(at + 1).takeWhile((r) => r.first != 'TOTAL')) [r[1], r[3], r[5]]];
}

void main() {
  test('numbers: read as typed, multiplied as by hand, no digit left off', () {
    expect([for (final s in ['1,234.5', '￥99', '９９円', '.5', '', '0', '-3', 'x', '1.2.3']) parsePrice(s)],
        [1234.5, 99, 99, 0.5, null, null, null, null, null]);
    expect(exactTimes(49, 1.1), 53.9);
    expect(exactTimes(99.715, 3), 299.145);
    expect(exactTimes(83.3, 1.85), 154.105);
    expect(exactTimes(100, 0.05), 5);
    expect([for (final x in ['50', '49.5%', '５０％', '120 %', '%', '0', 'x']) parsePercent(x)], [50, 49.5, 50, 120, null, null, null]);
    expect([percentOf(150, 49.5), percentOf(80, 49), percentOf(125, 33.33), percentOf(550, 100)], [74.25, 39.2, 41.6625, 550]);
    expect([pieceOf(300, 12), pieceOf(270, 12), pieceOf(272.25, 12), pieceOf(400, 10), pieceOf(250, 12)], [25, 22.5, 22.6875, 40, null]);
    InvoicePriceRow row(String unit, String name) => InvoicePriceRow(line: PcPackLine.fromJson({'line_id': 1, 'qty': 1, 'name': name}), qty: 1, listOf: (price: 600, unit: unit));
    expect([
      for (final (u, n) in const [('D', '鉛筆'), ('ﾀﾞｰｽ', '鉛筆'), ('箱', 'カートリッジ 10本入り'), ('箱', 'カートリッシ 10ﾎﾝｲﾘ'), ('箱', '鉛筆 0.5'), ('P', '替芯 3本入り'), ('ﾎﾝ', 'ペン')]) row(u, n).pieces,
    ], [12, 12, 10, 10, null, null, null]);
    expect([for (final u in ['ﾎﾝ', '本', 'P', 'ｺ', 'ｻﾂ', 'pcs', 'D', 'セット', 'ｸﾐ', '箱', 'KG']) unitWord(u)], ['PCS', 'PCS', 'PCS', 'PCS', 'PCS', 'PCS', 'DOZ', 'SET', 'SET', 'BOX', 'KG']);
    expect([priceText(99), priceText(99.715), priceText(154.105)], ['99', '99.715', '154.105']);
  });

  test('pasted from Excel: by 品番 or JAN, the heading passed over, what is not here said', () {
    final got = readPastedPrices('品番\t品名\t単価\r\nab01\t商品A\t1,200.5\r\nC 3\t\t340\nZZ-9\t\t5\nAB-02\t商品B\t\n', invoicePriceRows(_shipment()));
    expect(got.prices, {1: 1200.5, 3: 340});
    expect(got.unread.map((u) => u.split(' ').first), ['ZZ-9', 'AB-02']);
    expect(readPastedPrices('4900000000001 77\nC 3 8', invoicePriceRows(_shipment())).prices, {1: 77, 3: 8});
    // A code alone is no price, though it is a number.
    expect(readPastedPrices('4900000000001', invoicePriceRows(_shipment())).prices, isEmpty);
  });

  test('the INV: the purchase price as it was; a price set by hand printed as set, in a row of its own', () {
    expect(_inv(_shipment()).last, ['Metal Toy', '2', '340']);
    expect(shipmentAmount(_shipment()), 49 * 15 + 83.3 * 4 + 680);
    final s = _shipment(prices: const {1: 99.715, 3: 160});
    expect(_inv(s), [['Pen', '15', '99.715'], ['Pen', '4', '83.3'], ['Metal Toy', '2', '160']]);
    // The total in 銭 (2148.925): the prices themselves as they are.
    expect(shipmentAmount(s), 2148.93);
    // Two at one price: one row.
    expect(_inv(_shipment(prices: const {1: 60, 2: 60})).first, ['Pen', '19', '60']);
    // Below what it was bought at: said, never in the way.
    final l = AppLocalizationsJa();
    expect(shipmentChecks(l, s, housePl(s.lines, const {})), contains((false, l.inpBelow('1'))));
    expect(shipmentChecks(l, _shipment(), housePl(_shipment().lines, const {})).where((c) => c.$2 == l.inpBelow('1')), isEmpty);
  });

  test('kept with the shipment', () {
    final s = PcShipment.fromJson(const {'id': 1, 'invoice_prices': {'5': 99.715, '6': '12'}, 'lines': [
      {'line_id': 5, 'qty': 1, 'unit_price': 49}, {'line_id': 8, 'qty': 1, 'unit_price': 3},
    ]});
    expect([for (final x in s.lines) s.invoicePriceOf(x)], [99.715, 3]);
  });

  Future<void> open(WidgetTester tester, FakeProcurementRepository repo, {Size size = const Size(1300, 1400)}) async {
    await pumpPc(tester, const ShipmentScreen(id: 7), repo, size: size);
    await tester.pump(const Duration(milliseconds: 100));
    await tapMenu(tester, 'invoice-menu', 'shipment-prices');
    await tester.pump(const Duration(milliseconds: 500));
  }

  String field(WidgetTester tester, int id) => tester.widget<TextField>(find.byKey(ValueKey('inp-price-$id'))).controller!.text;

  Future<void> tap(WidgetTester tester, String key) async {
    await tester.tap(find.byKey(ValueKey(key)));
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('in bulk: a rate on all, one price on a Description, back to the purchase price on the picked; undone; kept', (tester) async {
    final repo = FakeProcurementRepository(shipmentList: [_shipment(prices: const {3: 160})]);
    await open(tester, repo);
    expect([for (final id in [1, 2, 3]) field(tester, id)], ['', '', '160']);
    await tester.enterText(find.byKey(const ValueKey('inp-bulk-rate')), '1.85');
    await tester.pump();
    await tap(tester, 'inp-set-rate');
    expect([for (final id in [1, 2, 3]) field(tester, id)], ['90.65', '154.105', '629']);

    await tap(tester, 'inp-name-metal toy');
    expect(find.text('一括の対象: 表示中の 1 品'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('inp-bulk-price')), '300');
    await tester.pump();
    await tap(tester, 'inp-set-price');
    await tap(tester, 'inp-name-metal toy');
    expect([for (final id in [1, 2, 3]) field(tester, id)], ['90.65', '154.105', '300']);
    expect(find.byKey(const ValueKey('inp-below')), findsOneWidget);

    await tap(tester, 'inp-pick-2');
    expect(find.text('一括の対象: 選んだ 1 品'), findsOneWidget);
    await tapMenu(tester, 'inp-more', 'inp-reset');
    expect([for (final id in [1, 2, 3]) field(tester, id)], ['90.65', '', '300']);
    await tap(tester, 'inp-undo');
    expect(field(tester, 2), '154.105');
    await tapMenu(tester, 'inp-more', 'inp-reset');

    await tester.enterText(find.byKey(const ValueKey('inp-price-1')), 'abc');
    await tester.pump();
    expect(tester.widget<FilledButton>(find.byKey(const ValueKey('inp-save'))).onPressed, isNull);
    await tester.enterText(find.byKey(const ValueKey('inp-price-1')), '95.5');
    await tester.pump();
    await tap(tester, 'inp-save');
    // The 2nd was and is at the purchase price: nothing to keep.
    expect(repo.invoicePricesSet.single.$1, 7);
    expect(repo.invoicePricesSet.single.$2, {1: 95.5, 3: 300});
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('a % of the 定価: also where the purchase price is not known; the choice is kept; undone', (tester) async {
    writeLocalPref('inp.basis', '');
    addTearDown(() => writeLocalPref('inp.basis', ''));
    final s = PcShipment.fromJson(const {'id': 7, 'ship_no': 'SH-000007', 'status': 'shipped', 'lines': [
      {'line_id': 1, 'qty': 10, 'product_code': 'AB-01', 'name_en': 'Pen', 'unit_price': 49, 'extra': {'定価': '150', '掛率': '0.49'}},
      {'line_id': 2, 'qty': 4, 'product_code': 'AB-02', 'name_en': 'Pen', 'extra': {'上代': '80', '単位': 'P'}},
      {'line_id': 3, 'qty': 2, 'product_code': 'C 3', 'name_en': 'Metal Toy', 'unit_price': 340, 'extra': {'定価': '-'}},
      {'line_id': 4, 'qty': 1, 'product_code': 'D 4', 'name_en': 'Metal Toy', 'unit_price': 10, 'jan_code': '4909999000045'},
    ]});
    // The 4th's paper has none: from the prices kept, the newest of its JAN.
    final repo = FakeProcurementRepository(shipmentList: [s])
      ..prices = [
        PcSupplierPrice(supplierName: 'テスト商事', jan: '4909999000045', code: 'D4', history: [
          PcPricePoint(on: DateTime(2026, 12, 2), unitPrice: 600),
          PcPricePoint(on: DateTime(2026, 12, 1), listPrice: 1200, unit: 'D'),
          PcPricePoint(on: DateTime(2026, 11, 1), listPrice: 900),
        ]),
        PcSupplierPrice(supplierName: 'テスト文具', jan: '4909999000099', code: 'D4', history: [PcPricePoint(on: DateTime(2026, 12, 9), listPrice: 5)]),
      ];
    final l = AppLocalizationsJa();
    await open(tester, repo);
    expect(find.text(l.inpOfList), findsOneWidget);
    expect(find.textContaining(l.inpList('150')), findsOneWidget);
    expect(find.textContaining(l.inpList('1200 / D（12）')), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('inp-bulk-rate')), '49.5％');
    await tester.pump();
    await tap(tester, 'inp-set-rate');
    expect([for (final id in [1, 2, 3, 4]) field(tester, id)], ['74.25', '39.6', '', '594']);
    expect(find.text('${l.inpNoList('1')}\n${l.inpListPacks('1', 'D 4（D=12）')}'), findsOneWidget);
    await tap(tester, 'inp-undo');
    expect(field(tester, 1), '');

    // The dozen's as one piece's, as chosen.
    await tapMenu(tester, 'inp-packs', 'inp-per-piece');
    await tap(tester, 'inp-set-rate');
    expect([field(tester, 1), field(tester, 4)], ['74.25', '49.5']);
    expect(find.textContaining(l.inpPiecesDone('1', 'D 4（D=12）')), findsOneWidget);
    await tap(tester, 'inp-undo');
    await tester.enterText(find.byKey(const ValueKey('inp-bulk-rate')), '33.33');
    await tester.pump();
    await tap(tester, 'inp-set-rate');
    expect([field(tester, 1), field(tester, 4)], ['49.995', '33.33']);
    await tap(tester, 'inp-undo');

    // By the purchase price instead: what was typed as a % goes.
    await tapMenu(tester, 'inp-basis', 'inp-of-cost');
    expect(readLocalPref('inp.basis'), 'cost');
    expect(tester.widget<TextField>(find.byKey(const ValueKey('inp-bulk-rate'))).controller!.text, '');
    await tester.enterText(find.byKey(const ValueKey('inp-bulk-rate')), '2');
    await tester.pump();
    await tap(tester, 'inp-set-rate');
    expect([for (final id in [1, 2, 3, 4]) field(tester, id)], ['98', '', '680', '20']);
    await tap(tester, 'inp-undo');
    await tapMenu(tester, 'inp-basis', 'inp-of-list');

    // Only the picked.
    await tap(tester, 'inp-pick-2');
    await tester.enterText(find.byKey(const ValueKey('inp-bulk-rate')), '100');
    await tester.pump();
    await tap(tester, 'inp-set-rate');
    await tap(tester, 'inp-save');
    expect(repo.invoicePricesSet.single.$2, {2: 80});
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('a dozen that does not divide evenly keeps its price', (tester) async {
    writeLocalPref('inp.basis', '');
    final s = PcShipment.fromJson(const {'id': 7, 'ship_no': 'SH-000007', 'status': 'shipped', 'lines': [
      {'line_id': 1, 'qty': 10, 'product_code': 'AB-01', 'name_en': 'Pencil', 'extra': {'定価': '500', '単位': 'D'}},
      {'line_id': 2, 'qty': 10, 'product_code': 'AB-02', 'name_en': 'Pencil', 'extra': {'定価': '800', '単位': '箱'}},
    ]});
    await open(tester, FakeProcurementRepository(shipmentList: [s]));
    await tapMenu(tester, 'inp-packs', 'inp-per-piece');
    await tester.enterText(find.byKey(const ValueKey('inp-bulk-rate')), '50');
    await tester.pump();
    await tap(tester, 'inp-set-rate');
    expect([field(tester, 1), field(tester, 2)], ['', '']);
    expect(find.text(AppLocalizationsJa().inpPiecesLeft('2', 'AB-01（D=12）、AB-02（箱）')), findsOneWidget);
  });

  testWidgets('pasted from Excel, on a phone', (tester) async {
    final repo = FakeProcurementRepository(shipmentList: [_shipment()]);
    await open(tester, repo, size: const Size(400, 800));
    await tapMenu(tester, 'inp-more', 'inp-paste');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.enterText(find.byKey(const ValueKey('inp-paste-text')), 'AB-01\t99\nNO-1\t5');
    await tester.pump();
    await tap(tester, 'inp-paste-ok');
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('見つからない・読めない行: NO-1 5'), findsOneWidget);
    await tap(tester, 'inp-save');
    expect(repo.invoicePricesSet.single.$2, {1: 99});
    await tester.pump(const Duration(seconds: 5));
  });
}
