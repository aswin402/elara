import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_style_tokens.dart';
import '../../app/theme/app_typography.dart';
import '../../core/widgets/elara_icons.dart';
import '../../core/widgets/elara_widgets.dart';
import '../models/user_preferences.dart';

/// Maps the canonical base hex tokens authored inside ELARA's bundled
/// `assets/illustrations/*.svg` plates onto the active theme's [ElaraMoodPalette]
/// and accent colors—preserving every fill, stroke, and gradient stop opacity.
@immutable
class ElaraMoodSvgColorMapper extends ColorMapper {
  const ElaraMoodSvgColorMapper({
    required this.mood,
    required this.accent,
    required this.accentSoft,
  });

  factory ElaraMoodSvgColorMapper.fromColors(ElaraColors colors) {
    return ElaraMoodSvgColorMapper(
      mood: colors.mood,
      accent: colors.accent,
      accentSoft: colors.accentSoft,
    );
  }

  final ElaraMoodPalette mood;
  final Color accent;
  final Color accentSoft;

  static int _rgb(Color c) => c.toARGB32() & 0x00FFFFFF;

  static final int _srcSkyTop = _rgb(AppColors.moodLightSkyTop);
  static final int _srcSkyMid = _rgb(AppColors.moodLightSkyMid);
  static final int _srcSkyLow = _rgb(AppColors.moodLightSkyLow);
  static final int _srcSkyDeep = _rgb(AppColors.moodLightSkyDeep);
  static final int _srcGlow = _rgb(AppColors.moodLightGlow);
  static final int _srcGlowFade = _rgb(AppColors.moodLightGlowFade);
  static final int _srcFarRidge = _rgb(AppColors.moodLightFarRidge);
  static final int _srcMidLeft = _rgb(AppColors.moodLightMidLeft);
  static final int _srcMidRight = _rgb(AppColors.moodLightMidRight);
  static final int _srcMist = _rgb(AppColors.moodLightMist);
  static final int _srcFgLeft = _rgb(AppColors.moodLightFgLeft);
  static final int _srcFgRight = _rgb(AppColors.moodLightFgRight);
  static final int _srcRiver = _rgb(AppColors.moodLightRiver);
  static final int _srcAccent = _rgb(AppColors.lightAccent);
  static final int _srcAccentSoft = _rgb(AppColors.lightAccentSoft);

  @override
  Color substitute(
    String? id,
    String elementName,
    String attributeName,
    Color color,
  ) {
    final rgb = _rgb(color);
    Color? target;

    if (rgb == _srcSkyTop) {
      target = mood.skyTop;
    } else if (rgb == _srcSkyMid) {
      target = mood.skyMid;
    } else if (rgb == _srcSkyLow) {
      target = mood.skyLow;
    } else if (rgb == _srcSkyDeep) {
      target = mood.skyDeep;
    } else if (rgb == _srcGlow) {
      target = mood.glow;
    } else if (rgb == _srcGlowFade) {
      target = mood.glowFade;
    } else if (rgb == _srcFarRidge) {
      target = mood.farRidge;
    } else if (rgb == _srcMidLeft) {
      target = mood.midLeft;
    } else if (rgb == _srcMidRight) {
      target = mood.midRight;
    } else if (rgb == _srcMist) {
      target = mood.mist;
    } else if (rgb == _srcFgLeft) {
      target = mood.fgLeft;
    } else if (rgb == _srcFgRight) {
      target = mood.fgRight;
    } else if (rgb == _srcRiver) {
      target = mood.river;
    } else if (rgb == _srcAccent) {
      target = accent;
    } else if (rgb == _srcAccentSoft) {
      target = accentSoft;
    }

    if (target == null) return color;
    return target.withValues(alpha: color.a);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ElaraMoodSvgColorMapper &&
        other.mood == mood &&
        other.accent == accent &&
        other.accentSoft == accentSoft;
  }

  @override
  int get hashCode => Object.hash(mood, accent, accentSoft);
}

/// Offline atmospheric context card inspired by the "Visual Context" gallery
/// plate in the Lexical Curator design system.
///
/// Renders bundled crisp vector `.svg` artwork dynamically recolored to the
/// active Light/Dark theme & Color Palette via [ElaraMoodSvgColorMapper], and
/// expands responsively to full parent width across all screen sizes.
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

  /// Resolves the bundled offline SVG asset path for any illustrated
  /// [VisualPlateVariant], or `null` for [VisualPlateVariant.compactNone].
  static String? assetPathFor(VisualPlateVariant variant) {
    return switch (variant) {
      VisualPlateVariant.mistyValley => 'assets/illustrations/misty_valley.svg',
      VisualPlateVariant.coastalHorizon =>
        'assets/illustrations/coastal_horizon.svg',
      VisualPlateVariant.rollingDunes =>
        'assets/illustrations/rolling_dunes.svg',
      VisualPlateVariant.botanicalMist =>
        'assets/illustrations/botanical_mist.svg',
      VisualPlateVariant.geometricZen =>
        'assets/illustrations/geometric_zen.svg',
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
    final assetPath = assetPathFor(variant);

    if (assetPath == null) {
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

    final colorMapper = ElaraMoodSvgColorMapper.fromColors(colors);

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
                    // Base tonal backdrop while SVG decodes on first frame
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [mood.skyMid, mood.skyDeep],
                          ),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: RepaintBoundary(
                        child: SvgPicture.asset(
                          assetPath,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity,
                          colorMapper: colorMapper,
                        ),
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
                              mood.scrimBase.withValues(alpha: 0.80),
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

/// Miniature live SVG artwork preview used in Settings to pick a
/// [VisualPlateVariant] dynamically recolored to the active theme palette.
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
    final assetPath = AtmosphericMoodCard.assetPathFor(variant);

    if (assetPath == null) {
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

    return ClipRRect(
      borderRadius: radius,
      child: SizedBox(
        width: width,
        height: height,
        child: ColoredBox(
          color: colors.mood.skyMid,
          child: RepaintBoundary(
            child: SvgPicture.asset(
              assetPath,
              fit: BoxFit.cover,
              width: width,
              height: height,
              colorMapper: ElaraMoodSvgColorMapper.fromColors(colors),
            ),
          ),
        ),
      ),
    );
  }
}
