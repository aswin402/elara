import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../shared/models/user_preferences.dart';
import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_style_tokens.dart';
import 'app_typography.dart';

/// Builds ELARA's Organic Minimalist Material 3 Light and Dark themes,
/// dynamically customized by palette, card style, corner geometry, typography,
/// highlight style, and navigation bar presets.
abstract final class AppTheme {
  static final ThemeData light = build(brightness: Brightness.light);

  static final ThemeData dark = build(brightness: Brightness.dark);

  static ThemeData build({
    required Brightness brightness,
    ColorPalettePreset colorPalette = ColorPalettePreset.slateEditorial,
    CardStylePreset cardStyle = CardStylePreset.tonal,
    CornerStylePreset cornerStyle = CornerStylePreset.balanced,
    TypographyStylePreset typographyStyle =
        TypographyStylePreset.editorialSerif,
    IconPackPreset iconPack = IconPackPreset.hugeRounded,
    IconMotionPreset iconMotion = IconMotionPreset.morph,
    HighlightStylePreset highlightStyle = HighlightStylePreset.underline,
    NavBarStylePreset navBarStyle = NavBarStylePreset.frostedGlass,
  }) {
    final isDark = brightness == Brightness.dark;
    final colors = ElaraColors.forPalette(colorPalette, brightness);
    final styles = ElaraStyleTokens.fromPreferences(
      cardStyle: cardStyle,
      cornerStyle: cornerStyle,
      typographyStyle: typographyStyle,
      iconPack: iconPack,
      iconMotion: iconMotion,
      highlightStyle: highlightStyle,
      navBarStyle: navBarStyle,
    );
    final textTheme = AppTypography.buildTextTheme(
      colors,
      preset: typographyStyle,
    );
    final onHighContrastAccent =
        isDark ? AppColors.darkBackground : Colors.white;

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: colors.primary,
      onPrimary: colors.onPrimary,
      primaryContainer: colors.surfaceMid,
      onPrimaryContainer: colors.textPrimary,
      secondary: colors.accent,
      onSecondary: onHighContrastAccent,
      secondaryContainer: colors.accentSoft,
      onSecondaryContainer: colors.onAccentSoft,
      tertiary: colors.warning,
      onTertiary: onHighContrastAccent,
      tertiaryContainer: colors.warningSoft,
      onTertiaryContainer: colors.textPrimary,
      error: colors.error,
      onError: onHighContrastAccent,
      errorContainer: colors.errorSoft,
      onErrorContainer: colors.error,
      surface: colors.card,
      onSurface: colors.textPrimary,
      surfaceContainerLowest: colors.card,
      surfaceContainerLow: colors.surfaceLow,
      surfaceContainer: colors.surfaceMid,
      surfaceContainerHigh: colors.surfaceHigh,
      surfaceContainerHighest: colors.surfaceHigh,
      onSurfaceVariant: colors.textSecondary,
      outline: colors.outline,
      outlineVariant: colors.ghostBorder,
      shadow: colors.textPrimary.withValues(alpha: isDark ? 0.25 : 0.04),
      scrim: Colors.black45,
      inverseSurface: colors.textPrimary,
      onInverseSurface: colors.background,
      inversePrimary: colors.accent,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colors.background,
      textTheme: textTheme,
      fontFamily: AppTypography.bodyFamilyFor(typographyStyle),
      extensions: [colors, styles],
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: colors.background,
        foregroundColor: colors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.headlineMedium,
        systemOverlayStyle: isDark
            ? SystemUiOverlayStyle.light.copyWith(
                statusBarColor: Colors.transparent,
                systemNavigationBarColor: colors.background,
              )
            : SystemUiOverlayStyle.dark.copyWith(
                statusBarColor: Colors.transparent,
                systemNavigationBarColor: colors.background,
              ),
      ),
      cardTheme: CardThemeData(
        color: colors.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(styles.radiusLg),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colors.surfaceMid,
        thickness: 1,
        space: 1,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colors.primary,
          foregroundColor: colors.onPrimary,
          minimumSize: const Size(
            AppSpacing.minTouchTarget,
            AppSpacing.primaryButtonHeight,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(styles.buttonRadius),
          ),
          textStyle: textTheme.labelLarge,
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.textPrimary,
          backgroundColor: colors.surfaceLow,
          minimumSize: const Size(
            AppSpacing.minTouchTarget,
            AppSpacing.minTouchTarget,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
          side: cardStyle == CardStylePreset.outlined
              ? BorderSide(color: colors.ghostBorder, width: 1.1)
              : BorderSide.none,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(styles.buttonRadius),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colors.accent,
          minimumSize: const Size(
            AppSpacing.minTouchTarget,
            AppSpacing.minTouchTarget,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(styles.buttonRadius),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(
            AppSpacing.minTouchTarget,
            AppSpacing.minTouchTarget,
          ),
          foregroundColor: colors.textSecondary,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surfaceLow,
        hintStyle: textTheme.bodyMedium?.copyWith(color: colors.outline),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(styles.radiusLg),
          borderSide: cardStyle == CardStylePreset.outlined
              ? BorderSide(color: colors.ghostBorder)
              : BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(styles.radiusLg),
          borderSide: cardStyle == CardStylePreset.outlined
              ? BorderSide(color: colors.ghostBorder)
              : BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(styles.radiusLg),
          borderSide: BorderSide(
            color: colors.accent.withValues(alpha: 0.45),
            width: 1.5,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colors.card,
        selectedColor: colors.accentSoft,
        side: cardStyle == CardStylePreset.outlined
            ? BorderSide(color: colors.ghostBorder)
            : BorderSide.none,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(styles.buttonRadius),
        ),
        labelStyle: textTheme.bodySmall?.copyWith(
          color: colors.textPrimary,
          fontWeight: FontWeight.w500,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colors.textPrimary,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: colors.background,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(styles.radiusMd),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(styles.radiusXl),
          ),
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }
}
