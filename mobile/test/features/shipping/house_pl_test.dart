import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/core/export/xlsx.dart';
import 'package:wms_mobile/features/procurement/domain/carton.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/shipping/data/house_pl_xlsx.dart';
import 'package:wms_mobile/features/shipping/domain/house_pl.dart';
import 'package:wms_mobile/features/shipping/domain/own_pl.dart';
import 'package:wms_mobile/l10n/app_localizations_ja.dart';

PcPackLine _l(int id, String code, int qty, {int pallet = 1, String? en = 'Pen', double? g}) =>
    PcPackLine(lineId: id, pallet: pallet, qty: qty, label: '商品$code', productCode: code, nameEn: en, unitWeightG: g);

void main() {
  const facts = {
    'AAA-1': PcCarton(pcs: 100, l: 40, w: 30, h: 20, kg: 5.4, tare: 0.4),
    'BBB-1': PcCarton(pcs: 50, l: 40, w: 30, h: 20, tare: 0.4, dimsFrom: PcCartonFrom.estimate),
  };

  test('by carton, whichever pallet: the full ones, what is left put together, what is not known not counted', () {
    final pl = housePl([
      _l(1, 'AAA-1', 130),
      _l(2, 'AAA-1', 100), // the same product of another order
      _l(3, 'BBB-1', 60, g: 20),
      _l(4, 'CCC-1', 7, en: null),
      _l(5, 'AAA-1', 100, pallet: 2),
    ], facts);
    expect([
      for (final b in pl.boxes) (b.no, [for (final i in b.items) (i.line.productCode, i.qty)].toString(), b.kg)
    ], [
      (1, '[(AAA-1, 100)]', 5.4),
      (2, '[(AAA-1, 100)]', 5.4),
      (3, '[(AAA-1, 100)]', 5.4),
      (4, '[(BBB-1, 50)]', 1.4),
      (null, '[(CCC-1, 7)]', null),
      // 30/100 of a carton and 10/50 of one: together.
      (5, '[(AAA-1, 30), (BBB-1, 10)]', 2.1),
    ]);
    expect(pl.qty, 130 + 100 + 60 + 7 + 100);
    expect((pl.cartons, pl.allCartons), (5, 6));
    expect(pl.boxes[5].flags, {HousePlFlag.mixed, HousePlFlag.estimate});
    expect((pl.noPcs.single.productCode, pl.noEnglish.single.productCode, pl.noWeight.single.productCode), ('CCC-1', 'CCC-1', 'CCC-1'));
  });

  test('goods of another 識別コード are never in one carton; a size not known: counted, its volume by the like ones', () {
    PcPackLine of(String cls, int id) =>
        PcPackLine(lineId: id, pallet: 1, qty: 30, label: 'x', productCode: 'DDD-1', nameEn: 'Pen', unitWeightG: 10, classCode: cls);
    final pl = housePl([of('AB1', 1), of('CD2', 2), of('ab1', 3)], const {'DDD-1': PcCarton(pcs: 100, m3Pc: 0.0005)});
    expect([for (final b in pl.boxes) (b.no, b.items.single.qty, b.size, b.m3)], [(1, 60, null, 0.05), (2, 30, null, 0.05)]);
    expect((pl.counted, pl.sized, pl.noSize.length, pl.noPcs.length), (true, false, 1, 0));
    expect(pl.boxes.first.flags, {HousePlFlag.noSize, HousePlFlag.part});
  });

  test('the workbook to check with: as it goes out, by carton (as our own PLs are read back), what to put right', () {
    final lines = [_l(1, 'AAA-1', 230), _l(3, 'BBB-1', 60, g: 20), _l(4, 'CCC-1', 7, en: null)];
    final s = PcShipment(id: 0, shipNo: '—', status: 'planned', lines: lines, pallets: const [PcPallet(no: 1)]);
    final sheets = readXlsxSheets(buildPackingCheckXlsx(AppLocalizationsJa(), s, housePl(lines, facts),
        inks: const {'BBB-1': PcPenInk(applies: true, need: true)}));
    expect([for (final x in sheets) x.name], ['Packing List', '箱ごと（自社書式）', '確認すること']);
    final back = pcReadOwnPl(sheets[1].rows)!;
    expect(back.qty, 297);
    expect(back.rows[5].more, isTrue);
    // The carton, weight and Description of one, the ink of another.
    expect(sheets[2].rows.length, 5);
    expect(sheets[1].rows.first, containsAllInOrder(['水性', '油性']));
    expect([for (final x in sheets) for (final r in x.rows) ...r].where((c) => c.contains('パレット')), isEmpty);
  });

  test('finished PLs teach by themselves: a carton of one product, never a mixed one; what the goods are called', () {
    final pl = pcReadOwnPl(const [
      ['箱番号', '箱量', '品名', '品番', '数量', 'サイズ', '重量（kg）'],
      ['1', '1', 'Ballpoint Pen', 'AAA-1', '100', '40*30*20', '5.4'],
      ['2', '1', 'Ballpoint Pen', 'AAA-1', '30', '40*30*20', '2.1'],
      ['', '', 'Eraser', 'BBB-1', '10', '', ''],
      ['3-5', '3', 'Eraser', 'BBB-1', '150', '40*30*20', '1.4'],
      ['', '', '', '', '290', '', ''],
    ])!;
    expect((pl.boxes, pl.total), (5, 290));
    expect(pl.weightKg, closeTo(5.4 + 2.1 + 3 * 1.4, 0.001));
    final got = pcOwnPlLearn([pl]);
    expect(got.cartons, [
      {'code': 'AAA-1', 'pcs': 100, 'l': 40.0, 'w': 30.0, 'h': 20.0, 'kg': 5.4},
      {'code': 'BBB-1', 'pcs': 50, 'l': 40.0, 'w': 30.0, 'h': 20.0, 'kg': 1.4},
    ]);
    expect([for (final n in got.names) (n.code, n.nameEn)], [('AAA-1', 'Ballpoint Pen'), ('BBB-1', 'Eraser')]);
  });
}
