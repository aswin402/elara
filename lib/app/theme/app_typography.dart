import 'package:flutter/material.dart';

import '../../shared/models/user_preferences.dart';
import 'app_colors.dart';

/// Editorial voice pairing customizable serif and sans-serif typography.
abstract final class AppTypography {
  static const String serifFamily = 'NotoSerif';
  static const String sansFamily = 'Lato';
  static const String ipaFamily = 'NotoSansIPA';

  static String displayFamilyFor(TypographyStylePreset preset) =>
      switch (preset) {
        TypographyStylePreset.editorialSerif => serifFamily,
        TypographyStylePreset.modernSans => sansFamily,
        TypographyStylePreset.classicBook => serifFamily,
      };

  static String headingFamilyFor(TypographyStylePreset preset) =>
      switch (preset) {
        TypographyStylePreset.editorialSerif => sansFamily,
        TypographyStylePreset.modernSans => sansFamily,
        TypographyStylePreset.classicBook => serifFamily,
      };

  static String bodyFamilyFor(TypographyStylePreset preset) => switch (preset) {
        TypographyStylePreset.editorialSerif => sansFamily,
        TypographyStylePreset.modernSans => sansFamily,
        TypographyStylePreset.classicBook => serifFamily,
      };

  static TextTheme buildTextTheme(
    ElaraColors colors, {
    TypographyStylePreset preset = TypographyStylePreset.editorialSerif,
  }) {
    final displayFam = displayFamilyFor(preset);
    final headingFam = headingFamilyFor(preset);
    final bodyFam = bodyFamilyFor(preset);

    return TextTheme(
      displayLarge: TextStyle(
        fontFamily: displayFam,
        fontSize: 48,
        fontWeight: FontWeight.w700,
        height: 1.08,
        letterSpacing: -1.1,
        color: colors.textPrimary,
      ),
      displayMedium: TextStyle(
        fontFamily: displayFam,
        fontSize: 34,
        fontWeight: FontWeight.w700,
        height: 1.16,
        letterSpacing: -0.6,
        color: colors.textPrimary,
      ),
      displaySmall: TextStyle(
        fontFamily: headingFam,
        fontSize: 26,
        fontWeight: FontWeight.w700,
        height: 1.22,
        letterSpacing: -0.5,
        color: colors.textPrimary,
      ),
      headlineLarge: TextStyle(
        fontFamily: headingFam,
        fontSize: 22,
        fontWeight: FontWeight.w700,
        height: 1.26,
        letterSpacing: -0.3,
        color: colors.textPrimary,
      ),
      headlineMedium: TextStyle(
        fontFamily: headingFam,
        fontSize: 19,
        fontWeight: FontWeight.w700,
        height: 1.3,
        letterSpacing: -0.2,
        color: colors.textPrimary,
      ),
      headlineSmall: TextStyle(
        fontFamily: headingFam,
        fontSize: 17,
        fontWeight: FontWeight.w700,
        height: 1.35,
        color: colors.textPrimary,
      ),
      titleLarge: TextStyle(
        fontFamily: headingFam,
        fontSize: 17,
        fontWeight: FontWeight.w600,
        height: 1.38,
        color: colors.textPrimary,
      ),
      titleMedium: TextStyle(
        fontFamily: headingFam,
        fontSize: 15.5,
        fontWeight: FontWeight.w600,
        height: 1.4,
        color: colors.textPrimary,
      ),
      titleSmall: TextStyle(
        fontFamily: headingFam,
        fontSize: 13.5,
        fontWeight: FontWeight.w600,
        height: 1.4,
        color: colors.textSecondary,
      ),
      bodyLarge: TextStyle(
        fontFamily: bodyFam,
        fontSize: 17,
        fontWeight: FontWeight.w400,
        height: 1.6,
        color: colors.textPrimary,
      ),
      bodyMedium: TextStyle(
        fontFamily: bodyFam,
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 1.58,
        color: colors.textPrimary,
      ),
      bodySmall: TextStyle(
        fontFamily: sansFamily,
        fontSize: 13,
        fontWeight: FontWeight.w400,
        height: 1.48,
        color: colors.textSecondary,
      ),
      labelLarge: TextStyle(
        fontFamily: sansFamily,
        fontSize: 15,
        fontWeight: FontWeight.w600,
        height: 1.25,
        letterSpacing: 0.15,
        color: colors.textPrimary,
      ),
      labelMedium: TextStyle(
        fontFamily: sansFamily,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 1.3,
        letterSpacing: 0.6,
        color: colors.outline,
      ),
      labelSmall: TextStyle(
        fontFamily: sansFamily,
        fontSize: 11,
        fontWeight: FontWeight.w700,
        height: 1.3,
        letterSpacing: 1.6,
        color: colors.outline,
      ),
    );
  }

  /// Bold editorial hero word respecting the active [TypographyStylePreset].
  static TextStyle featuredWord(
    ElaraColors colors, {
    double fontSize = 48,
    TypographyStylePreset preset = TypographyStylePreset.editorialSerif,
  }) =>
      TextStyle(
        fontFamily: displayFamilyFor(preset),
        fontSize: fontSize,
        fontWeight: FontWeight.w700,
        height: 1.06,
        letterSpacing: -1.1,
        color: colors.textPrimary,
      );

  /// Crisp slate-blue IPA phonetic transcription rendered with upright NotoSans
  /// glyphs (avoiding synthetic slant on regular-only IPA font assets).
  static TextStyle phonetic(ElaraColors colors, {double fontSize = 17}) =>
      TextStyle(
        fontFamily: ipaFamily,
        fontSize: fontSize,
        fontWeight: FontWeight.w400,
        height: 1.4,
        letterSpacing: 0.3,
        color: colors.accent,
      );

  /// Literary italic quote for contextual usage examples.
  static TextStyle exampleQuote(
    ElaraColors colors, {
    TypographyStylePreset preset = TypographyStylePreset.editorialSerif,
  }) =>
      TextStyle(
        fontFamily: preset == TypographyStylePreset.modernSans
            ? sansFamily
            : serifFamily,
        fontSize: 16.5,
        fontStyle: FontStyle.italic,
        fontWeight: FontWeight.w400,
        height: 1.62,
        color: colors.textSecondary,
      );

  /// Clean, bold editorial header wordmark.
  static TextStyle wordmark(
    ElaraColors colors, {
    TypographyStylePreset preset = TypographyStylePreset.editorialSerif,
  }) =>
      TextStyle(
        fontFamily: headingFamilyFor(preset),
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
        color: colors.textPrimary,
      );
}
