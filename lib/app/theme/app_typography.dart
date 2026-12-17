import 'package:flutter/material.dart';

import '../../shared/models/user_preferences.dart';
import 'app_colors.dart';

/// Curated offline SIL Open Font License typography pairings inspired by
/// Apple Books, luxury editorial maisons, Swiss neo-grotesques, and OpenMono.
abstract final class AppTypography {
  static const String serifFamily = 'NotoSerif';
  static const String sansFamily = 'Lato';
  static const String ipaFamily = 'NotoSansIPA';

  static const String interFamily = 'Inter';
  static const String cormorantFamily = 'CormorantGaramond';
  static const String playfairFamily = 'PlayfairDisplay';
  static const String newsreaderFamily = 'Newsreader';
  static const String jakartaFamily = 'PlusJakartaSans';
  static const String dmSansFamily = 'DMSans';
  static const String openMonoFamily = 'OpenMono';

  static String displayFamilyFor(TypographyStylePreset preset) =>
      switch (preset) {
        TypographyStylePreset.editorialSerif => serifFamily,
        TypographyStylePreset.appleMinimal => interFamily,
        TypographyStylePreset.luxuryCouture => cormorantFamily,
        TypographyStylePreset.maisonEditorial => playfairFamily,
        TypographyStylePreset.classicBook => newsreaderFamily,
        TypographyStylePreset.modernSans => jakartaFamily,
        TypographyStylePreset.minimalSwiss => dmSansFamily,
        TypographyStylePreset.openMono => openMonoFamily,
      };

  static String headingFamilyFor(TypographyStylePreset preset) =>
      switch (preset) {
        TypographyStylePreset.editorialSerif => sansFamily,
        TypographyStylePreset.appleMinimal => interFamily,
        TypographyStylePreset.luxuryCouture => cormorantFamily,
        TypographyStylePreset.maisonEditorial => playfairFamily,
        TypographyStylePreset.classicBook => newsreaderFamily,
        TypographyStylePreset.modernSans => jakartaFamily,
        TypographyStylePreset.minimalSwiss => dmSansFamily,
        TypographyStylePreset.openMono => openMonoFamily,
      };

  static String bodyFamilyFor(TypographyStylePreset preset) => switch (preset) {
        TypographyStylePreset.editorialSerif => sansFamily,
        TypographyStylePreset.appleMinimal => interFamily,
        TypographyStylePreset.luxuryCouture => interFamily,
        TypographyStylePreset.maisonEditorial => jakartaFamily,
        TypographyStylePreset.classicBook => newsreaderFamily,
        TypographyStylePreset.modernSans => jakartaFamily,
        TypographyStylePreset.minimalSwiss => dmSansFamily,
        TypographyStylePreset.openMono => openMonoFamily,
      };

  static String quoteFamilyFor(TypographyStylePreset preset) =>
      switch (preset) {
        TypographyStylePreset.editorialSerif => serifFamily,
        TypographyStylePreset.appleMinimal => interFamily,
        TypographyStylePreset.luxuryCouture => cormorantFamily,
        TypographyStylePreset.maisonEditorial => playfairFamily,
        TypographyStylePreset.classicBook => newsreaderFamily,
        TypographyStylePreset.modernSans => jakartaFamily,
        TypographyStylePreset.minimalSwiss => dmSansFamily,
        TypographyStylePreset.openMono => openMonoFamily,
      };

  static String uiLabelFamilyFor(TypographyStylePreset preset) =>
      switch (preset) {
        TypographyStylePreset.openMono => openMonoFamily,
        TypographyStylePreset.appleMinimal => interFamily,
        TypographyStylePreset.luxuryCouture => interFamily,
        TypographyStylePreset.maisonEditorial => jakartaFamily,
        TypographyStylePreset.modernSans => jakartaFamily,
        TypographyStylePreset.minimalSwiss => dmSansFamily,
        TypographyStylePreset.editorialSerif ||
        TypographyStylePreset.classicBook =>
          sansFamily,
      };

  /// Optical display-size factor so tall high-fashion serifs (Cormorant) and
  /// crisp monospace faces (OpenMono) stay harmoniously balanced.
  static double displayScaleFor(TypographyStylePreset preset) =>
      switch (preset) {
        TypographyStylePreset.luxuryCouture => 1.08,
        TypographyStylePreset.openMono => 0.88,
        TypographyStylePreset.appleMinimal ||
        TypographyStylePreset.minimalSwiss =>
          0.96,
        _ => 1.0,
      };

  static double bodyScaleFor(TypographyStylePreset preset) => switch (preset) {
        TypographyStylePreset.openMono => 0.92,
        TypographyStylePreset.classicBook => 1.03,
        _ => 1.0,
      };

