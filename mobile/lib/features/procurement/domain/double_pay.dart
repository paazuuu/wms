import 'package:equatable/equatable.dart';

import '../../catalog/data/pdf_text.dart';

// 二重払い (0298): a supplier's bill paid twice — its 繰越 carried a bill
// already paid, and the next bill was paid in full. Found by
// pc_double_pays; shown with its papers in the 資料, each with boxes round
// what to look at.

int? _i(Object? v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}');
String? _s(Object? v) => v == null || '$v'.trim().isEmpty ? null : '$v'.trim();
DateTime? _day(Object? v) => v == null ? null : DateTime.tryParse('$v');
double? _d(Object? v) => v is num ? v.toDouble() : double.tryParse('${v ?? ''}');

/// A thing on a paper and where it is: [box] is [x0, y0, x1, y1] with the
/// page's width and height each 1000, from its top left; [page] from 1;
/// [value] the number written there, when it is one; [note] what is
/// written there in words — a payment row's 備考, a handwritten note
/// ('memo'), e.g. 「11月2日入金分」 (0302).
class PcMark extends Equatable {
  const PcMark({required this.field, this.page = 1, required this.box, this.value, this.note});

  final String field;
  final int page;
  final List<double> box;
  final double? value;
  final String? note;

  static PcMark? fromJson(Object? v) {
    if (v is! Map) return null;
    final b = v['box'];
    final field = _s(v['field']);
    if (field == null || b is! List || b.length != 4 || b.any((x) => x is! num)) return null;
    final box = [for (final x in b) (x as num).toDouble().clamp(0, 1000).toDouble()];
    if (box[2] <= box[0] || box[3] <= box[1]) return null;
    return PcMark(field: field, page: (_i(v['page']) ?? 1).clamp(1, 999), box: box, value: _d(v['value']), note: _s(v['note']));
  }

  static List<PcMark> listOf(Object? v) => [
        for (final e in (v is List ? v : const []))
          if (fromJson(e) case final m?) m,
      ];

  Map<String, dynamic> toJson() =>
      {'field': field, 'page': page, 'box': box, if (value != null) 'value': value, if (note != null) 'note': note};

  /// The day a note names (「11月2日入金分」「11/2 入金」「2026/11/02」), its
  /// year from [near] (the paper's day) when it has none: the latest such
  /// day not after it.
  DateTime? noteDay(DateTime? near) {
    final t = note?.replaceAllMapped(RegExp('[０-９／]'), (m) => m[0] == '／' ? '/' : String.fromCharCode(m[0]!.codeUnitAt(0) - 0xfee0));
    if (t == null) return null;
    final full = RegExp(r'(20\d{2})\s*[/年.-]\s*(\d{1,2})\s*[/月.-]\s*(\d{1,2})').firstMatch(t);
    if (full != null) return _valid(int.parse(full[1]!), int.parse(full[2]!), int.parse(full[3]!));
    final md = RegExp(r'(?<!\d)(\d{1,2})\s*(?:月|/)\s*(\d{1,2})(?!\d)').firstMatch(t);
    if (md == null) return null;
    final m = int.parse(md[1]!), d = int.parse(md[2]!);
    final y = near?.year ?? DateTime.now().year;
    final day = _valid(y, m, d);
    if (day == null || near == null || !day.isAfter(near)) return day;
    return _valid(y - 1, m, d);
  }

  static DateTime? _valid(int y, int m, int d) {
    if (m < 1 || m > 12 || d < 1 || d > 31) return null;
    final t = DateTime(y, m, d);
    return t.month == m ? t : null;
  }

  @override
  List<Object?> get props => [field, page, box, value, note];
}

/// A bill as the 資料 shows it (and its payment).
class PcBillBrief extends Equatable {
  const PcBillBrief({
    required this.id,
    this.receiptNo = '',
    this.docNo,
    this.supplierName,
    this.docDate,
    this.receivedOn,
    this.amount,
    this.taxAmount,
    this.carryOver,
    this.prevAmount,
    this.received,
    this.paidOn,
    this.paidAmount,
    this.fileName,
    this.storagePath,
    this.paymentFileName,
    this.paymentPath,
    this.marks = const [],
    this.paymentMarks = const [],
    this.role,
  });

