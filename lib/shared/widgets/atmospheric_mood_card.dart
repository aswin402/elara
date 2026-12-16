import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';

/// Offline monochrome atmospheric landscape card inspired by the "Visual Context"
/// gallery plate in the Lexical Curator design system.
///
/// Uses theme-aware [ElaraMoodPalette] tokens, deterministic FNV-1a seeding,
/// [RepaintBoundary] isolation, and flexible minimum height for Dynamic Type.
class AtmosphericMoodCard extends StatelessWidget {
  const AtmosphericMoodCard({
    super.key,
    required this.eyebrow,
    required this.caption,
    this.actionLabel,
    this.onAction,
    this.seedKey = '',
    this.minHeight = 228,
  });

  final String eyebrow;
  final String caption;
  final String? actionLabel;
  final VoidCallback? onAction;
  final String seedKey;
  final double minHeight;

  static int _deterministicSeed(String input) {
    var hash = 0x811C9DC5;
    for (var i = 0; i < input.length; i++) {
      hash ^= input.codeUnitAt(i);
      hash = (hash * 0x01000193) & 0x7FFFFFFF;
    }
    return hash;
  }

  @override
  Widget build(BuildContext context) {
    final mood = context.elaraColors.mood;
    final seed = _deterministicSeed(seedKey);

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: minHeight),
        child: IntrinsicHeight(
          child: Stack(
            fit: StackFit.passthrough,
            children: [
              Positioned.fill(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _MistyValleyPainter(seed: seed, palette: mood),
                  ),
                ),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0.0, 0.45, 1.0],
                      colors: [
                        mood.scrimBase.withValues(alpha: 0.0),
                        mood.scrimBase.withValues(alpha: 0.16),
                        mood.scrimBase.withValues(alpha: 0.80),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.cardPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      eyebrow.toUpperCase(),
                      style: context.textTheme.labelSmall?.copyWith(
                        fontSize: 10.5,
                        letterSpacing: 1.8,
                        color: mood.foreground.withValues(alpha: 0.80),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      caption,
                      style: TextStyle(
                        fontFamily: AppTypography.serifFamily,
                        fontSize: 19,
                        fontStyle: FontStyle.italic,
                        fontWeight: FontWeight.w400,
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
                          color: mood.foreground.withValues(alpha: 0.16),
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusPill),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: onAction,
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusPill),
                            child: Container(
                              constraints: const BoxConstraints(
                                minHeight: AppSpacing.minTouchTarget,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.radiusPill,
                                ),
                                border: Border.all(
                                  color: mood.foreground.withValues(alpha: 0.28),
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
                                      style: context.textTheme.labelLarge
                                          ?.copyWith(
                                        fontSize: 13.5,
                                        color: mood.foreground,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Icon(
                                    Icons.arrow_forward_rounded,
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
            ],
          ),
        ),
      ),
    );
  }
}

/// Renders a calm, monochrome misty valley artwork 100% offline using
/// theme-provided [ElaraMoodPalette] tokens.
class _MistyValleyPainter extends CustomPainter {
  const _MistyValleyPainter({required this.seed, required this.palette});

  final int seed;
  final ElaraMoodPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Rect.fromLTWH(0, 0, w, h);

    // 1. Overcast mist sky gradient
    final skyPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          palette.skyTop,
          palette.skyMid,
          palette.skyLow,
          palette.skyDeep,
        ],
      ).createShader(rect);
    canvas.drawRect(rect, skyPaint);

    // 2. Soft mist glow in center valley
    final glowPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0, -0.35),
        radius: 0.85,
        colors: [
          palette.glow.withValues(alpha: 0.65),
          palette.glowFade.withValues(alpha: 0.18),
          Colors.transparent,
        ],
      ).createShader(rect);
    canvas.drawRect(rect, glowPaint);

    final shift = (seed % 5) * 0.03;

    // 3. Far hazy ridge
    final farRidge = Path()
      ..moveTo(0, h * (0.42 + shift))
      ..quadraticBezierTo(w * 0.28, h * 0.24, w * 0.50, h * 0.48)
      ..quadraticBezierTo(w * 0.74, h * 0.22, w, h * (0.40 - shift))
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(farRidge, Paint()..color = palette.farRidge);

    // 4. Mid misty gorge slopes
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

    // 5. Horizontal mist veil across valley floor
    final mistRect = Rect.fromLTWH(0, h * 0.32, w, h * 0.42);
    final mistPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.transparent,
          palette.mist.withValues(alpha: 0.28),
          Colors.transparent,
        ],
      ).createShader(mistRect);
    canvas.drawRect(mistRect, mistPaint);

    // 6. Dark foreground ridges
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

    // 7. Subtle winding light line through center
    final riverPaint = Paint()
      ..color = palette.river.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final river = Path()
      ..moveTo(w * 0.50, h * 0.56)
      ..quadraticBezierTo(w * 0.46, h * 0.68, w * 0.52, h * 0.80)
      ..quadraticBezierTo(w * 0.56, h * 0.90, w * 0.47, h);
    canvas.drawPath(river, riverPaint);
  }

  @override
  bool shouldRepaint(covariant _MistyValleyPainter oldDelegate) =>
      oldDelegate.seed != seed || oldDelegate.palette != palette;
}
