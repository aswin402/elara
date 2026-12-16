import 'quiz_models.dart';

abstract interface class QuizRepository {
  Future<void> saveQuizResult({
    required QuizType quizType,
    required int score,
    required int totalQuestions,
    required Map<String, bool> wordOutcomes,
    int? dailyGoal,
    DateTime? completedAt,
  });

  Future<List<QuizResultSummary>> getRecentResults({int limit = 20});
}
