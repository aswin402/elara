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

@freezed
abstract class UserPreferences with _$UserPreferences {
  const factory UserPreferences({
    @Default(false) bool onboardingCompleted,
    @Default(DifficultyLevel.intermediate) DifficultyLevel englishLevel,
    @Default(5) int dailyWordGoal,
    @Default(LearningGoal.everydayCommunication) LearningGoal primaryGoal,
    @Default([]) List<String> interestCategoryIds,
    @Default(ThemePreference.system) ThemePreference themePreference,
    @Default(false) bool notificationsEnabled,
    @Default(9) int reminderHour,
    @Default(0) int reminderMinute,
  }) = _UserPreferences;

  factory UserPreferences.fromJson(Map<String, dynamic> json) =>
      _$UserPreferencesFromJson(json);
}
