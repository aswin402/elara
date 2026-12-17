import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import '../../shared/models/user_preferences.dart';

/// Semantic component-style tokens driven by user customization preferences and
/// accessible everywhere via `context.elaraStyles`.
@immutable
class ElaraStyleTokens extends ThemeExtension<ElaraStyleTokens> {
  const ElaraStyleTokens({
    required this.cardStyle,
    required this.cornerStyle,
    required this.typographyStyle,
    required this.iconPack,
    required this.iconMotion,
    required this.highlightStyle,
    required this.navBarStyle,
    required this.radiusSm,
    required this.radiusMd,
    required this.radiusLg,
    required this.radiusXl,
    required this.buttonRadius,
  });

  final CardStylePreset cardStyle;
  final CornerStylePreset cornerStyle;
  final TypographyStylePreset typographyStyle;
  final IconPackPreset iconPack;
  final IconMotionPreset iconMotion;
  final HighlightStylePreset highlightStyle;
  final NavBarStylePreset navBarStyle;

  final double radiusSm;
  final double radiusMd;
  final double radiusLg;
  final double radiusXl;
  final double buttonRadius;

  static const ElaraStyleTokens defaults = ElaraStyleTokens(
    cardStyle: CardStylePreset.tonal,
    cornerStyle: CornerStylePreset.balanced,
    typographyStyle: TypographyStylePreset.editorialSerif,
    iconPack: IconPackPreset.hugeRounded,
    iconMotion: IconMotionPreset.morph,
    highlightStyle: HighlightStylePreset.underline,
    navBarStyle: NavBarStylePreset.frostedGlass,
    radiusSm: 12,
    radiusMd: 18,
    radiusLg: 24,
    radiusXl: 28,
    buttonRadius: 999,
  );

  factory ElaraStyleTokens.fromPreferences({
    required CardStylePreset cardStyle,
    required CornerStylePreset cornerStyle,
    required TypographyStylePreset typographyStyle,
    required IconPackPreset iconPack,
    required IconMotionPreset iconMotion,
    required HighlightStylePreset highlightStyle,
    required NavBarStylePreset navBarStyle,
  }) {
    final radii = switch (cornerStyle) {
      CornerStylePreset.sharp => (
          sm: 6.0,
          md: 10.0,
          lg: 14.0,
          xl: 18.0,
          btn: 10.0,
        ),
      CornerStylePreset.balanced => (
          sm: 12.0,
          md: 18.0,
          lg: 24.0,
          xl: 28.0,
          btn: 999.0,
        ),
      CornerStylePreset.soft => (
          sm: 16.0,
          md: 24.0,
          lg: 30.0,
          xl: 34.0,
          btn: 999.0,
        ),
    };

    return ElaraStyleTokens(
      cardStyle: cardStyle,
      cornerStyle: cornerStyle,
      typographyStyle: typographyStyle,
      iconPack: iconPack,
      iconMotion: iconMotion,
      highlightStyle: highlightStyle,
      navBarStyle: navBarStyle,
      radiusSm: radii.sm,
      radiusMd: radii.md,
      radiusLg: radii.lg,
      radiusXl: radii.xl,
      buttonRadius: radii.btn,
    );
  }

  /// Resolves a semantic card radius scaled cleanly to the active [cornerStyle].
  double resolveCardRadius(double requested) {
    if (requested >= 900) return buttonRadius;
    if (requested >= 26) return radiusXl;
    if (requested >= 22) return radiusLg;
    if (requested >= 16) return radiusMd;
    return radiusSm;
  }

  @override
  ElaraStyleTokens copyWith({
    CardStylePreset? cardStyle,
    CornerStylePreset? cornerStyle,
    TypographyStylePreset? typographyStyle,
    IconPackPreset? iconPack,
    IconMotionPreset? iconMotion,
    HighlightStylePreset? highlightStyle,
    NavBarStylePreset? navBarStyle,
    double? radiusSm,
    double? radiusMd,
    double? radiusLg,
    double? radiusXl,
    double? buttonRadius,
  }) {
    return ElaraStyleTokens(
      cardStyle: cardStyle ?? this.cardStyle,
      cornerStyle: cornerStyle ?? this.cornerStyle,
      typographyStyle: typographyStyle ?? this.typographyStyle,
      iconPack: iconPack ?? this.iconPack,
      iconMotion: iconMotion ?? this.iconMotion,
      highlightStyle: highlightStyle ?? this.highlightStyle,
      navBarStyle: navBarStyle ?? this.navBarStyle,
      radiusSm: radiusSm ?? this.radiusSm,
      radiusMd: radiusMd ?? this.radiusMd,
      radiusLg: radiusLg ?? this.radiusLg,
      radiusXl: radiusXl ?? this.radiusXl,
      buttonRadius: buttonRadius ?? this.buttonRadius,
    );
  }

  @override
  ElaraStyleTokens lerp(ThemeExtension<ElaraStyleTokens>? other, double t) {
    if (other is! ElaraStyleTokens) return this;
    return ElaraStyleTokens(
      cardStyle: t < 0.5 ? cardStyle : other.cardStyle,
      cornerStyle: t < 0.5 ? cornerStyle : other.cornerStyle,
      typographyStyle: t < 0.5 ? typographyStyle : other.typographyStyle,
      iconPack: t < 0.5 ? iconPack : other.iconPack,
      iconMotion: t < 0.5 ? iconMotion : other.iconMotion,
      highlightStyle: t < 0.5 ? highlightStyle : other.highlightStyle,
      navBarStyle: t < 0.5 ? navBarStyle : other.navBarStyle,
      radiusSm: lerpDouble(radiusSm, other.radiusSm, t)!,
      radiusMd: lerpDouble(radiusMd, other.radiusMd, t)!,
      radiusLg: lerpDouble(radiusLg, other.radiusLg, t)!,
      radiusXl: lerpDouble(radiusXl, other.radiusXl, t)!,
      buttonRadius: lerpDouble(buttonRadius, other.buttonRadius, t)!,
    );
  }
}

extension ElaraStyleContext on BuildContext {
  ElaraStyleTokens get elaraStyles =>
      Theme.of(this).extension<ElaraStyleTokens>() ?? ElaraStyleTokens.defaults;
}
