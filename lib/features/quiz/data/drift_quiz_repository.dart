import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/date_utils.dart';
import '../../../shared/models/vocabulary_models.dart';
import '../domain/quiz_models.dart';
import '../domain/quiz_repository.dart';

class DriftQuizRepository implements QuizRepository {
  DriftQuizRepository(this._db);

  final AppDatabase _db;

  @override
  Future<void> saveQuizResult({
    required QuizType quizType,
    required int score,
    required int totalQuestions,
    required Map<String, bool> wordOutcomes,
    DateTime? completedAt,
  }) async {
    final now = completedAt ?? DateTime.now();
    final dateKey = ElaraDateUtils.toLocalDateKey(now);

    await _db.transaction(() async {
      await _db.into(_db.quizResults).insert(
            QuizResultsCompanion.insert(
              id: 'qz_${now.microsecondsSinceEpoch}_${quizType.name}',
              quizType: quizType.name,
              score: score,
              totalQuestions: totalQuestions,
              completedAt: Value(now),
            ),
          );

      // Update per-word accuracy counters gently without overwriting SRS intervals.
      for (final entry in wordOutcomes.entries) {
        final existing = await (_db.select(_db.userProgressTable)
              ..where((t) => t.wordId.equals(entry.key)))
            .getSingleOrNull();
        if (existing != null) {
          await (_db.update(_db.userProgressTable)
                ..where((t) => t.id.equals(existing.id)))
              .write(
            UserProgressTableCompanion(
              correctCount: Value(
                existing.correctCount + (entry.value ? 1 : 0),
              ),
              incorrectCount: Value(
                existing.incorrectCount + (entry.value ? 0 : 1),
              ),
              reviewCount: Value(existing.reviewCount + 1),
              lastReviewedAt: Value(now),
            ),
          );
        } else {
          await _db.into(_db.userProgressTable).insert(
                UserProgressTableCompanion.insert(
                  id: 'up_${entry.key}',
                  wordId: entry.key,
                  status: Value(
                    entry.value
                        ? LearningStatus.learning.dbValue
                        : LearningStatus.learning.dbValue,
                  ),
                  reviewCount: const Value(1),
                  correctCount: Value(entry.value ? 1 : 0),
                  incorrectCount: Value(entry.value ? 0 : 1),
                  lastReviewedAt: Value(now),
                  nextReviewAt: Value(now.add(const Duration(days: 1))),
                ),
              );
        }
      }

      final activity = await (_db.select(_db.dailyActivity)
            ..where((t) => t.date.equals(dateKey)))
          .getSingleOrNull();

      await _db.into(_db.dailyActivity).insertOnConflictUpdate(
            DailyActivityCompanion.insert(
              date: dateKey,
              wordsLearned: Value(activity?.wordsLearned ?? 0),
              wordsReviewed: Value(activity?.wordsReviewed ?? 0),
              quizzesCompleted: Value((activity?.quizzesCompleted ?? 0) + 1),
              goalMet: Value(activity?.goalMet ?? false),
              goalTarget: Value(activity?.goalTarget ?? 5),
              updatedAt: Value(now),
            ),
          );
    });
  }

  @override
  Future<List<QuizResultSummary>> getRecentResults({int limit = 20}) async {
    final rows = await (_db.select(_db.quizResults)
          ..orderBy([(t) => OrderingTerm.desc(t.completedAt)])
          ..limit(limit))
        .get();

    return rows
        .map(
          (r) => QuizResultSummary(
            id: r.id,
            quizType: QuizType.fromString(r.quizType),
            score: r.score,
            totalQuestions: r.totalQuestions,
            completedAt: r.completedAt,
          ),
        )
        .toList();
  }
}
