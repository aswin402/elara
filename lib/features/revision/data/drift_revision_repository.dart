import 'package:drift/drift.dart';

import '../../../app/constants/app_constants.dart';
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
    final rows = await _loadActiveProgressRows();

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
      if (LearningStatus.fromString(p.status).isLearned) {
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
    final rows = await _loadActiveProgressRows();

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
          .where((p) => LearningStatus.fromString(p.status).isLearned)
          .toList()
        ..sort((a, b) {
          final da = a.lastReviewedAt;
          final db = b.lastReviewedAt;
          if (da == null && db == null) return a.wordId.compareTo(b.wordId);
          if (da == null) return -1;
          if (db == null) return 1;
          return da.compareTo(db);
        }),
    };

    if (filtered.isEmpty) return const [];
    return _vocabularyRepo.getWordDetailsByIds(
      filtered.map((r) => r.wordId).toList(),
    );
  }

  /// Joins against `words` and `categories` so soft-deleted or unpublished
  /// entries never inflate revision counts or appear in review sessions.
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

  bool _isForgotten(UserProgressTableData p) {
    return p.incorrectCount > 0 &&
        (LearningStatus.fromString(p.status) == LearningStatus.learning ||
            p.confidence <= ReviewConfidence.forgot.score);
  }

  bool _isDifficult(UserProgressTableData p) {
    final cfg = _engine.config;
    return p.easeFactor < cfg.difficultEaseThreshold ||
        p.confidence <= cfg.difficultConfidenceThreshold ||
        (p.incorrectCount > 0 && p.incorrectCount >= p.correctCount);
  }

  @override
  Future<SpacedRepetitionUpdate> recordReview({
    required String wordId,
    required ReviewConfidence rating,
    int? dailyGoal,
    DateTime? now,
  }) async {
    final current = now ?? DateTime.now();
    final dateKey = ElaraDateUtils.toLocalDateKey(current);

    // Read & write inside a single transaction to eliminate TOCTOU races.
    return _db.transaction(() async {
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
              goalTarget: Value(
                activity?.goalTarget ??
                    dailyGoal ??
                    AppConstants.defaultDailyGoal,
              ),
              updatedAt: Value(current),
            ),
          );

      return update;
    });
  }
}
