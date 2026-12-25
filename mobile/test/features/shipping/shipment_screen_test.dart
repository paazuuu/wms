import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/procurement/domain/order.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/shipping/presentation/shipment_screen.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

class _Picker extends FilePicker {
  final saved = <String>[];
  final toPick = <PlatformFile>[];

  @override
  Future<FilePickerResult?> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    bool allowCompression = true,
    int compressionQuality = 30,
    bool allowMultiple = false,
    bool withData = false,
    bool withReadStream = false,
    bool lockParentWindow = false,
    bool readSequential = false,
  }) async =>
      toPick.isEmpty
          ? null
          : FilePickerResult(allowMultiple ? [for (; toPick.isNotEmpty;) toPick.removeAt(0)] : [toPick.removeAt(0)]);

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

  testWidgets("the export's documents: every order in it asked for, one ZIP; an order not read, none made", (tester) async {
    PcPackLine line(int id) => PcPackLine(lineId: id, pallet: 1, qty: 1, label: '商品$id', unitPrice: 1.5);
    final repo = FakeProcurementRepository(orderList: const [PcOrder(id: 1, orderNo: 'OD-000001')], shipmentList: [
      PcShipment(id: 7, shipNo: 'SH-000007', status: 'shipped', lines: [line(1), line(2)], orders: const [(1, 'OD-000001'), (2, 'OD-000002')]),
      PcShipment(id: 8, shipNo: 'SH-000008', status: 'shipped', lines: [line(1)], orders: const [(1, 'OD-000001')]),
    ]);
    for (final (id, made) in [(7, false), (8, true)]) {
      picker.saved.clear();
      await pumpPc(tester, ShipmentScreen(key: ValueKey(id), id: id), repo);
      await tester.pump(const Duration(milliseconds: 100));
      await tapMenu(tester, 'shipment-more', 'shipment-export-set');
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(seconds: 5));
      expect(picker.saved.where((f) => f.startsWith('SH-00000${id}_')).length, made ? 1 : 0);
    }
  });

  testWidgets('a PL made by hand read in: its rows put on the stock, what is not there or short said, kept on saving', (tester) async {
    final repo = FakeProcurementRepository(stockLines: const [
      PcStockLine(
        line: PcLine(id: 11, lineNo: 1, productCode: 'ABC01', name: '商品A', delivered: 60),
        caseNo: 'PC-000001',
        free: 55,
        classCode: 'AB12',
        warehouseId: 1,
      ),
      PcStockLine(
        line: PcLine(id: 12, lineNo: 2, productCode: 'ABC-02', name: '商品B', delivered: 10),
        caseNo: 'PC-000001',
        free: 10,
        classCode: 'AB12',
        warehouseId: 1,
      ),
    ]);
    await pumpPc(tester, const ShipmentScreen(), repo, size: const Size(1400, 1400));
    const csv = '箱番号,品名,品番,数量,サイズ,单箱重量（kg）\n'
        '1,玩具,TEST ABC01,24,35*27.5*15,3.15\n'
        '2,玩具,ABC-02,24,25*19*10,1.5\n'
        '3,玩具,QQQ9,6,,\n'
        ',,,54,,\n';
    picker.toPick.add(PlatformFile(name: 'my_pl.csv', size: csv.length, bytes: Uint8List.fromList(utf8.encode(csv))));
    await tapMenu(tester, 'packing-menu', 'shipment-own-pl');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('own-pl-result')), findsOneWidget);
    // 24 of ABC01 and the 10 left of ABC-02 packed; QQQ9 not in the stock.
    expect(find.text('パレットに載せた数：34 個（PLの 3 行・54 個のうち）'), findsOneWidget);
    expect(find.text('PLの合計 54 個と行の合計が一致しています'), findsOneWidget);
    expect(find.byKey(const ValueKey('own-pl-missing')), findsOneWidget);
    expect(find.textContaining('QQQ9'), findsOneWidget);
    expect(find.text('・3 行目 ABC-02  14 個たりない'), findsOneWidget);
    expect(find.text('ファイルは出庫を保存したときに、この出庫のPLとして保存します。'), findsOneWidget);
    // The cartons learnt for the packing AI: one carton to a row.
    expect(repo.cartonsLearnt, [
      {'code': 'ABC01', 'pcs': 24, 'l': 35.0, 'w': 27.5, 'h': 15.0, 'kg': 3.15},
      {'code': 'ABC-02', 'pcs': 24, 'l': 25.0, 'w': 19.0, 'h': 10.0, 'kg': 1.5},
    ]);
    await tester.tap(find.byKey(const ValueKey('own-pl-ok')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('shipment-save')));
    await tester.pumpAndSettle();
    expect(repo.savedShipments.single['lines'], [
      {'line_id': 11, 'pallet_no': 1, 'qty': 24},
      {'line_id': 12, 'pallet_no': 1, 'qty': 10},
    ]);
    // The file kept as the shipment's packing list.
    expect(repo.docs.map((d) => (d.$2, d.$3)), contains(('packing_list', 'my_pl.csv')));
  });

  List<PcStockLine> twoOrders() => [
        // The big product: 30 in order 1, 20 in order 2 (the oldest first).
        PcStockLine(
          line: const PcLine(id: 21, lineNo: 1, productCode: 'BIG-1', name: '大きな商品', delivered: 30),
          caseNo: 'PC-000001',
          free: 30,
          classCode: 'AB12',
          warehouseId: 1,
          orderId: 1,
          orderAt: DateTime(2026, 9, 1),
        ),
        PcStockLine(
          line: const PcLine(id: 31, lineNo: 1, productCode: 'BIG-1', name: '大きな商品', delivered: 20),
          caseNo: 'PC-000002',
          free: 20,
          classCode: 'AB12',
          warehouseId: 1,
          orderId: 2,
          orderAt: DateTime(2026, 10, 1),
        ),
        const PcStockLine(
          line: PcLine(id: 22, lineNo: 2, productCode: 'SML-2', name: '小さな商品', delivered: 100),
          caseNo: 'PC-000001',
          free: 100,
          classCode: 'AB12',
          warehouseId: 1,
          orderId: 1,
        ),
      ];
  PlatformFile csvFile(String name, String csv) =>
      PlatformFile(name: name, size: csv.length, bytes: Uint8List.fromList(utf8.encode(csv)));

  testWidgets('two PLs made by hand, a shipment to each: the second takes only what the first left', (tester) async {
    final repo = FakeProcurementRepository(stockLines: twoOrders());
    await pumpPc(tester, const ShipmentScreen(), repo, size: const Size(1400, 1400));
    picker.toPick
      ..add(csvFile('pl_1.csv', 'パレット,品番,数量\n1,BIG-1,40\n2,SML-2,100\n'))
      ..add(csvFile('pl_2.csv', 'パレット,品番,数量\n1,BIG-1,20\n'))
      ..add(csvFile('memo.csv', 'メモ\nこんにちは\n'));
    await tapMenu(tester, 'packing-menu', 'shipment-own-pl');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('own-pl-how')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('own-pl-split')));
    await tester.pumpAndSettle();
    // This one: 40 of BIG-1 (30 of order 1, 10 of order 2) and SML-2.
    expect(repo.savedShipments[0]['lines'], [
      {'line_id': 21, 'pallet_no': 1, 'qty': 30},
      {'line_id': 31, 'pallet_no': 1, 'qty': 10},
      {'line_id': 22, 'pallet_no': 2, 'qty': 100},
    ]);
    // The second file: the 10 left of BIG-1 only, a shipment of its own.
    final second = repo.savedShipments[1];
    expect(second['lines'], [
      {'line_id': 31, 'pallet_no': 1, 'qty': 10},
    ]);
    expect(second['note'], '自作のPL：pl_2.csv');
    expect(second['warehouse_id'], 1);
    expect(repo.docs.map((d) => (d.$1.shipmentId, d.$2, d.$3)), [(7, 'packing_list', 'pl_1.csv'), (8, 'packing_list', 'pl_2.csv')]);
    expect(find.byKey(const ValueKey('own-pl-files')), findsOneWidget);
    expect(find.text('2 個の出庫（予定）を作りました。それぞれ、その分の在庫を取り置きます。'), findsOneWidget);
    expect(find.text('10 個を載せました（PLは 20 個）'), findsOneWidget);
    expect(find.text('在庫にない 0 行・品が決まらない 0 行・残りより多い 1 行'), findsOneWidget);
    expect(find.byKey(const ValueKey('own-pl-open-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('own-pl-unread')), findsOneWidget);
    expect(find.text('・memo.csv'), findsOneWidget);
  });

  testWidgets('two PLs made by hand in one shipment: the pallets numbered on, both files kept', (tester) async {
    final repo = FakeProcurementRepository(stockLines: twoOrders());
    await pumpPc(tester, const ShipmentScreen(), repo, size: const Size(1400, 1400));
    picker.toPick
      ..add(csvFile('pl_a.csv', 'パレット,品番,数量\n1,BIG-1,30\n'))
      ..add(csvFile('pl_b.csv', 'パレット,品番,数量\n1,BIG-1,20\n2,SML-2,50\n'));
    await tapMenu(tester, 'packing-menu', 'shipment-own-pl');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('own-pl-merge')));
    await tester.pumpAndSettle();
    expect(find.text('パレット 2〜3'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('own-pl-ok')));
    await tester.pumpAndSettle();
    expect(repo.savedShipments, isEmpty);
    await tester.tap(find.byKey(const ValueKey('shipment-save')));
    await tester.pumpAndSettle();
    expect(repo.savedShipments.single['lines'], [
      {'line_id': 21, 'pallet_no': 1, 'qty': 30},
      {'line_id': 31, 'pallet_no': 2, 'qty': 20},
      {'line_id': 22, 'pallet_no': 3, 'qty': 50},
    ]);
    expect(repo.docs.map((d) => d.$3), ['pl_a.csv', 'pl_b.csv']);
  });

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
    await openPanel(tester, 'header');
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
    await tester.tap(find.byKey(const ValueKey('packing-menu')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.widget<MenuItemButton>(find.byKey(const ValueKey('packing-office'))).onPressed, isNull);
    await tester.tap(find.byKey(const ValueKey('packing-menu')));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byKey(const ValueKey('stock-add-11')));
    await tester.pump();
    expect(find.byKey(const ValueKey('ship-steps-empty')), findsNothing);
    await tapMenu(tester, 'packing-menu', 'packing-office');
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
    await tapMenu(tester, 'shipment-more', 'shipment-english');
    await tester.pumpAndSettle();
    expect(repo.askedEnglish, ['M 商品A']);
    expect(repo.namesEn, {11: 'EN M 商品A'});
    // 輸出入のQ&A opens over the shipment: what is loaded is still there.
    await tapMenu(tester, 'shipment-more', 'shipment-trade-qa');
    await tester.pump(const Duration(seconds: 1));
    expect(find.byKey(const ValueKey('tq-q')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('tq-close')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('tq-q')), findsNothing);
    expect(find.text('残 0'), findsOneWidget);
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
    expect(find.text('重さが不明 1'), findsOneWidget);
    await openPanel(tester, 'weight');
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
    await tapMenu(tester, 'invoice-menu', 'shipment-invoice');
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
    await openPanel(tester, 'header');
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
