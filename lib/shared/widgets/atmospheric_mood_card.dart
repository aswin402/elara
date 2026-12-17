import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_style_tokens.dart';
import '../../app/theme/app_typography.dart';
import '../../core/widgets/elara_icons.dart';
import '../../core/widgets/elara_widgets.dart';
import '../models/user_preferences.dart';

/// Offline atmospheric context card inspired by the "Visual Context" gallery
/// plate in the Lexical Curator design system.
///
/// Always expands to fill its parent's full width responsively across phones,
/// tablets, and desktop panes, and renders any of the 6 customizable
/// [VisualPlateVariant] styles 100% offline using theme-aware
/// [ElaraMoodPalette] and [ElaraStyleTokens].
class AtmosphericMoodCard extends StatelessWidget {
  const AtmosphericMoodCard({
    super.key,
    required this.eyebrow,
    required this.caption,
    this.actionLabel,
    this.onAction,
    this.seedKey = '',
    this.variant = VisualPlateVariant.mistyValley,
    this.minHeight,
  });

  final String eyebrow;
  final String caption;
  final String? actionLabel;
  final VoidCallback? onAction;
  final String seedKey;
  final VisualPlateVariant variant;

  /// Optional explicit minimum height override. When `null`, height scales
  /// responsively from the available width.
  final double? minHeight;

  static int deterministicSeed(String input) {
    var hash = 0x811C9DC5;
    for (var i = 0; i < input.length; i++) {
      hash ^= input.codeUnitAt(i);
      hash = (hash * 0x01000193) & 0x7FFFFFFF;
    }
    return hash;
  }

  static CustomPainter? painterFor({
    required VisualPlateVariant variant,
    required int seed,
    required ElaraMoodPalette palette,
  }) {
    return switch (variant) {
      VisualPlateVariant.mistyValley =>
        _MistyValleyPainter(seed: seed, palette: palette),
      VisualPlateVariant.coastalHorizon =>
        _CoastalHorizonPainter(seed: seed, palette: palette),
      VisualPlateVariant.rollingDunes =>
        _RollingDunesPainter(seed: seed, palette: palette),
      VisualPlateVariant.botanicalMist =>
        _BotanicalMistPainter(seed: seed, palette: palette),
      VisualPlateVariant.geometricZen =>
        _GeometricZenPainter(seed: seed, palette: palette),
      VisualPlateVariant.compactNone => null,
    };
  }

  static double _responsiveHeight(double availableWidth) {
    if (availableWidth < 380) return 208;
    if (availableWidth < 600) {
      return (availableWidth * 0.56).clamp(216.0, 256.0);
    }
    return (availableWidth * 0.34).clamp(236.0, 296.0);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;
    final styles = context.elaraStyles;
    final mood = colors.mood;
    final seed = deterministicSeed(seedKey);

    if (variant == VisualPlateVariant.compactNone) {
      return SizedBox(
        width: double.infinity,
        child: ElaraCard(
          tier: ElaraSurfaceTier.low,
          padding: const EdgeInsets.all(AppSpacing.cardPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                eyebrow.toUpperCase(),
                style: context.textTheme.labelSmall?.copyWith(
                  fontSize: 10.5,
                  letterSpacing: 1.8,
                  color: colors.outline,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                caption,
                style: AppTypography.exampleQuote(
                  colors,
                  preset: styles.typographyStyle,
                ).copyWith(
                  fontSize: 19,
                  color: colors.textPrimary,
                  height: 1.38,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: AppSpacing.md),
                ElaraPrimaryButton(
                  label: actionLabel!,
                  elaraIcon: ElaraIconId.arrowForward,
                  onPressed: onAction,
                ),
              ],
            ],
          ),
        ),
      );
    }

    final painter = painterFor(
      variant: variant,
      seed: seed,
      palette: mood,
    )!;

