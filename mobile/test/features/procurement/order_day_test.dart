import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/procurement/presentation/order_day.dart';

/// An .xlsx with only its own record of when it was made and saved.
Uint8List _xlsx({String? created, String? modified}) {
  final core = '<?xml version="1.0"?><cp:coreProperties xmlns:dcterms="http://purl.org/dc/terms/">'
      '${created == null ? '' : '<dcterms:created xsi:type="dcterms:W3CDTF">$created</dcterms:created>'}'
      '${modified == null ? '' : '<dcterms:modified xsi:type="dcterms:W3CDTF">$modified</dcterms:modified>'}'
      '</cp:coreProperties>';
  final a = Archive()..addFile(ArchiveFile('docProps/core.xml', utf8.encode(core).length, utf8.encode(core)));
  return Uint8List.fromList(ZipEncoder().encode(a));
}

void main() {
  final up = DateTime(2026, 12, 18, 15, 30);

  test('the file name\'s day comes first, whatever is written in the file', () {
    final r = pcOrderDay(
        name: '20261009注文_テスト通商.xlsx',
        bytes: _xlsx(created: '2026-10-08T01:00:00Z'),
        sheetDay: DateTime(2026, 10, 12),
        read: PcRead(wishDate: DateTime(2026, 10, 11)),
        uploaded: up);
    expect((r.day, r.from), (DateTime(2026, 10, 9), PcOrderDayFrom.fileName));
  });

  test('no day in the name: what is written in the file (our 発注日, the reading\'s dates)', () {
    var r = pcOrderDay(name: '注文_テスト通商.xlsx', bytes: _xlsx(), sheetDay: DateTime(2026, 10, 12), read: PcRead(wishDate: DateTime(2026, 10, 11)), uploaded: up);
    expect((r.day, r.from), (DateTime(2026, 10, 12), PcOrderDayFrom.inFile));
    r = pcOrderDay(name: '注文_テスト通商.xlsx', bytes: _xlsx(), read: PcRead(docDate: DateTime(2026, 10, 10, 9)), uploaded: up);
    expect((r.day, r.from), (DateTime(2026, 10, 10), PcOrderDayFrom.inFile));
  });

  test('nothing written: when the file was made, else the day it was put in', () {
    var r = pcOrderDay(name: '注文.xlsx', bytes: _xlsx(created: '2026-10-07T03:00:00Z', modified: '2026-10-08T03:00:00Z'), uploaded: up);
    expect((r.day, r.from), (DateTime(2026, 10, 7), PcOrderDayFrom.made));
    // A copied template keeps its old 作成日: its last save is used.
    r = pcOrderDay(name: '注文.xlsx', bytes: _xlsx(created: '2024-01-05T03:00:00Z', modified: '2026-10-08T03:00:00Z'), uploaded: up);
    expect((r.day, r.from), (DateTime(2026, 10, 8), PcOrderDayFrom.made));
    r = pcOrderDay(name: '注文.xlsx', bytes: _xlsx(), uploaded: up);
    expect((r.day, r.from), (DateTime(2026, 12, 18), PcOrderDayFrom.uploaded));
    r = pcOrderDay(name: '注文.csv', bytes: Uint8List(0), uploaded: up);
    expect(r.from, PcOrderDayFrom.uploaded);
    // A made day after the day it was put in is not believed.
    r = pcOrderDay(name: '注文.xlsx', bytes: _xlsx(created: '2027-01-05T03:00:00Z'), uploaded: up);
    expect(r.from, PcOrderDayFrom.uploaded);
  });

  test('a PDF\'s CreationDate', () {
    final pdf = Uint8List.fromList(latin1.encode('%PDF-1.4\n1 0 obj << /Producer (x) /CreationDate (D:20261005093000+09\'00\') >>'));
    expect(pdfCreated(pdf), DateTime(2026, 10, 5));
    expect(pcOrderDay(name: 'order.pdf', bytes: pdf, uploaded: up).from, PcOrderDayFrom.made);
    expect(pdfCreated(Uint8List.fromList(latin1.encode('%PDF-1.4 nothing'))), isNull);
  });

  test('days written with marks in a file name', () {
    expect(wishDateFromFileName('注文_2026-10-09_テスト通商.xlsx'), DateTime(2026, 10, 9));
    expect(wishDateFromFileName('注文 2026.1.5.xlsx'), DateTime(2026, 1, 5));
    expect(wishDateFromFileName('2026年10月9日注文.xlsx'), DateTime(2026, 10, 9));
    expect(wishDateFromFileName('2026-13-09.xlsx'), isNull);
    expect(wishDateFromFileName('20261009注文_2026-11-01.xlsx'), DateTime(2026, 10, 9));
  });
}
