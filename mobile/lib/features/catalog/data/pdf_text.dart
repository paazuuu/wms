import 'dart:typed_data';

import 'pdf_text_io.dart' if (dart.library.js_interop) 'pdf_text_web.dart' as impl;

/// A PDF's text read in the browser (pdf.js), page by page, each run as
/// [x, y down the page, width, text] — what the jan-catalog function places
/// JANs and weights by. A catalog of 300 pages is too big to send whole.
abstract class PdfTextReader {
  /// Opens [bytes]; how many pages it has.
  Future<int> open(Uint8List bytes);

  /// Page [n] (from 1): its runs of text.
  Future<List<List<Object>>> page(int n);

  /// SHA-256 of [bytes], as hex: the same file read twice is one catalog.
  Future<String> sha256(Uint8List bytes);

  /// Page [n] (from 1): its size and each run of text with its height —
  /// where on the page a thing is written (0298: the 資料's boxes). Null
  /// when the page cannot be read so.
  Future<PdfTextPage?> boxes(int n);

  Future<void> close();
}

/// Null where there is no pdf.js (the phone and desktop builds): a PDF
/// catalog is read from a PC's browser.
PdfTextReader? pdfTextReader() => impl.pdfTextReader();

/// A run of a page's text and the box it takes: from the page's top left,
/// in the page's own units (0298).
class PdfTextBox {
  const PdfTextBox(this.x, this.top, this.width, this.height, this.text);

  final double x, top, width, height;
  final String text;

  double get right => x + width;
  double get bottom => top + height;
}

/// A page: its size and its text's boxes.
class PdfTextPage {
  const PdfTextPage(this.width, this.height, this.boxes);

  final double width, height;
  final List<PdfTextBox> boxes;
}