    return SizedBox(
      width: double.infinity,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth.isFinite
              ? constraints.maxWidth
              : MediaQuery.sizeOf(context).width;
          final resolvedHeight = minHeight ?? _responsiveHeight(width);
          final captionFontSize = width >= 600 ? 22.0 : 19.0;
          final cardRadius = BorderRadius.circular(styles.radiusLg);
          final actionRadius = BorderRadius.circular(styles.buttonRadius);

          return ClipRRect(
            borderRadius: cardRadius,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: double.infinity,
                minHeight: resolvedHeight,
              ),
              child: IntrinsicHeight(
                child: Stack(
                  fit: StackFit.passthrough,
                  children: [
                    Positioned.fill(
                      child: RepaintBoundary(
                        child: CustomPaint(painter: painter),
                      ),
                    ),
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: const [0.0, 0.42, 1.0],
                            colors: [
                              mood.scrimBase.withValues(alpha: 0.0),
                              mood.scrimBase.withValues(alpha: 0.18),
                              mood.scrimBase.withValues(alpha: 0.82),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.cardPadding),
                      child: SizedBox(
                        width: double.infinity,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              eyebrow.toUpperCase(),
                              style: context.textTheme.labelSmall?.copyWith(
                                fontSize: 10.5,
                                letterSpacing: 1.8,
                                color: mood.foreground.withValues(alpha: 0.82),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              caption,
                              style: AppTypography.exampleQuote(
                                colors,
                                preset: styles.typographyStyle,
                              ).copyWith(
                                fontSize: captionFontSize,
                                height: 1.35,
                                color: mood.foreground,
                              ),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (actionLabel != null && onAction != null) ...[
                              const SizedBox(height: AppSpacing.md),
                              Semantics(
                                container: true,
                                button: true,
                                label: actionLabel,
                                excludeSemantics: true,
                                child: Material(
                                  color:
                                      mood.foreground.withValues(alpha: 0.16),
                                  borderRadius: actionRadius,
                                  clipBehavior: Clip.antiAlias,
                                  child: InkWell(
                                    onTap: onAction,
                                    borderRadius: actionRadius,
                                    child: Container(
                                      constraints: const BoxConstraints(
                                        minHeight: AppSpacing.minTouchTarget,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 18,
                                        vertical: 10,
                                      ),
                                      decoration: BoxDecoration(
                                        borderRadius: actionRadius,
                                        border: Border.all(
                                          color: mood.foreground
                                              .withValues(alpha: 0.28),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Flexible(
                                            child: Text(
                                              actionLabel!,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: context
                                                  .textTheme.labelLarge
                                                  ?.copyWith(
                                                fontSize: 13.5,
                                                color: mood.foreground,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          ElaraIcon(
                                            ElaraIconId.arrowForward,
                                            size: 16,
                                            color: mood.foreground,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Miniature live artwork preview used in Settings to pick a
/// [VisualPlateVariant] tinted with the active theme palette.
class VisualPlatePreview extends StatelessWidget {
  const VisualPlatePreview({
    super.key,
    required this.variant,
    this.width = 116,
    this.height = 76,
    this.borderRadius,
  });

  final VisualPlateVariant variant;
  final double width;
  final double height;
  final double? borderRadius;

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;
    final styles = context.elaraStyles;
    final radius = BorderRadius.circular(borderRadius ?? styles.radiusSm);

    if (variant == VisualPlateVariant.compactNone) {
      return ClipRRect(
        borderRadius: radius,
        child: Container(
          width: width,
          height: height,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: colors.surfaceLow,
            borderRadius: radius,
            border: Border.all(color: colors.ghostBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Container(
                width: 34,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.outline.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 6),
              Container(
                width: 68,
                height: 7,
                decoration: BoxDecoration(
                  color: colors.textPrimary.withValues(alpha: 0.72),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: 46,
                height: 12,
                decoration: BoxDecoration(
                  color: colors.accentSoft,
                  borderRadius: BorderRadius.circular(styles.buttonRadius),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final painter = AtmosphericMoodCard.painterFor(
      variant: variant,
      seed: AtmosphericMoodCard.deterministicSeed(variant.name),
      palette: colors.mood,
    )!;

    return ClipRRect(
      borderRadius: radius,
      child: SizedBox(
        width: width,
        height: height,
        child: RepaintBoundary(
          child: CustomPaint(painter: painter),
        ),
      ),
    );
  }
}

/// 1. Misty Valley — overcast alpine gorge with soft valley mist and river.
class _MistyValleyPainter extends CustomPainter {
  const _MistyValleyPainter({required this.seed, required this.palette});

  final int seed;
  final ElaraMoodPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Rect.fromLTWH(0, 0, w, h);

    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            palette.skyTop,
            palette.skyMid,
            palette.skyLow,
            palette.skyDeep,
          ],
        ).createShader(rect),
    );

    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, -0.35),
          radius: 0.85,
          colors: [
            palette.glow.withValues(alpha: 0.65),
            palette.glowFade.withValues(alpha: 0.18),
            Colors.transparent,
          ],
        ).createShader(rect),
    );

    final shift = (seed % 5) * 0.03;

    final farRidge = Path()
      ..moveTo(0, h * (0.42 + shift))
      ..quadraticBezierTo(w * 0.28, h * 0.24, w * 0.50, h * 0.48)
      ..quadraticBezierTo(w * 0.74, h * 0.22, w, h * (0.40 - shift))
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(farRidge, Paint()..color = palette.farRidge);

    final leftSlope = Path()
      ..moveTo(0, h * 0.10)
      ..quadraticBezierTo(w * 0.25, h * 0.34, w * 0.44, h * 0.74)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(leftSlope, Paint()..color = palette.midLeft);

    final rightSlope = Path()
      ..moveTo(w, h * 0.14)
      ..quadraticBezierTo(w * 0.74, h * 0.36, w * 0.56, h * 0.74)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(rightSlope, Paint()..color = palette.midRight);

    final mistRect = Rect.fromLTWH(0, h * 0.32, w, h * 0.42);
    canvas.drawRect(
      mistRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            palette.mist.withValues(alpha: 0.28),
            Colors.transparent,
          ],
        ).createShader(mistRect),
    );

    final leftFg = Path()
      ..moveTo(0, h * 0.34)
      ..quadraticBezierTo(w * 0.18, h * 0.58, w * 0.36, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(leftFg, Paint()..color = palette.fgLeft);

    final rightFg = Path()
      ..moveTo(w, h * 0.30)
      ..quadraticBezierTo(w * 0.80, h * 0.56, w * 0.62, h)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(rightFg, Paint()..color = palette.fgRight);

    final river = Path()
      ..moveTo(w * 0.50, h * 0.56)
      ..quadraticBezierTo(w * 0.46, h * 0.68, w * 0.52, h * 0.80)
      ..quadraticBezierTo(w * 0.56, h * 0.90, w * 0.47, h);
    canvas.drawPath(
      river,
      Paint()
        ..color = palette.river.withValues(alpha: 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _MistyValleyPainter oldDelegate) =>
      oldDelegate.seed != seed || oldDelegate.palette != palette;
}

/// 2. Coastal Mist — tranquil misty horizon, distant headland, and calm sea.
class _CoastalHorizonPainter extends CustomPainter {
  const _CoastalHorizonPainter({required this.seed, required this.palette});

  final int seed;
  final ElaraMoodPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Rect.fromLTWH(0, 0, w, h);
    final horizonY = h * 0.50;
    final sunX = w * (0.64 + ((seed % 5) - 2) * 0.04);

    // Sky above horizon
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, horizonY + 4),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [palette.skyTop, palette.skyMid, palette.mist],
        ).createShader(Rect.fromLTWH(0, 0, w, horizonY + 4)),
    );

    // Soft foggy sun halo
    canvas.drawCircle(
      Offset(sunX, horizonY * 0.62),
      h * 0.28,
      Paint()
        ..shader = RadialGradient(
          colors: [
            palette.glow.withValues(alpha: 0.72),
            palette.glowFade.withValues(alpha: 0.16),
            Colors.transparent,
          ],
        ).createShader(
          Rect.fromCircle(
            center: Offset(sunX, horizonY * 0.62),
            radius: h * 0.28,
          ),
        ),
    );
    canvas.drawCircle(
      Offset(sunX, horizonY * 0.62),
      math.min(w, h) * 0.075,
      Paint()..color = palette.glow.withValues(alpha: 0.62),
    );

    // Distant rocky headland silhouette
    final headland = Path()
      ..moveTo(0, horizonY)
      ..quadraticBezierTo(w * 0.14, horizonY - h * 0.15, w * 0.34, horizonY - h * 0.07)
      ..quadraticBezierTo(w * 0.48, horizonY - h * 0.02, w * 0.56, horizonY)
      ..close();
    canvas.drawPath(
      headland,
      Paint()..color = palette.farRidge.withValues(alpha: 0.78),
    );

    // Quiet ocean expanse
    final seaRect = Rect.fromLTWH(0, horizonY, w, h - horizonY);
    canvas.drawRect(
      seaRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [palette.skyLow, palette.midRight, palette.fgRight],
        ).createShader(seaRect),
    );

    // Horizon mist band
    final fogBand = Rect.fromLTWH(0, horizonY - h * 0.07, w, h * 0.16);
    canvas.drawRect(
      fogBand,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            palette.mist.withValues(alpha: 0.34),
            Colors.transparent,
          ],
        ).createShader(fogBand),
    );

    // Shimmering water reflection bands beneath the sun
    final shimmerPaint = Paint()
      ..color = palette.river.withValues(alpha: 0.24)
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    for (var i = 0; i < 6; i++) {
      final t = (i + 1) / 7.0;
      final y = horizonY + (h - horizonY) * (t * 0.78);
      final halfSpan = w * (0.04 + t * 0.14);
      shimmerPaint.strokeWidth = 1.2 + (1 - t) * 1.4;
      canvas.drawLine(
        Offset(sunX - halfSpan, y),
        Offset(sunX + halfSpan, y),
        shimmerPaint,
      );
    }

    // Subtle dark shoreline foreground edge
    final shore = Path()
      ..moveTo(0, h * 0.84)
      ..quadraticBezierTo(w * 0.45, h * 0.78, w, h * 0.88)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(shore, Paint()..color = palette.fgLeft.withValues(alpha: 0.55));
    // Ensure full coverage
    canvas.drawRect(rect, Paint()..color = Colors.transparent);
  }

  @override
  bool shouldRepaint(covariant _CoastalHorizonPainter oldDelegate) =>
      oldDelegate.seed != seed || oldDelegate.palette != palette;
}

/// 3. Quiet Dunes — sweeping layered desert ridges with luminous crests.
class _RollingDunesPainter extends CustomPainter {
  const _RollingDunesPainter({required this.seed, required this.palette});

  final int seed;
  final ElaraMoodPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Rect.fromLTWH(0, 0, w, h);
    final phase = ((seed % 7) - 3) * 0.025;

    // Warm diagonal atmospheric sky
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [palette.skyTop, palette.skyMid, palette.skyLow],
        ).createShader(rect),
    );

    // Soft oblique sunlight wash
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0.65, -0.55),
          radius: 1.05,
          colors: [
            palette.glow.withValues(alpha: 0.56),
            palette.glowFade.withValues(alpha: 0.12),
            Colors.transparent,
          ],
        ).createShader(rect),
    );

    void drawDune({
      required double startY,
      required double ctrl1X,
      required double ctrl1Y,
      required double midX,
      required double midY,
      required double ctrl2X,
      required double ctrl2Y,
      required double endY,
      required Color fill,
      required Color crest,
    }) {
      final path = Path()
        ..moveTo(0, h * startY)
        ..quadraticBezierTo(w * ctrl1X, h * ctrl1Y, w * midX, h * midY)
        ..quadraticBezierTo(w * ctrl2X, h * ctrl2Y, w, h * endY)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close();
      canvas.drawPath(path, Paint()..color = fill);

      final crestPath = Path()
        ..moveTo(0, h * startY)
        ..quadraticBezierTo(w * ctrl1X, h * ctrl1Y, w * midX, h * midY)
        ..quadraticBezierTo(w * ctrl2X, h * ctrl2Y, w, h * endY);
      canvas.drawPath(
        crestPath,
        Paint()
          ..color = crest
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }

    drawDune(
      startY: 0.44 + phase,
      ctrl1X: 0.26,
      ctrl1Y: 0.28,
      midX: 0.56,
      midY: 0.40,
      ctrl2X: 0.80,
      ctrl2Y: 0.50,
      endY: 0.34 - phase,
      fill: palette.farRidge,
      crest: palette.glow.withValues(alpha: 0.28),
    );

    drawDune(
      startY: 0.58 - phase,
      ctrl1X: 0.22,
      ctrl1Y: 0.70,
      midX: 0.50,
      midY: 0.54,
      ctrl2X: 0.78,
      ctrl2Y: 0.36,
      endY: 0.50 + phase,
      fill: palette.midLeft,
      crest: palette.mist.withValues(alpha: 0.22),
    );

    drawDune(
      startY: 0.72,
      ctrl1X: 0.32,
      ctrl1Y: 0.52,
      midX: 0.66,
      midY: 0.70,
      ctrl2X: 0.86,
      ctrl2Y: 0.80,
      endY: 0.66,
      fill: palette.fgLeft,
      crest: palette.river.withValues(alpha: 0.16),
    );
  }

  @override
  bool shouldRepaint(covariant _RollingDunesPainter oldDelegate) =>
      oldDelegate.seed != seed || oldDelegate.palette != palette;
}

/// 4. Botanical Mist — layered translucent olive/eucalyptus fronds in soft fog.
class _BotanicalMistPainter extends CustomPainter {
  const _BotanicalMistPainter({required this.seed, required this.palette});

  final int seed;
  final ElaraMoodPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Rect.fromLTWH(0, 0, w, h);

    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            palette.skyTop,
            palette.skyMid,
            palette.midLeft,
            palette.fgRight,
          ],
        ).createShader(rect),
    );

    // Diagonal light beam
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.55, -0.55),
          radius: 1.1,
          colors: [
            palette.glow.withValues(alpha: 0.44),
            Colors.transparent,
          ],
        ).createShader(rect),
    );

