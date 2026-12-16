import '../domain/order.dart';
import '../domain/procurement.dart';

/// 商品台帳 (社内確認): an order's every product followed through the steps —
/// 発注 → 返信 → 最終案 → 正式発注 → 納品 → パレット → 出庫 — one row per
/// product and supplier, each step set beside the one before, and where it
/// ended up. What does not add up, and what has not ended anywhere, is
/// what to look at.

/// Where a row ended up (or stands).
enum PcLedgerState {
  /// Still asked of the supplier: no formal order yet.
  asking,

  /// Ordered and not all come (注残).
  waiting,

  /// Come and not all gone out (在庫).
  inStock,

  /// All that was ordered has gone out.
  shipped,

  /// Ordered and then cancelled, whole.
  cancelled,

  /// Answered, and none of it ordered.
  notOrdered,

  /// Asked of no supplier at all.
  nowhere,
}

/// How much an issue matters: red must be put right; yellow is to be
/// looked at (it may be meant).
enum PcLedgerLevel { red, yellow }

enum PcLedgerIssueKind {
  /// Wished, and no supplier was asked for it (red).
  notAsked,

  /// The supplier's answer came and said nothing of it (yellow).
  noAnswer,

  /// Every supplier ordered from, and the order is short of the wish by [n]
  /// with no one else asked (yellow).
  short,

  /// The answer offered [n], and none was ordered (yellow).
  offeredNotOrdered,

  /// More came than was ordered, by [n] (red).
  overDelivered,

  /// Goods came of a product not ordered from that supplier, [n] (red).
  deliveredNotOrdered,

  /// More went out (or is on pallets to go) than came, by [n] (red).
  overShipped,

  /// Ordered with no unit price, and the bill has come: it cannot be
  /// checked against it (yellow).
  noPrice,

  /// The file's JAN is not the one its 品番 has (yellow).
  janMismatch,

  /// Saved before its 品番 or JAN showed it right (yellow).
  unconfirmed,
}

class PcLedgerIssue {
  const PcLedgerIssue(this.kind, [this.n]);

  final PcLedgerIssueKind kind;
  final int? n;

  PcLedgerLevel get level => switch (kind) {
        PcLedgerIssueKind.notAsked ||
        PcLedgerIssueKind.overDelivered ||
        PcLedgerIssueKind.deliveredNotOrdered ||
        PcLedgerIssueKind.overShipped =>
          PcLedgerLevel.red,
        _ => PcLedgerLevel.yellow,
      };

  @override
  bool operator ==(Object other) => other is PcLedgerIssue && other.kind == kind && other.n == n;

  @override
  int get hashCode => Object.hash(kind, n);

  @override
  String toString() => '${kind.name}${n == null ? '' : '($n)'}';
}

/// One product with one supplier (or with none), through the steps.
class PcLedgerRow {
  PcLedgerRow({
    required this.line,
    required this.first,
    this.pcCase,
    this.caseLine,
    required this.state,
    required this.issues,
  });

  /// The order's line (what was wished).
  final PcOrderLine line;

  /// The first row of its product: the wish is shown here only, so a
  /// product asked of two suppliers is not counted twice.
  final bool first;
  final PcCase? pcCase;
  final PcLine? caseLine;
  final PcLedgerState state;
  final List<PcLedgerIssue> issues;

  int? get wished => first ? line.wished : null;
  String? get supplier => pcCase?.supplierName;
  String? get available => caseLine?.available;
  int? get availableQty => caseLine?.availableQty;
  int? get reply => caseLine?.reply;
  int? get confirmed => caseLine?.confirmed;
  int get cancelled => caseLine?.cancelled ?? 0;
  int get delivered => caseLine?.delivered ?? 0;
  int get planned => caseLine?.planned ?? 0;
  int get shipped => caseLine?.shipped ?? 0;
  double? get unitPrice => caseLine?.unitPrice;

  /// What is still to come (正式発注 − 納品), when something was ordered.
  int get owed => (confirmed ?? 0) > delivered ? confirmed! - delivered : 0;

