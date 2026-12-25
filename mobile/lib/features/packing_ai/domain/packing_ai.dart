import 'dart:math';

import 'package:equatable/equatable.dart';

import '../../ai_harness/domain/ai_harness.dart';

String? _s(Object? v) => v == null || '$v'.trim().isEmpty ? null : '$v'.trim();
double? _d(Object? v) => v is num ? v.toDouble() : double.tryParse('${v ?? ''}');
int? _i(Object? v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}');
DateTime? _at(Object? v) => v == null ? null : DateTime.tryParse('$v')?.toLocal();
List<Map<String, dynamic>> _list(Object? v) => [for (final e in (v is List ? v : const [])) if (e is Map) e.cast<String, dynamic>()];

/// One line of an order or of a packing list (0248).
class PkLine extends Equatable {
  const PkLine({this.lineNo, this.palletNo, this.code, this.jan, this.name, this.maker, this.qty, this.note, this.reason, this.weightG, this.size, this.classCode, this.supplierId, this.supplier});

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

  /// The 識別コード (HL, BL …): different codes go on different pallets.
  final String? classCode;

  /// Whom it was bought from: its cartons are that supplier's (0319).
  final int? supplierId;
  final String? supplier;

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
        classCode: _s(j['class_code']),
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
        if (classCode != null) 'class_code': classCode,
        if (supplierId != null) 'supplier_id': supplierId,
        if (supplier != null) 'supplier': supplier,
      };

  @override
  List<Object?> get props => [lineNo, palletNo, code, jan, name, maker, qty, note, reason, weightG, size, classCode];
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
    this.source,
    this.engine,
    this.tried = const [],
    this.draftPallets,
  });

  /// 0307: who made the pallets — 'draft' (計算での振り分け), 'gemini' or
  /// 'claude' (the AI's moves on the draft); what was asked for ('auto',
  /// 'gemini', 'claude', 'draft'); each AI tried and how it went; how many
  /// pallets the draft had.
  final String? source;
  final String? engine;
  final List<PkTry> tried;
  final int? draftPallets;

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
      source: _s(p['source']),
      engine: _s(p['engine']),
      tried: [for (final e in _list(p['tried'])) PkTry.fromJson(e)],
      draftPallets: _i(p['draft_pallets']),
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
        at, decidedAt, by, palletCount, lineCount, changed, harness, plan, source, engine, tried, draftPallets];
}

/// One AI asked to better the draft (0307): which, whether its answer was
/// used, how long, how many moves it made and how many could not be done.
class PkTry extends Equatable {
  const PkTry({required this.ai, required this.ok, this.ms, this.moves, this.skipped, this.error});

  factory PkTry.fromJson(Map<String, dynamic> j) => PkTry(
        ai: _s(j['ai']) ?? '',
        ok: j['ok'] == true,
        ms: _i(j['ms']),
        moves: _i(j['moves']),
        skipped: _i(j['skipped']),
        error: _s(j['error']),
      );

  final String ai;
  final bool ok;
  final int? ms;
  final int? moves;
  final int? skipped;
  final String? error;

  @override
  List<Object?> get props => [ai, ok, ms, moves, skipped, error];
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

/// Goods the agent asks to be moved (0322).
class PkMove extends Equatable {
  const PkMove({required this.lineNo, required this.from, required this.to, required this.qty, this.reason});

  factory PkMove.fromJson(Map<String, dynamic> j) =>
      PkMove(lineNo: _i(j['line_no']) ?? 0, from: _i(j['from']) ?? 0, to: _i(j['to']) ?? 0, qty: _i(j['qty']) ?? 0, reason: _s(j['reason']));

  final int lineNo, from, to, qty;
  final String? reason;

  @override
  List<Object?> get props => [lineNo, from, to, qty, reason];
}

/// The packing agent's answer to a person (0322): what it says, what it
/// would move (nothing is moved until the person takes it), what it could
/// not do, and — when told something to keep to from now on — that.
class PkAnswer extends Equatable {
  const PkAnswer({required this.reply, this.moves = const [], this.skipped = const [], this.lesson});

