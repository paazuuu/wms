import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_result.dart';
import '../../../l10n/app_localizations.dart';
import '../../procurement/presentation/pc_ui.dart';
import '../data/ai_keys_repository.dart';
import '../domain/ai_keys.dart';

/// AI（Gemini）のキー (0300): the system administrator registers keys, chooses
/// the one for reading and the one for looking products up, tries them, edits
/// them and takes them away. The key is typed once and never shown again.
class AiKeysSection extends ConsumerStatefulWidget {
  const AiKeysSection({super.key});

  @override
  ConsumerState<AiKeysSection> createState() => _AiKeysSectionState();
}

class _AiKeysSectionState extends ConsumerState<AiKeysSection> {
  final Map<int, AiPing> _pings = {};
  final Set<int> _testing = {};
  bool _busy = false;

  AiKeysRepository get _repo => ref.read(aiKeysRepositoryProvider);

  Future<void> _run(Future<ApiResult<Object?>> Function() call, String done) async {
    setState(() => _busy = true);
    final r = await pcRun(context, call());
    if (!mounted) return;
    setState(() => _busy = false);
    if (r != null) {
      ref.invalidate(aiKeysProvider);
      pcToast(context, done);
    }
  }

  Future<void> _ping(AiKey k) async {
    setState(() => _testing.add(k.id));
    final r = await pcRun(context, _repo.ping(k.id));
    if (!mounted) return;
    setState(() {
      _testing.remove(k.id);
      if (r != null) _pings[k.id] = r;
    });
    ref.invalidate(aiKeysProvider);
  }

  Future<void> _add() async {
    final l = AppLocalizations.of(context);
    final f = await showDialog<_KeyForm>(context: context, builder: (_) => const _KeyDialog());
    if (f == null || !mounted) return;
    await _run(
        () => _repo.add(label: f.label, key: f.key!, purpose: f.purpose, tier: f.tier, model: f.model, use: f.use, note: f.note),
        l.aikSaved);
  }

  Future<void> _addClaude() async {
    final l = AppLocalizations.of(context);
    final f = await showDialog<_KeyForm>(context: context, builder: (_) => const _KeyDialog(claude: true));
    if (f == null || !mounted) return;
    await _run(() => _repo.addClaude(label: f.label, key: f.key!, model: f.model, note: f.note), l.aikSaved);
  }

