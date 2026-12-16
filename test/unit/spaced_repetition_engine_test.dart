import 'package:elara/features/revision/domain/spaced_repetition_engine.dart';
import 'package:elara/shared/models/vocabulary_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SpacedRepetitionEngine', () {
    const engine = SpacedRepetitionEngine();
    final baseTime = DateTime(2026, 12, 16, 22, 45);

    test('schedules initial interval of 1 day anchored to local start-of-day', () {
      final result = engine.schedule(
        previous: null,
        rating: ReviewConfidence.good,
        reviewedAt: baseTime,
      );

      expect(result.status, LearningStatus.learned);
      expect(result.intervalDays, 1);
      expect(result.reviewCount, 1);
      expect(result.correctCount, 1);
      expect(result.incorrectCount, 0);
      // Even when reviewed at 22:45, card becomes due at 00:00 tomorrow.
      expect(result.nextReviewAt, DateTime(2026, 12, 17));
    });

    test('Hard rating genuinely shortens multi-day intervals', () {
      const progress = WordProgressModel(
        wordId: 'word_011',
        status: LearningStatus.mastered,
        reviewCount: 4,
        correctCount: 4,
        incorrectCount: 0,
        easeFactor: 2.5,
        intervalDays: 20,
      );

      final update = engine.schedule(
        previous: progress,
        rating: ReviewConfidence.hard,
        reviewedAt: baseTime,
      );

      expect(update.intervalDays, lessThan(20));
      expect(update.intervalDays, 16); // floor(20 * 0.8)
      expect(update.easeFactor, lessThan(2.5));
      expect(ReviewConfidence.hard.isCleanRecall, isFalse);
    });

    test('grows intervals across repeated Good ratings and reaches mastery', () {
      var progress = const WordProgressModel(
        wordId: 'word_011',
        status: LearningStatus.learned,
        intervalDays: 1,
        easeFactor: 2.5,
      );

      // Review 1 (interval 1 -> 3)
      var update = engine.schedule(
        previous: progress,
        rating: ReviewConfidence.good,
        reviewedAt: baseTime,
      );
      expect(update.intervalDays, 3);
      expect(update.status, LearningStatus.learned);

      // Review 2 (interval 3 -> ~8)
      progress = WordProgressModel(
        wordId: 'word_011',
        status: update.status,
        reviewCount: update.reviewCount,
        correctCount: update.correctCount,
        incorrectCount: update.incorrectCount,
        easeFactor: update.easeFactor,
        intervalDays: update.intervalDays,
      );
      update = engine.schedule(
        previous: progress,
        rating: ReviewConfidence.good,
        reviewedAt: baseTime.add(const Duration(days: 3)),
      );
      expect(update.intervalDays, greaterThanOrEqualTo(7));

      // Review 3 (interval >= 14 and >= 3 correct -> mastered)
      progress = WordProgressModel(
        wordId: 'word_011',
        status: update.status,
        reviewCount: update.reviewCount,
        correctCount: update.correctCount,
        incorrectCount: update.incorrectCount,
        easeFactor: update.easeFactor,
        intervalDays: update.intervalDays,
      );
      update = engine.schedule(
        previous: progress,
        rating: ReviewConfidence.good,
        reviewedAt: baseTime.add(const Duration(days: 11)),
      );
      expect(update.intervalDays, greaterThanOrEqualTo(14));
      expect(update.status, LearningStatus.mastered);
    });

    test('resets interval and marks learning when Forgot is chosen', () {
      const progress = WordProgressModel(
        wordId: 'word_011',
        status: LearningStatus.mastered,
        reviewCount: 4,
        correctCount: 4,
        incorrectCount: 0,
        easeFactor: 2.5,
        intervalDays: 21,
      );

      final update = engine.schedule(
        previous: progress,
        rating: ReviewConfidence.forgot,
        reviewedAt: baseTime,
      );

      expect(update.status, LearningStatus.learning);
      expect(update.intervalDays, 1);
      expect(update.incorrectCount, 1);
      expect(update.easeFactor, lessThan(2.5));
      expect(update.confidence, 1);
    });

    test('clamps easeFactor within configured bounds', () {
      const lowEase = WordProgressModel(
        wordId: 'w1',
        easeFactor: 1.35,
        intervalDays: 2,
      );
      final afterForgot = engine.schedule(
        previous: lowEase,
        rating: ReviewConfidence.forgot,
        reviewedAt: baseTime,
      );
      expect(afterForgot.easeFactor, 1.3);

      const highEase = WordProgressModel(
        wordId: 'w1',
        easeFactor: 2.95,
        intervalDays: 10,
      );
      final afterEasy = engine.schedule(
        previous: highEase,
        rating: ReviewConfidence.easy,
        reviewedAt: baseTime,
      );
      expect(afterEasy.easeFactor, 3.0);
    });
  });
}