  factory PcBillBrief.fromJson(Map<String, dynamic> j) => PcBillBrief(
        id: _i(j['id']) ?? 0,
        receiptNo: _s(j['receipt_no']) ?? '',
        docNo: _s(j['doc_no']),
        supplierName: _s(j['supplier_name']),
        docDate: _day(j['doc_date']),
        receivedOn: _day(j['received_on']),
        amount: _d(j['amount']),
        taxAmount: _d(j['tax_amount']),
        carryOver: _d(j['carry_over']),
        prevAmount: _d(j['prev_amount']),
        received: _d(j['received']),
        paidOn: _day(j['paid_on']),
        paidAmount: _d(j['paid_amount']),
        fileName: _s(j['file_name']),
        storagePath: _s(j['storage_path']),
        paymentFileName: _s(j['payment_file_name']),
        paymentPath: _s(j['payment_path']),
        marks: PcMark.listOf(j['marks']),
        paymentMarks: PcMark.listOf(j['payment_marks']),
        role: _s(j['role']),
      );

  final int id;
  final String receiptNo;

  /// 請求書番号.
  final String? docNo;
  final String? supplierName;
  final DateTime? docDate, receivedOn;
  final double? amount, taxAmount, carryOver, prevAmount, received;
  final DateTime? paidOn;
  final double? paidAmount;
  final String? fileName, storagePath, paymentFileName, paymentPath;
  final List<PcMark> marks, paymentMarks;

  /// A later paper: 'over' (払いすぎ) or 'refund' (返金).
  final String? role;

  DateTime? get day => docDate ?? receivedOn;

  /// What this bill asks for its own goods (without the 繰越).
  double? get goods => amount == null ? null : amount! - (carryOver ?? 0);

  @override
  List<Object?> get props => [id, receiptNo, docNo, docDate, amount, carryOver, prevAmount, received, paidOn, paidAmount, fileName,
        storagePath, paymentFileName, paymentPath, marks, paymentMarks, role];
}

enum PcDoublePayState { warn, twice, refunded }

/// What the check found (0303): a 繰越 carrying a bill already paid; the
/// same bill registered twice; a bill paid more than it asks; a supplier's
/// paper saying it was paid too much.
enum PcPayCheckKind { carry, sameBill, overPaid, supplierSays }

const _kindNames = {
  PcPayCheckKind.carry: 'carry',
  PcPayCheckKind.sameBill: 'same_bill',
  PcPayCheckKind.overPaid: 'over_paid',
  PcPayCheckKind.supplierSays: 'supplier_says',
};

/// A bill paid twice, or about to be.
class PcDoublePay extends Equatable {
  const PcDoublePay({
    this.kind = PcPayCheckKind.carry,
    this.ok = false,
    required this.state,
    this.supplierId,
    this.supplierName,
    required this.amount,
    this.toPay,
    this.refunded = 0,
    required this.first,
    required this.second,
    this.after = const [],
  });

  factory PcDoublePay.fromJson(Map<String, dynamic> j) => PcDoublePay(
        kind: _kindNames.entries.where((e) => e.value == _s(j['kind'])).firstOrNull?.key ?? PcPayCheckKind.carry,
        ok: j['ok'] == true,
        state: switch (_s(j['state'])) {
          'warn' => PcDoublePayState.warn,
          'refunded' => PcDoublePayState.refunded,
          _ => PcDoublePayState.twice,
        },
        supplierId: _i(j['supplier_id']),
        supplierName: _s(j['supplier_name']),
        amount: _d(j['amount']) ?? 0,
        toPay: _d(j['to_pay']),
        refunded: _d(j['refunded']) ?? 0,
        first: PcBillBrief.fromJson((j['first'] is Map ? j['first'] as Map : const {}).cast()),
        second: PcBillBrief.fromJson((j['second'] is Map ? j['second'] as Map : const {}).cast()),
        after: [for (final e in (j['after'] is List ? j['after'] as List : const [])) if (e is Map) PcBillBrief.fromJson(e.cast())],
      );

  final PcPayCheckKind kind;

  /// Set aside by a person as right (pc_pay_check_ok).
  final bool ok;

  /// The kind as the server names it.
  String get kindName => _kindNames[kind]!;

  final PcDoublePayState state;
  final int? supplierId;
  final String? supplierName;

  /// What is (or would be) paid twice.
  final double amount;

  /// What the second bill asks without what was already paid.
  final double? toPay;

  /// What the supplier gave back.
  final double refunded;

  /// The bill paid; the bill that carried it again; the supplier's later
  /// papers that show it (払いすぎ, 返金).
  final PcBillBrief first, second;
  final List<PcBillBrief> after;

