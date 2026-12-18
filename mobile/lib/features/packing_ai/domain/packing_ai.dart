import 'package:equatable/equatable.dart';

import '../../ai_harness/domain/ai_harness.dart';

String? _s(Object? v) => v == null || '$v'.trim().isEmpty ? null : '$v'.trim();
double? _d(Object? v) => v is num ? v.toDouble() : double.tryParse('${v ?? ''}');
int? _i(Object? v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}');
DateTime? _at(Object? v) => v == null ? null : DateTime.tryParse('$v')?.toLocal();
List<Map<String, dynamic>> _list(Object? v) => [for (final e in (v is List ? v : const [])) if (e is Map) e.cast<String, dynamic>()];

/// One line of an order or of a packing list (0248).
class PkLine extends Equatable {
  const PkLine({this.lineNo, this.palletNo, this.code, this.jan, this.name, this.maker, this.qty, this.note, this.reason, this.weightG, this.size});

  final int? lineNo;
  final int? palletNo;
  final String? code;
  final String? jan;
  final String? name;
  final String? maker;
  final double? qty;
  final String? note;

  /// Why the AI put it on its pallet.
  final String? reason;
  final double? weightG;
  final String? size;

  String get label => name ?? code ?? jan ?? (lineNo == null ? '—' : '#$lineNo');

  factory PkLine.fromJson(Map<String, dynamic> j) => PkLine(
        lineNo: _i(j['line_no']),
        palletNo: _i(j['pallet_no']),
        code: _s(j['product_code']),
        jan: _s(j['jan_code']),
        name: _s(j['name']),
        maker: _s(j['maker']),
        qty: _d(j['qty']),
        note: _s(j['note']),
        reason: _s(j['reason']),
        weightG: _d(j['weight_g']),
        size: _s(j['size']),
      );

  Map<String, dynamic> toJson() => {
        'line_no': lineNo,
        'pallet_no': palletNo,
        'product_code': code,
        'jan_code': jan,
        'name': name,
        'maker': maker,
        'qty': qty,
        'note': note,
        'weight_g': weightG,
      };

  @override
  List<Object?> get props => [lineNo, palletNo, code, jan, name, maker, qty, note, reason, weightG, size];
}

class PkPallet extends Equatable {
  const PkPallet(
      {required this.no, this.size, this.weightKg, this.lines = const [], this.heightCm, this.cartons, this.volumeM3});

  final int no;
  final String? size;

  /// From the cartons (a proposal, 0289): the pallet's height with the
  /// pallet, how many cartons, their volume.
  final int? heightCm;
  final int? cartons;
  final double? volumeM3;

  /// As written (an example, the file taken) or estimated (a proposal).
  final double? weightKg;
  final List<PkLine> lines;

  factory PkPallet.fromJson(Map<String, dynamic> j) => PkPallet(
        no: _i(j['no']) ?? 1,
        size: _s(j['size']),
        weightKg: _d(j['weight_kg']) ?? _d(j['est_weight_kg']),
        lines: [for (final e in _list(j['lines'])) PkLine.fromJson(e)],
        heightCm: _i(j['est_height_cm']),
        cartons: _i(j['est_cartons']),
        volumeM3: _d(j['est_volume_m3']),
      );

  Map<String, dynamic> toJson() => {'no': no, 'size': size, 'weight_kg': weightKg};

  @override
  List<Object?> get props => [no, size, weightKg, lines, heightCm, cartons, volumeM3];
}

/// A packing list as read: its pallets and its lines.
typedef PkPacking = ({List<PkPallet> pallets, List<PkLine> lines});

/// A past order kept with the packing list made for it.
class PkExample extends Equatable {
  const PkExample({
    required this.id,
    required this.title,
    this.note,
    this.source = 'upload',
    this.orderFileName,
    this.orderPath,
    this.packingFileName,
    this.packingPath,
    this.orderCount = 0,
    this.packingCount = 0,
    this.palletCount = 0,
    this.proposalId,
    this.at,
    this.by,
  });

  final int id;
  final String title;
  final String? note;

  /// upload (a person's), adopted (a proposal taken).
  final String source;
  final String? orderFileName;
  final String? orderPath;
  final String? packingFileName;
  final String? packingPath;
  final int orderCount;
  final int packingCount;
  final int palletCount;
  final int? proposalId;
  final DateTime? at;
  final String? by;