  Future<void> _stopClaude(ClaudeKey k) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        content: Text(l.ackRetireAsk(k.label)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.aikCancel)),
          FilledButton(key: const ValueKey('ack-stop-ok'), onPressed: () => Navigator.pop(c, true), child: Text(l.ackStop)),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await _run(() => _repo.retireClaude(k.id), l.ackStopped);
  }

  /// 0307: the Claude keys, under the Gemini ones.
  Widget _claude(AppLocalizations l, ThemeData t, AiKeys d) {
    final muted = t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant);
    return Column(key: const ValueKey('ack-section'), crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Divider(height: 32),
      Row(children: [
        Expanded(child: Text(l.ackTitle, style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700))),
        OutlinedButton.icon(
          key: const ValueKey('ack-add'),
          onPressed: _busy ? null : _addClaude,
          icon: const Icon(Icons.add),
          label: Text(l.ackAdd),
        ),
      ]),
      const SizedBox(height: 4),
      Text(l.ackHelp, style: muted),
      const SizedBox(height: 8),
      if (d.claudeKeys.isEmpty)
        Text(l.ackNone, key: const ValueKey('ack-none'), style: muted)
      else ...[
        for (final (i, k) in d.claudeKeys.indexed)
          ListTile(
            key: ValueKey('ack-key-${k.id}'),
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.vpn_key_outlined, color: i == 0 ? t.colorScheme.primary : t.colorScheme.onSurfaceVariant),
            title: Text([k.label, k.hint ?? '', if (i == 0) '・${l.ackInUse}'].where((x) => x.isNotEmpty).join(' ')),
            subtitle: Text([
              if (k.model != null) l.aikModel(k.model!),
              if (k.note != null) k.note!,
            ].join(' · ')),
            trailing: TextButton(
              key: ValueKey('ack-stop-${k.id}'),
              onPressed: _busy ? null : () => _stopClaude(k),
              child: Text(l.ackStop),
            ),
          ),
        Text(l.ackDay('${d.claudeCalls24h}', '${d.claudeFailed24h}'), key: const ValueKey('ack-day'), style: muted),
      ],
    ]);
  }

  Future<void> _edit(AiKey k) async {
    final l = AppLocalizations.of(context);
    final f = await showDialog<_KeyForm>(context: context, builder: (_) => _KeyDialog(editing: k));
    if (f == null || !mounted) return;
    await _run(
        () => _repo.update(k.id, label: f.label, tier: f.tier, model: f.model ?? '', note: f.note ?? '', newKey: f.key), l.aikSaved);
  }

  Future<void> _retire(AiKey k) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        content: Text(l.aikRetireAsk(k.label)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.aikCancel)),
          FilledButton(
            key: const ValueKey('aik-retire-ok'),
            style: FilledButton.styleFrom(backgroundColor: Theme.of(c).colorScheme.error),
            onPressed: () => Navigator.pop(c, true),
            child: Text(l.aikRetire),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await _run(() => _repo.retire(k.id), l.aikRetired);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final keys = ref.watch(aiKeysProvider);
    return PcSection(
      key: const ValueKey('aik-section'),
      title: l.aikTitle,
      trailing: FilledButton.icon(
        key: const ValueKey('aik-add'),
        onPressed: _busy ? null : _add,
        icon: const Icon(Icons.add),
        label: Text(l.aikAdd),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(l.aikHelp, style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
        const SizedBox(height: 12),
        keys.when(
          loading: () => const Padding(padding: EdgeInsets.all(12), child: Center(child: CircularProgressIndicator())),
          error: (e, _) => Text(l.aikLoadFailed('$e'), style: TextStyle(color: t.colorScheme.error)),
          data: (d) => _body(l, t, d),
        ),
      ]),
    );
  }

  Widget _body(AppLocalizations l, ThemeData t, AiKeys d) {
    final reading = d.readingKey;
    final lookup = d.lookupKey;
    final spare = d.spareKey;
    final amber = Colors.amber.shade800;
    final covering = spare != null && !spare.tripped
        ? {for (final k in [reading, lookup]) if (k != null && k.tripped && k.id != spare.id) k.label}
        : const <String>{};
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
        Text(l.aikReadingNow(reading?.label ?? l.aikServerKey),
            key: const ValueKey('aik-reading-now'), style: const TextStyle(fontWeight: FontWeight.w600)),
        if (reading != null)
          TextButton(
            key: const ValueKey('aik-reading-server'),
            onPressed: _busy ? null : () => _run(() => _repo.use('general', null), l.aikSwitched),
            child: Text(l.aikBackToServer),
          ),
      ]),
      Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
        Text(l.aikLookupNow(lookup?.label ?? l.aikSameAsReading), key: const ValueKey('aik-lookup-now')),
        if (lookup != null)
          TextButton(
            key: const ValueKey('aik-lookup-same'),
            onPressed: _busy ? null : () => _run(() => _repo.use('spec_lookup', null), l.aikSwitched),
            child: Text(l.aikLookupSame),
          ),
      ]),
      Text(l.aikSpareNow(spare == null ? l.aikNoSpare : '${spare.label} ${spare.hint ?? ''}'.trim()),
          key: const ValueKey('aik-spare-now')),
      Text(l.aikSpareHelp, style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
      for (final name in covering)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Row(children: [
            Icon(Icons.swap_horiz, color: amber, size: 18),
            const SizedBox(width: 6),
            Expanded(
              child: Text(l.aikSpareInUse(name, spare!.label),
                  key: ValueKey('aik-spare-in-use-$name'), style: TextStyle(color: amber, fontWeight: FontWeight.w600)),
            ),
          ]),
        ),
      const SizedBox(height: 8),
      if (d.keys.isEmpty)
        Text(l.aikNone, style: TextStyle(color: t.colorScheme.onSurfaceVariant))
      else
        for (final k in d.keys) Padding(padding: const EdgeInsets.only(top: 8), child: _tile(l, t, k)),
      _claude(l, t, d),
    ]);
  }

  Widget _tile(AppLocalizations l, ThemeData t, AiKey k) {
    final blue = t.colorScheme.primary;
    final amber = Colors.amber.shade800;
    final red = t.colorScheme.error;
    Widget tag(String text, Color c, {Key? key}) => Container(
          key: key,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(border: Border.all(color: c), borderRadius: BorderRadius.circular(12)),
          child: Text(text, style: TextStyle(color: c, fontSize: 12, fontWeight: FontWeight.w600)),
        );
    final last = k.lastUsedAt == null
        ? null
        : (k.lastOk == true
            ? (l.aikLast(fmtAt(k.lastUsedAt), l.aikLastOk), blue)
            : (l.aikLast(fmtAt(k.lastUsedAt), aiErrorLabel(l, k.lastErrorKind)), k.lastErrorKind == 'quota' ? amber : red));
    final ping = _pings[k.id];
    final used = k.reading || k.lookup;
    return Container(
      key: ValueKey('aik-key-${k.id}'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: used ? blue : t.colorScheme.outlineVariant, width: used ? 2 : 1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
          Text(k.label, style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
          if (k.hint != null) Text(k.hint!, style: TextStyle(color: t.colorScheme.onSurfaceVariant)),
          Text(aiTierLabel(l, k.tier), style: t.textTheme.bodySmall),
          if (k.reading) tag(l.aikInReading, blue, key: ValueKey('aik-in-reading-${k.id}')),
          if (k.lookup) tag(l.aikInLookup, blue, key: ValueKey('aik-in-lookup-${k.id}')),
          if (k.spare) tag(l.aikIsSpare, blue, key: ValueKey('aik-is-spare-${k.id}')),
          if (k.tripped) tag(l.aikTripped, amber, key: ValueKey('aik-tripped-${k.id}')),
        ]),
        if (k.model != null) Text(l.aikModel(k.model!), style: t.textTheme.bodySmall),
        if (k.note != null) Text(k.note!, style: t.textTheme.bodySmall),
        if (last != null) Text(last.$1, key: ValueKey('aik-last-${k.id}'), style: TextStyle(color: last.$2)),
        Text(l.aikDay('${k.calls24h}', '${k.failed24h}'),
            style: t.textTheme.bodySmall?.copyWith(color: k.failed24h > 0 ? amber : t.colorScheme.onSurfaceVariant)),
        if (ping != null)
          Text(
            ping.ok
                ? l.aikPingOk(ping.model ?? '-', '${ping.latencyMs ?? '-'}')
                : l.aikPingNg(aiErrorLabel(l, ping.errorKind)),
            key: ValueKey('aik-ping-result-${k.id}'),
            style: TextStyle(color: ping.ok ? blue : (ping.errorKind == 'quota' ? amber : red), fontWeight: FontWeight.w600),
          ),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 6, children: [
          OutlinedButton.icon(
            key: ValueKey('aik-ping-${k.id}'),
            onPressed: _testing.contains(k.id) ? null : () => _ping(k),
            icon: _testing.contains(k.id)
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.wifi_tethering, size: 18),
            label: Text(l.aikPing),
          ),
          if (!k.reading)
            OutlinedButton(
              key: ValueKey('aik-read-${k.id}'),
              onPressed: _busy ? null : () => _run(() => _repo.use('general', k.id), l.aikSwitched),
              child: Text(l.aikUseReading),
            ),
          if (!k.lookup)
            OutlinedButton(
              key: ValueKey('aik-lookup-${k.id}'),
              onPressed: _busy ? null : () => _run(() => _repo.use('spec_lookup', k.id), l.aikSwitched),
              child: Text(l.aikUseLookup),
            ),
          if (k.spare)
            TextButton(
              key: ValueKey('aik-unspare-${k.id}'),
              onPressed: _busy ? null : () => _run(() => _repo.spare(null), l.aikSpareSet),
              child: Text(l.aikUnspare),
            )
          else
            OutlinedButton(
              key: ValueKey('aik-spare-${k.id}'),
              onPressed: _busy ? null : () => _run(() => _repo.spare(k.id), l.aikSpareSet),
              child: Text(l.aikMakeSpare),
            ),
          TextButton.icon(
            key: ValueKey('aik-edit-${k.id}'),
            onPressed: _busy ? null : () => _edit(k),
            icon: const Icon(Icons.edit_outlined, size: 18),
            label: Text(l.aikEdit),
          ),
          TextButton.icon(
            key: ValueKey('aik-retire-${k.id}'),
            style: TextButton.styleFrom(foregroundColor: red),
            onPressed: _busy ? null : () => _retire(k),
            icon: const Icon(Icons.delete_outline, size: 18),
            label: Text(l.aikRetire),
          ),
        ]),
      ]),
    );
  }
}

