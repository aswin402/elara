import 'dart:math';

import 'package:drift/drift.dart';

import '../../../app/constants/app_constants.dart';
import '../../../core/database/app_database.dart';
import '../../../core/utils/date_utils.dart';
import '../../../shared/models/vocabulary_models.dart';
import '../domain/quiz_models.dart';
import '../domain/quiz_repository.dart';

class DriftQuizRepository implements QuizRepository {
  DriftQuizRepository(this._db, {Random? random})
      : _random = random ?? Random.secure();

  final AppDatabase _db;
  final Random _random;

  String _nextQuizId() {
    final buf = StringBuffer('qz_');
    for (var i = 0; i < 4; i++) {
      buf.write(_random.nextInt(0x100000000).toRadixString(16).padLeft(8, '0'));
    }
    return buf.toString();
  }

  @override
  Future<void> saveQuizResult({
    required QuizType quizType,
    required int score,
    required int totalQuestions,
    required Map<String, bool> wordOutcomes,
    int? dailyGoal,
    DateTime? completedAt,
  }) async {
    final now = completedAt ?? DateTime.now();
    final dateKey = ElaraDateUtils.toLocalDateKey(now);
    final nextReview = ElaraDateUtils.startOfLocalDay(now, daysAhead: 1);

    await _db.transaction(() async {
      await _db.into(_db.quizResults).insert(
            QuizResultsCompanion.insert(
              id: _nextQuizId(),
              quizType: quizType.name,
              score: score,
              totalQuestions: totalQuestions,
              completedAt: Value(now),
            ),
          );

      // Fetch existing progress rows in a single batched lookup, then update.
      final outcomeIds = wordOutcomes.keys.toList();
      final existingByWord = <String, UserProgressTableData>{};
      for (var i = 0;
          i < outcomeIds.length;
          i += AppConstants.sqlInClauseChunkSize) {
        final chunk = outcomeIds.sublist(
          i,
          (i + AppConstants.sqlInClauseChunkSize).clamp(0, outcomeIds.length),
        );
        final rows = await (_db.select(_db.userProgressTable)
              ..where((t) => t.wordId.isIn(chunk)))
            .get();
        for (final row in rows) {
          existingByWord[row.wordId] = row;
        }
      }

      await _db.batch((batch) {
        for (final entry in wordOutcomes.entries) {
          final existing = existingByWord[entry.key];
          if (existing != null) {
            batch.update(
              _db.userProgressTable,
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
              where: (t) => t.id.equals(existing.id),
            );
          } else {
            batch.insert(
              _db.userProgressTable,
              UserProgressTableCompanion.insert(
                id: 'up_${entry.key}',
                wordId: entry.key,
                status: Value(LearningStatus.learning.dbValue),
                reviewCount: const Value(1),
                correctCount: Value(entry.value ? 1 : 0),
                incorrectCount: Value(entry.value ? 0 : 1),
                lastReviewedAt: Value(now),
                nextReviewAt: Value(nextReview),
              ),
            );
          }
        }
      });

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
              goalTarget: Value(
                activity?.goalTarget ??
                    dailyGoal ??
                    AppConstants.defaultDailyGoal,
              ),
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