  /// Which payment a note names: 1 the first bill's, 2 the second's, by
  /// its day, else by its amount (when the two differ); null: neither.
  int? paymentOf({double? value, DateTime? day}) {
    bool sameDay(DateTime? a, DateTime? b) => a != null && b != null && a.year == b.year && a.month == b.month && a.day == b.day;
    bool same(double? a, double? b) => a != null && b != null && (a.abs() - b.abs()).abs() < 0.5;
    if (day != null) return sameDay(day, first.paidOn) ? 1 : (sameDay(day, second.paidOn) ? 2 : null);
    if (same(value, first.paidAmount) && !same(value, second.paidAmount)) return 1;
    if (same(value, second.paidAmount) && !same(value, first.paidAmount)) return 2;
    return null;
  }

  /// What the supplier wrote by hand (or in a row's 備考) on its later
  /// papers about the payments: each note once, with the amount it is
  /// beside and the payment it names.
  List<({String note, double? amount, int? payment, PcBillBrief paper})> get notes {
    final out = <({String note, double? amount, int? payment, PcBillBrief paper})>[];
    for (final a in after) {
      for (final m in [...a.marks.where((m) => m.field == 'memo'), ...a.marks.where((m) => m.field == 'payment')]) {
        final n = m.note;
        if (n == null || out.any((o) => o.note == n && o.paper.id == a.id)) continue;
        out.add((note: n, amount: m.value, payment: paymentOf(value: m.value, day: m.noteDay(a.day)), paper: a));
      }
    }
    return out;
  }

  bool involves(int billId) => first.id == billId || second.id == billId || after.any((a) => a.id == billId);

  /// The refund's paper, when there is one.
  PcBillBrief? get refund => after.where((a) => a.role == 'refund').lastOrNull;

  /// The papers of the 資料, in order: each bill and its payment. A bill
  /// paid too much, or a supplier's paper, is one bill (first and second
  /// the same).
  List<PcPaper> get papers {
    bool paid(PcBillBrief b) => b.paymentFileName != null || b.paymentPath != null;
    return [
      if (kind == PcPayCheckKind.supplierSays)
        PcPaper(PcPaperRole.over, first)
      else ...[
        PcPaper(PcPaperRole.firstBill, first),
        if (paid(first)) PcPaper(PcPaperRole.firstPayment, first),
        if (kind != PcPayCheckKind.overPaid) ...[
          PcPaper(PcPaperRole.secondBill, second),
          if (paid(second)) PcPaper(PcPaperRole.secondPayment, second),
        ],
      ],
      for (final a in after) PcPaper(a.role == 'refund' ? PcPaperRole.refund : PcPaperRole.over, a),
    ];
  }

  @override
  List<Object?> get props => [kind, ok, state, supplierId, amount, toPay, refunded, first, second, after];
}

enum PcPaperRole { firstBill, firstPayment, secondBill, secondPayment, over, refund }

/// The colours of the boxes: red what was paid twice, blue the second bill
/// and its goods, yellow when and to whom.
enum PcInk { red, blue, yellow }

/// One paper of the 資料: a bill's file or its payment's.
class PcPaper {
  const PcPaper(this.role, this.bill);

  final PcPaperRole role;
  final PcBillBrief bill;

  bool get isPayment => role == PcPaperRole.firstPayment || role == PcPaperRole.secondPayment;
  String? get fileName => isPayment ? bill.paymentFileName : bill.fileName;
  String? get path => isPayment ? bill.paymentPath : bill.storagePath;
  List<PcMark> get marks => isPayment ? bill.paymentMarks : bill.marks;
  DateTime? get day => isPayment ? bill.paidOn : bill.day;
  double? get amount => isPayment ? bill.paidAmount : bill.amount;

