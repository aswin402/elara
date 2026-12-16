import 'package:drift/drift.dart';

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

    final [progressRows, activities, quizRows, bookmarks, publishedCount] =
        await Future.wait([
      _db.select(_db.userProgressTable).get(),
      _db.select(_db.dailyActivity).get(),
      _db.select(_db.quizResults).get(),
      _db.select(_db.bookmarks).get(),
      _countPublishedWords(),
    ]);

    final progresses = progressRows as List<UserProgressTableData>;
    final dailyList = activities as List<DailyActivityData>;
    final quizzes = quizRows as List<QuizResult>;
    final bookmarkList = bookmarks as List<Bookmark>;
    final totalCatalog = publishedCount as int;

    var totalLearned = 0;
    var totalMastered = 0;
    var totalReviewed = 0;
    var dueCount = 0;

    for (final p in progresses) {
      if (p.status == LearningStatus.learned.dbValue ||
          p.status == LearningStatus.mastered.dbValue) {
        totalLearned++;
      }
      if (p.status == LearningStatus.mastered.dbValue) {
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

    // Consistency across last 14 calendar days (active = any learning or review).
    var activeDays14 = 0;
    for (var offset = -13; offset <= 0; offset++) {
      final key = ElaraDateUtils.addCalendarDays(todayKey, offset);
      final day = activityByDate[key];
      if (day != null &&
          (day.wordsLearned > 0 ||
              day.wordsReviewed > 0 ||
              day.quizzesCompleted > 0)) {
        activeDays14++;
      }
    }

    var totalCorrect = 0;
    var totalQuestions = 0;
    for (final q in quizzes) {
      totalCorrect += q.score;
      totalQuestions += q.totalQuestions;
    }

    final quizAccuracy =
        totalQuestions == 0 ? 0.0 : (totalCorrect / totalQuestions) * 100.0;

    return ProgressStats(
      totalWordsLearned: totalLearned,
      totalWordsMastered: totalMastered,
      totalWordsReviewed: totalReviewed,
      totalCatalogWords: totalCatalog,
      wordsLearnedToday: activityByDate[todayKey]?.wordsLearned ?? 0,
      dailyGoal: dailyGoal,
      dueRevisionCount: dueCount,
      bookmarkCount: bookmarkList.length,
      currentStreak: streaks.current,
      longestStreak: streaks.longest,
      quizAccuracy: quizAccuracy,
      totalQuizzesCompleted: quizzes.length,
      consistencyPercent: (activeDays14 / 14.0) * 100.0,
      weeklyActivity: weekly,
    );
  }

  Future<int> _countPublishedWords() async {
    final countExp = _db.words.id.count();
    final q = _db.selectOnly(_db.words)
      ..addColumns([countExp])
      ..where(_db.words.published.equals(true) & _db.words.deletedAt.isNull());
    final row = await q.getSingle();
    return row.read(countExp) ?? 0;
  }
}
