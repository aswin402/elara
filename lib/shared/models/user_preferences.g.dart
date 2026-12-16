// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_preferences.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserPreferences _$UserPreferencesFromJson(Map<String, dynamic> json) =>
    _UserPreferences(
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
          $enumDecodeNullable(
            _$ThemePreferenceEnumMap,
            json['themePreference'],
          ) ??
          ThemePreference.system,
      notificationsEnabled: json['notificationsEnabled'] as bool? ?? false,
      reminderHour: (json['reminderHour'] as num?)?.toInt() ?? 9,
      reminderMinute: (json['reminderMinute'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$UserPreferencesToJson(_UserPreferences instance) =>
    <String, dynamic>{
      'onboardingCompleted': instance.onboardingCompleted,
      'englishLevel': _$DifficultyLevelEnumMap[instance.englishLevel]!,
      'dailyWordGoal': instance.dailyWordGoal,
      'primaryGoal': _$LearningGoalEnumMap[instance.primaryGoal]!,
      'interestCategoryIds': instance.interestCategoryIds,
      'themePreference': _$ThemePreferenceEnumMap[instance.themePreference]!,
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
