// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_preferences.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserPreferences _$UserPreferencesFromJson(
  Map<String, dynamic> json,
) => _UserPreferences(
  onboardingCompleted: json['onboardingCompleted'] as bool? ?? false,
  englishLevel:
      $enumDecodeNullable(_$DifficultyLevelEnumMap, json['englishLevel']) ??
      DifficultyLevel.intermediate,
  dailyWordGoal: (json['dailyWordGoal'] as num?)?.toInt() ?? 5,
  primaryGoal:
      $enumDecodeNullable(_$LearningGoalEnumMap, json['primaryGoal']) ??
      LearningGoal.everydayCommunication,
  interestCategoryIds:
      (json['interestCategoryIds'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
  themePreference:
      $enumDecodeNullable(_$ThemePreferenceEnumMap, json['themePreference']) ??
      ThemePreference.system,
  colorPalette:
      $enumDecodeNullable(_$ColorPalettePresetEnumMap, json['colorPalette']) ??
      ColorPalettePreset.slateEditorial,
  cardStyle:
      $enumDecodeNullable(_$CardStylePresetEnumMap, json['cardStyle']) ??
      CardStylePreset.tonal,
  cornerStyle:
      $enumDecodeNullable(_$CornerStylePresetEnumMap, json['cornerStyle']) ??
      CornerStylePreset.balanced,
  typographyStyle:
      $enumDecodeNullable(
        _$TypographyStylePresetEnumMap,
        json['typographyStyle'],
      ) ??
      TypographyStylePreset.editorialSerif,
  iconPack:
      $enumDecodeNullable(_$IconPackPresetEnumMap, json['iconPack']) ??
      IconPackPreset.hugeRounded,
  iconMotion:
      $enumDecodeNullable(_$IconMotionPresetEnumMap, json['iconMotion']) ??
      IconMotionPreset.morph,
  highlightStyle:
      $enumDecodeNullable(
        _$HighlightStylePresetEnumMap,
        json['highlightStyle'],
      ) ??
      HighlightStylePreset.underline,
  navBarStyle:
      $enumDecodeNullable(_$NavBarStylePresetEnumMap, json['navBarStyle']) ??
      NavBarStylePreset.frostedGlass,
  visualPlateVariant:
      $enumDecodeNullable(
        _$VisualPlateVariantEnumMap,
        json['visualPlateVariant'],
      ) ??
      VisualPlateVariant.mistyValley,
  notificationsEnabled: json['notificationsEnabled'] as bool? ?? false,
  reminderHour: (json['reminderHour'] as num?)?.toInt() ?? 9,
  reminderMinute: (json['reminderMinute'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$UserPreferencesToJson(
  _UserPreferences instance,
) => <String, dynamic>{
  'onboardingCompleted': instance.onboardingCompleted,
  'englishLevel': _$DifficultyLevelEnumMap[instance.englishLevel]!,
  'dailyWordGoal': instance.dailyWordGoal,
  'primaryGoal': _$LearningGoalEnumMap[instance.primaryGoal]!,
  'interestCategoryIds': instance.interestCategoryIds,
  'themePreference': _$ThemePreferenceEnumMap[instance.themePreference]!,
  'colorPalette': _$ColorPalettePresetEnumMap[instance.colorPalette]!,
  'cardStyle': _$CardStylePresetEnumMap[instance.cardStyle]!,
  'cornerStyle': _$CornerStylePresetEnumMap[instance.cornerStyle]!,
  'typographyStyle': _$TypographyStylePresetEnumMap[instance.typographyStyle]!,
  'iconPack': _$IconPackPresetEnumMap[instance.iconPack]!,
  'iconMotion': _$IconMotionPresetEnumMap[instance.iconMotion]!,
  'highlightStyle': _$HighlightStylePresetEnumMap[instance.highlightStyle]!,
  'navBarStyle': _$NavBarStylePresetEnumMap[instance.navBarStyle]!,
  'visualPlateVariant':
      _$VisualPlateVariantEnumMap[instance.visualPlateVariant]!,
  'notificationsEnabled': instance.notificationsEnabled,
  'reminderHour': instance.reminderHour,
  'reminderMinute': instance.reminderMinute,
};

const _$DifficultyLevelEnumMap = {
  DifficultyLevel.beginner: 'beginner',
  DifficultyLevel.intermediate: 'intermediate',
  DifficultyLevel.advanced: 'advanced',
};

const _$LearningGoalEnumMap = {
  LearningGoal.everydayCommunication: 'everyday_communication',
  LearningGoal.professionalEnglish: 'professional_english',
  LearningGoal.academicEnglish: 'academic_english',
  LearningGoal.vocabularyImprovement: 'vocabulary_improvement',
  LearningGoal.betterSelfExpression: 'better_self_expression',
};

const _$ThemePreferenceEnumMap = {
  ThemePreference.system: 'system',
  ThemePreference.light: 'light',
  ThemePreference.dark: 'dark',
};

const _$ColorPalettePresetEnumMap = {
  ColorPalettePreset.slateEditorial: 'slate_editorial',
  ColorPalettePreset.sageBotanical: 'sage_botanical',
  ColorPalettePreset.warmTerracotta: 'warm_terracotta',
  ColorPalettePreset.indigoInk: 'indigo_ink',
  ColorPalettePreset.monochromeGallery: 'monochrome_gallery',
};

const _$CardStylePresetEnumMap = {
  CardStylePreset.tonal: 'tonal',
  CardStylePreset.outlined: 'outlined',
  CardStylePreset.elevated: 'elevated',
  CardStylePreset.flat: 'flat',
};

const _$CornerStylePresetEnumMap = {
  CornerStylePreset.sharp: 'sharp',
  CornerStylePreset.balanced: 'balanced',
  CornerStylePreset.soft: 'soft',
};

const _$TypographyStylePresetEnumMap = {
  TypographyStylePreset.editorialSerif: 'editorial_serif',
  TypographyStylePreset.appleMinimal: 'apple_minimal',
  TypographyStylePreset.luxuryCouture: 'luxury_couture',
  TypographyStylePreset.maisonEditorial: 'maison_editorial',
  TypographyStylePreset.classicBook: 'classic_book',
  TypographyStylePreset.modernSans: 'modern_sans',
  TypographyStylePreset.minimalSwiss: 'minimal_swiss',
  TypographyStylePreset.openMono: 'open_mono',
};

const _$IconPackPresetEnumMap = {
  IconPackPreset.hugeRounded: 'huge_rounded',
  IconPackPreset.lucideMinimal: 'lucide_minimal',
  IconPackPreset.editorialThin: 'editorial_thin',
  IconPackPreset.classicMaterial: 'classic_material',
};

const _$IconMotionPresetEnumMap = {
  IconMotionPreset.morph: 'morph',
  IconMotionPreset.lively: 'lively',
  IconMotionPreset.subtle: 'subtle',
  IconMotionPreset.still: 'still',
};

const _$HighlightStylePresetEnumMap = {
  HighlightStylePreset.underline: 'underline',
  HighlightStylePreset.pillFill: 'pill_fill',
  HighlightStylePreset.boldAccent: 'bold_accent',
};

const _$NavBarStylePresetEnumMap = {
  NavBarStylePreset.frostedGlass: 'frosted_glass',
  NavBarStylePreset.floatingCapsule: 'floating_capsule',
  NavBarStylePreset.solidMinimal: 'solid_minimal',
};

const _$VisualPlateVariantEnumMap = {
  VisualPlateVariant.mistyValley: 'misty_valley',
  VisualPlateVariant.coastalHorizon: 'coastal_horizon',
  VisualPlateVariant.rollingDunes: 'rolling_dunes',
  VisualPlateVariant.botanicalMist: 'botanical_mist',
  VisualPlateVariant.geometricZen: 'geometric_zen',
  VisualPlateVariant.compactNone: 'compact_none',
};
