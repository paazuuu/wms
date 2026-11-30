import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/l10n/locale_controller.dart';
import 'core/router/app_router.dart';
import 'core/ui/popconfirm.dart';
import 'core/ui/responsive.dart';
import 'core/ui/selectable_app.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/appearance_controller.dart';
import 'core/theme/text_scale_controller.dart';
import 'l10n/app_localizations.dart';

class WmsApp extends ConsumerWidget {
  const WmsApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeControllerProvider);
    final textScale = ref.watch(textScaleControllerProvider);
    final look = ref.watch(appearanceControllerProvider);
    // A popconfirm opens beside the button that was clicked.
    PopconfirmAnchor.install();

    return MaterialApp.router(
      routerConfig: ref.watch(goRouterProvider),
      onGenerateTitle: (context) {
        final l10n = AppLocalizations.of(context);
        return '${l10n.appTitle} ${l10n.brandSubtitle}';
      },
      debugShowCheckedModeBanner: false,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      // The design and brightness chosen in the theme menu (palette icon).
      theme: AppTheme.light(look.style),
      darkTheme: AppTheme.dark(look.style),
      themeMode: look.mode,
      // Apply the operator's text-size choice on top of the OS setting so the
      // whole app scales consistently for on-site readability.
      builder: (context, child) {
        final media = MediaQuery.of(context);
        // At "normal" respect the OS accessibility scale; once the operator
        // picks a larger app size, apply it explicitly.
        return MediaQuery(
          data: media.copyWith(
            textScaler: textScale == 1.0
                ? media.textScaler
                : TextScaler.linear(textScale),
          ),
          // Every text on screen — names, codes, labels — can be selected
          // and copied, so a JAN or 品番 never has to be typed out again.
          // Scanning is unaffected: the hardware scanner and shortcuts
          // listen on HardwareKeyboard, not on focus.
          // Never laid out smaller than a small phone: see [MinimumLayoutSize].
          child: MinimumLayoutSize(child: SelectableApp(child: child ?? const SizedBox.shrink())),
        );
      },
    );
  }
}

/// The name with its subtitle: "Chongko" over a small, spaced "WMS".
class BrandWordmark extends StatelessWidget {
  const BrandWordmark({super.key, this.titleStyle, this.crossAxisAlignment = CrossAxisAlignment.start});

  final TextStyle? titleStyle;
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: crossAxisAlignment,
      children: [
        Text(l10n.appTitle, style: titleStyle ?? theme.textTheme.titleMedium),
        Text(
          l10n.brandSubtitle,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            letterSpacing: 2.4,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

/// Chongko's mark: a rounded tile in the accent (black on light, near-white
/// on dark — Astryx Neutral) with a "C" holding a parcel — the same drawing
/// as the app icon.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 56});

  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: scheme.primary,
        borderRadius: BorderRadius.circular(size * 0.22),
      ),
      child: CustomPaint(painter: _ChongkoGlyph(scheme.onPrimary)),
    );
  }
}

class _ChongkoGlyph extends CustomPainter {
  const _ChongkoGlyph(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final c = Offset(size.width / 2, size.height / 2);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.10
      ..strokeCap = StrokeCap.round;
    // The "C": open on the right, between 45° and 315°.
    canvas.drawArc(Rect.fromCircle(center: c, radius: s * 0.25), math.pi / 4, math.pi * 1.5, false, stroke);
    // The parcel it holds.
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromCenter(center: c, width: s * 0.15, height: s * 0.15), Radius.circular(s * 0.025)),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_ChongkoGlyph old) => old.color != color;
}
