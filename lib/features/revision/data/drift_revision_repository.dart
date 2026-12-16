import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/date_utils.dart';
import '../../../shared/models/vocabulary_models.dart';
import '../../vocabulary/domain/vocabulary_repository.dart';
import '../domain/revision_repository.dart';
import '../domain/spaced_repetition_engine.dart';

class DriftRevisionRepository implements RevisionRepository {
  DriftRevisionRepository(
    this._db,
    this._vocabularyRepo, {
    SpacedRepetitionEngine? engine,
  }) : _engine = engine ?? const SpacedRepetitionEngine();

  final AppDatabase _db;
  final VocabularyRepository _vocabularyRepo;
  final SpacedRepetitionEngine _engine;

  @override
  Future<RevisionOverview> getOverview({DateTime? now}) async {
    final current = now ?? DateTime.now();
    final rows = await _db.select(_db.userProgressTable).get();

    var due = 0;
    var forgotten = 0;
    var difficult = 0;
    var learned = 0;

    for (final p in rows) {
      if (p.nextReviewAt != null && !p.nextReviewAt!.isAfter(current)) {
        due++;
      }
      if (_isForgotten(p)) {
        forgotten++;
      }
      if (_isDifficult(p)) {
        difficult++;
      }
      if (p.status == LearningStatus.learned.dbValue ||
          p.status == LearningStatus.mastered.dbValue) {
        learned++;
      }
    }

    return RevisionOverview(
      dueCount: due,
      forgottenCount: forgotten,
      difficultCount: difficult,
      learnedCount: learned,
    );
  }

  @override
  Future<List<WordDetailModel>> getWordsForBucket(
    RevisionBucket bucket, {
    DateTime? now,
  }) async {
    final current = now ?? DateTime.now();
    final rows = await _db.select(_db.userProgressTable).get();

    final filtered = switch (bucket) {
      RevisionBucket.due => rows
          .where(
            (p) => p.nextReviewAt != null && !p.nextReviewAt!.isAfter(current),
          )
          .toList()
        ..sort((a, b) => a.nextReviewAt!.compareTo(b.nextReviewAt!)),
      RevisionBucket.forgotten => rows.where(_isForgotten).toList()
        ..sort((a, b) => b.incorrectCount.compareTo(a.incorrectCount)),
      RevisionBucket.difficult => rows.where(_isDifficult).toList()
        ..sort((a, b) => a.easeFactor.compareTo(b.easeFactor)),
      RevisionBucket.learned => rows
          .where(
            (p) =>
                p.status == LearningStatus.learned.dbValue ||
                p.status == LearningStatus.mastered.dbValue,
          )
          .toList()
        ..sort((a, b) {
          final da = a.lastReviewedAt ?? DateTime(2000);
          final db = b.lastReviewedAt ?? DateTime(2000);
          return da.compareTo(db);
        }),
    };

    if (filtered.isEmpty) return const [];
    return _vocabularyRepo.getWordDetailsByIds(
      filtered.map((r) => r.wordId).toList(),
    );
  }

  bool _isForgotten(UserProgressTableData p) {
    return p.incorrectCount > 0 &&
        (p.status == LearningStatus.learning.dbValue || p.confidence <= 1);
  }

  bool _isDifficult(UserProgressTableData p) {
    return p.easeFactor < 2.25 ||
        p.confidence <= 2 ||
        (p.incorrectCount > 0 && p.incorrectCount >= p.correctCount);
  }

  @override
  Future<SpacedRepetitionUpdate> recordReview({
    required String wordId,
    required ReviewConfidence rating,
    DateTime? now,
  }) async {
    final current = now ?? DateTime.now();
    final dateKey = ElaraDateUtils.toLocalDateKey(current);

    final existing = await (_db.select(_db.userProgressTable)
          ..where((t) => t.wordId.equals(wordId)))
        .getSingleOrNull();

    final prevModel = existing == null
        ? null
        : WordProgressModel(
            wordId: existing.wordId,
            status: LearningStatus.fromString(existing.status),
            reviewCount: existing.reviewCount,
            correctCount: existing.correctCount,
            incorrectCount: existing.incorrectCount,
            confidence: existing.confidence,
            easeFactor: existing.easeFactor,
            intervalDays: existing.intervalDays,
            learnedAt: existing.learnedAt,
            lastReviewedAt: existing.lastReviewedAt,
            nextReviewAt: existing.nextReviewAt,
          );

    final update = _engine.schedule(
      previous: prevModel,
      rating: rating,
      reviewedAt: current,
    );

    await _db.transaction(() async {
      await _db.into(_db.userProgressTable).insertOnConflictUpdate(
            UserProgressTableCompanion.insert(
              id: existing?.id ?? 'up_$wordId',
              wordId: wordId,
              status: Value(update.status.dbValue),
              reviewCount: Value(update.reviewCount),
              correctCount: Value(update.correctCount),
              incorrectCount: Value(update.incorrectCount),
              confidence: Value(update.confidence),
              easeFactor: Value(update.easeFactor),
              intervalDays: Value(update.intervalDays),
              learnedAt: Value(existing?.learnedAt ?? current),
              lastReviewedAt: Value(update.lastReviewedAt),
              nextReviewAt: Value(update.nextReviewAt),
            ),
          );

      final activity = await (_db.select(_db.dailyActivity)
            ..where((t) => t.date.equals(dateKey)))
          .getSingleOrNull();

      await _db.into(_db.dailyActivity).insertOnConflictUpdate(
            DailyActivityCompanion.insert(
              date: dateKey,
              wordsLearned: Value(activity?.wordsLearned ?? 0),
              wordsReviewed: Value((activity?.wordsReviewed ?? 0) + 1),
              quizzesCompleted: Value(activity?.quizzesCompleted ?? 0),
              goalMet: Value(activity?.goalMet ?? false),
              goalTarget: Value(activity?.goalTarget ?? 5),
              updatedAt: Value(current),
            ),
          );
    });

    return update;
  }
}
