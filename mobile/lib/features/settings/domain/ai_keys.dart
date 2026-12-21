/// One Gemini key registered on the server (0137, 0141). The key itself is
/// never sent to the app: only its name and last four characters.
class AiKey {
  const AiKey({
    required this.id,
    required this.label,
    this.hint,
    this.tier = 'unknown',
    this.model,
    this.note,
    this.purpose = 'general',
    this.reading = false,
    this.lookup = false,
    this.lastUsedAt,
    this.lastOk,
    this.lastErrorKind,
    this.calls24h = 0,
    this.failed24h = 0,
    this.createdAt,
    this.createdBy,
    this.spare = false,
    this.tripped = false,
  });

  final int id;
  final String label;

  /// The last four characters, as "…mivA".
  final String? hint;

  /// free, paid or unknown.
  final String tier;

  /// The key's own model, when set: it replaces the usual one.
  final String? model;
  final String? note;

  /// What it was registered for: general (reading) or spec_lookup.
  final String purpose;

  /// In use for reading files and names (`is_active`).
  final bool reading;

  /// In use for looking products up on the web (`spec_active`).
  final bool lookup;
  final DateTime? lastUsedAt;
  final bool? lastOk;

  /// quota, auth, overload, network, no_key, parse, bad_request …
  final String? lastErrorKind;
  final int calls24h;
  final int failed24h;
  final DateTime? createdAt;
  final String? createdBy;

  /// The spare (0301): used when the chosen key is refused or limited.
  final bool spare;

  /// Its last call, in the last 10 minutes, was refused or limited; the
  /// spare is used meanwhile.
  final bool tripped;

  factory AiKey.fromJson(Map<String, dynamic> j) => AiKey(
        id: (j['id'] as num).toInt(),
        label: (j['label'] ?? '').toString(),
        hint: j['key_hint'] as String?,
        tier: (j['tier'] as String?) ?? 'unknown',
        model: j['model'] as String?,
        note: j['note'] as String?,
        purpose: (j['purpose'] as String?) ?? 'general',
        reading: j['is_active'] == true,
        lookup: j['spec_active'] == true,
        lastUsedAt: DateTime.tryParse('${j['last_used_at'] ?? ''}')?.toLocal(),
        lastOk: j['last_ok'] as bool?,
        lastErrorKind: j['last_error_kind'] as String?,
        calls24h: (j['calls_24h'] as num?)?.toInt() ?? 0,
        failed24h: (j['failed_24h'] as num?)?.toInt() ?? 0,
        createdAt: DateTime.tryParse('${j['created_at'] ?? ''}')?.toLocal(),
        createdBy: j['created_by_name'] as String?,
        spare: j['is_fallback'] == true,
        tripped: j['tripped'] == true,
      );
}

/// The keys and which are in use. With no key chosen for reading, the
/// server's own key (GEMINI_API_KEY) is used; with none for the lookup, the
/// reading key.
class AiKeys {
  const AiKeys(
      {this.keys = const [],
      this.usingServerKey = false,
      this.lookupUsesReading = true,
      this.claudeKeys = const [],
      this.claudeCalls24h = 0,
      this.claudeFailed24h = 0});

  final List<AiKey> keys;
  final bool usingServerKey;
  final bool lookupUsesReading;

  /// 0307: the Claude keys (the newest is used where Gemini fails), and how
  /// Claude's calls went in the last 24 hours.
  final List<ClaudeKey> claudeKeys;
  final int claudeCalls24h;
  final int claudeFailed24h;

  factory AiKeys.fromJson(Map<String, dynamic> j) => AiKeys(
        keys: [for (final e in (j['keys'] is List ? j['keys'] as List : const []).whereType<Map>()) AiKey.fromJson(e.cast())],
        usingServerKey: j['using_server_key'] == true,
        lookupUsesReading: j['spec_uses_general'] != false,
        claudeKeys: [
          for (final e in (j['claude_keys'] is List ? j['claude_keys'] as List : const []).whereType<Map>()) ClaudeKey.fromJson(e.cast())
        ],
        claudeCalls24h: (j['claude_calls_24h'] as num?)?.toInt() ?? 0,
        claudeFailed24h: (j['claude_failed_24h'] as num?)?.toInt() ?? 0,
      );

  AiKey? get readingKey => keys.where((k) => k.reading).firstOrNull;
  AiKey? get lookupKey => keys.where((k) => k.lookup).firstOrNull;
  AiKey? get spareKey => keys.where((k) => k.spare).firstOrNull;
}

/// What a connection test gave.
class AiPing {
  const AiPing({required this.ok, this.model, this.latencyMs, this.errorKind, this.message});

  final bool ok;
  final String? model;
  final int? latencyMs;
  final String? errorKind;
  final String? message;

  factory AiPing.fromJson(Map<String, dynamic> j) => AiPing(
        ok: j['ok'] == true,
        model: j['model'] as String?,
        latencyMs: (j['latency_ms'] as num?)?.toInt(),
        errorKind: j['error_kind'] as String?,
        message: j['message'] as String?,
      );
}

/// A Claude (Anthropic) key (0307): tried where Gemini cannot make the
/// packing better. Never the key itself: its name and last four characters.
class ClaudeKey {
  const ClaudeKey({required this.id, required this.label, this.hint, this.model, this.note, this.lastUsedAt, this.createdAt, this.createdBy});

  final int id;
  final String label;
  final String? hint;
  final String? model;
  final String? note;
  final DateTime? lastUsedAt;
  final DateTime? createdAt;
  final String? createdBy;

  factory ClaudeKey.fromJson(Map<String, dynamic> j) => ClaudeKey(
        id: (j['id'] as num).toInt(),
        label: (j['label'] ?? '').toString(),
        hint: j['key_hint'] as String?,
        model: j['model'] as String?,
        note: j['note'] as String?,
        lastUsedAt: DateTime.tryParse('${j['last_used_at'] ?? ''}')?.toLocal(),
        createdAt: DateTime.tryParse('${j['created_at'] ?? ''}')?.toLocal(),
        createdBy: j['created_by_name'] as String?,
      );
}