  factory PkExample.fromJson(Map<String, dynamic> j) => PkExample(
        id: _i(j['id']) ?? 0,
        title: _s(j['title']) ?? '',
        note: _s(j['note']),
        source: _s(j['source']) ?? 'upload',
        orderFileName: _s(j['order_file_name']),
        orderPath: _s(j['order_path']),
        packingFileName: _s(j['packing_file_name']),
        packingPath: _s(j['packing_path']),
        orderCount: _i(j['order_count']) ?? 0,
        packingCount: _i(j['packing_count']) ?? 0,
        palletCount: _i(j['pallet_count']) ?? 0,
        proposalId: _i(j['proposal_id']),
        at: _at(j['created_at']),
        by: _s(j['by']),
      );

  @override
  List<Object?> get props => [id, title, note, source, orderFileName, orderPath, packingFileName, packingPath, orderCount,
        packingCount, palletCount, proposalId, at, by];
}

/// One product changed between the proposal and what was taken.
class PkChange extends Equatable {
  const PkChange({required this.kind, required this.label, this.proposed = const {}, this.taken = const {}});

  /// moved (other pallets), qty (another count), added, removed.
  final String kind;
  final String label;

  /// Pallet → count.
  final Map<String, double> proposed;
  final Map<String, double> taken;

  factory PkChange.fromJson(Map<String, dynamic> j) {
    Map<String, double> at(Object? v) => (v is Map ? v : const {}).map((k, x) => MapEntry('$k', _d(x) ?? 0));
    return PkChange(kind: _s(j['kind']) ?? 'moved', label: _s(j['label']) ?? '', proposed: at(j['proposed']), taken: at(j['final']));
  }

  @override
  List<Object?> get props => [kind, label, proposed, taken];
}

class PkDiff extends Equatable {
  const PkDiff({this.changes = const [], this.same = 0, this.palletsProposed = 0, this.palletsTaken = 0});

  final List<PkChange> changes;
  final int same;
  final int palletsProposed;
  final int palletsTaken;

  factory PkDiff.fromJson(Map<String, dynamic> j) => PkDiff(
        changes: [for (final e in _list(j['changes'])) PkChange.fromJson(e)],
        same: _i(j['same']) ?? 0,
        palletsProposed: _i(j['pallets_proposed']) ?? 0,
        palletsTaken: _i(j['pallets_final']) ?? 0,
      );

  @override
  List<Object?> get props => [changes, same, palletsProposed, palletsTaken];
}

/// The AI's weighing of a person's changes.
class PkReview extends Equatable {
  const PkReview({this.summary = '', this.lessons = const []});

  final String summary;
  final List<String> lessons;

  factory PkReview.fromJson(Map<String, dynamic> j) =>
      PkReview(summary: _s(j['summary']) ?? '', lessons: [for (final x in (j['lessons'] is List ? j['lessons'] as List : const [])) '$x']);

  @override
  List<Object?> get props => [summary, lessons];
}

/// The AI's proposal of a packing list, and what became of it.
class PkProposal extends Equatable {
  const PkProposal({
    required this.id,
    required this.title,
    this.status = 'proposed',
    this.orderId,
    this.orderNo,
    this.orderFileName,
    this.inputLines = const [],
    this.constraints,
    this.pallets = const [],
    this.warnings = const [],
    this.rationale,
    this.rulesVersion,
    this.exampleIds = const [],
    this.takenPallets = const [],
    this.takenLines = const [],
    this.finalFileName,
    this.finalPath,
    this.diff,
    this.review,
    this.newRulesVersion,
    this.at,
    this.decidedAt,
    this.by,
    this.palletCount = 0,
    this.lineCount = 0,
    this.changed = false,
    this.harness,
    this.plan,
  });

  /// What the pallets were planned by (0289): the height kept under, how
  /// much there is, the fewest pallets, how many products' cartons were
  /// known.
  final PkPlan? plan;

  final int id;
  final String title;

  /// proposed, adopted, rejected.
  final String status;
  final int? orderId;
  final String? orderNo;
  final String? orderFileName;
  final List<PkLine> inputLines;
  final String? constraints;
  final List<PkPallet> pallets;
  final List<String> warnings;
  final String? rationale;
  final int? rulesVersion;
  final List<int> exampleIds;

  /// What was taken (the file a person made).
  final List<PkPallet> takenPallets;
  final List<PkLine> takenLines;
  final String? finalFileName;
  final String? finalPath;
  final PkDiff? diff;
  final PkReview? review;
  final int? newRulesVersion;
  final DateTime? at;
  final DateTime? decidedAt;
  final String? by;

  /// For the list.
  final int palletCount;
  final int lineCount;
  final bool changed;

  /// What the proposal's checks said, and what harness² tried (0252).
  final AiHarnessInfo? harness;

