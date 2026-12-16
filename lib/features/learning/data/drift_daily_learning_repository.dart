import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/date_utils.dart';
import '../../../shared/models/user_preferences.dart';
import '../../../shared/models/vocabulary_models.dart';
import '../../vocabulary/domain/vocabulary_repository.dart';
import '../domain/daily_learning_repository.dart';

/// Scoring weights governing offline daily word curation.
abstract final class _DailySelectionWeights {
  static const int statusNew = 1000;
  static const int statusLearning = 500;
  static const int statusLearned = 100;
  static const int exactDifficulty = 200;
  static const int adjacentDifficulty = 100;
  static const int preferredCategory = 80;

  /// Staleness bonus per day since last shown/reviewed (capped) so completed
  /// catalogs rotate smoothly instead of repeating the same 5 words forever.
  static const int maxRecencyBonus = 180;
  static const int recencyBonusPerDay = 6;
}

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

    var lessons = await _loadValidLessonsForDate(dateKey);

    // Only scan candidate words if today's lesson queue actually needs more words.
    if (lessons.length < goal) {
      final allPublished = await _loadActivePublishedWords();
      if (allPublished.isNotEmpty) {
        final existingIds = lessons.map((l) => l.wordId).toSet();
        final needed = goal - lessons.length;
        final selected = await _selectCandidateWords(
          allPublished: allPublished,
          excludeWordIds: existingIds,
          preferences: preferences,
          todayKey: dateKey,
          count: needed,
        );

        final startPos = lessons.isEmpty
            ? 0
            : lessons.map((l) => l.position).reduce((a, b) => a > b ? a : b) +
                1;

        await _db.transaction(() async {
          await _db.batch((batch) {
            for (var i = 0; i < selected.length; i++) {
              final word = selected[i];
              batch.insert(
                _db.dailyLessons,
                DailyLessonsCompanion.insert(
                  id: 'dl_${dateKey}_${word.id}',
                  date: dateKey,
                  wordId: word.id,
                  difficulty: word.difficulty,
                  position: startPos + i,
                ),
                onConflict: DoUpdate(
                  (_) => DailyLessonsCompanion(
                    difficulty: Value(word.difficulty),
                    position: Value(startPos + i),
                  ),
                ),
              );
            }
          });
        });

        lessons = await _loadValidLessonsForDate(dateKey);
      }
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

  /// Loads today's lessons joined against active published words so no full
  /// catalog scan is performed on repeated Home screen loads.
  Future<List<DailyLesson>> _loadValidLessonsForDate(String dateKey) async {
    final joined = _db.select(_db.dailyLessons).join([
      innerJoin(
        _db.words,
        _db.words.id.equalsExp(_db.dailyLessons.wordId) &
            _db.words.published.equals(true) &
            _db.words.deletedAt.isNull(),
      ),
      innerJoin(
        _db.categories,
        _db.categories.id.equalsExp(_db.words.categoryId) &
            _db.categories.deletedAt.isNull(),
      ),
    ])
      ..where(_db.dailyLessons.date.equals(dateKey))
      ..orderBy([OrderingTerm.asc(_db.dailyLessons.position)]);

    final rows = await joined.get();
    return rows.map((r) => r.readTable(_db.dailyLessons)).toList();
  }

  Future<List<Word>> _loadActivePublishedWords() async {
    final joined = _db.select(_db.words).join([
      innerJoin(
        _db.categories,
        _db.categories.id.equalsExp(_db.words.categoryId) &
            _db.categories.deletedAt.isNull(),
      ),
    ])
      ..where(_db.words.published.equals(true) & _db.words.deletedAt.isNull());

    final rows = await joined.get();
    return rows.map((r) => r.readTable(_db.words)).toList();
  }

  Future<List<Word>> _selectCandidateWords({
    required List<Word> allPublished,
    required Set<String> excludeWordIds,
    required UserPreferences preferences,
    required String todayKey,
    required int count,
  }) async {
    final [progressesRaw, categoriesRaw, recentLessonsRaw] = await Future.wait([
      _db.select(_db.userProgressTable).get(),
      (_db.select(_db.categories)..where((t) => t.deletedAt.isNull())).get(),
      _db.select(_db.dailyLessons).get(),
    ]);

    final progresses = progressesRaw as List<UserProgressTableData>;
    final categories = categoriesRaw as List<Category>;
    final recentLessons = recentLessonsRaw as List<DailyLesson>;

    final progressByWord = {for (final p in progresses) p.wordId: p};

    // Track most recent date each word appeared in a daily lesson for rotation.
    final lastShownByWord = <String, String>{};
    for (final lesson in recentLessons) {
      final prev = lastShownByWord[lesson.wordId];
      if (prev == null || lesson.date.compareTo(prev) > 0) {
        lastShownByWord[lesson.wordId] = lesson.date;
      }
    }

    // Dynamically match goal-relevant categories from DB metadata (no hardcoded IDs).
    final goalMatchedCategories = {
      for (final c in categories)
        if (preferences.primaryGoal.matchesCategory(
          name: c.name,
          description: c.description,
        ))
          c.id,
    };

    final preferredCategories = {
      ...preferences.interestCategoryIds,
      ...goalMatchedCategories,
    };

    final todayEpoch = ElaraDateUtils.toEpochDay(todayKey);

    // Precompute scores once in O(N) before sorting.
    final scored = <({Word word, int score})>[];
    for (final w in allPublished) {
      if (excludeWordIds.contains(w.id)) continue;

      var score = 0;
      final prog = progressByWord[w.id];
      final status = prog == null
          ? LearningStatus.newWord
          : LearningStatus.fromString(prog.status);

      score += switch (status) {
        LearningStatus.newWord => _DailySelectionWeights.statusNew,
        LearningStatus.learning => _DailySelectionWeights.statusLearning,
        LearningStatus.learned ||
        LearningStatus.mastered =>
          _DailySelectionWeights.statusLearned,
      };

      final wordDifficulty = DifficultyLevel.fromString(w.difficulty);
      if (wordDifficulty == preferences.englishLevel) {
        score += _DailySelectionWeights.exactDifficulty;
      } else if ((wordDifficulty.index - preferences.englishLevel.index)
              .abs() ==
          1) {
        score += _DailySelectionWeights.adjacentDifficulty;
      }

      if (preferredCategories.contains(w.categoryId)) {
        score += _DailySelectionWeights.preferredCategory;
      }

      // Recency / rotation bonus: words not shown recently rise ahead of words
      // shown yesterday, preventing an exhausted catalog from repeating the same 5 words.
      final lastShownKey = lastShownByWord[w.id] ??
          (prog?.lastReviewedAt != null
              ? ElaraDateUtils.toLocalDateKey(prog!.lastReviewedAt!)
              : null);
      if (lastShownKey == null) {
        score += _DailySelectionWeights.maxRecencyBonus;
      } else {
        try {
          final daysAgo = (todayEpoch - ElaraDateUtils.toEpochDay(lastShownKey))
              .clamp(0, 365);
          score += (daysAgo * _DailySelectionWeights.recencyBonusPerDay)
              .clamp(0, _DailySelectionWeights.maxRecencyBonus);
        } on FormatException {
          // Ignore malformed legacy keys safely.
        }
      }

      scored.add((word: w, score: score));
    }

    scored.sort((a, b) {
      final diff = b.score.compareTo(a.score);
      if (diff != 0) return diff;
      // Rotate deterministic tie-breaking by day so tied candidates cycle cleanly.
      final keyA = _dayRotatedOrderKey(a.word.id, todayEpoch);
      final keyB = _dayRotatedOrderKey(b.word.id, todayEpoch);
      final rotDiff = keyA.compareTo(keyB);
      if (rotDiff != 0) return rotDiff;
      return a.word.id.compareTo(b.word.id);
    });

    return scored.take(count).map((e) => e.word).toList();
  }

  /// Simple deterministic FNV-1a mix of `(wordId, dayEpoch)` for stable daily rotation.
  int _dayRotatedOrderKey(String id, int dayEpoch) {
    var hash = 0x811C9DC5 ^ dayEpoch;
    for (var i = 0; i < id.length; i++) {
      hash ^= id.codeUnitAt(i);
      hash = (hash * 0x01000193) & 0x7FFFFFFF;
    }
    return hash;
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

      // 2. Upsert user_progress and schedule initial spaced-repetition review at
      // local start of tomorrow (DST-safe and available from morning).
      final existingProgress = await (_db.select(_db.userProgressTable)
            ..where((t) => t.wordId.equals(wordId)))
          .getSingleOrNull();

      final nextReview = ElaraDateUtils.startOfLocalDay(current, daysAhead: 1);
      final wasAlreadyLearned = existingProgress != null &&
          LearningStatus.fromString(existingProgress.status).isLearned;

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
      final goalMet =
          (activity?.goalMet ?? false) || nextWordsLearned >= dailyGoal;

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
