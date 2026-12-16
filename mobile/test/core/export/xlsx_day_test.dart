import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/core/export/xlsx.dart';

void main() {
  test('a number shown as a day reads as the day it shows', () {
    expect(xlsxDayFormat(56), isTrue); // 10月16日 (Japanese built-in)
    expect(xlsxDayFormat(14), isTrue);
    expect(xlsxDayFormat(38), isFalse); // #,##0
    expect(xlsxDayFormat(176, 'yyyy/mm/dd'), isTrue);
    expect(xlsxDayFormat(177, 'm"月"d"日"'), isTrue);
    expect(xlsxDayFormat(178, '#,##0"円"'), isFalse);
    expect(xlsxDayFormat(179, 'h:mm'), isFalse);
    expect(xlsxDayText('46311'), '2026/10/16');
    expect(xlsxDayText('46311.5'), '2026/10/16 12:00');
    expect(xlsxDayText('abc'), isNull);
  });
}
