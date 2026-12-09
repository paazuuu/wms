import 'package:equatable/equatable.dart';

/// harness² (0252): the rules an AI follows for a kind of work (the
/// improvement harness, Markdown in versions), the machine checks of what it
/// did, and — when a check failed — the edits of the rules it tried on the
/// same work (INV: how to work, DOM: what a practitioner knows) and the one
/// kept.

String? _s(Object? v) => v == null || '$v'.trim().isEmpty ? null : '$v';
int? _i(Object? v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}');
DateTime? _at(Object? v) => v == null ? null : DateTime.tryParse('$v')?.toLocal();

/// A check that did not pass.
typedef AiProblem = ({String severity, String message});

/// What a reading or a proposal tells of the harness it was made with.
class AiHarnessInfo extends Equatable {
  const AiHarnessInfo({
    this.version,
    this.runId,
    this.chosen = 'base',
    this.tried = 0,
    this.baseScore = 0,
    this.score = 0,
    this.problems = const [],
  });

  /// The rules' version the work was done with.
  final int? version;

  /// The harness² run, when one was made (a check failed).
  final int? runId;

  /// base (the rules as they were), inv or dom (an edit that did better).
  final String chosen;

  /// How many edits were tried.
  final int tried;

  /// Problems weighed (an error 10, a warning 1): before, and as kept.
  final int baseScore;
  final int score;
  final List<AiProblem> problems;

  bool get improved => chosen != 'base';
  bool get clean => problems.isEmpty;
  bool get hasError => problems.any((p) => p.severity == 'error');

  static AiHarnessInfo? fromJson(Object? v) {
    if (v is! Map) return null;
    final j = v.cast<String, dynamic>();
    return AiHarnessInfo(
      version: _i(j['version']),
      runId: _i(j['run_id']),
      chosen: _s(j['chosen']) ?? 'base',
      tried: _i(j['tried']) ?? 0,
      baseScore: _i(j['base_score']) ?? 0,
      score: _i(j['score']) ?? 0,
      problems: [
        for (final e in (j['problems'] is List ? j['problems'] as List : const []).whereType<Map>())
          (severity: _s(e['severity']) ?? 'warn', message: _s(e['message']) ?? ''),
      ],
    );
  }

  @override
  List<Object?> get props => [version, runId, chosen, tried, baseScore, score, problems];
}

/// One candidate of a run: the rules as they were, or an edit of them.
class AiCandidate extends Equatable {
  const AiCandidate({required this.label, this.score, this.keepBase = false, this.rationale, this.problems = const []});

  final String label;

  /// null: the edit could not be tried (none given, or it failed).
  final int? score;
  final bool keepBase;
  final String? rationale;
  final List<AiProblem> problems;

  factory AiCandidate.fromJson(Map<String, dynamic> j) => AiCandidate(
        label: _s(j['label']) ?? 'base',
        score: _i(j['score']),
        keepBase: j['keep_base'] == true,
        rationale: _s(j['rationale']),
        problems: [
          for (final e in (j['checks'] is List ? j['checks'] as List : const []).whereType<Map>())
            if (e['ok'] != true) (severity: _s(e['severity']) ?? 'warn', message: _s(e['message']) ?? ''),
        ],
      );

  @override
  List<Object?> get props => [label, score, keepBase, rationale, problems];
}

/// A harness² run kept: what was tried, what was chosen, and whether a
/// person took the result (and so the edit became the rules' next version).
class AiHarnessRun extends Equatable {
  const AiHarnessRun({
    required this.id,
    required this.kind,
    this.subject,
    this.subjectId,
    this.harnessVersion,
    this.chosen = 'base',
    this.baseScore,
    this.bestScore,
    this.adopted = false,
    this.newVersion,
    this.corrections,
    this.candidates = const [],
    this.at,
    this.by,
  });

  final int id;

  /// order_read or packing.
  final String kind;
  final String? subject;
  final int? subjectId;
  final int? harnessVersion;
  final String chosen;
  final int? baseScore;
  final int? bestScore;
  final bool adopted;
  final int? newVersion;
  final int? corrections;
  final List<AiCandidate> candidates;
  final DateTime? at;
  final String? by;

  factory AiHarnessRun.fromJson(Map<String, dynamic> j) => AiHarnessRun(
        id: _i(j['id']) ?? 0,
        kind: _s(j['kind']) ?? 'order_read',
        subject: _s(j['subject']),
        subjectId: _i(j['subject_id']),
        harnessVersion: _i(j['harness_version']),
        chosen: _s(j['chosen']) ?? 'base',
        baseScore: _i(j['base_score']),
        bestScore: _i(j['best_score']),
        adopted: j['adopted'] == true,
        newVersion: _i(j['new_version']),
        corrections: _i(j['corrections']),
        candidates: [
          for (final e in (j['candidates'] is List ? j['candidates'] as List : const []).whereType<Map>()) AiCandidate.fromJson(e.cast()),
        ],
        at: _at(j['created_at']),
        by: _s(j['by']),
      );

  @override
  List<Object?> get props =>
      [id, kind, subject, subjectId, harnessVersion, chosen, baseScore, bestScore, adopted, newVersion, corrections, candidates, at, by];
}