  factory PkProposal.fromJson(Map<String, dynamic> j) {
    final p = (j['proposal'] is Map ? j['proposal'] as Map : const {}).cast<String, dynamic>();
    final f = (j['final'] is Map ? j['final'] as Map : const {}).cast<String, dynamic>();
    return PkProposal(
      id: _i(j['id']) ?? 0,
      title: _s(j['title']) ?? '',
      status: _s(j['status']) ?? 'proposed',
      orderId: _i(j['order_id']),
      orderNo: _s(j['order_no']),
      orderFileName: _s(j['order_file_name']),
      inputLines: [for (final e in _list(j['input_lines'])) PkLine.fromJson(e)],
      constraints: _s(j['constraints']),
      pallets: [for (final e in _list(p['pallets'])) PkPallet.fromJson(e)],
      warnings: [for (final x in (p['warnings'] is List ? p['warnings'] as List : const [])) '$x'],
      harness: AiHarnessInfo.fromJson(p['harness']),
      plan: p['plan'] is Map ? PkPlan.fromJson((p['plan'] as Map).cast()) : null,
      rationale: _s(j['rationale']),
      rulesVersion: _i(j['rules_version']),
      exampleIds: [for (final x in (j['example_ids'] is List ? j['example_ids'] as List : const [])) if (_i(x) != null) _i(x)!],
      takenPallets: [for (final e in _list(f['pallets'])) PkPallet.fromJson(e)],
      takenLines: [for (final e in _list(f['lines'])) PkLine.fromJson(e)],
      finalFileName: _s(j['final_file_name']),
      finalPath: _s(j['final_path']),
      diff: j['diff'] is Map ? PkDiff.fromJson((j['diff'] as Map).cast()) : null,
      review: j['review'] is Map ? PkReview.fromJson((j['review'] as Map).cast()) : null,
      newRulesVersion: _i(j['new_rules_version']),
      at: _at(j['created_at']),
      decidedAt: _at(j['decided_at']),
      by: _s(j['by']),
      palletCount: _i(j['pallet_count']) ?? (p['pallets'] is List ? (p['pallets'] as List).length : 0),
      lineCount: _i(j['line_count']) ?? _list(j['input_lines']).length,
      changed: j['changed'] == true || j['final'] is Map,
    );
  }

  @override
  List<Object?> get props => [id, title, status, orderId, orderNo, orderFileName, inputLines, constraints, pallets, warnings,
        rationale, rulesVersion, exampleIds, takenPallets, takenLines, finalFileName, finalPath, diff, review, newRulesVersion,
        at, decidedAt, by, palletCount, lineCount, changed, harness, plan];
}

/// What a proposal's pallets were planned by (0289).
class PkPlan extends Equatable {
  const PkPlan({this.maxHeightCm, this.totalM3, this.totalKg, this.minPallets, this.cartonKnown = 0, this.unknown = 0});

  factory PkPlan.fromJson(Map<String, dynamic> j) {
    final k = (j['known'] is Map ? j['known'] as Map : const {}).cast<String, dynamic>();
    return PkPlan(
      maxHeightCm: _i(j['max_height_cm']),
      totalM3: _d(j['total_m3']),
      totalKg: _d(j['total_kg']),
      minPallets: _i(j['min_pallets']),
      cartonKnown: _i(k['carton']) ?? 0,
      unknown: (_i(k['weight']) ?? 0) + (_i(k['typical']) ?? 0),
    );
  }

  final int? maxHeightCm;
  final double? totalM3;
  final double? totalKg;
  final int? minPallets;

  /// Products whose carton (入数・size) was known, and those estimated.
  final int cartonKnown;
  final int unknown;

  @override
  List<Object?> get props => [maxHeightCm, totalM3, totalKg, minPallets, cartonKnown, unknown];
}

/// A version of the packing rules (Markdown) the AI follows.
class PkRules extends Equatable {
  const PkRules({required this.version, required this.bodyMd, this.note, this.at, this.by, this.proposalId});

  final int version;
  final String bodyMd;
  final String? note;
  final DateTime? at;
  final String? by;

  /// The proposal whose review wrote it (null: a person's edit).
  final int? proposalId;

  factory PkRules.fromJson(Map<String, dynamic> j) => PkRules(
        version: _i(j['version']) ?? 0,
        bodyMd: _s(j['body_md']) ?? '',
        note: _s(j['note']),
        at: _at(j['created_at']),
        by: _s(j['by']),
        proposalId: _i(j['proposal_id']),
      );

  @override
  List<Object?> get props => [version, bodyMd, note, at, by, proposalId];
}

/// What a decision gave back: the differences, the AI's weighing, the new
/// rules version.
typedef PkDecision = ({PkDiff? diff, PkReview? review, int? rulesVersion});