  /// What came and has not gone out.
  int get stock => delivered - shipped;

  /// The amount ordered (正式発注 × 単価), when both are known.
  double? get amount => confirmed == null || unitPrice == null ? null : confirmed! * unitPrice!;

  PcLedgerLevel? get level => issues.isEmpty
      ? null
      : (issues.any((i) => i.level == PcLedgerLevel.red) ? PcLedgerLevel.red : PcLedgerLevel.yellow);

  /// Ended where it should: gone out whole, cancelled, or (by choice) not
  /// ordered — and nothing wrong with it.
  bool get closed =>
      issues.isEmpty &&
      (state == PcLedgerState.shipped || state == PcLedgerState.cancelled || state == PcLedgerState.notOrdered);
}

/// The money of one supplier: what was ordered (正式発注 × 単価, before tax),
/// billed and paid — the bills paid twice, or not as billed.
class PcLedgerMoney {
  const PcLedgerMoney({
    required this.pcCase,
    required this.ordered,
    required this.unpriced,
    required this.billed,
    required this.paid,
    required this.bills,
  });

  final PcCase pcCase;
  final double ordered;

  /// Lines ordered with no unit price (left out of [ordered]).
  final int unpriced;
  final double? billed;
  final double? paid;
  final int bills;

  /// Paid otherwise than billed (a refund counted in): to look at.
  bool get paidOff => billed != null && paid != null && (paid! - billed!).abs() >= 1;

  /// The bill against the order: about the order, or the order with 10% or
  /// 8% tax. Null when there is nothing to set it against.
  bool? get billMatches {
    if (billed == null || ordered <= 0 || unpriced > 0) return null;
    bool near(double v) => (billed! - v).abs() <= (v * 0.005).clamp(2, double.infinity);
    return near(ordered) || near(ordered * 1.1) || near(ordered * 1.08);
  }
}

class PcLedger {
  PcLedger(this.rows, this.money);

  final List<PcLedgerRow> rows;
  final List<PcLedgerMoney> money;

  List<PcLedgerRow> get issueRows => [for (final r in rows) if (r.issues.isNotEmpty) r];
  int get red => rows.where((r) => r.level == PcLedgerLevel.red).length;
  int get yellow => rows.where((r) => r.level == PcLedgerLevel.yellow).length;

  /// Products (not rows) wholly ended — gone out, cancelled or not ordered.
  int get closedProducts {
    final byLine = <int, bool>{};
    for (final r in rows) {
      byLine[r.line.id] = (byLine[r.line.id] ?? true) && r.closed;
    }
    return byLine.values.where((v) => v).length;
  }

  int get products => {for (final r in rows) r.line.id}.length;

  int total(int? Function(PcLedgerRow r) f) => rows.fold<int>(0, (a, r) => a + (f(r) ?? 0));
}

int _rank(PcStatus s) => PcStatus.values.indexOf(s);

/// Whether the case reached [s] (a case closed counts as having gone as far
/// as its lines show).
bool _reached(PcCase c, PcStatus s) => c.status == PcStatus.closed || _rank(c.status) >= _rank(s);

