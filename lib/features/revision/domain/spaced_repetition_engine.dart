import '../../../core/utils/date_utils.dart';
import '../../../shared/models/vocabulary_models.dart';

/// User self-rating during a spaced repetition review session.
enum ReviewConfidence {
  forgot(1, 'Forgot', 'Review again tomorrow'),
  hard(2, 'Hard', 'Shorten interval'),
  good(4, 'Good', 'Standard interval'),
  easy(5, 'Easy', 'Extend interval');

  const ReviewConfidence(this.score, this.label, this.hint);

  final int score;
  final String label;
  final String hint;

  bool get isCorrect => this != ReviewConfidence.forgot;

  /// True only for confident recall (`Good` / `Easy`), distinguishing struggled
  /// (`Hard`) recall from effortless recall in session summaries.
  bool get isCleanRecall =>
      this == ReviewConfidence.good || this == ReviewConfidence.easy;
}

/// Configurable parameters for ELARA's SM-2-inspired spaced repetition engine.
class SpacedRepetitionConfig {
  const SpacedRepetitionConfig({
    this.defaultEaseFactor = 2.5,
    this.minEaseFactor = 1.3,
    this.maxEaseFactor = 3.0,
    this.forgotEaseDelta = -0.25,
    this.hardEaseDelta = -0.12,
    this.goodEaseDelta = 0.02,
    this.easyEaseDelta = 0.15,
    this.initialIntervalDays = 1,
    this.secondIntervalDays = 3,
    this.easyBonusMultiplier = 1.3,
    this.hardMultiplier = 0.8,
    this.maxIntervalDays = 180,
    this.masteryIntervalThreshold = 14,
    this.masteryMinReviews = 3,
    this.difficultEaseThreshold = 2.25,
    this.difficultConfidenceThreshold = 2,
  });

  final double defaultEaseFactor;
  final double minEaseFactor;
  final double maxEaseFactor;
  final double forgotEaseDelta;
  final double hardEaseDelta;
  final double goodEaseDelta;
  final double easyEaseDelta;
  final int initialIntervalDays;
  final int secondIntervalDays;
  final double easyBonusMultiplier;

  /// Multiplier (< 1.0) applied on `Hard` ratings so intervals genuinely shorten.
  final double hardMultiplier;
  final int maxIntervalDays;
  final int masteryIntervalThreshold;
  final int masteryMinReviews;
  final double difficultEaseThreshold;
  final int difficultConfidenceThreshold;
}

class SpacedRepetitionUpdate {
  const SpacedRepetitionUpdate({
    required this.status,
    required this.reviewCount,
    required this.correctCount,
    required this.incorrectCount,
    required this.confidence,
    required this.easeFactor,
    required this.intervalDays,
    required this.lastReviewedAt,
    required this.nextReviewAt,
  });

  final LearningStatus status;
  final int reviewCount;
  final int correctCount;
  final int incorrectCount;
  final int confidence;
  final double easeFactor;
  final int intervalDays;
  final DateTime lastReviewedAt;
  final DateTime nextReviewAt;
}

/// Pure, configurable SM-2-inspired spaced repetition scheduler.
class SpacedRepetitionEngine {
  const SpacedRepetitionEngine({
    this.config = const SpacedRepetitionConfig(),
  });

  final SpacedRepetitionConfig config;

  SpacedRepetitionUpdate schedule({
    required WordProgressModel? previous,
    required ReviewConfidence rating,
    required DateTime reviewedAt,
  }) {
    final prevReviews = previous?.reviewCount ?? 0;
    final prevCorrect = previous?.correctCount ?? 0;
    final prevIncorrect = previous?.incorrectCount ?? 0;
    final prevEase = previous?.easeFactor ?? config.defaultEaseFactor;
    final prevInterval = previous?.intervalDays ?? 0;

    final nextReviews = prevReviews + 1;
    final nextCorrect = prevCorrect + (rating.isCorrect ? 1 : 0);
    final nextIncorrect = prevIncorrect + (rating.isCorrect ? 0 : 1);

    late double nextEase;
    late int nextIntervalDays;
    late LearningStatus nextStatus;

    switch (rating) {
      case ReviewConfidence.forgot:
        nextEase = _clampEase(prevEase + config.forgotEaseDelta);
        // Schedule back tomorrow (1 day) and mark as `learning` so it appears in Forgotten.
        nextIntervalDays = config.initialIntervalDays;
        nextStatus = LearningStatus.learning;

      case ReviewConfidence.hard:
        nextEase = _clampEase(prevEase + config.hardEaseDelta);
        if (prevInterval <= 1) {
          nextIntervalDays = config.initialIntervalDays;
        } else {
          // Shorten the prior interval while keeping at least 1 day.
          final shortened = (prevInterval * config.hardMultiplier).floor();
          nextIntervalDays = shortened < config.initialIntervalDays
              ? config.initialIntervalDays
              : (shortened >= prevInterval ? prevInterval - 1 : shortened);
        }
        nextStatus = LearningStatus.learned;

      case ReviewConfidence.good:
        nextEase = _clampEase(prevEase + config.goodEaseDelta);
        if (prevInterval <= 0) {
          nextIntervalDays = config.initialIntervalDays;
        } else if (prevInterval == 1) {
          nextIntervalDays = config.secondIntervalDays;
        } else {
          nextIntervalDays = (prevInterval * nextEase).round();
        }
        nextStatus = _resolveMastery(
          nextIntervalDays: nextIntervalDays,
          nextCorrect: nextCorrect,
          nextIncorrect: nextIncorrect,
        );

      case ReviewConfidence.easy:
        nextEase = _clampEase(prevEase + config.easyEaseDelta);
        if (prevInterval <= 0) {
          nextIntervalDays = config.secondIntervalDays;
        } else if (prevInterval == 1) {
          nextIntervalDays = config.secondIntervalDays * 2;
        } else {
          nextIntervalDays =
              (prevInterval * nextEase * config.easyBonusMultiplier).round();
        }
        nextStatus = _resolveMastery(
          nextIntervalDays: nextIntervalDays,
          nextCorrect: nextCorrect,
          nextIncorrect: nextIncorrect,
        );
    }

    nextIntervalDays = nextIntervalDays.clamp(1, config.maxIntervalDays);
    // Anchor next review to local start-of-day (DST-safe and morning-ready).
    final nextReviewAt = ElaraDateUtils.startOfLocalDay(
      reviewedAt,
      daysAhead: nextIntervalDays,
    );

    return SpacedRepetitionUpdate(
      status: nextStatus,
      reviewCount: nextReviews,
      correctCount: nextCorrect,
      incorrectCount: nextIncorrect,
      confidence: rating.score,
      easeFactor: double.parse(nextEase.toStringAsFixed(2)),
      intervalDays: nextIntervalDays,
      lastReviewedAt: reviewedAt,
      nextReviewAt: nextReviewAt,
    );
  }

  double _clampEase(double value) =>
      value.clamp(config.minEaseFactor, config.maxEaseFactor);

  LearningStatus _resolveMastery({
    required int nextIntervalDays,
    required int nextCorrect,
    required int nextIncorrect,
  }) {
    if (nextIntervalDays >= config.masteryIntervalThreshold &&
        nextCorrect >= config.masteryMinReviews &&
        nextCorrect > nextIncorrect) {
      return LearningStatus.mastered;
    }
    return LearningStatus.learned;
  }
}
