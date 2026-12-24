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

  test('by carton: the full ones, what is left put together, what is not known not counted', () {
    final pl = housePl([
      _l(1, 'AAA-1', 130),
      _l(2, 'AAA-1', 100), // the same product of another order
      _l(3, 'BBB-1', 60, g: 20),
      _l(4, 'CCC-1', 7, en: null),
      _l(5, 'AAA-1', 100, pallet: 2),
    ], facts);
    expect([
      for (final b in pl.boxes) (b.no, b.pallet, [for (final i in b.items) (i.line.productCode, i.qty)].toString(), b.kg)
    ], [
      (1, 1, '[(AAA-1, 100)]', 5.4),
      (2, 1, '[(AAA-1, 100)]', 5.4),
      (3, 1, '[(BBB-1, 50)]', 1.4),
      (null, 1, '[(CCC-1, 7)]', null),
      // 30/100 of a carton and 10/50 of one: together.
      (4, 1, '[(AAA-1, 30), (BBB-1, 10)]', 2.1),
      (5, 2, '[(AAA-1, 100)]', 5.4),
    ]);
    expect(pl.qty, 130 + 100 + 60 + 7 + 100);
    expect(pl.boxes[4].flags, {HousePlFlag.mixed, HousePlFlag.estimate});
    expect((pl.noPcs.single.productCode, pl.noEnglish.single.productCode, pl.noWeight.single.productCode), ('CCC-1', 'CCC-1', 'CCC-1'));
  });

  test('the workbook to check with: by pallet, by carton (as our own PLs are read back), what to put right', () {
    final lines = [_l(1, 'AAA-1', 230), _l(3, 'BBB-1', 60, g: 20), _l(4, 'CCC-1', 7, en: null)];
    final s = PcShipment(id: 0, shipNo: '—', status: 'planned', lines: lines, pallets: const [PcPallet(no: 1)]);
    final sheets = readXlsxSheets(buildPackingCheckXlsx(AppLocalizationsJa(), s, housePl(lines, facts)));
    expect([for (final x in sheets) x.name], ['Packing List', '箱ごと（自社書式）', '確認すること']);
    final back = pcReadOwnPl(sheets[1].rows)!;
    expect(back.qty, 297);
    expect(back.rows[5].more, isTrue);
    expect(sheets[2].rows.length, 4);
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
