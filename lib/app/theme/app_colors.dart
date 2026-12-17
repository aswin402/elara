import 'package:flutter/material.dart';

import '../../shared/models/user_preferences.dart';

/// ELARA "Lexical Curator" tonal palette — warm fine-paper neutrals, curated
/// editorial accent palettes, and harmonized Light & Dark variants.
abstract final class AppColors {
  // Default Light — Slate Editorial
  static const Color lightBackground = Color(0xFFF9F9F7);
  static const Color lightSurfaceLow = Color(0xFFF2F4F2);
  static const Color lightSurfaceMid = Color(0xFFECEFEC);
  static const Color lightSurfaceHigh = Color(0xFFE5E9E6);
  static const Color lightCard = Color(0xFFFFFFFF);

  static const Color lightTextPrimary = Color(0xFF2D3432);
  static const Color lightTextSecondary = Color(0xFF5A605E);
  static const Color lightOutline = Color(0xFF767C79);
  static const Color lightOutlineVariant = Color(0xFFADB3B0);

  static const Color lightPrimary = Color(0xFF5F5E5E);
  static const Color lightPrimaryDim = Color(0xFF535252);
  static const Color lightOnPrimary = Color(0xFFFAF7F6);

  static const Color lightAccent = Color(0xFF466370);
  static const Color lightAccentSoft = Color(0xFFC9E7F7);
  static const Color lightOnAccentSoft = Color(0xFF395663);

  static const Color lightSuccess = Color(0xFF3E6B52);
  static const Color lightSuccessSoft = Color(0xFFDCEEE3);
  static const Color lightWarning = Color(0xFF9C6D32);
  static const Color lightWarningSoft = Color(0xFFF5E9D6);
  static const Color lightError = Color(0xFF9F403D);
  static const Color lightErrorSoft = Color(0xFFFBE4E2);

  // Default Dark — Evening Editorial Gallery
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

  // Atmospheric gallery plate palette (light overcast & nocturnal mist variants)
  static const Color moodLightSkyTop = Color(0xFFB5BCBA);
  static const Color moodLightSkyMid = Color(0xFF8B9492);
  static const Color moodLightSkyLow = Color(0xFF474E4D);
  static const Color moodLightSkyDeep = Color(0xFF1A1E1D);
  static const Color moodLightGlow = Color(0xFFE7ECEA);
  static const Color moodLightGlowFade = Color(0xFFB7C0BD);
  static const Color moodLightFarRidge = Color(0xFF636B69);
  static const Color moodLightMidLeft = Color(0xFF343A38);
  static const Color moodLightMidRight = Color(0xFF2D3331);
  static const Color moodLightMist = Color(0xFFDDE3E0);
  static const Color moodLightFgLeft = Color(0xFF181C1B);
  static const Color moodLightFgRight = Color(0xFF141817);
  static const Color moodLightRiver = Color(0xFFE5ECE9);
  static const Color moodScrimBase = Color(0xFF0C0F0E);
  static const Color moodForeground = Color(0xFFFFFFFF);

  static const Color moodDarkSkyTop = Color(0xFF4F5A58);
  static const Color moodDarkSkyMid = Color(0xFF36403E);
  static const Color moodDarkSkyLow = Color(0xFF202625);
  static const Color moodDarkSkyDeep = Color(0xFF0F1211);
  static const Color moodDarkGlow = Color(0xFF9FB5BE);
  static const Color moodDarkGlowFade = Color(0xFF4F6066);
  static const Color moodDarkFarRidge = Color(0xFF2D3635);
  static const Color moodDarkMidLeft = Color(0xFF1D2322);
  static const Color moodDarkMidRight = Color(0xFF171C1B);
  static const Color moodDarkMist = Color(0xFF8EA1A8);
  static const Color moodDarkFgLeft = Color(0xFF101413);
  static const Color moodDarkFgRight = Color(0xFF0B0E0D);
  static const Color moodDarkRiver = Color(0xFFB5DCF0);

  /// Preview swatch colors for Settings palette cards.
  static ({Color accent, Color soft, Color paper}) previewFor(
    ColorPalettePreset preset,
    Brightness brightness,
  ) {
    final c = ElaraColors.forPalette(preset, brightness);
    return (accent: c.accent, soft: c.accentSoft, paper: c.background);
  }
}

/// Semantic atmospheric palette tokens for offline visual context plates.
@immutable
class ElaraMoodPalette {
  const ElaraMoodPalette({
    required this.skyTop,
    required this.skyMid,
    required this.skyLow,
    required this.skyDeep,
    required this.glow,
    required this.glowFade,
    required this.farRidge,
    required this.midLeft,
    required this.midRight,
    required this.mist,
    required this.fgLeft,
    required this.fgRight,
    required this.river,
    required this.scrimBase,
    required this.foreground,
  });