String aiTierLabel(AppLocalizations l, String tier) => switch (tier) {
      'free' => l.aikTierFree,
      'paid' => l.aikTierPaid,
      _ => l.aikTierUnknown,
    };

String aiErrorLabel(AppLocalizations l, String? kind) => switch (kind) {
      'quota' => l.aikErrQuota,
      'auth' => l.aikErrAuth,
      'overload' => l.aikErrOverload,
      'network' => l.aikErrNetwork,
      'no_key' => l.aikErrNoKey,
      _ => l.aikErrOther,
    };

/// What the key dialog gives back. [key] is null when an edit keeps the key.
class _KeyForm {
  const _KeyForm({required this.label, this.key, this.purpose = 'general', this.tier = 'unknown', this.model, this.note, this.use = false});

  final String label;
  final String? key;
  final String purpose;
  final String tier;
  final String? model;
  final String? note;
  final bool use;
}

class _KeyDialog extends StatefulWidget {
  const _KeyDialog({this.editing, this.claude = false});

  final AiKey? editing;

  /// 0307: a Claude key — no tier, no use to choose (the newest is used).
  final bool claude;

  @override
  State<_KeyDialog> createState() => _KeyDialogState();
}

class _KeyDialogState extends State<_KeyDialog> {
  late final _label = TextEditingController(text: widget.editing?.label ?? '');
  final _key = TextEditingController();
  late final _model = TextEditingController(text: widget.editing?.model ?? '');
  late final _note = TextEditingController(text: widget.editing?.note ?? '');
  late String _tier = widget.editing?.tier ?? 'unknown';
  String _purpose = 'general';
  bool _use = false;
  bool _show = false;
  String? _error;

