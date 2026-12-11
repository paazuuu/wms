import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/order.dart';
import 'pc_ui.dart';

/// The way of an order (or of one supplier) as a line of large steps, left
/// to right in time: done (a tick), skipped (passed without a file), under
/// way, the one to do now (ringed, 今ここ) and those not begun — each with
/// its day. Wide enough, the steps share the width; else it scrolls.
class PcFlowStepper extends StatelessWidget {
  const PcFlowStepper({super.key, required this.stages, this.now, this.compact = false});

  final List<PcStageInfo> stages;

  /// The stage to do now (null: none — all done, or waiting on others).
  final PcStage? now;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final s = t.colorScheme;
    final dot = compact ? 34.0 : 50.0;
    final minEach = compact ? 84.0 : 112.0;

    String when(PcStageInfo x) {
      if (x.first == null) return '';
      if (x.last == null || fmtDay(x.first) == fmtDay(x.last)) return compact ? fmtDay(x.first) : fmtAt(x.first);
      return '${fmtDay(x.first)} – ${fmtDay(x.last)}';
    }

    Widget step(int i, PcStageInfo x, double width) {
      final here = x.stage == now && x.state != PcStageState.done;
      final done = x.state == PcStageState.done;
      final (Color bg, Color fg, IconData icon) = switch ((done, x.skipped, x.state, here)) {
        (true, true, _, _) => (s.secondaryContainer, s.onSecondaryContainer, Icons.fast_forward),
        (true, false, _, _) => (s.primary, s.onPrimary, Icons.check),
        // 今ここ: yellow.
        (_, _, _, true) => (pcNowColor, pcNowInk, pcStageIcon(x.stage)),
        (_, _, PcStageState.partial, _) => (s.tertiaryContainer, s.onTertiaryContainer, pcStageIcon(x.stage)),
        _ => (s.surfaceContainerHighest, s.onSurfaceVariant, pcStageIcon(x.stage)),
      };
      final status = done
          ? (x.skipped ? l.flowSkipped : l.pcStageDone)
          : here
              ? l.flowNow
              : (x.state == PcStageState.partial ? l.pcStagePartial : l.pcStageNone);
      Color line(bool lit) => lit ? s.primary : s.outlineVariant;
      final leftLit = i > 0 && stages[i - 1].state == PcStageState.done;
      final rightLit = done;
      return SizedBox(
        key: ValueKey('flow-${x.stage.name}'),
        width: width,
        child: Column(children: [
          SizedBox(
            height: dot + 8,
            child: Row(children: [
              Expanded(child: i == 0 ? const SizedBox() : Container(height: 4, color: line(leftLit))),
              Container(
                width: dot,
                height: dot,
                decoration: BoxDecoration(
                  color: bg,
                  shape: BoxShape.circle,
                  border: here ? Border.all(color: pcNowColor, width: 3) : null,
                  boxShadow: here ? [BoxShadow(color: pcNowColor.withValues(alpha: 0.5), blurRadius: 12)] : null,
                ),
                child: Icon(icon, size: dot * 0.5, color: fg),
              ),
              Expanded(child: i == stages.length - 1 ? const SizedBox() : Container(height: 4, color: line(rightLit))),
            ]),
          ),
          const SizedBox(height: 6),
          Text('${i + 1}. ${pcStageLabel(l, x.stage)}',
              textAlign: TextAlign.center,
              maxLines: 2,
              style: (compact ? t.textTheme.labelMedium : t.textTheme.titleSmall)
                  ?.copyWith(fontWeight: FontWeight.w700, color: here ? pcNowColor : null)),
          const SizedBox(height: 2),
          here
              ? Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
                  key: const ValueKey('flow-now'),
                  decoration: BoxDecoration(color: pcNowColor, borderRadius: BorderRadius.circular(999)),
                  child: Text(status, style: t.textTheme.labelSmall?.copyWith(color: pcNowInk, fontWeight: FontWeight.w800)),
                )
              : Text(status,
                  style: t.textTheme.labelSmall?.copyWith(
                      color: x.skipped && done ? s.secondary : s.onSurfaceVariant, fontWeight: done ? FontWeight.w700 : null)),
          if (when(x).isNotEmpty)
            Text(when(x), textAlign: TextAlign.center, style: t.textTheme.labelSmall?.copyWith(color: s.onSurfaceVariant)),
        ]),
      );
    }

    return LayoutBuilder(builder: (_, box) {
      final fits = box.maxWidth.isFinite && box.maxWidth >= minEach * stages.length;
      final each = fits ? box.maxWidth / stages.length : minEach;
      final row = Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        for (final (i, x) in stages.indexed) step(i, x, each),
      ]);
      return fits ? row : SingleChildScrollView(scrollDirection: Axis.horizontal, child: row);
    });
  }
}

/// The stage to do now on an order: the first not done.
PcStage? pcOrderNow(List<PcStageInfo> stages) => stages.where((s) => s.state != PcStageState.done).firstOrNull?.stage;