  factory PkAnswer.fromJson(Map<String, dynamic> j) => PkAnswer(
        reply: _s(j['reply']) ?? '',
        moves: [for (final e in _list(j['moves'])) PkMove.fromJson(e)],
        skipped: [for (final x in (j['skipped'] is List ? j['skipped'] as List : const [])) '$x'],
        lesson: _s(j['lesson']),
      );

  final String reply;
  final List<PkMove> moves;
  final List<String> skipped;
  final String? lesson;

  @override
  List<Object?> get props => [reply, moves, skipped, lesson];
}

/// One thing the agent has learnt (覚えたこと, 0322).
class PkLesson extends Equatable {
  const PkLesson({required this.id, required this.text, this.status = 'candidate', this.origin = 'change', this.seen = 0, this.against = 0, this.at, this.by});

  factory PkLesson.fromJson(Map<String, dynamic> j) => PkLesson(
        id: _i(j['id']) ?? 0,
        text: _s(j['text']) ?? '',
        status: _s(j['status']) ?? 'candidate',
        origin: _s(j['origin']) ?? 'change',
        seen: _i(j['seen']) ?? 0,
        against: _i(j['against']) ?? 0,
        at: _at(j['created_at']),
        by: _s(j['by']),
      );

  final int id;
  final String text;

  /// candidate (seen once), active (the agent goes by it), off.
  final String status;

  /// change (from what a person put right), person (told by one).
  final String origin;

  /// On how many proposals it was seen, and gone against.
  final int seen, against;
  final DateTime? at;
  final String? by;

  @override
  List<Object?> get props => [id, text, status, origin, seen, against, at, by];
}

/// How the agent does (0322): how much of each proposal taken was left as
/// it was (0–1; null: not known), the newest first.
class PkAgentStats extends Equatable {
  const PkAgentStats({this.kept = const [], this.active = 0, this.candidates = 0, this.examples = 0});

  factory PkAgentStats.fromJson(Map<String, dynamic> j) => PkAgentStats(
        kept: [for (final e in _list(j['taken'])) if (_d(e['kept']) != null) _d(e['kept'])!],
        active: _i(j['active']) ?? 0,
        candidates: _i(j['candidates']) ?? 0,
        examples: _i(j['examples']) ?? 0,
      );

  final List<double> kept;
  final int active, candidates, examples;

  static double? _mean(Iterable<double> xs) => xs.isEmpty ? null : xs.fold(0.0, (a, x) => a + x) / xs.length;

  /// The last five taken, and the five before them.
  double? get now => _mean(kept.take(5));
  double? get before => _mean(kept.skip(5).take(5));

  @override
  List<Object?> get props => [kept, active, candidates, examples];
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

// ── AIでパレットに振り分ける, as it goes (0305) ──────────────────────────

/// The steps of a run, in order (as packing-ai says them). [harness]: the
/// rules mended and tried again, only when the first proposal fails a
/// check; [split]: a pallet too tall split; [draft] (0307): the pallets
/// worked out by calculation first, which the AI then only betters.
enum PkStage { knowledge, cartons, examples, draft, ai, check, harness, split, save }

PkStage? pkStageOf(Object? v) => PkStage.values.where((s) => s.name == _s(v)).firstOrNull;

/// How much of the whole each step is, and how long it is thought to take
/// (seconds); the AI's own step by the number of products.
const _stageWeight = {
  PkStage.knowledge: 4, PkStage.cartons: 4, PkStage.examples: 4, PkStage.draft: 4, PkStage.ai: 56,
  PkStage.check: 3, PkStage.harness: 20, PkStage.split: 2, PkStage.save: 3,
};

double _stageSecs(PkStage s, int products) => switch (s) {
      PkStage.ai => (20 + products * 0.4).clamp(20, 240).toDouble(),
      PkStage.harness => 45,
      _ => 3,
    };

enum PkRunStatus { running, done, failed, cancelled, lost }

/// A step reached: when, and what it said.
typedef PkRunStep = ({PkStage stage, DateTime? at, String? note});

/// One run of AIでパレットに振り分ける (packing_ai_runs).
class PkRun extends Equatable {
  const PkRun({
    required this.job,
    this.id,
    this.title,
    this.products,
    this.pieces,
    this.constraints,
    this.status = PkRunStatus.running,
    this.stage,
    this.steps = const [],
    this.error,
    this.errorStage,
    this.cause,
    this.proposalId,
    this.pallets,
    this.startedAt,
    this.finishedAt,
    this.ms,
    this.userEmail,
  });