  static TextTheme buildTextTheme(
    ElaraColors colors, {
    TypographyStylePreset preset = TypographyStylePreset.editorialSerif,
  }) {
    final displayFam = displayFamilyFor(preset);
    final headingFam = headingFamilyFor(preset);
    final bodyFam = bodyFamilyFor(preset);
    final uiFam = uiLabelFamilyFor(preset);
    final dScale = displayScaleFor(preset);
    final bScale = bodyScaleFor(preset);

    return TextTheme(
      displayLarge: TextStyle(
        fontFamily: displayFam,
        fontSize: 48 * dScale,
        fontWeight: FontWeight.w700,
        height: 1.08,
        letterSpacing: preset == TypographyStylePreset.openMono ? -1.4 : -1.0,
        color: colors.textPrimary,
      ),
      displayMedium: TextStyle(
        fontFamily: displayFam,
        fontSize: 34 * dScale,
        fontWeight: FontWeight.w700,
        height: 1.16,
        letterSpacing: preset == TypographyStylePreset.openMono ? -0.9 : -0.5,
        color: colors.textPrimary,
      ),
      displaySmall: TextStyle(
        fontFamily: headingFam,
        fontSize: 26 * bScale,
        fontWeight: FontWeight.w700,
        height: 1.22,
        letterSpacing: -0.4,
        color: colors.textPrimary,
      ),
      headlineLarge: TextStyle(
        fontFamily: headingFam,
        fontSize: 22 * bScale,
        fontWeight: FontWeight.w700,
        height: 1.26,
        letterSpacing: -0.25,
        color: colors.textPrimary,
      ),
      headlineMedium: TextStyle(
        fontFamily: headingFam,
        fontSize: 19 * bScale,
        fontWeight: FontWeight.w700,
        height: 1.3,
        letterSpacing: -0.15,
        color: colors.textPrimary,
      ),
      headlineSmall: TextStyle(
        fontFamily: headingFam,
        fontSize: 17 * bScale,
        fontWeight: FontWeight.w700,
        height: 1.35,
        color: colors.textPrimary,
      ),
      titleLarge: TextStyle(
        fontFamily: headingFam,
        fontSize: 17 * bScale,
        fontWeight: FontWeight.w600,
        height: 1.38,
        color: colors.textPrimary,
      ),
      titleMedium: TextStyle(
        fontFamily: uiFam,
        fontSize: 15.5 * bScale,
        fontWeight: FontWeight.w600,
        height: 1.4,
        color: colors.textPrimary,
      ),
      titleSmall: TextStyle(
        fontFamily: uiFam,
        fontSize: 13.5 * bScale,
        fontWeight: FontWeight.w600,
        height: 1.4,
        color: colors.textSecondary,
      ),
      bodyLarge: TextStyle(
        fontFamily: bodyFam,
        fontSize: 17 * bScale,
        fontWeight: FontWeight.w400,
        height: 1.6,
        color: colors.textPrimary,
      ),
      bodyMedium: TextStyle(
        fontFamily: bodyFam,
        fontSize: 15 * bScale,
        fontWeight: FontWeight.w400,
        height: 1.58,
        color: colors.textPrimary,
      ),
      bodySmall: TextStyle(
        fontFamily: uiFam,
        fontSize: 13 * bScale,
        fontWeight: FontWeight.w400,
        height: 1.48,
        color: colors.textSecondary,
      ),
      labelLarge: TextStyle(
        fontFamily: uiFam,
        fontSize: 15 * bScale,
        fontWeight: FontWeight.w600,
        height: 1.25,
        letterSpacing: 0.15,
        color: colors.textPrimary,
      ),
      labelMedium: TextStyle(
        fontFamily: uiFam,
        fontSize: 12 * bScale,
        fontWeight: FontWeight.w600,
        height: 1.3,
        letterSpacing: 0.6,
        color: colors.outline,
      ),
      labelSmall: TextStyle(
        fontFamily: uiFam,
        fontSize: 11 * bScale,
        fontWeight: FontWeight.w700,
        height: 1.3,
        letterSpacing: 1.5,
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
        fontSize: fontSize * displayScaleFor(preset),
        fontWeight: FontWeight.w700,
        height: 1.06,
        letterSpacing: preset == TypographyStylePreset.luxuryCouture
            ? -0.6
            : preset == TypographyStylePreset.openMono
                ? -1.4
                : -1.0,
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
        fontFamily: quoteFamilyFor(preset),
        fontSize: 16.5 *
            (preset == TypographyStylePreset.luxuryCouture
                ? 1.12
                : bodyScaleFor(preset)),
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
        fontSize: 20 * (preset == TypographyStylePreset.luxuryCouture ? 1.15 : 1.0),
        fontWeight: FontWeight.w700,
        letterSpacing: preset == TypographyStylePreset.luxuryCouture ? 0.6 : -0.4,
        color: colors.textPrimary,
      );
}
