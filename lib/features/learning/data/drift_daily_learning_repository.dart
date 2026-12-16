import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/date_utils.dart';
import '../../../shared/models/user_preferences.dart';
import '../../../shared/models/vocabulary_models.dart';
import '../../vocabulary/domain/vocabulary_repository.dart';
import '../domain/daily_learning_repository.dart';

class DriftDailyLearningRepository implements DailyLearningRepository {
  DriftDailyLearningRepository(this._db, this._vocabularyRepo);

  final AppDatabase _db;
  final VocabularyRepository _vocabularyRepo;

  @override
  Future<DailySession> getTodaySession(
    UserPreferences preferences, {
    DateTime? now,
  }) async {
    final current = now ?? DateTime.now();
    final dateKey = ElaraDateUtils.toLocalDateKey(current);
    final goal = preferences.dailyWordGoal.clamp(1, 20);

    var lessons = await (_db.select(_db.dailyLessons)
          ..where((t) => t.date.equals(dateKey))
          ..orderBy([(t) => OrderingTerm.asc(t.position)]))
        .get();

    // Remove unpublished / deleted words from today's queue if any were soft-deleted via sync.
    final publishedRows = await (_db.select(_db.words)
          ..where((t) => t.published.equals(true) & t.deletedAt.isNull()))
        .get();
    final publishedMap = {for (final w in publishedRows) w.id: w};

    lessons = lessons.where((l) => publishedMap.containsKey(l.wordId)).toList();

    // Generate or top up today's lesson to match the user's daily word goal.
    if (lessons.length < goal && publishedRows.isNotEmpty) {
      final existingIds = lessons.map((l) => l.wordId).toSet();
      final needed = goal - lessons.length;
      final selected = await _selectCandidateWords(
        allPublished: publishedRows,
        excludeWordIds: existingIds,
        preferences: preferences,
        count: needed,
      );

      final startPos = lessons.isEmpty
          ? 0
          : lessons.map((l) => l.position).reduce((a, b) => a > b ? a : b) + 1;

      await _db.transaction(() async {
        for (var i = 0; i < selected.length; i++) {
          final word = selected[i];
          await _db.into(_db.dailyLessons).insertOnConflictUpdate(
                DailyLessonsCompanion.insert(
                  id: 'dl_${dateKey}_${word.id}',
                  date: dateKey,
                  wordId: word.id,
                  difficulty: word.difficulty,
                  position: startPos + i,
                ),
              );
        }
      });

      lessons = await (_db.select(_db.dailyLessons)
            ..where((t) => t.date.equals(dateKey))
            ..orderBy([(t) => OrderingTerm.asc(t.position)]))
          .get();
      lessons =
          lessons.where((l) => publishedMap.containsKey(l.wordId)).toList();
    }

    // Limit displayed session to user's dailyGoal unless they already completed more.
    final completedCount = lessons.where((l) => l.completed).length;
    final visibleCount = completedCount > goal ? completedCount : goal;
    final visibleLessons = lessons.take(visibleCount).toList();

    final details = await _vocabularyRepo.getWordDetailsByIds(
      visibleLessons.map((l) => l.wordId).toList(),
    );
    final detailMap = {for (final d in details) d.id: d};

    final items = <DailyLessonItem>[];
    for (final lesson in visibleLessons) {
      final detail = detailMap[lesson.wordId];
      if (detail == null) continue;
      items.add(
        DailyLessonItem(
          lessonId: lesson.id,
          position: lesson.position,
          completed: lesson.completed,
          word: detail,
        ),
      );
    }

    return DailySession(
      dateKey: dateKey,
      dailyGoal: goal,
      items: items,
    );
  }

  Future<List<Word>> _selectCandidateWords({
    required List<Word> allPublished,
    required Set<String> excludeWordIds,
    required UserPreferences preferences,
    required int count,
  }) async {
    final progresses = await _db.select(_db.userProgressTable).get();
    final progressByWord = {for (final p in progresses) p.wordId: p};

    final preferredCategories = {
      ...preferences.interestCategoryIds,
      ..._goalCategoryHints(preferences.primaryGoal),
    };

    final candidates =
        allPublished.where((w) => !excludeWordIds.contains(w.id)).toList();

    int scoreWord(Word w) {
      var score = 0;
      final prog = progressByWord[w.id];
      final status = prog?.status ?? 'new';

      // Strongly prioritize unlearned words first.
      if (status == 'new') {
        score += 1000;
      } else if (status == 'learning') {
        score += 500;
      } else {
        score += 100;
      }

      // Match selected English proficiency level.
      if (w.difficulty == preferences.englishLevel.dbValue) {
        score += 200;
      } else if (_isAdjacentLevel(w.difficulty, preferences.englishLevel)) {
        score += 100;
      }

      // Favor user's chosen learning goal & interest categories.
      if (preferredCategories.contains(w.categoryId)) {
        score += 80;
      }

      return score;
    }

    candidates.sort((a, b) {
      final diff = scoreWord(b).compareTo(scoreWord(a));
      if (diff != 0) return diff;
      // Deterministic tie-breaker so offline sessions stay stable.
      return a.id.compareTo(b.id);
    });

    return candidates.take(count).toList();
  }

