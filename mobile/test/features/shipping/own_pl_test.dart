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
  group('past PLs (0328)', () {
    final inv = [
      ['Brand', 'Description', 'Model No.', 'QTY', 'UNIT PRICE'],
      ['ブランド名', '品名', '型番', '数量', '単価'],
      ['aa', 'Pen', 'AB-1', '900', '70'],
      ['aa', 'Pen', 'AB-2', '400', '70'],
      ['aa', 'Pen', 'AB-3', '200', '70'],
      for (final (i, q) in [300, 310, 320, 330, 340, 350, 360, 370, 380, 390, 410, 420, 430, 440, 450, 460, 470, 480, 490, 510].indexed) ['aa', 'Pen', 'CD-$i', '$q', '70'],
    ];
    List<List<String>> pl(List<int> qty) => [
          ['箱番号', '数量', '受取人', 'サイズ', '重量（kg）'],
          for (final (i, q) in qty.indexed) ['S$i', '$q', 'x', '45*42*32', '9.5'],
        ];
    const rest = [300, 310, 320, 330, 340, 350, 360, 370, 380, 390, 410, 420, 430, 440, 450, 460, 470, 480, 490, 510];

    test('cartons that name no 品番: the invoice beside them says it, in the same order', () {
      final got = pcReadOwnPlBook([inv, pl([900, 400, 200, ...rest])])!;
      expect((got.rows.length, got.fromInvoice, got.unnamed), (rest.length + 3, rest.length + 3, 0));
      expect(got.differ, isEmpty);
      expect([for (final r in got.rows.take(3)) r.code], ['AB-1', 'AB-2', 'AB-3']);
      expect(got.rows.first.name, 'Pen');
    });

    test('a count that is not the invoice\'s is said; a carton that could be any is left unnamed', () {
      // AB-2 in two cartons of 200, one of them at the end.
      final got = pcReadOwnPlBook([pl([900, 200, 200, ...rest, 200]), inv], pick: 0)!;
      expect(got.rows.first.code, 'AB-1');
      expect(got.unnamed, greaterThan(0));
      expect(got.rows.where((r) => r.code == 'CD-0').single.qty, 300);
      // Not alike at all: the cartons as they are.
      final apart = pcReadOwnPlBook([pl([1, 2, 3]), inv])!;
      expect((apart.fromInvoice, apart.unnamed), (0, 3));
    });

    test('合計数量 is the count beside 分数量; the weight of one carton as headed; a carton written again is the same one', () {
      final got = pcReadOwnPl(const [
        ['箱番号', '箱数', '品番', '分数量', '分数量', '合計数量', '長さ×幅×高さ', '重量（1箱）', '合計重量'],
        ['1-60，217-226', '70', 'AB-1', '50000', '20000', '70000', '31*31*36.5', '12', '840'],
        ['208', '1', 'AB-2', '200', '', '200', '31*31*36.5', '10', '10'],
        ['208', '', 'AB-3', '100', '', '100', '', '', ''],
      ])!;
      expect((got.qty, got.boxes, got.weightKg), (70300, 71, 850));
      expect(got.rows.last.more, isTrue);
    });

    test('长・宽・高 a column each, and the weight of all the cartons of a row shared out', () {
      final got = pcReadOwnPl(const [
        ['PACKING LIST'],
        ['箱号', '箱数', '品番', 'PCS数', '长.cm', '宽.cm', '高.cm', '体积.m³', '重量.kg'],
        ['N/A', '200', 'AB-1', '20000', '35', '48', '34', '11.424', '1600'],
        ['2-Z5', '1', 'AB-2', '370', '35', '47', '33', '0.054', '11.2'],
        ['', '', 'AB-3', '500', '0', '0', '0', '0', ''],
        ['总计', '201', '', '20870', '', '', '', '11.478', '1611.2'],
      ])!;
      expect((got.qty, got.total, got.boxes), (20870, 20870, 201));
      expect(got.rows.first.weightKg, 8);
      expect(got.rows.first.dims, (35.0, 48.0, 34.0));
      expect(got.weightKg, closeTo(1611.2, 0.001));
    });

    test('a carton\'s own name is no range', () {
      expect([for (final s in ['2-Z5', 'W25-W26', '1-3', 'S1-3']) pcOwnPlBoxes(s)], [1, 2, 3, 3]);
    });
  });
}
