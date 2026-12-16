import 'package:drift/drift.dart';

import '../../../app/constants/app_constants.dart';

/// User-owned learning progress kept isolated from remote content updates.
/// Note: `wordId` has a `UNIQUE` constraint which automatically creates a
/// SQLite index, so no redundant explicit `@TableIndex` is declared for it.
@TableIndex(name: 'idx_user_progress_next_review', columns: {#nextReviewAt})
@TableIndex(name: 'idx_user_progress_status', columns: {#status})
class UserProgressTable extends Table {
  @override
  String get tableName => 'user_progress';

  TextColumn get id => text()();
  TextColumn get wordId => text().customConstraint(
      'NOT NULL UNIQUE REFERENCES words(id) ON DELETE CASCADE')();

  /// One of: `new`, `learning`, `learned`, `mastered`.
  TextColumn get status => text().withDefault(const Constant('new'))();
  IntColumn get reviewCount => integer().withDefault(const Constant(0))();
  IntColumn get correctCount => integer().withDefault(const Constant(0))();
  IntColumn get incorrectCount => integer().withDefault(const Constant(0))();

  /// User confidence score in [1..5].
  IntColumn get confidence => integer().withDefault(const Constant(3))();

  /// Configurable spaced-repetition state.
  RealColumn get easeFactor => real().withDefault(const Constant(2.5))();
  IntColumn get intervalDays => integer().withDefault(const Constant(0))();

  DateTimeColumn get learnedAt => dateTime().nullable()();
  DateTimeColumn get lastReviewedAt => dateTime().nullable()();
  DateTimeColumn get nextReviewAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Offline user bookmarks. Preserved across remote content updates.
/// `wordId` UNIQUE constraint creates SQLite's autoindex automatically.
class Bookmarks extends Table {
  TextColumn get id => text()();
  TextColumn get wordId => text().customConstraint(
      'NOT NULL UNIQUE REFERENCES words(id) ON DELETE CASCADE')();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// Historical quiz sessions and accuracy records.
@TableIndex(name: 'idx_quiz_results_completed', columns: {#completedAt})
class QuizResults extends Table {
  TextColumn get id => text()();
  TextColumn get quizType => text()();
  IntColumn get score => integer()();
  IntColumn get totalQuestions => integer()();
  DateTimeColumn get completedAt =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// Local calendar-date activity summary powering streaks and weekly charts.
class DailyActivity extends Table {
  TextColumn get date => text()();
  IntColumn get wordsLearned => integer().withDefault(const Constant(0))();
  IntColumn get wordsReviewed => integer().withDefault(const Constant(0))();
  IntColumn get quizzesCompleted => integer().withDefault(const Constant(0))();
  BoolColumn get goalMet => boolean().withDefault(const Constant(false))();
  IntColumn get goalTarget =>
      integer().withDefault(const Constant(AppConstants.defaultDailyGoal))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {date};
}

/// Singleton metadata table tracking synced content & schema versions.
class AppMetadata extends Table {
  IntColumn get id =>
      integer().withDefault(const Constant(AppConstants.metadataSingletonId))();
  IntColumn get contentVersion => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastSyncAt => dateTime().nullable()();
  IntColumn get schemaVersion => integer()
      .withDefault(const Constant(AppConstants.databaseSchemaVersion))();

  @override
  Set<Column> get primaryKey => {id};
}