/// The order's 商品台帳.
PcLedger pcLedger(PcOrder o) {
  final cases = {for (final c in o.cases) c.id: c};
  final rows = <PcLedgerRow>[];
  final lines = [...o.lines]..sort((a, b) => a.lineNo.compareTo(b.lineNo));
  for (final line in lines) {
    final lineIssues = <PcLedgerIssue>[
      if (line.janMismatch) const PcLedgerIssue(PcLedgerIssueKind.janMismatch),
      if (line.checkState == 'unconfirmed') const PcLedgerIssue(PcLedgerIssueKind.unconfirmed),
    ];
    final pers = [
      for (final p in line.per)
        if (cases[p.caseId] case final c?) (c, c.lines.where((x) => x.id == p.lineId).firstOrNull),
    ];
    if (pers.isEmpty) {
      rows.add(PcLedgerRow(
        line: line,
        first: true,
        state: PcLedgerState.nowhere,
        issues: [if ((line.wished ?? 0) > 0) const PcLedgerIssue(PcLedgerIssueKind.notAsked), ...lineIssues],
      ));
      continue;
    }
    // Short of the wish once every supplier asked has ordered (or given up).
    final allOrdered = pers.every((p) => _reached(p.$1, PcStatus.confirmed));
    final ordered = pers.fold<int>(0, (a, p) => a + (p.$2?.confirmed ?? 0));
    final cancelledAll = pers.fold<int>(0, (a, p) => a + (p.$2?.cancelled ?? 0));
    final short = (line.wished ?? 0) - ordered - cancelledAll;
    for (final (i, (c, x)) in pers.indexed) {
      final issues = <PcLedgerIssue>[];
      final confirmed = x?.confirmed;
      final delivered = x?.delivered ?? 0;
      final out = (x?.shipped ?? 0) + (x?.planned ?? 0);
      final formal = _reached(c, PcStatus.confirmed);
      if (_reached(c, PcStatus.answered) && x != null && x.available == null && x.availableQty == null) {
        issues.add(const PcLedgerIssue(PcLedgerIssueKind.noAnswer));
      }
      if (formal && (confirmed ?? 0) == 0 && (x?.cancelled ?? 0) == 0 && (x?.availableQty ?? 0) > 0) {
        issues.add(PcLedgerIssue(PcLedgerIssueKind.offeredNotOrdered, x!.availableQty));
      }
      if ((confirmed ?? 0) > 0 && delivered > confirmed!) {
        issues.add(PcLedgerIssue(PcLedgerIssueKind.overDelivered, delivered - confirmed));
      }
      if ((confirmed ?? 0) == 0 && delivered > 0) {
        issues.add(PcLedgerIssue(PcLedgerIssueKind.deliveredNotOrdered, delivered));
      }
      if (out > delivered) issues.add(PcLedgerIssue(PcLedgerIssueKind.overShipped, out - delivered));
      if ((confirmed ?? 0) > 0 && x?.unitPrice == null && c.isInvoiced) {
        issues.add(const PcLedgerIssue(PcLedgerIssueKind.noPrice));
      }
      if (i == 0 && allOrdered && short > 0) issues.add(PcLedgerIssue(PcLedgerIssueKind.short, short));
      if (i == 0) issues.addAll(lineIssues);
      final state = switch ((formal, confirmed ?? 0)) {
        (false, _) when delivered == 0 => PcLedgerState.asking,
        (_, 0) when delivered == 0 => (x?.cancelled ?? 0) > 0 ? PcLedgerState.cancelled : PcLedgerState.notOrdered,
        (_, final q) when delivered < q => PcLedgerState.waiting,
        _ when delivered > (x?.shipped ?? 0) => PcLedgerState.inStock,
        _ => PcLedgerState.shipped,
      };
      rows.add(PcLedgerRow(line: line, first: i == 0, pcCase: c, caseLine: x, state: state, issues: issues));
    }
  }
  final money = [
    for (final c in o.cases)
      if (_reached(c, PcStatus.confirmed) || c.invoices.isNotEmpty)
        () {
          final ordered = [for (final x in c.lines) if ((x.confirmed ?? 0) > 0) x];
          final bills = [for (final b in c.invoices) if (!b.skipped) b];
          final billed = bills.where((b) => b.amount != null).fold<double?>(null, (a, b) => (a ?? 0) + b.amount!);
          final paid = bills.where((b) => b.paidAmount != null).fold<double?>(null, (a, b) => (a ?? 0) + b.paidAmount!);
          return PcLedgerMoney(
            pcCase: c,
            ordered: ordered.fold<double>(0, (a, x) => a + (x.unitPrice == null ? 0 : x.confirmed! * x.unitPrice!)),
            unpriced: ordered.where((x) => x.unitPrice == null).length,
            billed: billed,
            paid: paid,
            bills: bills.length,
          );
        }(),
  ];
  return PcLedger(rows, money);
}