  final Color skyTop;
  final Color skyMid;
  final Color skyLow;
  final Color skyDeep;
  final Color glow;
  final Color glowFade;
  final Color farRidge;
  final Color midLeft;
  final Color midRight;
  final Color mist;
  final Color fgLeft;
  final Color fgRight;
  final Color river;
  final Color scrimBase;
  final Color foreground;

  static const ElaraMoodPalette light = ElaraMoodPalette(
    skyTop: AppColors.moodLightSkyTop,
    skyMid: AppColors.moodLightSkyMid,
    skyLow: AppColors.moodLightSkyLow,
    skyDeep: AppColors.moodLightSkyDeep,
    glow: AppColors.moodLightGlow,
    glowFade: AppColors.moodLightGlowFade,
    farRidge: AppColors.moodLightFarRidge,
    midLeft: AppColors.moodLightMidLeft,
    midRight: AppColors.moodLightMidRight,
    mist: AppColors.moodLightMist,
    fgLeft: AppColors.moodLightFgLeft,
    fgRight: AppColors.moodLightFgRight,
    river: AppColors.moodLightRiver,
    scrimBase: AppColors.moodScrimBase,
    foreground: AppColors.moodForeground,
  );

  static const ElaraMoodPalette dark = ElaraMoodPalette(
    skyTop: AppColors.moodDarkSkyTop,
    skyMid: AppColors.moodDarkSkyMid,
    skyLow: AppColors.moodDarkSkyLow,
    skyDeep: AppColors.moodDarkSkyDeep,
    glow: AppColors.moodDarkGlow,
    glowFade: AppColors.moodDarkGlowFade,
    farRidge: AppColors.moodDarkFarRidge,
    midLeft: AppColors.moodDarkMidLeft,
    midRight: AppColors.moodDarkMidRight,
    mist: AppColors.moodDarkMist,
    fgLeft: AppColors.moodDarkFgLeft,
    fgRight: AppColors.moodDarkFgRight,
    river: AppColors.moodDarkRiver,
    scrimBase: AppColors.moodScrimBase,
    foreground: AppColors.moodForeground,
  );

