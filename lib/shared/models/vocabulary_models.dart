import 'package:freezed_annotation/freezed_annotation.dart';

part 'vocabulary_models.freezed.dart';
part 'vocabulary_models.g.dart';

enum DifficultyLevel {
  @JsonValue('beginner')
  beginner,
  @JsonValue('intermediate')
  intermediate,
  @JsonValue('advanced')
  advanced;

  String get label => switch (this) {
        DifficultyLevel.beginner => 'Beginner',
        DifficultyLevel.intermediate => 'Intermediate',
        DifficultyLevel.advanced => 'Advanced',
      };

  String get dbValue => name;

  static DifficultyLevel fromString(String value) {
    return DifficultyLevel.values.firstWhere(
      (e) => e.name == value.toLowerCase().trim(),
      orElse: () => DifficultyLevel.intermediate,
    );
  }
}

enum LearningStatus {
  newWord('new', 'New'),
  learning('learning', 'Learning'),
  learned('learned', 'Learned'),
  mastered('mastered', 'Mastered');

  const LearningStatus(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static LearningStatus fromString(String value) {
    return LearningStatus.values.firstWhere(
      (e) => e.dbValue == value.toLowerCase().trim(),
      orElse: () => LearningStatus.newWord,
    );
  }
}

@freezed
abstract class CategoryModel with _$CategoryModel {
  const factory CategoryModel({
    required String id,
    required String name,
    required String description,
    @Default(0) int sortOrder,
    @Default(0) int wordCount,
  }) = _CategoryModel;

  factory CategoryModel.fromJson(Map<String, dynamic> json) =>
      _$CategoryModelFromJson(json);
}

@freezed
abstract class WordExampleModel with _$WordExampleModel {
  const factory WordExampleModel({
    required String id,
    required String sentence,
    @Default('') String explanation,
  }) = _WordExampleModel;

  factory WordExampleModel.fromJson(Map<String, dynamic> json) =>
      _$WordExampleModelFromJson(json);
}

@freezed
abstract class WordPhraseModel with _$WordPhraseModel {
  const factory WordPhraseModel({
    required String id,
    required String phrase,
    @Default('') String meaning,
    @Default('') String example,
  }) = _WordPhraseModel;

  factory WordPhraseModel.fromJson(Map<String, dynamic> json) =>
      _$WordPhraseModelFromJson(json);
}

@freezed
abstract class WordProgressModel with _$WordProgressModel {
  const factory WordProgressModel({
    required String wordId,
    @Default(LearningStatus.newWord) LearningStatus status,
    @Default(0) int reviewCount,
    @Default(0) int correctCount,
    @Default(0) int incorrectCount,
    @Default(3) int confidence,
    @Default(2.5) double easeFactor,
    @Default(0) int intervalDays,
    DateTime? learnedAt,
    DateTime? lastReviewedAt,
    DateTime? nextReviewAt,
  }) = _WordProgressModel;
}

@freezed
abstract class WordSummaryModel with _$WordSummaryModel {
  const factory WordSummaryModel({
    required String id,
    required String word,
    required String phonetic,
    required String partOfSpeech,
    required String definition,
    required DifficultyLevel difficulty,
    required String categoryId,
    required String categoryName,
    @Default(false) bool isBookmarked,
    @Default(LearningStatus.newWord) LearningStatus status,
  }) = _WordSummaryModel;
}

@freezed
abstract class WordDetailModel with _$WordDetailModel {
  const factory WordDetailModel({
    required String id,
    required String word,
    required String pronunciation,
    required String phonetic,
    required String partOfSpeech,
    required String definition,
    @Default('') String detailedMeaning,
    required String usage,
    required DifficultyLevel difficulty,
    required String categoryId,
    required String categoryName,
    String? audioUrl,
    @Default([]) List<String> synonyms,
    @Default([]) List<String> antonyms,
    @Default([]) List<WordPhraseModel> phrases,
    @Default([]) List<WordExampleModel> examples,
    @Default(false) bool isBookmarked,
    WordProgressModel? progress,
  }) = _WordDetailModel;
}
