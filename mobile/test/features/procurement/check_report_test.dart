import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/core/export/xlsx.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/procurement/presentation/check_report.dart';
import 'package:wms_mobile/features/procurement/presentation/lines_editor.dart';
import 'package:wms_mobile/l10n/app_localizations_ja.dart';

void main() {
  test('the check as Excel: every row as read and as now, what was found and why, and a sheet of the rows to check', () {
    final l = AppLocalizationsJa();
    PcEditRow row(String code, String jan, {List<String> notes = const []}) {
      final read = PcLine(productCode: code, janCode: jan, wished: 5, contentNotes: notes);
      return PcEditRow(read, count: 5, fromFile: true, read: read)
        ..checked = true
        ..rowNo = 10;
    }

    final ok = row('ZZ-1', '4909999000014')..found = const PcFoundJan(jan: '4909999000014', source: 'web');
    final bad = row('ZZ-2', '4909999000015', notes: ['JANのチェック桁が合わない（4909999000015）']);
    final mismatch = row('ZZ-3', '4909999000021')
      ..found = const PcFoundJan(jan: '4909999000038', source: 'catalog')
      ..warning = 'JANが違う';
    final settled = row('ZZ-4', '4909999000045')..confirmManual();
    settled.jan.text = '4909999000052';
    final sheets = readXlsxSheets(pcCheckReportXlsx(l, [ok, bad, mismatch, settled], fileName: 'テスト.xlsx'), keepRowNumbers: false);
    expect(sheets.map((s) => s.name), ['全行', '要確認の行']);
    String all(int i) => sheets[i].rows.map((r) => r.join('|')).join('\n');
    expect(all(0), contains('テスト.xlsx'));
    expect(all(0), contains('ZZ-1|ZZ-1|4909999000014|4909999000014|4909999000014'));
    expect(all(0), contains('確認済み'));
    expect(all(0), contains('ファイルの中身がおかしい: JANのチェック桁が合わない（4909999000015）'));
    expect(all(0), contains('JANが品番のJANと違う: JANが違う'));
    expect(all(0), contains('4909999000038'));
    // Settled by hand: the JAN typed differs from the file's, and is said so.
    expect(all(0), contains('手動で確定'));
    expect(all(0), contains('4909999000045|4909999000052'));
    // Only the two rows to check on the second sheet.
    expect(all(1), contains('ZZ-2'));
    expect(all(1), contains('ZZ-3'));
    expect(all(1), isNot(contains('ZZ-1|')));
    expect(all(1), isNot(contains('ZZ-4')));
  });
}
