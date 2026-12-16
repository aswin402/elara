import 'package:flutter/material.dart';

/// ELARA "Lexical Curator" tonal palette — warm fine-paper neutrals, soft
/// slate-blue book highlighter accents, and zero harsh 1px borders.
abstract final class AppColors {
  // Light theme — Fine Paper Digital Gallery
  static const Color lightBackground = Color(0xFFF9F9F7); // surface
  static const Color lightSurfaceLow = Color(0xFFF2F4F2); // surface_container_low
  static const Color lightSurfaceMid = Color(0xFFECEFEC); // surface_container
  static const Color lightSurfaceHigh = Color(0xFFE5E9E6); // surface_container_high
  static const Color lightCard = Color(0xFFFFFFFF); // surface_container_lowest

  static const Color lightTextPrimary = Color(0xFF2D3432); // on_surface
  static const Color lightTextSecondary = Color(0xFF5A605E); // on_surface_variant
  static const Color lightOutline = Color(0xFF767C79); // outline
  static const Color lightOutlineVariant = Color(0xFFADB3B0); // ghost border (15%)

  static const Color lightPrimary = Color(0xFF5F5E5E); // silk primary
  static const Color lightPrimaryDim = Color(0xFF535252);
  static const Color lightOnPrimary = Color(0xFFFAF7F6);

  static const Color lightAccent = Color(0xFF466370); // secondary (slate blue)
  static const Color lightAccentSoft = Color(0xFFC9E7F7); // secondary_container highlighter
  static const Color lightOnAccentSoft = Color(0xFF395663); // on_secondary_container

  static const Color lightSuccess = Color(0xFF3E6B52);
  static const Color lightSuccessSoft = Color(0xFFDCEEE3);
  static const Color lightWarning = Color(0xFF9C6D32);
  static const Color lightWarningSoft = Color(0xFFF5E9D6);
  static const Color lightError = Color(0xFF9F403D);
  static const Color lightErrorSoft = Color(0xFFFBE4E2);

  // Dark theme — Evening Editorial Gallery
  static const Color darkBackground = Color(0xFF141615);
  static const Color darkSurfaceLow = Color(0xFF1B1E1D);
  static const Color darkSurfaceMid = Color(0xFF222624);
  static const Color darkSurfaceHigh = Color(0xFF2A2F2D);
  static const Color darkCard = Color(0xFF262A28);

  static const Color darkTextPrimary = Color(0xFFF2F4F2);
  static const Color darkTextSecondary = Color(0xFFA2AAA7);
  static const Color darkOutline = Color(0xFF7D8582);
  static const Color darkOutlineVariant = Color(0xFF59615E);

  static const Color darkPrimary = Color(0xFFE8ECEA);
  static const Color darkPrimaryDim = Color(0xFFD5DCD9);
  static const Color darkOnPrimary = Color(0xFF181C1A);

  static const Color darkAccent = Color(0xFFB5DCF0);
  static const Color darkAccentSoft = Color(0xFF223742);
  static const Color darkOnAccentSoft = Color(0xFFC9E7F7);

  static const Color darkSuccess = Color(0xFF8BC4A2);
  static const Color darkSuccessSoft = Color(0xFF1E3026);
  static const Color darkWarning = Color(0xFFE0B474);
  static const Color darkWarningSoft = Color(0xFF31281B);
  static const Color darkError = Color(0xFFEA8A84);
  static const Color darkErrorSoft = Color(0xFF382221);
}

/// Semantic tonal tokens accessible via `context.elaraColors`.
@immutable
class ElaraColors extends ThemeExtension<ElaraColors> {
  const ElaraColors({
    required this.background,
    required this.surfaceLow,
    required this.surfaceMid,
    required this.surfaceHigh,
    required this.card,
    required this.textPrimary,
    required this.textSecondary,
    required this.outline,
    required this.ghostBorder,
    required this.primary,
    required this.primaryDim,
    required this.onPrimary,
    required this.accent,
    required this.accentSoft,
    required this.onAccentSoft,
    required this.success,
    required this.successSoft,
    required this.warning,
    required this.warningSoft,
    required this.error,
    required this.errorSoft,
  });

  final Color background;
  final Color surfaceLow;
  final Color surfaceMid;
  final Color surfaceHigh;
  final Color card;
  final Color textPrimary;
  final Color textSecondary;
  final Color outline;
  final Color ghostBorder;
  final Color primary;
  final Color primaryDim;
  final Color onPrimary;
  final Color accent;
  final Color accentSoft;
  final Color onAccentSoft;
  final Color success;
  final Color successSoft;
  final Color warning;
  final Color warningSoft;
  final Color error;
  final Color errorSoft;

  /// Backwards-compatible aliases for clean tonal transitions.
  Color get border => ghostBorder;
  Color get surfaceSubtle => surfaceLow;