  factory PkRun.fromJson(Map<String, dynamic> j) => PkRun(
        job: _s(j['job']) ?? '',
        id: _i(j['id']),
        title: _s(j['title']),
        products: _i(j['products']),
        pieces: _d(j['pieces']),
        constraints: _s(j['constraints']),
        status: PkRunStatus.values.where((s) => s.name == _s(j['status'])).firstOrNull ?? PkRunStatus.running,
        stage: pkStageOf(j['stage']),
        steps: [
          for (final e in (j['stages'] is List ? j['stages'] as List : const []))
            if (e is Map && pkStageOf(e['stage']) != null) (stage: pkStageOf(e['stage'])!, at: _at(e['at']), note: _s(e['note'])),
        ],
        error: _s(j['error']),
        errorStage: pkStageOf(j['error_stage']),
        cause: _s(j['cause']),
        proposalId: _i(j['proposal_id']),
        pallets: _i(j['pallets']),
        startedAt: _at(j['started_at']),
        finishedAt: _at(j['finished_at']),
        ms: _i(j['ms']),
        userEmail: _s(j['user_email']),
      );

  final String job;
  final int? id;
  final String? title;
  final int? products;
  final double? pieces;
  final String? constraints;
  final PkRunStatus status;

  /// The step it is at (or was at when it ended).
  final PkStage? stage;
  final List<PkRunStep> steps;
  final String? error;
  final PkStage? errorStage;

  /// Why it could not be made: quota, key, timeout, ai_down, bad_answer,
  /// no_pallets, save, network, cancelled, other.
  final String? cause;
  final int? proposalId;
  final int? pallets;
  final DateTime? startedAt;
  final DateTime? finishedAt;
  final int? ms;
  final String? userEmail;

  bool get failed => status == PkRunStatus.failed || status == PkRunStatus.lost;

  /// How far it has got, 0–1: the steps done, and of the step it is at the
  /// part its time so far is of the time it is thought to take ([now]).
  /// The steps it passed by (no mending, no pallet too tall) count as done.
  double progress(DateTime now) {
    if (status == PkRunStatus.done) return 1;
    final at = stage;
    if (at == null) return 0;
    var done = 0;
    for (final s in PkStage.values) {
      if (s.index < at.index) done += _stageWeight[s]!;
    }
    final since = steps.where((x) => x.stage == at).lastOrNull?.at;
    final secs = since == null ? 0.0 : now.difference(since).inMilliseconds / 1000;
    final expect = _stageSecs(at, products ?? 50);
    // Never quite there until the step is: at most 95% of the step.
    final part = (1 - 1 / (1 + secs / expect)) * 1.9;
    return ((done + _stageWeight[at]! * part.clamp(0, 0.95)) / 100).clamp(0, 0.99);
  }

  @override
  List<Object?> get props => [job, id, status, stage, steps, error, errorStage, cause, proposalId, pallets, startedAt, finishedAt, ms];
}

/// A job's name for a run: pk-<time><random>.
String pkNewJob([DateTime? now]) {
  final t = (now ?? DateTime.now()).microsecondsSinceEpoch;
  return 'pk-${t.toRadixString(36)}${Random().nextInt(1679616).toRadixString(36).padLeft(4, '0')}';
}
