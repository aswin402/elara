import 'package:drift/drift.dart';

import '../../../app/constants/app_constants.dart';
import '../../../core/database/app_database.dart';
import '../../../core/utils/date_utils.dart';
import '../../../shared/models/vocabulary_models.dart';
import '../domain/progress_models.dart';
import '../domain/progress_repository.dart';

class DriftProgressRepository implements ProgressRepository {
  DriftProgressRepository(this._db);

  final AppDatabase _db;

  @override
  Future<ProgressStats> getProgressStats({
    required int dailyGoal,
    DateTime? now,
  }) async {
    final current = now ?? DateTime.now();
    final todayKey = ElaraDateUtils.toLocalDateKey(current);

    final [
      activeProgressRaw,
      activitiesRaw,
      quizAggRaw,
      bookmarkCountRaw,
      publishedCountRaw,
    ] = await Future.wait([
      _loadActiveProgressRows(),
      _db.select(_db.dailyActivity).get(),
      _loadQuizAggregates(),
      _countActiveBookmarks(),
      _countPublishedWords(),
    ]);

    final progresses = activeProgressRaw as List<UserProgressTableData>;
    final dailyList = activitiesRaw as List<DailyActivityData>;
    final quizAgg =
        quizAggRaw as ({int count, int totalScore, int totalQuestions});
    final bookmarkCount = bookmarkCountRaw as int;
    final totalCatalog = publishedCountRaw as int;

    var totalLearned = 0;
    var totalMastered = 0;
    var totalReviewed = 0;
    var dueCount = 0;

    for (final p in progresses) {
      final status = LearningStatus.fromString(p.status);
      if (status.isLearned) {
        totalLearned++;
      }
      if (status == LearningStatus.mastered) {
        totalMastered++;
      }
      totalReviewed += p.reviewCount;
      if (p.nextReviewAt != null && !p.nextReviewAt!.isAfter(current)) {
        dueCount++;
      }
    }

    final activityByDate = {for (final a in dailyList) a.date: a};
    final completedDates = dailyList
        .where((a) => a.goalMet)
        .map((a) => a.date)
        .toList();

    final streaks = ElaraDateUtils.computeStreaks(
      completedDateKeys: completedDates,
      todayKey: todayKey,
    );

    // Build last 7 calendar days (oldest -> today).
    final weekly = <DayActivityPoint>[];
    for (var offset = -6; offset <= 0; offset++) {
      final key = ElaraDateUtils.addCalendarDays(todayKey, offset);
      final day = activityByDate[key];
      weekly.add(
        DayActivityPoint(
          dateKey: key,
          weekdayLabel: ElaraDateUtils.shortWeekday(key),
          wordsLearned: day?.wordsLearned ?? 0,
          wordsReviewed: day?.wordsReviewed ?? 0,
          goalMet: day?.goalMet ?? false,
          isToday: offset == 0,
        ),
      );
    }

    // Consistency across the rolling window (capped at AppConstants.consistencyWindowDays,
    // scaled fairly to actual days since the user's first recorded activity so Day-1
    // learners aren't penalized with "7%" on their very first completed session).
    const maxWindow = AppConstants.consistencyWindowDays;
    var effectiveWindow = maxWindow;
    if (dailyList.isNotEmpty) {
      final earliestDate = dailyList
          .map((d) => d.date)
          .reduce((a, b) => a.compareTo(b) < 0 ? a : b);
      try {
        final daysSinceStart =
            ElaraDateUtils.calendarDaysBetween(earliestDate, todayKey) + 1;
        effectiveWindow = daysSinceStart.clamp(1, maxWindow);
      } on FormatException {
        effectiveWindow = maxWindow;
      }
    }

    var activeDays = 0;
    for (var offset = -(effectiveWindow - 1); offset <= 0; offset++) {
      final key = ElaraDateUtils.addCalendarDays(todayKey, offset);
      final day = activityByDate[key];
      if (day != null &&
          (day.wordsLearned > 0 ||
              day.wordsReviewed > 0 ||
              day.quizzesCompleted > 0)) {
        activeDays++;
      }
    }

    final quizAccuracy = quizAgg.totalQuestions == 0
        ? 0.0
        : (quizAgg.totalScore / quizAgg.totalQuestions) * 100.0;

    return ProgressStats(
      totalWordsLearned: totalLearned,
      totalWordsMastered: totalMastered,
      totalWordsReviewed: totalReviewed,
      totalCatalogWords: totalCatalog,
      wordsLearnedToday: activityByDate[todayKey]?.wordsLearned ?? 0,
      dailyGoal: dailyGoal,
      dueRevisionCount: dueCount,
      bookmarkCount: bookmarkCount,
      currentStreak: streaks.current,
      longestStreak: streaks.longest,
      quizAccuracy: quizAccuracy,
      totalQuizzesCompleted: quizAgg.count,
      consistencyPercent: (activeDays / effectiveWindow) * 100.0,
      weeklyActivity: weekly,
    );
  }

  Future<List<UserProgressTableData>> _loadActiveProgressRows() async {
    final joined = _db.select(_db.userProgressTable).join([
      innerJoin(
        _db.words,
        _db.words.id.equalsExp(_db.userProgressTable.wordId) &
            _db.words.published.equals(true) &
            _db.words.deletedAt.isNull(),
      ),
      innerJoin(
        _db.categories,
        _db.categories.id.equalsExp(_db.words.categoryId) &
            _db.categories.deletedAt.isNull(),
      ),
    ]);
    final rows = await joined.get();
    return rows.map((r) => r.readTable(_db.userProgressTable)).toList();
  }

  Future<({int count, int totalScore, int totalQuestions})>
      _loadQuizAggregates() async {
    final countExp = _db.quizResults.id.count();
    final scoreSumExp = _db.quizResults.score.sum();
    final totalSumExp = _db.quizResults.totalQuestions.sum();
    final q = _db.selectOnly(_db.quizResults)
      ..addColumns([countExp, scoreSumExp, totalSumExp]);
    final row = await q.getSingle();
    return (
      count: row.read(countExp) ?? 0,
      totalScore: row.read(scoreSumExp) ?? 0,
      totalQuestions: row.read(totalSumExp) ?? 0,
    );
  }

  Future<int> _countActiveBookmarks() async {
    final countExp = _db.bookmarks.id.count();
    final joined = _db.selectOnly(_db.bookmarks).join([
      innerJoin(
        _db.words,
        _db.words.id.equalsExp(_db.bookmarks.wordId) &
            _db.words.published.equals(true) &
            _db.words.deletedAt.isNull(),
      ),
      innerJoin(
        _db.categories,
        _db.categories.id.equalsExp(_db.words.categoryId) &
            _db.categories.deletedAt.isNull(),
      ),
    ])
      ..addColumns([countExp]);
    final row = await joined.getSingle();
    return row.read(countExp) ?? 0;
  }

  Future<int> _countPublishedWords() async {
    final countExp = _db.words.id.count();
    final joined = _db.selectOnly(_db.words).join([
      innerJoin(
        _db.categories,
        _db.categories.id.equalsExp(_db.words.categoryId) &
            _db.categories.deletedAt.isNull(),
      ),
    ])
      ..addColumns([countExp])
      ..where(_db.words.published.equals(true) & _db.words.deletedAt.isNull());
    final row = await joined.getSingle();
    return row.read(countExp) ?? 0;
  }
}
