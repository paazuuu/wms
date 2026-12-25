import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_result.dart';
import '../../../l10n/app_localizations.dart';
import '../../procurement/data/procurement_repository.dart';
import '../../procurement/domain/carton.dart';
import '../../procurement/presentation/pc_ui.dart';
import '../../shipping/presentation/carton_dialogs.dart';

/// The pallet settings and how many kinds of carton are registered.
final pcPackingSetupProvider = FutureProvider.autoDispose<(PcPalletSettings, int)>((ref) async {
  final repo = ref.watch(procurementRepositoryProvider);
  final (s, c) = await (repo.palletSettings(), repo.cartonTypes()).wait;
  return (
    s is ApiSuccess<PcPalletSettings> ? s.data : const PcPalletSettings(),
    c is ApiSuccess<List<PcCartonType>> ? c.data.length : 0,
  );
});

/// パレット・段ボール in システム設定 (0317): the usual pallet's size (1100×1100
/// mm at first), the others registered, and the kinds of carton.
class PackingSection extends ConsumerWidget {
  const PackingSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final got = ref.watch(pcPackingSetupProvider).value;
    final repo = ref.read(procurementRepositoryProvider);
    final (s, n) = got ?? (const PcPalletSettings(), 0);
    String name(PcPalletSize x) => x.name == null ? x.label : '${x.label}（${x.name}）';
    return PcSection(
      title: l.psTitle,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(l.psNow(name(s.standard)), style: const TextStyle(fontWeight: FontWeight.w600)),
        if (s.choices.length > 1) Text(l.psOthers(s.choices.skip(1).map(name).join('・'))),
        Text(l.psCodes(s.mixCodes ? l.pzCodesFit : l.pzCodesNever)),
        Text(l.psCartons('$n')),
        const SizedBox(height: 12),
        Wrap(spacing: 12, runSpacing: 8, children: [
          FilledButton.icon(
            key: const ValueKey('set-pallet'),
            onPressed: got == null
                ? null
                : () async {
                    if (await pcPalletSettingsDialog(context, repo) != null) ref.invalidate(pcPackingSetupProvider);
                  },
            icon: const Icon(Icons.tune),
            label: Text(l.psPallet),
          ),
          OutlinedButton.icon(
            key: const ValueKey('set-cartons'),
            onPressed: got == null
                ? null
                : () async {
                    if (await pcCartonTypesDialog(context, repo)) ref.invalidate(pcPackingSetupProvider);
                  },
            icon: const Icon(Icons.inventory_2_outlined),
            label: Text(l.ctTitle),
          ),
        ]),
      ]),
    );
  }
}
