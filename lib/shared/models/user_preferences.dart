import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'vocabulary_models.dart';

part 'user_preferences.freezed.dart';
part 'user_preferences.g.dart';

enum LearningGoal {
  @JsonValue('everyday_communication')
  everydayCommunication(
    'everyday_communication',
    'Everyday communication',
    'Speak with warmth and clarity in daily life.',
    {'everyday', 'communication', 'expression', 'common'},
  ),
  @JsonValue('professional_english')
  professionalEnglish(
    'professional_english',
    'Professional English',
    'Communicate crisply across meetings and writing.',
    {'professional', 'business', 'communication', 'workplace'},
  ),
  @JsonValue('academic_english')
  academicEnglish(
    'academic_english',
    'Academic English',
    'Articulate complex ideas with precision.',
    {'academic', 'thinking', 'idea', 'advanced', 'analysis'},
  ),
  @JsonValue('vocabulary_improvement')
  vocabularyImprovement(
    'vocabulary_improvement',
    'Vocabulary improvement',
    'Steadily broaden your active English lexicon.',
    {'advanced', 'descriptive', 'thinking', 'nuance'},
  ),
  @JsonValue('better_self_expression')
  betterSelfExpression(
    'better_self_expression',
    'Better self-expression',
    'Find the exact word for subtle thoughts and feelings.',
    {'emotion', 'personality', 'relationship', 'descriptive', 'feeling'},
  );

  const LearningGoal(
    this.jsonKey,
    this.label,
    this.description,
    this.categoryKeywords,
  );

  final String jsonKey;
  final String label;
  final String description;

  /// Semantic keywords matched dynamically against category names/descriptions
  /// so daily word ranking stays resilient even if remote category IDs change.
  final Set<String> categoryKeywords;

  bool matchesCategory({required String name, required String description}) {
    final haystack = '${name.toLowerCase()} ${description.toLowerCase()}';
    return categoryKeywords.any(haystack.contains);
  }

  static LearningGoal fromString(String value) {
    final normalized = value.trim().toLowerCase();
    for (final goal in LearningGoal.values) {
      if (goal.name.toLowerCase() == normalized || goal.jsonKey == normalized) {
        return goal;
      }
    }
    return LearningGoal.everydayCommunication;
  }
}

enum ThemePreference {
  @JsonValue('system')
  system('System'),
  @JsonValue('light')
  light('Light'),
  @JsonValue('dark')
  dark('Dark');

  const ThemePreference(this.label);

  final String label;

  ThemeMode get themeMode => switch (this) {
        ThemePreference.system => ThemeMode.system,
        ThemePreference.light => ThemeMode.light,
        ThemePreference.dark => ThemeMode.dark,
      };

  static ThemePreference fromString(String value) {
    final normalized = value.trim().toLowerCase();
    for (final pref in ThemePreference.values) {
      if (pref.name == normalized) return pref;
    }
    return ThemePreference.system;
  }
}

/// Editorial color palette presets applied across Light & Dark themes.
enum ColorPalettePreset {
  @JsonValue('slate_editorial')
  slateEditorial('Slate'),
  @JsonValue('sage_botanical')
  sageBotanical('Sage'),
  @JsonValue('warm_terracotta')
  warmTerracotta('Terracotta'),
  @JsonValue('indigo_ink')
  indigoInk('Indigo'),
  @JsonValue('monochrome_gallery')
  monochromeGallery('Monochrome');

  const ColorPalettePreset(this.label);

  final String label;
}

/// Surface treatment applied across all `ElaraCard` and tile components.
enum CardStylePreset {
  @JsonValue('tonal')
  tonal('Tonal'),
  @JsonValue('outlined')
  outlined('Outlined'),
  @JsonValue('elevated')
  elevated('Elevated'),
  @JsonValue('flat')
  flat('Flat');

  const CardStylePreset(this.label);

  final String label;
}

/// Corner geometry applied across cards, inputs, pills, buttons, and docks.
enum CornerStylePreset {
  @JsonValue('sharp')
  sharp('Sharp'),
  @JsonValue('balanced')
  balanced('Balanced'),
  @JsonValue('soft')
  soft('Soft');

  const CornerStylePreset(this.label);

  final String label;
}

