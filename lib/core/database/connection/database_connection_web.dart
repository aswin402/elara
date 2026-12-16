import 'package:drift/drift.dart';
import 'package:drift/wasm.dart';
import 'package:flutter/foundation.dart';
import 'package:sqlite3/wasm.dart';

import '../../../app/constants/app_constants.dart';

/// True if Web SQLite had to fall back to non-persistent memory storage because
/// IndexedDB was unavailable or timed out (e.g. embedded WebKit2GTK or private
/// browsing restrictions).
bool isWebEphemeralStorage = false;

QueryExecutor createElaraConnection() {
  return LazyDatabase(() async {
    // Resolve from origin root so deep/nested URLs like `/word/word_001` still
    // load `/sqlite3.wasm` rather than `/word/sqlite3.wasm` (404).
    final wasmUri = Uri.base.resolve(AppConstants.sqliteWasmPath);
    if (kDebugMode) {
      debugPrint('[ELARA] Loading SQLite Wasm from $wasmUri...');
    }
    final sqlite3 = await WasmSqlite3.loadFromUrl(wasmUri);

    IndexedDbFileSystem? idbFs;
    try {
      idbFs = await IndexedDbFileSystem.open(
        dbName: AppConstants.webDatabaseName,
      ).timeout(const Duration(seconds: 4));
      sqlite3.registerVirtualFileSystem(idbFs, makeDefault: true);
      isWebEphemeralStorage = false;
      return WasmDatabase(
        sqlite3: sqlite3,
        path: '/${AppConstants.databaseFileName}',
        fileSystem: idbFs,
      );
    } catch (e) {
      isWebEphemeralStorage = true;
      if (kDebugMode) {
        debugPrint('[ELARA] IndexedDB fallback to InMemoryFileSystem: $e');
      }
      if (idbFs == null) {
        sqlite3.registerVirtualFileSystem(
          InMemoryFileSystem(),
          makeDefault: true,
        );
      }
      return WasmDatabase.inMemory(sqlite3);
    }
  });
}
