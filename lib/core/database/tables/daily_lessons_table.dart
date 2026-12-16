import 'package:drift/drift.dart';

/// Scheduled or locally composed daily lesson queue keyed by local YYYY-MM-DD.
@TableIndex(name: 'idx_daily_lessons_date', columns: {#date})
class DailyLessons extends Table {
  TextColumn get id => text()();
  TextColumn get date => text()();
  TextColumn get wordId => text()
      .customConstraint('NOT NULL REFERENCES words(id) ON DELETE CASCADE')();
  TextColumn get difficulty => text()();
  IntColumn get position => integer()();
  BoolColumn get completed => boolean().withDefault(const Constant(false))();
  DateTimeColumn get completedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
        {date, wordId},
      ];
}