  /// Harmonizes the atmospheric SVG plate visibly toward the active palette's
  /// accent and soft highlight tones while keeping calm gallery restraint.
  ElaraMoodPalette tintedWith(
    Color accent, {
    Color? softAccent,
    double amount = 0.28,
  }) {
    final soft = softAccent ?? accent;
    return ElaraMoodPalette(
      skyTop: Color.lerp(skyTop, soft, amount * 0.85)!,
      skyMid: Color.lerp(skyMid, accent, amount * 0.90)!,
      skyLow: Color.lerp(skyLow, accent, amount * 0.72)!,
      skyDeep: Color.lerp(skyDeep, accent, amount * 0.28)!,
      glow: Color.lerp(glow, soft, amount * 0.75)!,
      glowFade: Color.lerp(glowFade, soft, amount * 0.65)!,
      farRidge: Color.lerp(farRidge, accent, amount * 0.78)!,
      midLeft: Color.lerp(midLeft, accent, amount * 0.40)!,
      midRight: Color.lerp(midRight, accent, amount * 0.36)!,
      mist: Color.lerp(mist, soft, amount * 0.55)!,
      fgLeft: Color.lerp(fgLeft, accent, amount * 0.24)!,
      fgRight: Color.lerp(fgRight, accent, amount * 0.20)!,
      river: Color.lerp(river, soft, amount * 0.85)!,
      scrimBase: Color.lerp(scrimBase, accent, amount * 0.16)!,
      foreground: foreground,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ElaraMoodPalette &&
        other.skyTop == skyTop &&
        other.skyMid == skyMid &&
        other.skyLow == skyLow &&
        other.skyDeep == skyDeep &&
        other.glow == glow &&
        other.glowFade == glowFade &&
        other.farRidge == farRidge &&
        other.midLeft == midLeft &&
        other.midRight == midRight &&
        other.mist == mist &&
        other.fgLeft == fgLeft &&
        other.fgRight == fgRight &&
        other.river == river &&
        other.scrimBase == scrimBase &&
        other.foreground == foreground;
  }

  @override
  int get hashCode => Object.hash(
        skyTop,
        skyMid,
        skyLow,
        skyDeep,
        glow,
        glowFade,
        farRidge,
        midLeft,
        midRight,
        mist,
        fgLeft,
        fgRight,
        river,
        scrimBase,
        foreground,
      );

  static ElaraMoodPalette lerp(
    ElaraMoodPalette a,
    ElaraMoodPalette b,
    double t,
  ) {
    return ElaraMoodPalette(
      skyTop: Color.lerp(a.skyTop, b.skyTop, t)!,
      skyMid: Color.lerp(a.skyMid, b.skyMid, t)!,
      skyLow: Color.lerp(a.skyLow, b.skyLow, t)!,
      skyDeep: Color.lerp(a.skyDeep, b.skyDeep, t)!,
      glow: Color.lerp(a.glow, b.glow, t)!,
      glowFade: Color.lerp(a.glowFade, b.glowFade, t)!,
      farRidge: Color.lerp(a.farRidge, b.farRidge, t)!,
      midLeft: Color.lerp(a.midLeft, b.midLeft, t)!,
      midRight: Color.lerp(a.midRight, b.midRight, t)!,
      mist: Color.lerp(a.mist, b.mist, t)!,
      fgLeft: Color.lerp(a.fgLeft, b.fgLeft, t)!,
      fgRight: Color.lerp(a.fgRight, b.fgRight, t)!,
      river: Color.lerp(a.river, b.river, t)!,
      scrimBase: Color.lerp(a.scrimBase, b.scrimBase, t)!,
      foreground: Color.lerp(a.foreground, b.foreground, t)!,
    );
  }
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
    required this.dockShadowColor,
    required this.mood,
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
  final Color dockShadowColor;
  final ElaraMoodPalette mood;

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

  List<BoxShadow> get elevatedShadow => [
        BoxShadow(
          color: textPrimary.withValues(alpha: 0.08),
          blurRadius: 28,
          offset: const Offset(0, 12),
        ),
        BoxShadow(
          color: textPrimary.withValues(alpha: 0.03),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ];

  List<BoxShadow> get dockShadow => [
        BoxShadow(
          color: dockShadowColor,
          blurRadius: 28,
          offset: const Offset(0, -8),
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
    ghostBorder: AppColors.lightOutlineVariant.withValues(alpha: 0.28),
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
    dockShadowColor: Colors.black.withValues(alpha: 0.04),
    mood: ElaraMoodPalette.light,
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
    ghostBorder: AppColors.darkOutlineVariant.withValues(alpha: 0.34),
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
    dockShadowColor: Colors.black.withValues(alpha: 0.22),
    mood: ElaraMoodPalette.dark,
  );

  static ElaraColors forPalette(
    ColorPalettePreset preset,
    Brightness brightness,
  ) {
    final isDark = brightness == Brightness.dark;
    final base = isDark ? dark : light;

    return switch (preset) {
      ColorPalettePreset.slateEditorial => isDark
          ? base.copyWith(
              mood: ElaraMoodPalette.dark.tintedWith(
                AppColors.darkAccent,
                softAccent: AppColors.darkOnAccentSoft,
                amount: 0.22,
              ),
            )
          : base.copyWith(
              mood: ElaraMoodPalette.light.tintedWith(
                AppColors.lightAccent,
                softAccent: AppColors.lightAccentSoft,
                amount: 0.22,
              ),
            ),
      ColorPalettePreset.sageBotanical => isDark
          ? base.copyWith(
              background: const Color(0xFF151714),
              surfaceLow: const Color(0xFF1C1F1A),
              surfaceMid: const Color(0xFF242821),
              surfaceHigh: const Color(0xFF2D3229),
              card: const Color(0xFF262A23),
              accent: const Color(0xFFA7BF96),
              accentSoft: const Color(0xFF263322),
              onAccentSoft: const Color(0xFFD5E6C9),
              mood: ElaraMoodPalette.dark.tintedWith(
                const Color(0xFF7D9A6B),
                softAccent: const Color(0xFFA7BF96),
                amount: 0.34,
              ),
            )
          : base.copyWith(
              background: const Color(0xFFF8F7F2),
              surfaceLow: const Color(0xFFF1F2EB),
              surfaceMid: const Color(0xFFE9EBE1),
              surfaceHigh: const Color(0xFFE0E3D6),
              primary: const Color(0xFF53634A),
              primaryDim: const Color(0xFF45543D),
              accent: const Color(0xFF5C7154),
              accentSoft: const Color(0xFFDCEAD5),
              onAccentSoft: const Color(0xFF34472D),
              mood: ElaraMoodPalette.light.tintedWith(
                const Color(0xFF5C7154),
                softAccent: const Color(0xFFDCEAD5),
                amount: 0.34,
              ),
            ),
      ColorPalettePreset.warmTerracotta => isDark
          ? base.copyWith(
              background: const Color(0xFF181514),
              surfaceLow: const Color(0xFF211C1A),
              surfaceMid: const Color(0xFF2A2421),
              surfaceHigh: const Color(0xFF342C28),
              card: const Color(0xFF2C2623),
              accent: const Color(0xFFE4A58B),
              accentSoft: const Color(0xFF3B261E),
              onAccentSoft: const Color(0xFFF7D7C9),
              mood: ElaraMoodPalette.dark.tintedWith(
                const Color(0xFFB56E52),
                softAccent: const Color(0xFFE4A58B),
                amount: 0.34,
              ),
            )
          : base.copyWith(
              background: const Color(0xFFFAF7F4),
              surfaceLow: const Color(0xFFF4EEEA),
              surfaceMid: const Color(0xFFECE4DE),
              surfaceHigh: const Color(0xFFE4D9D1),
              primary: const Color(0xFF6B4C41),
              primaryDim: const Color(0xFF593D33),
              accent: const Color(0xFF9A5A42),
              accentSoft: const Color(0xFFF3DFD6),
              onAccentSoft: const Color(0xFF633422),
              mood: ElaraMoodPalette.light.tintedWith(
                const Color(0xFF9A5A42),
                softAccent: const Color(0xFFF3DFD6),
                amount: 0.34,
              ),
            ),
      ColorPalettePreset.indigoInk => isDark
          ? base.copyWith(
              background: const Color(0xFF13151A),
              surfaceLow: const Color(0xFF1A1D24),
              surfaceMid: const Color(0xFF222630),
              surfaceHigh: const Color(0xFF2B303D),
              card: const Color(0xFF242833),
              accent: const Color(0xFFAEBEF0),
              accentSoft: const Color(0xFF232C45),
              onAccentSoft: const Color(0xFFD9E1FA),
              mood: ElaraMoodPalette.dark.tintedWith(
                const Color(0xFF5A6FA8),
                softAccent: const Color(0xFFAEBEF0),
                amount: 0.36,
              ),
            )
          : base.copyWith(
              background: const Color(0xFFF8F9FB),
              surfaceLow: const Color(0xFFF0F2F7),
              surfaceMid: const Color(0xFFE6E9F2),
              surfaceHigh: const Color(0xFFDCE0EC),
              primary: const Color(0xFF434C66),
              primaryDim: const Color(0xFF353D54),
              accent: const Color(0xFF475687),
              accentSoft: const Color(0xFFDCE2F7),
              onAccentSoft: const Color(0xFF2B365C),
              mood: ElaraMoodPalette.light.tintedWith(
                const Color(0xFF475687),
                softAccent: const Color(0xFFDCE2F7),
                amount: 0.34,
              ),
            ),
      ColorPalettePreset.monochromeGallery => isDark
          ? base.copyWith(
              background: const Color(0xFF121212),
              surfaceLow: const Color(0xFF1A1A1A),
              surfaceMid: const Color(0xFF232323),
              surfaceHigh: const Color(0xFF2C2C2C),
              card: const Color(0xFF242424),
              accent: const Color(0xFFDADADA),
              accentSoft: const Color(0xFF303030),
              onAccentSoft: const Color(0xFFF2F2F2),
              mood: ElaraMoodPalette.dark,
            )
          : base.copyWith(
              background: const Color(0xFFF7F7F6),
              surfaceLow: const Color(0xFFEFEFEE),
              surfaceMid: const Color(0xFFE7E7E5),
              surfaceHigh: const Color(0xFFDEDEDC),
              primary: const Color(0xFF262626),
              primaryDim: const Color(0xFF171717),
              accent: const Color(0xFF3A3D3B),
              accentSoft: const Color(0xFFE4E7E5),
              onAccentSoft: const Color(0xFF1F2120),
              mood: ElaraMoodPalette.light,
            ),
    };
  }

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
    Color? dockShadowColor,
    ElaraMoodPalette? mood,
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
      dockShadowColor: dockShadowColor ?? this.dockShadowColor,
      mood: mood ?? this.mood,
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
      dockShadowColor: Color.lerp(dockShadowColor, other.dockShadowColor, t)!,
      mood: ElaraMoodPalette.lerp(mood, other.mood, t),
    );
  }
}

extension ElaraThemeContext on BuildContext {
  ElaraColors get elaraColors {
    final theme = Theme.of(this);
    return theme.extension<ElaraColors>() ??
        (theme.brightness == Brightness.dark
            ? ElaraColors.dark
            : ElaraColors.light);
  }

  TextTheme get textTheme => Theme.of(this).textTheme;
}
