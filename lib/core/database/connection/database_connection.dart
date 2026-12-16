import 'package:drift/drift.dart';

import 'database_connection_unsupported.dart'
    if (dart.library.io) 'database_connection_native.dart'
    if (dart.library.js_interop) 'database_connection_web.dart';

/// Opens the platform-appropriate SQLite database connection (Native SQLite on
/// Android/iOS/Desktop, Wasm SQLite + IndexedDB on Flutter Web).
QueryExecutor openElaraConnection() => createElaraConnection();
