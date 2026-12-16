import 'package:drift/drift.dart';

import '../../../app/constants/app_constants.dart';
import '../app_database.dart';

/// Encapsulates Drift schema creation and incremental upgrade migrations.
abstract final class DatabaseMigrations {
  static MigrationStrategy buildStrategy(AppDatabase db) {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
        await db.into(db.appMetadata).insertOnConflictUpdate(
              AppMetadataCompanion.insert(
                id: const Value(AppConstants.metadataSingletonId),
                contentVersion: const Value(0),
                schemaVersion: const Value(AppConstants.databaseSchemaVersion),
              ),
            );
      },
      onUpgrade: (Migrator m, int from, int to) async {
        if (from < 2) {
          // Schema v2 added detailed_meaning, audio_url, deleted_at, daily_activity,
          // and confidence / ease_factor / interval_days / learned_at on user_progress.
          await _addColumnIfMissing(db, m, db.categories, db.categories.deletedAt);
          await _addColumnIfMissing(db, m, db.words, db.words.detailedMeaning);
          await _addColumnIfMissing(db, m, db.words, db.words.audioUrl);
          await _addColumnIfMissing(db, m, db.words, db.words.deletedAt);
          await _addColumnIfMissing(
            db,
            m,
            db.userProgressTable,
            db.userProgressTable.confidence,
          );
          await _addColumnIfMissing(
            db,
            m,
            db.userProgressTable,
            db.userProgressTable.easeFactor,
          );
          await _addColumnIfMissing(
            db,
            m,
            db.userProgressTable,
            db.userProgressTable.intervalDays,
          );
          await _addColumnIfMissing(
            db,
            m,
            db.userProgressTable,
            db.userProgressTable.learnedAt,
          );

          if (!await _tableExists(db, db.dailyActivity.actualTableName)) {
            await m.createTable(db.dailyActivity);
          }
        }

        // Keep schema_version accurate across all future schema upgrades.
        final existingMeta = await (db.select(db.appMetadata)
              ..where((t) => t.id.equals(AppConstants.metadataSingletonId)))
            .getSingleOrNull();
        await db.into(db.appMetadata).insertOnConflictUpdate(
              AppMetadataCompanion.insert(
                id: const Value(AppConstants.metadataSingletonId),
                contentVersion: Value(existingMeta?.contentVersion ?? 0),
                lastSyncAt: Value(existingMeta?.lastSyncAt),
                schemaVersion: Value(to),
              ),
            );
      },
      beforeOpen: (OpeningDetails details) async {
        await db.customStatement('PRAGMA foreign_keys = ON');
      },
    );
  }

  static Future<bool> _tableExists(AppDatabase db, String tableName) async {
    final rows = await db.customSelect(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name = ?",
      variables: [Variable.withString(tableName)],
    ).get();
    return rows.isNotEmpty;
  }

  static Future<void> _addColumnIfMissing(
    AppDatabase db,
    Migrator m,
    TableInfo<Table, dynamic> table,
    GeneratedColumn<Object> column,
  ) async {
    final rows = await db
        .customSelect('PRAGMA table_info("${table.actualTableName}")')
        .get();
    final exists = rows.any((row) => row.read<String>('name') == column.name);
    if (!exists) {
      await m.addColumn(table, column);
    }
  }
}