  bool _isAdjacentLevel(String raw, DifficultyLevel target) {
    final level = DifficultyLevel.fromString(raw);
    return (level.index - target.index).abs() == 1;
  }

  List<String> _goalCategoryHints(LearningGoal goal) {
    return switch (goal) {
      LearningGoal.everydayCommunication => [
          'cat_everyday',
          'cat_communication',
          'cat_expressions',
        ],
      LearningGoal.professionalEnglish => [
          'cat_professional',
          'cat_business',
          'cat_communication',
        ],
      LearningGoal.academicEnglish => [
          'cat_academic',
          'cat_thinking',
          'cat_advanced',
        ],
      LearningGoal.vocabularyImprovement => [
          'cat_advanced',
          'cat_descriptive',
          'cat_thinking',
        ],
      LearningGoal.betterSelfExpression => [
          'cat_emotions',
          'cat_personality',
          'cat_relationships',
          'cat_descriptive',
        ],
    };
  }

  @override
  Future<void> markWordLearned({
    required String wordId,
    required int dailyGoal,
    DateTime? now,
  }) async {
    final current = now ?? DateTime.now();
    final dateKey = ElaraDateUtils.toLocalDateKey(current);

    await _db.transaction(() async {
      // 1. Update today's lesson entry if present.
      final lesson = await (_db.select(_db.dailyLessons)
            ..where((t) => t.date.equals(dateKey) & t.wordId.equals(wordId)))
          .getSingleOrNull();

      final alreadyCompletedToday = lesson?.completed ?? false;
      if (lesson != null && !lesson.completed) {
        await (_db.update(_db.dailyLessons)
              ..where((t) => t.id.equals(lesson.id)))
            .write(
          DailyLessonsCompanion(
            completed: const Value(true),
            completedAt: Value(current),
          ),
        );
      }

      // 2. Upsert user_progress and schedule initial spaced-repetition review (+1 day).
      final existingProgress = await (_db.select(_db.userProgressTable)
            ..where((t) => t.wordId.equals(wordId)))
          .getSingleOrNull();

      final nextReview = current.add(const Duration(days: 1));
      final wasAlreadyLearned = existingProgress != null &&
          (existingProgress.status == LearningStatus.learned.dbValue ||
              existingProgress.status == LearningStatus.mastered.dbValue);

      if (existingProgress == null) {
        await _db.into(_db.userProgressTable).insert(
              UserProgressTableCompanion.insert(
                id: 'up_$wordId',
                wordId: wordId,
                status: Value(LearningStatus.learned.dbValue),
                reviewCount: const Value(0),
                correctCount: const Value(0),
                incorrectCount: const Value(0),
                confidence: const Value(3),
                easeFactor: const Value(2.5),
                intervalDays: const Value(1),
                learnedAt: Value(current),
                lastReviewedAt: Value(current),
                nextReviewAt: Value(nextReview),
              ),
            );
      } else if (!wasAlreadyLearned) {
        await (_db.update(_db.userProgressTable)
              ..where((t) => t.id.equals(existingProgress.id)))
            .write(
          UserProgressTableCompanion(
            status: Value(LearningStatus.learned.dbValue),
            intervalDays: Value(
              existingProgress.intervalDays < 1
                  ? 1
                  : existingProgress.intervalDays,
            ),
            learnedAt: Value(existingProgress.learnedAt ?? current),
            lastReviewedAt: Value(current),
            nextReviewAt: Value(existingProgress.nextReviewAt ?? nextReview),
          ),
        );
      }

      // 3. Record local daily activity and check whether the daily goal is met.
      final shouldIncrementToday =
          !alreadyCompletedToday && (lesson != null || !wasAlreadyLearned);
      final activity = await (_db.select(_db.dailyActivity)
            ..where((t) => t.date.equals(dateKey)))
          .getSingleOrNull();

      final nextWordsLearned =
          (activity?.wordsLearned ?? 0) + (shouldIncrementToday ? 1 : 0);
      final goalMet = (activity?.goalMet ?? false) || nextWordsLearned >= dailyGoal;

      await _db.into(_db.dailyActivity).insertOnConflictUpdate(
            DailyActivityCompanion.insert(
              date: dateKey,
              wordsLearned: Value(nextWordsLearned),
              wordsReviewed: Value(activity?.wordsReviewed ?? 0),
              quizzesCompleted: Value(activity?.quizzesCompleted ?? 0),
              goalMet: Value(goalMet),
              goalTarget: Value(dailyGoal),
              updatedAt: Value(current),
            ),
          );
    });
  }
}
