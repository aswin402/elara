import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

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
                id: const Value(1),
                contentVersion: const Value(0),
                schemaVersion: const Value(AppConstants.databaseSchemaVersion),
              ),
            );
      },
      onUpgrade: (Migrator m, int from, int to) async {
        if (from < 2) {
          // Schema v2 added detailed_meaning, audio_url, daily_activity, and
          // confidence / ease_factor / interval_days columns on user_progress.
          await _safeAddColumn(
            db,
            table: 'words',
            column: 'detailed_meaning',
            definition: "TEXT NOT NULL DEFAULT ''",
          );
          await _safeAddColumn(
            db,
            table: 'words',
            column: 'audio_url',
            definition: 'TEXT',
          );
          await _safeAddColumn(
            db,
            table: 'words',
            column: 'deleted_at',
            definition: 'INTEGER',
          );
          await _safeAddColumn(
            db,
            table: 'user_progress',
            column: 'confidence',
            definition: 'INTEGER NOT NULL DEFAULT 3',
          );
          await _safeAddColumn(
            db,
            table: 'user_progress',
            column: 'ease_factor',
            definition: 'REAL NOT NULL DEFAULT 2.5',
          );
          await _safeAddColumn(
            db,
            table: 'user_progress',
            column: 'interval_days',
            definition: 'INTEGER NOT NULL DEFAULT 0',
          );
          await _safeAddColumn(
            db,
            table: 'user_progress',
            column: 'learned_at',
            definition: 'INTEGER',
          );
          await m.createTable(db.dailyActivity);
          await db.customStatement(
            'UPDATE app_metadata SET schema_version = ? WHERE id = 1',
            [to],
          );
        }
      },
      beforeOpen: (OpeningDetails details) async {
        await db.customStatement('PRAGMA foreign_keys = ON');
        if (!kIsWeb) {
          await db.customStatement('PRAGMA journal_mode = WAL');
        }
      },
    );
  }

  static Future<void> _safeAddColumn(
    AppDatabase db, {
    required String table,
    required String column,
    required String definition,
  }) async {
    final rows = await db.customSelect('PRAGMA table_info($table)').get();
    final exists = rows.any((row) => row.read<String>('name') == column);
    if (!exists) {
      await db.customStatement(
        'ALTER TABLE $table ADD COLUMN $column $definition',
      );
    }
  }
}
