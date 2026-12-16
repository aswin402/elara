import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../app/constants/app_constants.dart';

/// Opens the local SQLite database inside the platform's application support
/// directory (avoids polluting user `Documents` on desktop and prevents iCloud
/// WAL corruption on iOS). Automatically migrates any legacy DB file previously
/// placed in `Documents`.
QueryExecutor createElaraConnection() {
  return LazyDatabase(() async {
    final supportDir = await getApplicationSupportDirectory();
    if (!supportDir.existsSync()) {
      supportDir.createSync(recursive: true);
    }
    final targetFile = File(p.join(supportDir.path, AppConstants.databaseFileName));

    if (!targetFile.existsSync()) {
      try {
        final docsDir = await getApplicationDocumentsDirectory();
        final legacyFile =
            File(p.join(docsDir.path, AppConstants.databaseFileName));
        if (legacyFile.existsSync() && legacyFile.path != targetFile.path) {
          for (final suffix in const ['', '-wal', '-shm']) {
            final src = File('${legacyFile.path}$suffix');
            final dst = File('${targetFile.path}$suffix');
            if (src.existsSync() && !dst.existsSync()) {
              src.copySync(dst.path);
              src.deleteSync();
            }
          }
        }
      } catch (_) {
        // Proceed with fresh database inside supportDir if legacy check fails.
      }
    }

    return NativeDatabase.createInBackground(
      targetFile,
      setup: (rawDb) {
        rawDb.execute('PRAGMA foreign_keys = ON;');
        rawDb.execute('PRAGMA journal_mode = WAL;');
        rawDb.execute('PRAGMA busy_timeout = 5000;');
      },
    );
  });
}
