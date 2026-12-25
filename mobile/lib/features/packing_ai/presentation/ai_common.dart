import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_result.dart';
import '../../../core/export/save_bytes.dart';
import '../../../l10n/app_localizations.dart';
import '../../procurement/presentation/pc_ui.dart';
import '../domain/packing_ai.dart';

/// A long piece of work, with a window saying what is going on.
Future<T?> aiWorking<T>(BuildContext context, String what, Future<T> Function() work) async {
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => AlertDialog(
      content: Row(children: [
        const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 3)),
        const SizedBox(width: 16),
        Expanded(child: Text(what)),
      ]),
    ),
  );
  try {
    return await work();
  } finally {
    if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
  }
}

/// The rules (Markdown, in versions) an AI follows: read, edited by hand
/// into a new version, saved as a .md file, the versions before.
class AiRulesTab extends ConsumerWidget {
  const AiRulesTab({
    super.key,
    required this.help,
    required this.current,
    required this.history,
    required this.save,
    required this.refresh,
    required this.fileStem,
    this.keyPrefix = 'pka',
    this.header,
  });

  /// Said before the rules (what the agent has learnt by itself).
  final Widget? header;

  final String help;
  final ProviderListenable<AsyncValue<PkRules>> current;
  final ProviderListenable<AsyncValue<List<PkRules>>> history;
  final Future<ApiResult<int>> Function(WidgetRef ref, String bodyMd, String note) save;
  final void Function(WidgetRef ref) refresh;
  final String fileStem;
  final String keyPrefix;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final rights = ref.watch(pcRightsProvider);
    final cur = ref.watch(current);
    final hist = ref.watch(history).valueOrNull ?? const <PkRules>[];
    return ListView(padding: const EdgeInsets.all(16), children: [
      if (header != null) ...[header!, const SizedBox(height: 16)],
      Text(help, style: t.textTheme.bodySmall),
      const SizedBox(height: 8),
      cur.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Text('$e', style: TextStyle(color: t.colorScheme.error)),
        data: (r) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
            Text('v${r.version}', key: ValueKey('$keyPrefix-rules-version'), style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            if (r.note != null) Text(r.note!, style: t.textTheme.bodySmall),
            if (r.at != null) Text(fmtAt(r.at), style: t.textTheme.bodySmall),
            if (rights.edit || rights.ship)
              OutlinedButton.icon(
                key: ValueKey('$keyPrefix-rules-edit'),
                onPressed: () async {
                  final saved = await showDialog<bool>(
                      context: context, builder: (_) => _RulesEditDialog(rules: r, save: save, keyPrefix: keyPrefix));
                  if (saved == true) refresh(ref);
                },
                icon: const Icon(Icons.edit_outlined),
                label: Text(l.pkaEditRules),
              ),
            OutlinedButton.icon(
              key: ValueKey('$keyPrefix-rules-md'),
              onPressed: () => saveBytes('${fileStem}_v${r.version}.md', Uint8List.fromList(utf8.encode(r.bodyMd))),
              icon: const Icon(Icons.file_download_outlined),
              label: Text(l.pkaSaveMd),
            ),
          ]),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SelectableText(r.bodyMd, key: ValueKey('$keyPrefix-rules-body'), style: t.textTheme.bodyMedium?.copyWith(height: 1.5)),
            ),
          ),
        ]),
      ),
      if (hist.length > 1) ...[
        const SizedBox(height: 16),
        Text(l.pkaRulesHistory, style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
        for (final h in hist.skip(1))
          ExpansionTile(
            title: Text('v${h.version}  ${h.note ?? ''}'),
            subtitle: Text([if (h.at != null) fmtAt(h.at), if (h.by != null) h.by!].join(' · ')),
            children: [Padding(padding: const EdgeInsets.all(12), child: SelectableText(h.bodyMd))],
          ),
      ],
    ]);
  }
}

class _RulesEditDialog extends ConsumerStatefulWidget {
  const _RulesEditDialog({required this.rules, required this.save, required this.keyPrefix});

  final PkRules rules;
  final Future<ApiResult<int>> Function(WidgetRef ref, String bodyMd, String note) save;
  final String keyPrefix;

  @override
  ConsumerState<_RulesEditDialog> createState() => _RulesEditDialogState();
}

class _RulesEditDialogState extends ConsumerState<_RulesEditDialog> {
  late final _body = TextEditingController(text: widget.rules.bodyMd);
  final _note = TextEditingController();

  @override
  void dispose() {
    _body.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l.pkaEditRules),
      content: SizedBox(
        width: 720,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
            key: ValueKey('${widget.keyPrefix}-rules-text'),
            controller: _body,
            minLines: 14,
            maxLines: 24,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
            decoration: const InputDecoration(border: OutlineInputBorder()),
          ),
          const SizedBox(height: 8),
          TextField(controller: _note, decoration: InputDecoration(isDense: true, labelText: l.pkaRulesNote, border: const OutlineInputBorder())),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.pcCancel)),
        FilledButton(
          key: ValueKey('${widget.keyPrefix}-rules-save'),
          onPressed: () async {
            final v = await pcRun(context, widget.save(ref, _body.text, _note.text.trim().isEmpty ? l.pkaEditedByHand : _note.text.trim()));
            if (v != null && context.mounted) Navigator.of(context).pop(true);
          },
          child: Text(l.pcSave),
        ),
      ],
    );
  }
}
