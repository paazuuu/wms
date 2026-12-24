import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../../procurement/data/procurement_repository.dart';
import '../../procurement/presentation/order_complete.dart';
import '../../procurement/presentation/pc_ui.dart';
import 'ai_keys_section.dart';
import 'packing_section.dart';

/// システム設定 (0271): what a system administrator sets — the due date's
/// days after the order date, and how many days before it the date turns
/// red — and the AI (Gemini) keys, for the system administrator alone.
/// Others are told this screen is not theirs.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _due = TextEditingController();
  final _warn = TextEditingController();
  bool _filled = false;
  bool _busy = false;

  @override
  void dispose() {
    _due.dispose();
    _warn.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final due = int.tryParse(_due.text.trim());
    final warn = int.tryParse(_warn.text.trim());
    if (due == null || due < 1 || due > 365 || warn == null || warn < 0 || warn > 90) return pcToast(context, l.setRange);
    setState(() => _busy = true);
    final ok = await pcRun(context, ref.read(procurementRepositoryProvider).saveSettings(dueDays: due, warnDays: warn));
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok == true) {
      ref.invalidate(pcSettingsProvider);
      pcToast(context, l.setSaved);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    if (!ref.watch(pcRightsProvider).admin) {
      return Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(l.setOnlyAdmin)));
    }
    final s = ref.watch(pcSettingsProvider);
    if (!_filled && s.hasValue) {
      _due.text = '${s.value!.$1}';
      _warn.text = '${s.value!.$2}';
      _filled = true;
    }
    Widget field(Key key, TextEditingController c, String label, {String? help}) => SizedBox(
          width: 320,
          child: TextField(
            key: key,
            controller: c,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(labelText: label, helperText: help, helperMaxLines: 3, border: const OutlineInputBorder()),
          ),
        );
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text(l.setNav, style: t.textTheme.headlineSmall),
      Text(l.setNavHelp, style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant)),
      const SizedBox(height: 16),
      PcSection(
        title: l.unSetTitle,
        child: Wrap(spacing: 16, runSpacing: 16, crossAxisAlignment: WrapCrossAlignment.end, children: [
          field(const ValueKey('set-due-days'), _due, l.setDueDays, help: l.setDueDaysHelp),
          field(const ValueKey('set-warn-days'), _warn, l.setWarnDays),
          FilledButton.icon(
            key: const ValueKey('set-save'),
            onPressed: _busy || !s.hasValue ? null : _save,
            icon: const Icon(Icons.save_outlined),
            label: Text(l.setSave),
          ),
        ]),
      ),
      const SizedBox(height: 16),
      const PackingSection(),
      // The Gemini keys: the system administrator only (0300), not whoever
      // holds system.settings.
      if (ref.watch(pcRightsProvider).systemAdmin) ...[
        const SizedBox(height: 16),
        const AiKeysSection(),
      ],
    ]);
  }
}
