import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/ai_harness.dart';

String hxDimLabel(AppLocalizations l, String label) => switch (label) {
      'inv' => l.hxDimInv,
      'dom' => l.hxDimDom,
      _ => l.hxDimBase,
    };

/// What the AI's checks said of a reading or a proposal and, when one
/// failed, what harness² did: the rules edited and the work done again, or
/// the rules kept; the problems still to look at listed under it.
class AiHarnessBar extends StatelessWidget {
  const AiHarnessBar({super.key, required this.info});

  final AiHarnessInfo info;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final v = info.version?.toString() ?? '?';
    final (IconData icon, Color color, String head) = info.improved
        ? (Icons.auto_fix_high, t.colorScheme.primary, l.hxImproved(hxDimLabel(l, info.chosen), info.baseScore, info.score))
        : info.runId != null && info.tried > 0
            ? (Icons.rule, t.colorScheme.tertiary, l.hxKept(info.tried))
            : info.runId != null
                ? (Icons.rule, t.colorScheme.tertiary, l.hxNoEdit)
                : info.clean
                    ? (Icons.verified_outlined, Colors.green.shade700, l.hxClean(v))
                    : (Icons.info_outline, t.colorScheme.tertiary, l.hxProblems(info.problems.length, v));
    return Container(
      key: const ValueKey('ai-harness-bar'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.07),
        border: Border.all(color: color.withValues(alpha: 0.35)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(child: Text(head, key: const ValueKey('ai-harness-head'), style: t.textTheme.bodyMedium)),
          TextButton(
            key: const ValueKey('ai-harness-open'),
            onPressed: () => context.go(AppRoutes.aiHarness),
            child: Text(l.hxNav),
          ),
        ]),
        for (final p in info.problems)
          Padding(
            padding: const EdgeInsets.only(left: 26, top: 2),
            child: Text('・${p.message}',
                style: t.textTheme.bodySmall?.copyWith(color: p.severity == 'error' ? t.colorScheme.error : t.colorScheme.onSurfaceVariant)),
          ),
      ]),
    );
  }
}