/// Font pairing voice applied across featured words, headings, and reading copy.
enum TypographyStylePreset {
  @JsonValue('editorial_serif')
  editorialSerif('Editorial', 'Noto Serif · Fine-paper gallery'),
  @JsonValue('apple_minimal')
  appleMinimal('Apple Minimal', 'Inter · Crisp Swiss clarity'),
  @JsonValue('luxury_couture')
  luxuryCouture('Luxury Couture', 'Cormorant · High-fashion serif'),
  @JsonValue('maison_editorial')
  maisonEditorial('Maison Serif', 'Playfair · Luxury magazine'),
  @JsonValue('classic_book')
  classicBook('Classic Book', 'Newsreader · Literary reader'),
  @JsonValue('modern_sans')
  modernSans('Modern Luxury', 'Plus Jakarta · Refined sans'),
  @JsonValue('minimal_swiss')
  minimalSwiss('Minimal Swiss', 'DM Sans · Clean geometric'),
  @JsonValue('open_mono')
  openMono('OpenMono', 'OpenMono · Precision monospace');

  const TypographyStylePreset(this.label, this.subtitle);

  final String label;
  final String subtitle;
}

/// Curated vector icon family applied across navigation, actions, and screens.
enum IconPackPreset {
  @JsonValue('huge_rounded')
  hugeRounded('HugeIcons', '1.7px rounded strokes'),
  @JsonValue('lucide_minimal')
  lucideMinimal('Lucide', 'Crisp geometric lines'),
  @JsonValue('editorial_thin')
  editorialThin('Fine Line', '1.2px luxury hairline'),
  @JsonValue('classic_material')
  classicMaterial('Classic', 'Material rounded');

  const IconPackPreset(this.label, this.subtitle);

  final String label;
  final String subtitle;
}

/// Micro-animation style applied to interactive icons on state change & hover.
enum IconMotionPreset {
  @JsonValue('morph')
  morph('Morph', 'Spring state morph'),
  @JsonValue('lively')
  lively('Lively', 'Bounce & hover tilt'),
  @JsonValue('subtle')
  subtle('Subtle', 'Gentle fade'),
  @JsonValue('still')
  still('Still', 'No motion');

  const IconMotionPreset(this.label, this.subtitle);

  final String label;
  final String subtitle;
}

/// Visual emphasis applied to target words inside contextual usage examples.
enum HighlightStylePreset {
  @JsonValue('underline')
  underline('Underline'),
  @JsonValue('pill_fill')
  pillFill('Soft Fill'),
  @JsonValue('bold_accent')
  boldAccent('Bold Accent');

  const HighlightStylePreset(this.label);

  final String label;
}

/// Navigation bar appearance preset.
enum NavBarStylePreset {
  @JsonValue('frosted_glass')
  frostedGlass('Frosted Glass'),
  @JsonValue('floating_capsule')
  floatingCapsule('Floating Pill'),
  @JsonValue('solid_minimal')
  solidMinimal('Solid Bar');

  const NavBarStylePreset(this.label);

  final String label;
}

/// Home page visual context card artwork variants.
enum VisualPlateVariant {
  @JsonValue('misty_valley')
  mistyValley('Misty Valley'),
  @JsonValue('coastal_horizon')
  coastalHorizon('Coastal Mist'),
  @JsonValue('rolling_dunes')
  rollingDunes('Quiet Dunes'),
  @JsonValue('botanical_mist')
  botanicalMist('Botanical'),
  @JsonValue('geometric_zen')
  geometricZen('Editorial Arcs'),
  @JsonValue('compact_none')
  compactNone('Minimal Card');

  const VisualPlateVariant(this.label);

  final String label;
}

@freezed
abstract class UserPreferences with _$UserPreferences {
  const factory UserPreferences({
    @Default(false) bool onboardingCompleted,
    @Default(DifficultyLevel.intermediate) DifficultyLevel englishLevel,
    @Default(5) int dailyWordGoal,
    @Default(LearningGoal.everydayCommunication) LearningGoal primaryGoal,
    @Default([]) List<String> interestCategoryIds,
    @Default(ThemePreference.system) ThemePreference themePreference,
    @Default(ColorPalettePreset.slateEditorial) ColorPalettePreset colorPalette,
    @Default(CardStylePreset.tonal) CardStylePreset cardStyle,
    @Default(CornerStylePreset.balanced) CornerStylePreset cornerStyle,
    @Default(TypographyStylePreset.editorialSerif)
    TypographyStylePreset typographyStyle,
    @Default(IconPackPreset.hugeRounded) IconPackPreset iconPack,
    @Default(IconMotionPreset.morph) IconMotionPreset iconMotion,
    @Default(HighlightStylePreset.underline)
    HighlightStylePreset highlightStyle,
    @Default(NavBarStylePreset.frostedGlass) NavBarStylePreset navBarStyle,
    @Default(VisualPlateVariant.mistyValley)
    VisualPlateVariant visualPlateVariant,
    @Default(false) bool notificationsEnabled,
    @Default(9) int reminderHour,
    @Default(0) int reminderMinute,
  }) = _UserPreferences;

  factory UserPreferences.fromJson(Map<String, dynamic> json) =>
      _$UserPreferencesFromJson(json);
}