  /// The colour of a thing on this paper; null: not boxed. [day]: the day
  /// its note names (a payment row's 備考, a handwritten note).
  PcInk? inkOf(String field, PcDoublePay d, {double? value, DateTime? day}) {
    bool same(double? a, double? b) => a != null && b != null && (a.abs() - b.abs()).abs() < 0.5;
    if (field == 'doc_date' || field == 'payee' || field == 'status') return PcInk.yellow;
    // A handwritten note: red when it names the payment made twice.
    if (field == 'memo') return d.paymentOf(value: value, day: day) == 1 ? PcInk.red : PcInk.blue;
    // The same bill twice: each bill's amount, and each payment, red.
    if (d.kind == PcPayCheckKind.sameBill && role != PcPaperRole.over && role != PcPaperRole.refund) {
      return field == 'amount' ? PcInk.red : null;
    }
    // A bill paid too much: what it asks blue, what was paid red.
    if (d.kind == PcPayCheckKind.overPaid && (role == PcPaperRole.firstBill || role == PcPaperRole.firstPayment)) {
      return field == 'amount' ? (role == PcPaperRole.firstPayment ? PcInk.red : PcInk.blue) : (field == 'carry_over' ? PcInk.blue : null);
    }
    return switch (role) {
      PcPaperRole.firstBill => field == 'amount' ? PcInk.red : (field == 'prev_amount' || field == 'received' ? PcInk.blue : null),
      PcPaperRole.firstPayment => field == 'amount' ? PcInk.red : null,
      PcPaperRole.secondBill => switch (field) {
          'prev_amount' || 'received' || 'carry_over' => PcInk.red,
          'purchase' || 'tax' || 'amount' => PcInk.blue,
          _ => null,
        },
      PcPaperRole.secondPayment => field == 'amount' ? PcInk.red : null,
      PcPaperRole.over => switch (field) {
          'received' || 'carry_over' || 'amount' => PcInk.red,
          'payment' => same(value, d.first.paidAmount) || d.paymentOf(day: day) == 1 ? PcInk.red : PcInk.blue,
          'prev_amount' => PcInk.blue,
          _ => null,
        },
      PcPaperRole.refund => switch (field) {
          'received' || 'payment' => PcInk.red,
          'amount' || 'prev_amount' => PcInk.blue,
          _ => null,
        },
    };
  }

  /// The values to look for in a paper's own text, when it has no marks:
  /// each thing whose number is known.
  Map<String, double> get values => {
        if (amount != null) 'amount': amount!,
        if (!isPayment && bill.prevAmount != null) 'prev_amount': bill.prevAmount!,
        if (!isPayment && bill.received != null) 'received': bill.received!,
        if (!isPayment && bill.carryOver != null) 'carry_over': bill.carryOver!,
      };
}

/// The labels a bank's transfer slip writes its things under.
final pcSlipLabels = <String, RegExp>{
  'payee': RegExp(r'(お?受取人|振込先|お振込先|受取口座)'),
  'doc_date': RegExp(r'(振込指定日|指定日|お?振込日|お?取引日)'),
  'amount': RegExp(r'(お?振込金額|お?振込額|送金金額)'),
  'status': RegExp(r'(手続状況|お?取引状況|ステータス)'),
};

String _plain(String t) => t
    .replaceAll(RegExp(r'[\s¥￥円,，]'), '')
    .replaceAllMapped(RegExp('[０-９]'), (m) => String.fromCharCode(m[0]!.codeUnitAt(0) - 0xfee0))
    .replaceFirst(RegExp('^[−－‐▲△]'), '-');

/// Where a paper's own text writes each thing (a PDF with text, as a bank's
/// slip is): a label's row (the label and what is to its right on the
/// same line; for the payee also the lines just above and below it), and
/// each number of [values] wherever it is written. Boxes a little wider
/// than the text, as the AI's are.
List<PcMark> pcMarksFromText(PdfTextPage page, {int pageNo = 1, Map<String, RegExp> labels = const {}, Map<String, double> values = const {}}) {
  if (page.width <= 0 || page.height <= 0 || page.boxes.isEmpty) return const [];
  final out = <PcMark>[];
  PcMark mark(String field, Iterable<PdfTextBox> bs, {double? value}) {
    final h = bs.map((b) => b.height).reduce((a, b) => a > b ? a : b);
    final pad = h * 0.45;
    double nx(double x) => (x / page.width * 1000).clamp(0, 1000).toDouble();
    double ny(double y) => (y / page.height * 1000).clamp(0, 1000).toDouble();
    return PcMark(
      field: field,
      page: pageNo,
      box: [
        nx(bs.map((b) => b.x).reduce((a, b) => a < b ? a : b) - pad),
        ny(bs.map((b) => b.top).reduce((a, b) => a < b ? a : b) - pad * 0.6),
        nx(bs.map((b) => b.right).reduce((a, b) => a > b ? a : b) + pad),
        ny(bs.map((b) => b.bottom).reduce((a, b) => a > b ? a : b) + pad * 0.6),
      ],
      value: value,
    );
  }

  bool sameLine(PdfTextBox a, PdfTextBox b) {
    final overlap = (a.bottom < b.bottom ? a.bottom : b.bottom) - (a.top > b.top ? a.top : b.top);
    return overlap >= 0.5 * (a.height < b.height ? a.height : b.height);
  }

  for (final MapEntry(key: field, value: re) in labels.entries) {
    final label = page.boxes.where((b) => re.hasMatch(b.text.replaceAll(RegExp(r'\s'), ''))).firstOrNull;
    if (label == null) continue;
    final row = [label, for (final b in page.boxes) if (b != label && b.x >= label.x && sameLine(label, b)) b];
    if (field == 'payee') {
      final reach = label.height * 1.4;
      row.addAll([
        for (final b in page.boxes)
          if (!row.contains(b) && b.x > label.right && b.bottom >= label.top - reach && b.top <= label.bottom + reach) b,
      ]);
    }
    out.add(mark(field, row));
  }
  for (final MapEntry(key: field, value: v) in values.entries) {
    final want = {v.abs().toStringAsFixed(0), _commas(v.abs())};
    for (final b in page.boxes) {
      final t = _plain(b.text).replaceFirst('-', '');
      if (want.contains(t) || want.contains(_plain(b.text).replaceFirst('-', ''))) {
        if (out.any((m) => m.field == field && m.box[1] <= (b.top / page.height * 1000) && (b.bottom / page.height * 1000) <= m.box[3])) continue;
        out.add(mark(field, [b], value: v));
      }
    }
  }
  return out;
}

