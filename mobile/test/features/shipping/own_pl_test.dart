import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/procurement/domain/receipt.dart';
import 'package:wms_mobile/features/shipping/domain/own_pl.dart';

void main() {
  test('a PL made by hand: its header found below a title, rows read, its total row kept apart', () {
    final pl = pcReadOwnPl(const [
      ['出荷 PL', '', '', '', '', ''],
      ['箱番号', '品名', '品番', '数量', 'サイズ', '单箱重量（kg）'],
      ['27', 'Metal toy', 'TEST ABC01', '24', '35*27.5*15', '3.15'],
      ['28-29', 'Metal toy', 'ABC-02', '72', '25x19x10', '1.5'],
      ['30', 'Metal toy', '', '', '', ''],
      ['', '', '', '96', '', '6.15'],
    ])!;
    expect(pl.rows.length, 2);
    expect((pl.rows[0].row, pl.rows[0].code, pl.rows[0].qty, pl.rows[0].box, pl.rows[0].weightKg), (3, 'TEST ABC01', 24, '27', 3.15));
    expect(pl.rows[0].dims, (35.0, 27.5, 15.0));
    expect(pl.rows[1].boxes, 2);
    expect(pl.total, 96);
    expect(pl.qty, 96);
    expect(pl.boxes, 3);
    expect(pl.weightKg, closeTo(3.15 + 1.5 * 2, 1e-9));
    expect((pl.hasBox, pl.hasPallet), (true, false));
  });

  test('箱数 is the cartons, not the pieces; a パレット column read; no header, nothing', () {
    final pl = pcReadOwnPl(const [
      ['パレット', '箱数', 'JAN', '数量'],
      ['P2', '3', '4909999000014', '36'],
    ])!;
    expect((pl.rows.single.qty, pl.rows.single.jan, pl.rows.single.palletNo), (36, '4909999000014', 2));
    expect(pcReadOwnPl(const [
      ['a', 'b'],
      ['1', '2'],
    ]), isNull);
  });

  test('a row found by JAN, by 品番, or by the one 品番 it ends with; none or many said', () {
    const products = [
      (code: 'ABC01', jan: '4909999000014'),
      (code: 'ABC-02', jan: null),
      (code: 'XY1', jan: null),
      (code: 'ZXY1', jan: null),
    ];
    PcOwnPlRow r(String? code, {String? jan}) => PcOwnPlRow(row: 1, qty: 1, code: code, jan: jan);
    expect(pcOwnPlMatch(r(null, jan: '4909999000014'), products), 0);
    expect(pcOwnPlMatch(r('abc 02'), products), 1);
    expect(pcOwnPlMatch(r('TEST ABC01'), products), 0);
    expect(pcOwnPlMatch(r('QQQ9'), products), -1);
    expect(pcOwnPlMatch(r('WZXY1'), products), -2);
    expect(pcOwnPlBoxes('1~3'), 3);
    expect(pcOwnPlDims('35×27×15'), (35.0, 27.0, 15.0));
    expect(pcOwnPlDims('35*27'), isNull);
  });

  test('a bill against what came: billed and not come, more than ordered, another price, on no order', () {
    final c = pcBillVsDelivery([
      (
        allocs: const [PcAlloc(lineId: 1, caseId: 1, qty: 10, confirmed: 10, delivered: 4, billed: 0, linePrice: 100)],
        price: 100.0,
        over: 0
      ),
      (
        allocs: const [PcAlloc(lineId: 2, caseId: 1, qty: 5, confirmed: 3, delivered: 5, billed: 0, linePrice: 200)],
        price: 210.0,
        over: 0
      ),
      (allocs: const <PcAlloc>[], price: 0.0, over: 2),
      (allocs: const <PcAlloc>[], price: 50.0, over: 3),
    ]);
    expect((c.undeliveredLines, c.undeliveredQty, c.undeliveredValue), (1, 6, 600.0));
    expect((c.overLines, c.priceLines, c.strayLines, c.strayQty), (1, 1, 1, 3));
    expect(c.deliveredValue, 4 * 100 + 5 * 210);
    expect(c.clear, isFalse);
    final ok = pcBillVsDelivery([
      (allocs: const [PcAlloc(id: 9, lineId: 1, caseId: 1, qty: 10, confirmed: 10, delivered: 10, billed: 10, linePrice: 100)], price: 100.0, over: 0),
    ]);
    expect((ok.clear, ok.deliveredValue), (true, 1000.0));
  });

  test('a PL put on the stock: oldest line first, what the file before took counted, pallets numbered on', () {
    final a = pcReadOwnPl([
      ['箱番号', 'パレット', '品番', '数量', 'サイズ', '单箱重量（kg）'],
      ['1', '1', 'BIG-1', '40', '60*50*40', '12'],
      ['2', '2', 'NONE-9', '5', '', ''],
    ])!;
    final b = pcReadOwnPl([
      ['品番', '数量'],
      ['BIG-1', '20'],
    ])!;
    final products = [(code: 'BIG-1', jan: null)];
    final groups = [
      [(id: 21, left: 30), (id: 31, left: 20)],
    ];
    final used = <int, int>{};
    final p1 = pcOwnPlPlan(a, products, groups, used: used);
    expect(p1.takes, [(group: 0, id: 21, pallet: 1, qty: 30), (group: 0, id: 31, pallet: 1, qty: 10)]);
    expect(p1.missing.single.code, 'NONE-9');
    expect(p1.learn['BIG-1'], {'code': 'BIG-1', 'pcs': 40, 'l': 60.0, 'w': 50.0, 'h': 40.0, 'kg': 12.0});
    final p2 = pcOwnPlPlan(b, products, groups, palletBase: 1, used: used);
    expect(p2.takes, [(group: 0, id: 31, pallet: 2, qty: 10)]);
    expect(p2.short.single.$2, 10);
    expect(p2.took, 10);
    expect(used, {21: 30, 31: 20});
  });
}
