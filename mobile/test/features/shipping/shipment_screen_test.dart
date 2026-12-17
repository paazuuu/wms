import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/shipping/presentation/shipment_screen.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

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
  final picker = _Picker();
  setUpAll(() => FilePicker.platform = picker);

  testWidgets('stock put on two pallets, saved and shipped', (tester) async {
    final repo = FakeProcurementRepository(stockLines: const [
      PcStockLine(
        line: PcLine(id: 11, lineNo: 1, janCode: '4909999000014', name: '商品A', delivered: 75, shipped: 20),
        caseNo: 'PC-000001',
        free: 55,
        classCode: 'AB12',
        warehouseId: 1,
      ),
    ]);
    await pumpPc(tester, const ShipmentScreen(), repo);
    expect(find.text('商品A'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('stock-qty-11')), '30');
    await tester.tap(find.byKey(const ValueKey('stock-add-11')));
    await tester.pump();
    expect(find.text('残 25'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('pallet-add')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('stock-add-11')));
    await tester.pump();
    expect(find.text('残 0'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('shipment-dest')), '大阪センター');
    await tester.tap(find.byKey(const ValueKey('shipment-ship')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('ship-confirm')));
    await tester.pumpAndSettle();
    final p = repo.savedShipments.single;
    expect(p['warehouse_id'], 1);
    expect(p['destination'], '大阪センター');
    expect(p['lines'], [
      {'line_id': 11, 'pallet_no': 1, 'qty': 30},
      {'line_id': 11, 'pallet_no': 2, 'qty': 25},
    ]);
    expect((p['pallets'] as List).length, 2);
    expect(repo.shipped.single.$1, 7);
  });

  testWidgets('the packing list opened in ONLYOFFICE: a new shipment saved first, the PL kept with it, then opened', (tester) async {
    final repo = FakeProcurementRepository(stockLines: const [
      PcStockLine(
        line: PcLine(id: 11, lineNo: 1, janCode: '4909999000014', name: '商品A', delivered: 75, shipped: 20),
        caseNo: 'PC-000001',
        free: 55,
        classCode: 'AB12',
        warehouseId: 1,
      ),
    ]);
    await pumpPc(tester, const ShipmentScreen(), repo);
    // Nothing on a pallet yet: it says how to get there.
    expect(find.byKey(const ValueKey('ship-steps-empty')), findsOneWidget);
    expect(tester.widget<ButtonStyleButton>(find.byKey(const ValueKey('packing-office'))).onPressed, isNull);
    await tester.tap(find.byKey(const ValueKey('stock-add-11')));
    await tester.pump();
    expect(find.byKey(const ValueKey('ship-steps-empty')), findsNothing);
    expect(find.text('パッキングリストをダウンロード（Excel）'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('packing-office')));
    await tester.pumpAndSettle();
    expect(repo.savedShipments, hasLength(1));
    final (owner, kind, name) = repo.docs.single;
    expect((owner.shipmentId, kind), (7, 'packing_list'));
    expect(name, endsWith('_PL.xlsx'));
    expect(repo.officeAsked, [901]);
  });

  testWidgets('a 品番 scanned in the search goes onto the pallet; English names filled', (tester) async {
    final repo = FakeProcurementRepository(stockLines: const [
      PcStockLine(
        line: PcLine(id: 11, lineNo: 1, janCode: '4909999000014', productCode: 'TN-1', name: '商品A', maker: 'M', delivered: 10),
        caseNo: 'PC-000001',
        free: 10,
        warehouseId: 1,
      ),
      PcStockLine(
        line: PcLine(id: 12, lineNo: 2, productCode: 'TN-2', name: '商品B', delivered: 5, nameEn: 'Notebook'),
        caseNo: 'PC-000001',
        free: 5,
        warehouseId: 1,
      ),
    ]);
    await pumpPc(tester, const ShipmentScreen(), repo);
    await tester.enterText(find.byKey(const ValueKey('stock-search')), 'tn1');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('残 0'), findsOneWidget);
    expect(find.textContaining('商品A を 10 パレット 1 に積みました'), findsOneWidget);
    // A code that names nothing loads nothing.
    await tester.enterText(find.byKey(const ValueKey('stock-search')), '4909999000099');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.enterText(find.byKey(const ValueKey('stock-search')), '');
    await tester.pump();
    expect(find.text('残 5'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('shipment-english')));
    await tester.pumpAndSettle();
    expect(repo.askedEnglish, ['M 商品A']);
    expect(repo.namesEn, {11: 'EN M 商品A'});
  });

  testWidgets('the weights: carried from the stock, totalled, and the unknown looked up', (tester) async {
    final repo = FakeProcurementRepository(stockLines: const [
      PcStockLine(
        line: PcLine(id: 11, lineNo: 1, productCode: 'TN-1', name: '商品A', delivered: 10, unitWeightG: 250, weightSource: 'catalog'),
        caseNo: 'PC-000001',
        free: 10,
        warehouseId: 1,
      ),
      PcStockLine(
        line: PcLine(id: 12, lineNo: 2, productCode: 'TN-2', name: '商品B', delivered: 4),
        caseNo: 'PC-000001',
        free: 4,
        warehouseId: 1,
      ),
    ])
      ..found = {'TN-2': const PcFoundJan(jan: '4909999000021', weightG: 500, sources: {'weight': 'web'})};
    await pumpPc(tester, const ShipmentScreen(), repo, size: const Size(1500, 1600));
    await tester.enterText(find.byKey(const ValueKey('stock-qty-11')), '10');
    await tester.tap(find.byKey(const ValueKey('stock-add-11')));
    await tester.enterText(find.byKey(const ValueKey('stock-qty-12')), '4');
    await tester.tap(find.byKey(const ValueKey('stock-add-12')));
    await tester.pump();
    final w = find.byKey(const ValueKey('ship-weights'));
    expect(find.descendant(of: w, matching: find.text('商品重量 合計: 2.50 kg')), findsOneWidget);
    expect(find.descendant(of: w, matching: find.text('重量不明 1行')), findsOneWidget);
    expect(find.textContaining('250g × 10 = 2.50 kg'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('ship-find-weights')));
    await tester.pumpAndSettle();
    expect(repo.findRounds.single, ['TN-2']);
    expect(find.descendant(of: w, matching: find.text('商品重量 合計: 4.50 kg')), findsOneWidget);
    expect(find.byKey(const ValueKey('ship-find-weights')), findsNothing);
    expect(find.text('重量が分かりました: 1 / 1行'), findsOneWidget);
  });

  testWidgets("the invoice asks its details (the shipment's own over the defaults), keeps them, and can make them the defaults",
      (tester) async {
    final repo = FakeProcurementRepository(shipmentList: const [
      PcShipment(
        id: 5,
        shipNo: 'SH-000005',
        status: 'planned',
        warehouseId: 1,
        lines: [PcPackLine(lineId: 11, pallet: 1, qty: 3, label: '商品A', nameEn: 'Pen', unitPrice: 50)],
        invoice: PcInvoiceTerms(consigneeName: 'Buyer Ltd.'),
      ),
    ])
      ..invoiceDefaultsStored = const PcInvoiceTerms(shipperName: 'Our Co.', currency: 'JPY');
    await pumpPc(tester, const ShipmentScreen(id: 5), repo, size: const Size(1400, 1600));
    await tester.tap(find.byKey(const ValueKey('shipment-invoice')));
    await tester.pumpAndSettle();
    String text(String k) => tester.widget<TextField>(find.byKey(ValueKey('invoice-$k'))).controller!.text;
    expect(text('shipper_name'), 'Our Co.');
    expect(text('consignee_name'), 'Buyer Ltd.');
    await tester.enterText(find.byKey(const ValueKey('invoice-port_loading')), 'NARITA');
    await tester.enterText(find.byKey(const ValueKey('invoice-invoice_no')), 'INV-9');
    await tester.tap(find.byKey(const ValueKey('invoice-as-defaults')));
    await tester.tap(find.byKey(const ValueKey('invoice-make')));
    await tester.pumpAndSettle();
    expect(repo.invoiceDefaultsStored.portLoading, 'NARITA');
    expect(repo.savedShipments.last['invoice'], containsPair('port_loading', 'NARITA'));
    expect(repo.savedShipments.last['invoice'], containsPair('invoice_no', 'INV-9'));
    expect(repo.docs.last.$2, 'invoice');
    expect(picker.saved.last, matches(RegExp(r'^OD-\d{6}-\d{3}_\d{8}_150_Buyer Ltd\._売上高_INV\.xlsx$')));
  });

  testWidgets('the same product of one 識別コード is taken from the oldest order first; orders can be left out', (tester) async {
    PcStockLine st(int id, int order, String no, int free, DateTime at, DateTime wish) => PcStockLine(
          line: PcLine(id: id, lineNo: 1, janCode: '4909999000014', productCode: 'TN-1', name: '商品A', delivered: free),
          caseNo: 'PC-$id',
          free: free,
          classCode: 'HL',
          warehouseId: 1,
          orderId: order,
          orderNo: no,
          orderAt: at,
          orderWishDate: wish,
        );
    final repo = FakeProcurementRepository(stockLines: [
      st(22, 2, 'OD-000002', 5, DateTime(2026, 12, 1), DateTime(2026, 12, 20)),
      st(21, 1, 'OD-000001', 3, DateTime(2026, 11, 1), DateTime(2026, 11, 30)),
    ]);
    await pumpPc(tester, const ShipmentScreen(), repo);
    // One row for the product: 8 left, OD-000001 (older) first.
    expect(find.text('残 8'), findsOneWidget);
    expect(find.textContaining('OD-000001 3 → OD-000002 5'), findsOneWidget);
    expect(find.textContaining('作成日 2026/11/30'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('stock-qty-21')), '4');
    await tester.tap(find.byKey(const ValueKey('stock-add-21')));
    await tester.pump();
    expect(find.text('残 4'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('shipment-dest')), '大阪');
    await tester.tap(find.byKey(const ValueKey('shipment-ship')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('ship-confirm')));
    await tester.pumpAndSettle();
    expect(repo.savedShipments.single['lines'], [
      {'line_id': 21, 'pallet_no': 1, 'qty': 3},
      {'line_id': 22, 'pallet_no': 1, 'qty': 1},
    ]);
  });

  testWidgets('an order left out is not shipped from', (tester) async {
    final repo = FakeProcurementRepository(stockLines: [
      PcStockLine(line: const PcLine(id: 21, janCode: '4909999000014', name: '商品A', delivered: 3), caseNo: 'PC-21', free: 3,
          classCode: 'HL', warehouseId: 1, orderId: 1, orderNo: 'OD-000001', orderAt: DateTime(2026, 11, 1)),
      PcStockLine(line: const PcLine(id: 22, janCode: '4909999000014', name: '商品A', delivered: 5), caseNo: 'PC-22', free: 5,
          classCode: 'HL', warehouseId: 1, orderId: 2, orderNo: 'OD-000002', orderAt: DateTime(2026, 12, 1)),
    ]);
    await pumpPc(tester, const ShipmentScreen(), repo);
    await tester.tap(find.byKey(const ValueKey('stock-order-1')));
    await tester.pump();
    expect(find.text('残 5'), findsOneWidget);
    expect(find.byKey(const ValueKey('stock-22')), findsOneWidget);
  });

  test('the order period: only orders placed (発注日) in it are shipped from', () {
    PcStockLine at(int order, DateTime? wish, DateTime made) => PcStockLine(
        line: PcLine(id: order), caseNo: 'PC-$order', free: 1, orderId: order, orderWishDate: wish, orderAt: made);
    final p = DateTimeRange(start: DateTime(2026, 11, 1), end: DateTime(2026, 11, 30));
    expect(pcStockTaken(at(1, DateTime(2026, 11, 27), DateTime(2026, 12, 2)), const {}, p), isTrue);
    expect(pcStockTaken(at(2, DateTime(2026, 12, 1), DateTime(2026, 11, 20)), const {}, p), isFalse);
    expect(pcStockTaken(at(3, null, DateTime(2026, 11, 30, 18)), const {}, p), isTrue);
    expect(pcStockTaken(at(1, DateTime(2026, 11, 27), DateTime(2026, 12, 2)), const {1}, null), isFalse);
    expect(pcStockTaken(at(1, DateTime(2026, 11, 27), DateTime(2026, 12, 2)), const {}, null), isTrue);
  });
}
