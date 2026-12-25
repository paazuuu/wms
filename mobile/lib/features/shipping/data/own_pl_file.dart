import 'dart:typed_data';

import '../../procurement/data/file_rows.dart';
import '../domain/own_pl.dart';

/// The PL in a file (Excel, whichever sheet it is on; CSV); null when it
/// holds none, or is no sheet.
PcOwnPl? pcOwnPlOfFile(String name, Uint8List bytes) {
  final book = readBook(name, bytes, want: SheetWant.packing);
  if (book != null) return pcReadOwnPlBook([for (final s in book.sheets) s.rows], pick: book.pick);
  final rows = readSheetRows(name, bytes);
  return rows == null ? null : pcReadOwnPl(rows);
}
