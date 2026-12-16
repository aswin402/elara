import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Editorial voice pairing bold literary serif hero words with crisp,
/// modern geometric sans-serif headings and high-legibility body copy.
abstract final class AppTypography {
  static const String serifFamily = 'NotoSerif';
  static const String sansFamily = 'Lato';
  static const String ipaFamily = 'NotoSansIPA';

  static TextTheme buildTextTheme(ElaraColors colors) {
    return TextTheme(
      displayLarge: TextStyle(
        fontFamily: serifFamily,
        fontSize: 48,
        fontWeight: FontWeight.w700,
        height: 1.08,
        letterSpacing: -1.1,
        color: colors.textPrimary,
      ),
      displayMedium: TextStyle(
        fontFamily: serifFamily,
        fontSize: 34,
        fontWeight: FontWeight.w700,
        height: 1.16,
        letterSpacing: -0.6,
        color: colors.textPrimary,
      ),
      displaySmall: TextStyle(
        fontFamily: sansFamily,
        fontSize: 26,
        fontWeight: FontWeight.w700,
        height: 1.22,
        letterSpacing: -0.5,
        color: colors.textPrimary,
      ),
      headlineLarge: TextStyle(
        fontFamily: sansFamily,
        fontSize: 22,
        fontWeight: FontWeight.w700,
        height: 1.26,
        letterSpacing: -0.3,
        color: colors.textPrimary,
      ),
      headlineMedium: TextStyle(
        fontFamily: sansFamily,
        fontSize: 19,
        fontWeight: FontWeight.w700,
        height: 1.3,
        letterSpacing: -0.2,
        color: colors.textPrimary,
      ),
      headlineSmall: TextStyle(
        fontFamily: sansFamily,
        fontSize: 17,
        fontWeight: FontWeight.w700,
        height: 1.35,
        color: colors.textPrimary,
      ),
      titleLarge: TextStyle(
        fontFamily: sansFamily,
        fontSize: 17,
        fontWeight: FontWeight.w600,
        height: 1.38,
        color: colors.textPrimary,
      ),
      titleMedium: TextStyle(
        fontFamily: sansFamily,
        fontSize: 15.5,
        fontWeight: FontWeight.w600,
        height: 1.4,
        color: colors.textPrimary,
      ),
      titleSmall: TextStyle(
        fontFamily: sansFamily,
        fontSize: 13.5,
        fontWeight: FontWeight.w600,
        height: 1.4,
        color: colors.textSecondary,
      ),
      bodyLarge: TextStyle(
        fontFamily: sansFamily,
        fontSize: 17,
        fontWeight: FontWeight.w400,
        height: 1.6,
        color: colors.textPrimary,
      ),
      bodyMedium: TextStyle(
        fontFamily: sansFamily,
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

  /// Bold editorial serif hero word matching The Lexical Curator specimen.
  static TextStyle featuredWord(ElaraColors colors, {double fontSize = 48}) =>
      TextStyle(
        fontFamily: serifFamily,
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

  /// Literary italic serif quote for contextual usage examples.
  static TextStyle exampleQuote(ElaraColors colors) => TextStyle(
        fontFamily: serifFamily,
        fontSize: 16.5,
        fontStyle: FontStyle.italic,
        fontWeight: FontWeight.w400,
        height: 1.62,
        color: colors.textSecondary,
      );

  /// Clean, bold editorial header wordmark.
  static TextStyle wordmark(ElaraColors colors) => TextStyle(
        fontFamily: sansFamily,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
        color: colors.textPrimary,
      );
}