String _commas(double v) {
  final s = v.toStringAsFixed(0);
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return b.toString();
}

/// 二重払いの資料 made in the background (0304): its state.
enum PcPayReportState { making, ready, failed }

/// A finding's 資料 as made and kept (pc_pay_reports).
class PcPayReport extends Equatable {
  const PcPayReport({
    required this.id,
    required this.state,
    this.path,
    this.fileName,
    this.size,
    this.error,
    this.startedAt,
    this.finishedAt,
    this.current = true,
    this.stale = false,
  });

  static PcPayReport? fromJson(Object? v) {
    if (v is! Map) return null;
    final id = _i(v['id']);
    if (id == null) return null;
    return PcPayReport(
      id: id,
      state: switch (_s(v['state'])) {
        'ready' => PcPayReportState.ready,
        'failed' => PcPayReportState.failed,
        _ => PcPayReportState.making,
      },
      path: _s(v['path']),
      fileName: _s(v['file_name']),
      size: _i(v['size']),
      error: _s(v['error']),
      startedAt: _day(v['started_at'])?.toLocal(),
      finishedAt: _day(v['finished_at'])?.toLocal(),
      current: v['current'] != false,
      stale: v['stale'] == true,
    );
  }

  final int id;
  final PcPayReportState state;

  /// Where it is kept (procurement-files), once made.
  final String? path;
  final String? fileName;
  final int? size;

  /// Why it could not be made.
  final String? error;
  final DateTime? startedAt;
  final DateTime? finishedAt;

  /// Made from the finding as it is now (false: the finding has changed
  /// since — paid, refunded, a new paper — and a new one is to be made).
  final bool current;

  /// Being made, but left so for 10 minutes: its maker has gone.
  final bool stale;

  @override
  List<Object?> get props => [id, state, path, fileName, size, error, startedAt, finishedAt, current, stale];
}

/// A finding now open with its latest 資料 (null: none yet).
class PcPayReportRow extends Equatable {
  const PcPayReportRow({required this.finding, this.report});

  factory PcPayReportRow.fromJson(Map<String, dynamic> j) => PcPayReportRow(
        finding: PcDoublePay.fromJson((j['finding'] is Map ? j['finding'] as Map : const {}).cast()),
        report: PcPayReport.fromJson(j['report']),
      );

  final PcDoublePay finding;
  final PcPayReport? report;

  /// Its 資料, made from the finding as it is now, ready to open.
  PcPayReport? get ready =>
      report != null && report!.state == PcPayReportState.ready && report!.current && report!.path != null ? report : null;

  /// To be made (or made again) in the background: none yet, the finding
  /// changed, its maker gone, or it failed (the server says when to try
  /// again).
  bool get toMake {
    final r = report;
    if (r == null || !r.current || r.stale) return true;
    return r.state == PcPayReportState.failed;
  }

  /// Being made now.
  bool get making => report != null && report!.current && report!.state == PcPayReportState.making && !report!.stale;

  @override
  List<Object?> get props => [finding, report];
}
