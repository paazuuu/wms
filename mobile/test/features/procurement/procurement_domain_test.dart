import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/procurement/presentation/lines_editor.dart';
import 'package:wms_mobile/features/procurement/presentation/pc_ui.dart';

void main() {
  group('wishDateFromFileName', () {
    test('takes the first 8 digits that make a day', () {
      expect(wishDateFromFileName('発注希望_20261113_A倉庫.xlsx'), DateTime(2026, 11, 13));
      expect(wishDateFromFileName('20260230_x_20261201.pdf'), DateTime(2026, 12, 1));
      expect(wishDateFromFileName('list_4909999000014.xlsx'), isNull);
      expect(wishDateFromFileName('no digits.csv'), isNull);
    });
  });

  group('lines', () {
    const wished = PcLine(id: 1, lineNo: 1, janCode: '4909999000014', productCode: 'TN-1', maker: 'ACME', wished: 100);

    test('gaps: what can be given against the wish, what came against what was settled', () {
      const l = PcLine(wished: 100, availableQty: 80, confirmed: 80, delivered: 75, shipped: 20, planned: 10);
      expect(l.offerGap, -20);
      expect(l.deliveryGap, -5);
      expect(l.stock, 55);
      expect(l.free, 45);
      expect(const PcLine(wished: 5).offerGap, isNull);
    });

    test('a read line finds its case line by JAN, else by 品番 (and maker)', () {
      const other = PcLine(id: 2, lineNo: 2, productCode: 'AB 200', maker: 'Foo');
      expect(pcMatchLine([wished, other], const PcLine(janCode: '4909999000014'))?.id, 1);
      expect(pcMatchLine([wished, other], const PcLine(productCode: 'tn1'))?.id, 1);
      expect(pcMatchLine([wished, other], const PcLine(productCode: 'AB-200', maker: 'Foo'))?.id, 2);
      expect(pcMatchLine([wished, other], const PcLine(productCode: 'AB-200', maker: 'Bar')), isNull);
      expect(pcMatchLine([wished, other], const PcLine(janCode: '4909999000021')), isNull);
    });

    test("品番 comes first; a JAN that differs from the line's is pointed out", () {
      const other = PcLine(id: 2, lineNo: 2, janCode: '4909999000021', productCode: 'AB 200');
      // The 品番 names line 2, though the JAN is line 1's: the 品番 wins.
      final m = pcMatch([wished, other], const PcLine(productCode: 'AB-200', janCode: '4909999000014'))!;
      expect(m.line.id, 2);
      expect(m.by, PcMatchBy.code);
      expect(m.janDiffers, isTrue);
      final same = pcMatch([wished, other], const PcLine(productCode: 'TN 1', janCode: '4909999000014'))!;
      expect(same.janDiffers, isFalse);
      final byJan = pcMatch([wished, other], const PcLine(janCode: '4909999000021'))!;
      expect(byJan.by, PcMatchBy.jan);
      expect(byJan.janDiffers, isFalse);
    });

    test('a correction names what changed', () {
      final ch = PcChange.fromJson(const {
        'id': 1, 'line_id': 2, 'at': '2026-11-20T01:00:00Z', 'by': '山田', 'note': '読み違い',
        'before': {'name': '商品B', 'wished_qty': 5, 'jan_code': '4909999000021'},
        'after': {'name': '商品B（正）', 'wished_qty': 6, 'jan_code': '4909999000021'},
      });
      expect(ch.fields.keys, ['name', 'wished_qty']);
      expect(ch.fields['wished_qty'], ('5', '6'));
    });

    test('a step sends only its own count', () {
      final j = wished.withCount(PcStepKind.answer, 60).toStepJson(PcStepKind.answer);
      expect(j['line_id'], 1);
      expect(j['available_qty'], 60);
      expect(j['available'], 'partial');
      expect(j.containsKey('wished_qty'), isFalse);
      expect(wished.withCount(PcStepKind.answer, 0).available, 'no');
      expect(wished.withCount(PcStepKind.answer, 100).available, 'yes');
      expect(wished.toStepJson(PcStepKind.delivery).containsKey('delivered_qty'), isTrue);
    });

    test('an edited row: the case line keeps its name; 有無 "なし" sends 0', () {
      final r = PcEditRow(wished, count: 30)..available = 'no';
      final l = r.toLine(PcStepKind.answer);
      expect(l.id, 1);
      expect(l.available, 'no');
      expect(l.availableQty, 0);
      final n = PcEditRow(const PcLine())
        ..jan.text = '4909999000038'
        ..cls.text = 'ab12'
        ..qty.text = '1,200';
      expect(n.isBlank, isFalse);
      final nl = n.toLine(PcStepKind.inquiry);
      expect(nl.janCode, '4909999000038');
      expect(nl.classCode, 'AB12');
      expect(nl.wished, 1200);
      expect(PcEditRow(const PcLine()).isBlank, isTrue);
      r.dispose();
      n.dispose();
    });
  });

  test('a unit price as it is stored: every decimal shown, none rounded', () {
    expect(fmtPrice(58.8), '58.8');
    expect(fmtPrice(609.5), '609.5');
    expect(fmtPrice(12.345), '12.345');
    expect(fmtPrice(0.1234), '0.1234');
    expect(fmtPrice(1200), '1,200');
    expect(fmtPrice(1234567.891), '1,234,567.891');
    expect(fmtPrice(-2.25), '-2.25');
    expect(fmtPrice(null), '—');
  });

  test('numbers as shown', () {
    expect(fmtQty(1234567), '1,234,567');
    expect(fmtQty(-1200), '-1,200');
    expect(fmtQty(null), '—');
    expect(fmtGap(5), '+5');
    expect(fmtGap(0), '±0');
    expect(fmtGap(-1000), '-1,000');
    expect(fmtDay(DateTime(2026, 1, 5)), '2026/01/05');
  });

  test('a case from the list', () {
    final c = PcCase.fromJson(const {
      'id': 3, 'case_no': 'PC-000003', 'status': 'confirmed', 'wish_date': '2026-11-13', 'lines': 4,
      'wished': 100, 'available': 90, 'delivered_on': '2026-12-01', 'days': 24, 'class_code': 'AB12',
    });
    expect(c.status, PcStatus.confirmed);
    expect(c.lineCount, 4);
    expect(c.availableTotal, 90);
    expect(c.deliveredOn, DateTime(2026, 12, 1));
  });
}