  @override
  void dispose() {
    _label.dispose();
    _key.dispose();
    _model.dispose();
    _note.dispose();
    super.dispose();
  }

  void _save() {
    final l = AppLocalizations.of(context);
    final label = _label.text.trim();
    final key = _key.text.trim();
    final adding = widget.editing == null;
    if (label.isEmpty) return setState(() => _error = l.aikNeedLabel);
    if ((adding || key.isNotEmpty) && (key.length < 20 || RegExp(r'\s').hasMatch(key))) {
      return setState(() => _error = l.aikBadKey);
    }
    String? opt(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();
    Navigator.pop(
        context,
        _KeyForm(
          label: label,
          key: key.isEmpty ? null : key,
          purpose: _purpose,
          tier: _tier,
          model: opt(_model),
          note: opt(_note),
          use: _use,
        ));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final adding = widget.editing == null;
    const gap = SizedBox(height: 12);
    return AlertDialog(
      title: Text(widget.claude ? l.ackAdd : (adding ? l.aikAddTitle : l.aikEditTitle)),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            TextField(
              key: const ValueKey('aik-f-label'),
              controller: _label,
              decoration: InputDecoration(labelText: l.aikFLabel, border: const OutlineInputBorder()),
            ),
            gap,
            TextField(
              key: const ValueKey('aik-f-key'),
              controller: _key,
              obscureText: !_show,
              autocorrect: false,
              enableSuggestions: false,
              decoration: InputDecoration(
                labelText: adding ? l.aikFKey : l.aikFNewKey,
                helperText: l.aikKeyNote,
                helperMaxLines: 2,
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: Icon(_show ? Icons.visibility_off : Icons.visibility),
                  onPressed: () => setState(() => _show = !_show),
                ),
              ),
            ),
            if (!widget.claude) ...[
            gap,
            DropdownButtonFormField<String>(
              key: const ValueKey('aik-f-tier'),
              initialValue: _tier,
              decoration: InputDecoration(labelText: l.aikFTier, border: const OutlineInputBorder()),
              items: [
                for (final v in const ['free', 'paid', 'unknown']) DropdownMenuItem(value: v, child: Text(aiTierLabel(l, v))),
              ],
              onChanged: (v) => setState(() => _tier = v ?? 'unknown'),
            ),
            ],
            gap,
            TextField(
              key: const ValueKey('aik-f-model'),
              controller: _model,
              decoration: InputDecoration(labelText: widget.claude ? l.ackModelHint : l.aikFModel, border: const OutlineInputBorder()),
            ),
            gap,
            TextField(
              key: const ValueKey('aik-f-note'),
              controller: _note,
              decoration: InputDecoration(labelText: l.aikFNote, border: const OutlineInputBorder()),
            ),
            if (adding && !widget.claude) ...[
              gap,
              Text(l.aikFPurpose, style: t.textTheme.labelLarge),
              SegmentedButton<String>(
                key: const ValueKey('aik-f-purpose'),
                segments: [
                  ButtonSegment(value: 'general', label: Text(l.aikPurposeReading)),
                  ButtonSegment(value: 'spec_lookup', label: Text(l.aikPurposeLookup)),
                ],
                selected: {_purpose},
                onSelectionChanged: (s) => setState(() => _purpose = s.first),
              ),
              CheckboxListTile(
                key: const ValueKey('aik-f-use'),
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: _use,
                onChanged: (v) => setState(() => _use = v ?? false),
                title: Text(l.aikFUse),
              ),
            ],
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(_error!, key: const ValueKey('aik-f-error'), style: TextStyle(color: t.colorScheme.error)),
              ),
          ]),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.aikCancel)),
        FilledButton(key: const ValueKey('aik-f-save'), onPressed: _save, child: Text(l.aikSave)),
      ],
    );
  }
}
