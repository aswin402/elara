import '../../../shared/models/user_preferences.dart';
import '../../../shared/models/vocabulary_models.dart';

class DailyLessonItem {
  const DailyLessonItem({
    required this.lessonId,
    required this.position,
    required this.completed,
    required this.word,
  });

  final String lessonId;
  final int position;
  final bool completed;
  final WordDetailModel word;
}

class DailySession {
  const DailySession({
    required this.dateKey,
    required this.dailyGoal,
    required this.items,
  });

  final String dateKey;
  final int dailyGoal;
  final List<DailyLessonItem> items;

  int get completedCount => items.where((i) => i.completed).length;
  int get totalCount => items.length;
  bool get isCompleted => totalCount > 0 && completedCount >= totalCount;
  double get progress => totalCount == 0 ? 0 : completedCount / totalCount;
}

abstract interface class DailyLearningRepository {
  Future<DailySession> getTodaySession(
    UserPreferences preferences, {
    DateTime? now,
  });

  Future<void> markWordLearned({
    required String wordId,
    required int dailyGoal,
    DateTime? now,
  });
}
