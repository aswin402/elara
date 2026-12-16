import 'package:drift/drift.dart';
import 'package:drift/wasm.dart';
import 'package:flutter/foundation.dart';
import 'package:sqlite3/wasm.dart';

QueryExecutor createElaraConnection() {
  return LazyDatabase(() async {
    debugPrint('[ELARA] Loading sqlite3.wasm...');
    final sqlite3 = await WasmSqlite3.loadFromUrl(Uri.parse('sqlite3.wasm'));
    debugPrint('[ELARA] sqlite3.wasm loaded, opening web VFS...');
    try {
      final fs = await IndexedDbFileSystem.open(dbName: 'elara_vocab_db')
          .timeout(const Duration(seconds: 4));
      sqlite3.registerVirtualFileSystem(fs, makeDefault: true);
      debugPrint('[ELARA] IndexedDbFileSystem ready');
      return WasmDatabase(
        sqlite3: sqlite3,
        path: '/elara_vocab.sqlite',
        fileSystem: fs,
      );
    } catch (e) {
      debugPrint('[ELARA] IndexedDB fallback to InMemoryFileSystem: $e');
      sqlite3.registerVirtualFileSystem(InMemoryFileSystem(), makeDefault: true);
      return WasmDatabase.inMemory(sqlite3);
    }
  });
}
