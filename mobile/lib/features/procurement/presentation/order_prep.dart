import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_result.dart';
import '../../../l10n/app_localizations.dart';
import '../data/procurement_repository.dart';

/// An item to look up: (index, 品番, maker, name).
typedef PcPrepItem = (int, String, String?, String?);

typedef PcPrepState = ({int done, int total, bool running});

/// 商品の下調べ (0253): an order's products looked up in the background —
/// the knowledge, the catalogs, then the web, a few at a time — and kept in
/// the knowledge, so its delivery is matched against products already
/// known. It goes on while the person moves to other screens.
class PcPrepRunner extends StateNotifier<PcPrepState> {
  PcPrepRunner(this._ref, this.orderId) : super((done: 0, total: 0, running: false));

  final Ref _ref;
  final int orderId;

  Future<void> run(List<PcPrepItem> items) async {
    if (state.running || items.isEmpty) return;
    final repo = _ref.read(procurementRepositoryProvider);
    var todo = [for (final i in items) i.$1];
    final byIndex = {for (final i in items) i.$1: i};
    state = (done: 0, total: items.length, running: true);
    var rounds = 0;
    while (todo.isNotEmpty && rounds < 30 && mounted) {
      rounds++;
      final r = await repo.findJans([for (final i in todo) byIndex[i]!]);
      final next = switch (r) {
        ApiSuccess(:final data) => data.$2,
        ApiFailure() => const <int>[],
      };
      if (!mounted) return;
      state = (done: items.length - next.length, total: items.length, running: next.isNotEmpty);
      if (next.length >= todo.length) break;
      todo = next;
    }
    if (!mounted) return;
    state = (done: state.done, total: state.total, running: false);
    _ref.invalidate(pcOrderPrepProvider(orderId));
  }
}

final pcPrepRunnerProvider =
    StateNotifierProvider.family<PcPrepRunner, PcPrepState, int>((ref, orderId) => PcPrepRunner(ref, orderId));

/// Starts looking up [items] of order [orderId] in the background.
void pcStartPrep(WidgetRef ref, int orderId, List<PcPrepItem> items) {
  final todo = [for (final i in items) if (i.$2.trim().isNotEmpty) i];
  if (todo.isEmpty) return;
  ref.read(pcPrepRunnerProvider(orderId).notifier).run(todo);
}

/// How much is known of an order's products (JAN, weight), what is being
/// looked up now, and the way to look up the rest.
class PcPrepCard extends ConsumerWidget {
  const PcPrepCard({super.key, required this.orderId, required this.items});

  final int orderId;

  /// The order's products, by line number.
  final List<PcPrepItem> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final prep = ref.watch(pcOrderPrepProvider(orderId)).valueOrNull;
    final run = ref.watch(pcPrepRunnerProvider(orderId));
    final n = prep?.length ?? items.length;
    final jan = prep?.where((p) => p.hasJan).length ?? 0;
    final weight = prep?.where((p) => p.hasWeight).length ?? 0;
    final missing = {
      for (final p in prep ?? const [])
        if (!(p.hasJan && p.hasWeight) && !p.looked) p.lineNo
    };
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(l.prepHelp, style: t.textTheme.bodySmall),
      const SizedBox(height: 8),
      Wrap(spacing: 12, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
        Text(l.prepStatus(jan, weight, n), key: const ValueKey('prep-status'), style: t.textTheme.titleSmall),
        if (run.running) ...[
          const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
          Text(l.prepRunning(run.done, run.total), key: const ValueKey('prep-running')),
        ] else if (missing.isNotEmpty)
          OutlinedButton.icon(
            key: const ValueKey('prep-run'),
            icon: const Icon(Icons.travel_explore, size: 18),
            label: Text(l.prepRun),
            onPressed: () => pcStartPrep(ref, orderId, [for (final i in items) if (missing.contains(i.$1)) i]),
          ),
      ]),
    ]);
  }
}
