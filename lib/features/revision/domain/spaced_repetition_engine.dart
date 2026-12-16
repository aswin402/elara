import '../../../shared/models/vocabulary_models.dart';

/// User self-rating during a spaced repetition review session.
enum ReviewConfidence {
  forgot(1, 'Forgot', 'Review again soon'),
  hard(2, 'Hard', 'Shorten interval'),
  good(4, 'Good', 'Standard interval'),
  easy(5, 'Easy', 'Extend interval');

  const ReviewConfidence(this.score, this.label, this.hint);

  final int score;
  final String label;
  final String hint;

  bool get isCorrect => this != ReviewConfidence.forgot;
}

/// Configurable parameters for ELARA's SM-2-inspired spaced repetition engine.
class SpacedRepetitionConfig {
  const SpacedRepetitionConfig({
    this.minEaseFactor = 1.3,
    this.maxEaseFactor = 3.0,
    this.initialIntervalDays = 1,
    this.secondIntervalDays = 3,
    this.easyBonusMultiplier = 1.3,
    this.hardMultiplier = 1.2,
    this.maxIntervalDays = 180,
    this.masteryIntervalThreshold = 14,
    this.masteryMinReviews = 3,
  });

  final double minEaseFactor;
  final double maxEaseFactor;
  final int initialIntervalDays;
  final int secondIntervalDays;
  final double easyBonusMultiplier;
  final double hardMultiplier;
  final int maxIntervalDays;
  final int masteryIntervalThreshold;
  final int masteryMinReviews;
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
    final prevEase = previous?.easeFactor ?? 2.5;
    final prevInterval = previous?.intervalDays ?? 0;

    final nextReviews = prevReviews + 1;
    final nextCorrect = prevCorrect + (rating.isCorrect ? 1 : 0);
    final nextIncorrect = prevIncorrect + (rating.isCorrect ? 0 : 1);

    late double nextEase;
    late int nextIntervalDays;
    late LearningStatus nextStatus;

    switch (rating) {
      case ReviewConfidence.forgot:
        nextEase = (prevEase - 0.25).clamp(
          config.minEaseFactor,
          config.maxEaseFactor,
        );
        // Schedule back tomorrow (1 day) and mark as `learning` so it appears in Forgotten.
        nextIntervalDays = config.initialIntervalDays;
        nextStatus = LearningStatus.learning;

      case ReviewConfidence.hard:
        nextEase = (prevEase - 0.12).clamp(
          config.minEaseFactor,
          config.maxEaseFactor,
        );
        nextIntervalDays = prevInterval <= 1
            ? config.initialIntervalDays
            : (prevInterval * config.hardMultiplier).round();
        nextStatus = LearningStatus.learned;

      case ReviewConfidence.good:
        nextEase = (prevEase + 0.02).clamp(
          config.minEaseFactor,
          config.maxEaseFactor,
        );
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
        );

      case ReviewConfidence.easy:
        nextEase = (prevEase + 0.15).clamp(
          config.minEaseFactor,
          config.maxEaseFactor,
        );
        if (prevInterval <= 0) {
          nextIntervalDays = config.secondIntervalDays;
        } else if (prevInterval == 1) {
          nextIntervalDays = (config.secondIntervalDays * 2);
        } else {
          nextIntervalDays =
              (prevInterval * nextEase * config.easyBonusMultiplier).round();
        }
        nextStatus = _resolveMastery(
          nextIntervalDays: nextIntervalDays,
          nextCorrect: nextCorrect,
        );
    }

    nextIntervalDays = nextIntervalDays.clamp(1, config.maxIntervalDays);
    final nextReviewAt = reviewedAt.add(Duration(days: nextIntervalDays));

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

  LearningStatus _resolveMastery({
    required int nextIntervalDays,
    required int nextCorrect,
  }) {
    if (nextIntervalDays >= config.masteryIntervalThreshold &&
        nextCorrect >= config.masteryMinReviews) {
      return LearningStatus.mastered;
    }
    return LearningStatus.learned;
  }
}