  LinearGradient get primaryGradient => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [primary, primaryDim],
      );

  List<BoxShadow> get ambientShadow => [
        BoxShadow(
          color: textPrimary.withValues(alpha: 0.035),
          blurRadius: 24,
          offset: const Offset(0, 10),
        ),
      ];

  static final ElaraColors light = ElaraColors(
    background: AppColors.lightBackground,
    surfaceLow: AppColors.lightSurfaceLow,
    surfaceMid: AppColors.lightSurfaceMid,
    surfaceHigh: AppColors.lightSurfaceHigh,
    card: AppColors.lightCard,
    textPrimary: AppColors.lightTextPrimary,
    textSecondary: AppColors.lightTextSecondary,
    outline: AppColors.lightOutline,
    ghostBorder: AppColors.lightOutlineVariant.withValues(alpha: 0.22),
    primary: AppColors.lightPrimary,
    primaryDim: AppColors.lightPrimaryDim,
    onPrimary: AppColors.lightOnPrimary,
    accent: AppColors.lightAccent,
    accentSoft: AppColors.lightAccentSoft,
    onAccentSoft: AppColors.lightOnAccentSoft,
    success: AppColors.lightSuccess,
    successSoft: AppColors.lightSuccessSoft,
    warning: AppColors.lightWarning,
    warningSoft: AppColors.lightWarningSoft,
    error: AppColors.lightError,
    errorSoft: AppColors.lightErrorSoft,
  );

  static final ElaraColors dark = ElaraColors(
    background: AppColors.darkBackground,
    surfaceLow: AppColors.darkSurfaceLow,
    surfaceMid: AppColors.darkSurfaceMid,
    surfaceHigh: AppColors.darkSurfaceHigh,
    card: AppColors.darkCard,
    textPrimary: AppColors.darkTextPrimary,
    textSecondary: AppColors.darkTextSecondary,
    outline: AppColors.darkOutline,
    ghostBorder: AppColors.darkOutlineVariant.withValues(alpha: 0.22),
    primary: AppColors.darkPrimary,
    primaryDim: AppColors.darkPrimaryDim,
    onPrimary: AppColors.darkOnPrimary,
    accent: AppColors.darkAccent,
    accentSoft: AppColors.darkAccentSoft,
    onAccentSoft: AppColors.darkOnAccentSoft,
    success: AppColors.darkSuccess,
    successSoft: AppColors.darkSuccessSoft,
    warning: AppColors.darkWarning,
    warningSoft: AppColors.darkWarningSoft,
    error: AppColors.darkError,
    errorSoft: AppColors.darkErrorSoft,
  );

  @override
  ElaraColors copyWith({
    Color? background,
    Color? surfaceLow,
    Color? surfaceMid,
    Color? surfaceHigh,
    Color? card,
    Color? textPrimary,
    Color? textSecondary,
    Color? outline,
    Color? ghostBorder,
    Color? primary,
    Color? primaryDim,
    Color? onPrimary,
    Color? accent,
    Color? accentSoft,
    Color? onAccentSoft,
    Color? success,
    Color? successSoft,
    Color? warning,
    Color? warningSoft,
    Color? error,
    Color? errorSoft,
  }) {
    return ElaraColors(
      background: background ?? this.background,
      surfaceLow: surfaceLow ?? this.surfaceLow,
      surfaceMid: surfaceMid ?? this.surfaceMid,
      surfaceHigh: surfaceHigh ?? this.surfaceHigh,
      card: card ?? this.card,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      outline: outline ?? this.outline,
      ghostBorder: ghostBorder ?? this.ghostBorder,
      primary: primary ?? this.primary,
      primaryDim: primaryDim ?? this.primaryDim,
      onPrimary: onPrimary ?? this.onPrimary,
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
      onAccentSoft: onAccentSoft ?? this.onAccentSoft,
      success: success ?? this.success,
      successSoft: successSoft ?? this.successSoft,
      warning: warning ?? this.warning,
      warningSoft: warningSoft ?? this.warningSoft,
      error: error ?? this.error,
      errorSoft: errorSoft ?? this.errorSoft,
    );
  }

  @override
  ElaraColors lerp(ThemeExtension<ElaraColors>? other, double t) {
    if (other is! ElaraColors) return this;
    return ElaraColors(
      background: Color.lerp(background, other.background, t)!,
      surfaceLow: Color.lerp(surfaceLow, other.surfaceLow, t)!,
      surfaceMid: Color.lerp(surfaceMid, other.surfaceMid, t)!,
      surfaceHigh: Color.lerp(surfaceHigh, other.surfaceHigh, t)!,
      card: Color.lerp(card, other.card, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      outline: Color.lerp(outline, other.outline, t)!,
      ghostBorder: Color.lerp(ghostBorder, other.ghostBorder, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryDim: Color.lerp(primaryDim, other.primaryDim, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      onAccentSoft: Color.lerp(onAccentSoft, other.onAccentSoft, t)!,
      success: Color.lerp(success, other.success, t)!,
      successSoft: Color.lerp(successSoft, other.successSoft, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningSoft: Color.lerp(warningSoft, other.warningSoft, t)!,
      error: Color.lerp(error, other.error, t)!,
      errorSoft: Color.lerp(errorSoft, other.errorSoft, t)!,
    );
  }
}

extension ElaraThemeContext on BuildContext {
  ElaraColors get elaraColors =>
      Theme.of(this).extension<ElaraColors>() ?? ElaraColors.light;

  TextTheme get textTheme => Theme.of(this).textTheme;
}
