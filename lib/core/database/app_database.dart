import 'package:drift/drift.dart';

import '../../app/constants/app_constants.dart';
import 'connection/database_connection.dart';
import 'migrations/database_migrations.dart';
import 'tables/categories_table.dart';
import 'tables/daily_lessons_table.dart';
import 'tables/user_data_tables.dart';
import 'tables/word_relations_tables.dart';
import 'tables/words_table.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Categories,
    Words,
    Synonyms,
    Antonyms,
    Examples,
    Phrases,
    DailyLessons,
    UserProgressTable,
    Bookmarks,
    QuizResults,
    DailyActivity,
    AppMetadata,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(openElaraConnection());

  /// Constructor for deterministic in-memory unit and migration tests.
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => AppConstants.databaseSchemaVersion;

  @override
  MigrationStrategy get migration => DatabaseMigrations.buildStrategy(this);
}
