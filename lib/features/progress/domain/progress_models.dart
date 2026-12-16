class DayActivityPoint {
  const DayActivityPoint({
    required this.dateKey,
    required this.weekdayLabel,
    required this.wordsLearned,
    required this.wordsReviewed,
    required this.goalMet,
    required this.isToday,
  });

  final String dateKey;
  final String weekdayLabel;
  final int wordsLearned;
  final int wordsReviewed;
  final bool goalMet;
  final bool isToday;

  int get totalTouches => wordsLearned + wordsReviewed;
}

class ProgressStats {
  const ProgressStats({
    required this.totalWordsLearned,
    required this.totalWordsMastered,
    required this.totalWordsReviewed,
    required this.totalCatalogWords,
    required this.wordsLearnedToday,
    required this.dailyGoal,
    required this.dueRevisionCount,
    required this.bookmarkCount,
    required this.currentStreak,
    required this.longestStreak,
    required this.quizAccuracy,
    required this.totalQuizzesCompleted,
    required this.consistencyPercent,
    required this.weeklyActivity,
  });

  final int totalWordsLearned;
  final int totalWordsMastered;
  final int totalWordsReviewed;
  final int totalCatalogWords;
  final int wordsLearnedToday;
  final int dailyGoal;
  final int dueRevisionCount;
  final int bookmarkCount;
  final int currentStreak;
  final int longestStreak;
  final double quizAccuracy;
  final int totalQuizzesCompleted;
  final double consistencyPercent;
  final List<DayActivityPoint> weeklyActivity;
}
