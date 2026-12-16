import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'vocabulary_models.dart';

part 'user_preferences.freezed.dart';
part 'user_preferences.g.dart';

enum LearningGoal {
  @JsonValue('everyday_communication')
  everydayCommunication('Everyday communication', 'Speak with warmth and clarity in daily life.'),
  @JsonValue('professional_english')
  professionalEnglish('Professional English', 'Communicate crisply across meetings and writing.'),
  @JsonValue('academic_english')
  academicEnglish('Academic English', 'Articulate complex ideas with precision.'),
  @JsonValue('vocabulary_improvement')
  vocabularyImprovement('Vocabulary improvement', 'Steadily broaden your active English lexicon.'),
  @JsonValue('better_self_expression')
  betterSelfExpression('Better self-expression', 'Find the exact word for subtle thoughts and feelings.');

  const LearningGoal(this.label, this.description);

  final String label;
  final String description;

  static LearningGoal fromString(String value) {
    return LearningGoal.values.firstWhere(
      (g) => g.name == value,
      orElse: () => LearningGoal.everydayCommunication,
    );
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
    return ThemePreference.values.firstWhere(
      (t) => t.name == value,
      orElse: () => ThemePreference.system,
    );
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