    final tilt = ((seed % 5) - 2) * 0.04;

    void drawLeaf(Offset anchor, double angle, double len, double wid, Color col) {
      canvas.save();
      canvas.translate(anchor.dx, anchor.dy);
      canvas.rotate(angle);
      final leaf = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(len * 0.45, -wid, len, 0)
        ..quadraticBezierTo(len * 0.45, wid, 0, 0)
        ..close();
      canvas.drawPath(leaf, Paint()..color = col);
      canvas.restore();
    }

    // Back translucent branch sweeping in from top-right
    final backStem = Path()
      ..moveTo(w * 0.96, h * 0.02)
      ..quadraticBezierTo(w * 0.76, h * 0.34, w * 0.56, h * 0.72);
    canvas.drawPath(
      backStem,
      Paint()
        ..color = palette.mist.withValues(alpha: 0.24)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round,
    );

    final backColor = palette.farRidge.withValues(alpha: 0.55);
    for (var i = 0; i < 6; i++) {
      final t = 0.14 + i * 0.13;
      final px = w * (0.94 - t * 0.38);
      final py = h * (0.06 + t * 0.64);
      final scale = math.min(w, h) * (0.16 + (1 - t) * 0.06);
      drawLeaf(
        Offset(px, py),
        -2.55 + tilt - i * 0.06,
        scale,
        scale * 0.34,
        backColor,
      );
      drawLeaf(
        Offset(px, py),
        0.55 + tilt + i * 0.05,
        scale * 0.92,
        scale * 0.32,
        backColor,
      );
    }

