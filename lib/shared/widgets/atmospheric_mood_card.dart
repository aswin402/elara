import 'package:flutter/material.dart';

import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';

/// Offline monochrome atmospheric landscape card inspired by the "Visual Context"
/// gallery plate in the Lexical Curator design system.
class AtmosphericMoodCard extends StatelessWidget {
  const AtmosphericMoodCard({
    super.key,
    required this.eyebrow,
    required this.caption,
    this.actionLabel,
    this.onAction,
    this.seed = 0,
    this.height = 228,
  });

  final String eyebrow;
  final String caption;
  final String? actionLabel;
  final VoidCallback? onAction;
  final int seed;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(
              painter: _MistyValleyPainter(seed: seed),
            ),
            // Soft cinematic bottom scrim
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.0, 0.45, 1.0],
                  colors: [
                    Color(0x000C0F0E),
                    Color(0x280C0F0E),
                    Color(0xCC0C0F0E),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    eyebrow.toUpperCase(),
                    style: const TextStyle(
                      fontFamily: AppTypography.sansFamily,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.8,
                      color: Color(0xCCFFFFFF),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    caption,
                    style: const TextStyle(
                      fontFamily: AppTypography.serifFamily,
                      fontSize: 19,
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.w400,
                      height: 1.35,
                      color: Colors.white,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (actionLabel != null && onAction != null) ...[
                    const SizedBox(height: 16),
                    Semantics(
                      container: true,
                      button: true,
                      label: actionLabel,
                      excludeSemantics: true,
                      child: Material(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusPill),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: onAction,
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusPill),
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 42),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusPill,
                              ),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.28),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  actionLabel!,
                                  style: const TextStyle(
                                    fontFamily: AppTypography.sansFamily,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                const Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 16,
                                  color: Colors.white,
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
    );
  }
}

/// Renders a calm, monochrome misty valley artwork 100% offline.
class _MistyValleyPainter extends CustomPainter {
  const _MistyValleyPainter({required this.seed});

  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Overcast pale mist sky gradient
    final skyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFB5BCBA),
          Color(0xFF8B9492),
          Color(0xFF474E4D),
          Color(0xFF1A1E1D),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), skyPaint);

    // 2. Soft sunlit mist glow in center valley
    final glowPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0, -0.35),
        radius: 0.85,
        colors: [
          const Color(0xFFE7ECEA).withValues(alpha: 0.65),
          const Color(0xFFB7C0BD).withValues(alpha: 0.18),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), glowPaint);

    final shift = (seed % 5) * 0.03;

    // 3. Far hazy ridge
    final farRidge = Path()
      ..moveTo(0, h * (0.42 + shift))
      ..quadraticBezierTo(w * 0.28, h * 0.24, w * 0.50, h * 0.48)
      ..quadraticBezierTo(w * 0.74, h * 0.22, w, h * (0.40 - shift))
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(farRidge, Paint()..color = const Color(0xFF636B69));

    // 4. Mid misty gorge slopes (framing a calm central valley)
    final leftSlope = Path()
      ..moveTo(0, h * 0.10)
      ..quadraticBezierTo(w * 0.25, h * 0.34, w * 0.44, h * 0.74)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(leftSlope, Paint()..color = const Color(0xFF343A38));

    final rightSlope = Path()
      ..moveTo(w, h * 0.14)
      ..quadraticBezierTo(w * 0.74, h * 0.36, w * 0.56, h * 0.74)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(rightSlope, Paint()..color = const Color(0xFF2D3331));

    // 5. Soft horizontal mist veil across the valley floor
    final mistPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.transparent,
          const Color(0xFFDDE3E0).withValues(alpha: 0.28),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, h * 0.32, w, h * 0.42));
    canvas.drawRect(Rect.fromLTWH(0, h * 0.32, w, h * 0.42), mistPaint);

    // 6. Dark foreground ridges on left and right edges
    final leftFg = Path()
      ..moveTo(0, h * 0.34)
      ..quadraticBezierTo(w * 0.18, h * 0.58, w * 0.36, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(leftFg, Paint()..color = const Color(0xFF181C1B));

    final rightFg = Path()
      ..moveTo(w, h * 0.30)
      ..quadraticBezierTo(w * 0.80, h * 0.56, w * 0.62, h)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(rightFg, Paint()..color = const Color(0xFF141817));

    // 7. Subtle winding river light line through center
    final riverPaint = Paint()
      ..color = const Color(0xFFE5ECE9).withValues(alpha: 0.22)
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
      oldDelegate.seed != seed;
}