    // Foreground crisp botanical silhouette on right edge
    final frontStem = Path()
      ..moveTo(w * 0.88, h * 1.02)
      ..quadraticBezierTo(w * 0.84, h * 0.56, w * 0.72, h * 0.16);
    canvas.drawPath(
      frontStem,
      Paint()
        ..color = palette.river.withValues(alpha: 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round,
    );

    final frontColor = palette.fgLeft.withValues(alpha: 0.68);
    for (var i = 0; i < 5; i++) {
      final t = 0.16 + i * 0.17;
      final px = w * (0.87 - t * 0.14);
      final py = h * (0.96 - t * 0.78);
      final scale = math.min(w, h) * (0.20 - t * 0.04);
      drawLeaf(
        Offset(px, py),
        -2.35 + tilt,
        scale,
        scale * 0.36,
        frontColor,
      );
      drawLeaf(
        Offset(px, py),
        -0.75 + tilt,
        scale * 0.95,
        scale * 0.34,
        frontColor,
      );
    }

    // Soft mist veil along bottom
    canvas.drawRect(
      Rect.fromLTWH(0, h * 0.45, w, h * 0.55),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            palette.skyDeep.withValues(alpha: 0.52),
          ],
        ).createShader(Rect.fromLTWH(0, h * 0.45, w, h * 0.55)),
    );
  }

  @override
  bool shouldRepaint(covariant _BotanicalMistPainter oldDelegate) =>
      oldDelegate.seed != seed || oldDelegate.palette != palette;
}

/// 5. Editorial Arcs — architectural concentric curves and luminous orb.
class _GeometricZenPainter extends CustomPainter {
  const _GeometricZenPainter({required this.seed, required this.palette});

  final int seed;
  final ElaraMoodPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Rect.fromLTWH(0, 0, w, h);
    final shiftX = ((seed % 5) - 2) * w * 0.03;

    // Deep tonal slate canvas
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [palette.skyMid, palette.midLeft, palette.fgRight],
        ).createShader(rect),
    );

    final center = Offset(w * 0.76 + shiftX, h * 0.30);
    final baseR = math.min(w, h) * 0.24;

    // Luminous orb glow
    canvas.drawCircle(
      center,
      baseR * 2.1,
      Paint()
        ..shader = RadialGradient(
          colors: [
            palette.glow.withValues(alpha: 0.42),
            palette.glowFade.withValues(alpha: 0.12),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: center, radius: baseR * 2.1)),
    );

    // Translucent layered geometric discs
    canvas.drawCircle(
      Offset(w * 0.84 + shiftX, h * 0.48),
      baseR * 1.95,
      Paint()..color = palette.farRidge.withValues(alpha: 0.34),
    );
    canvas.drawCircle(
      center,
      baseR * 0.92,
      Paint()..color = palette.glow.withValues(alpha: 0.26),
    );

    // Crisp editorial concentric hairline rings
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    for (var i = 1; i <= 4; i++) {
      ringPaint.color = palette.mist.withValues(alpha: 0.24 - i * 0.04);
      canvas.drawCircle(center, baseR * (0.92 + i * 0.62), ringPaint);
    }

    // Architectural oblique grid rule
    canvas.drawLine(
      Offset(w * 0.12, 0),
      Offset(w * 0.46, h),
      Paint()
        ..color = palette.river.withValues(alpha: 0.14)
        ..strokeWidth = 1.0,
    );
  }

  @override
  bool shouldRepaint(covariant _GeometricZenPainter oldDelegate) =>
      oldDelegate.seed != seed || oldDelegate.palette != palette;
}
