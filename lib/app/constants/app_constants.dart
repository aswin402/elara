/// Core application constants and build-time configuration.
///
/// Remote Supabase credentials are injected at build time via `--dart-define`
/// and NEVER embed a service-role key. When unconfigured, ELARA runs purely
/// offline against its bundled SQLite database.
abstract final class AppConstants {
  static const String appName = 'ELARA';
  static const String tagline = 'A little better every day.';
  static const String appVersion = '0.0.2';
  static const int bundledContentVersion = 1;
  static const int databaseSchemaVersion = 2;

  static const int metadataSingletonId = 1;
  static const int defaultDailyGoal = 5;
  static const List<int> dailyGoalOptions = [3, 5, 10];
  static const int consistencyWindowDays = 14;

  /// Safe chunk size for SQLite `IN (...)` clauses (well below 999 limit).
  static const int sqlInClauseChunkSize = 400;

  /// Page size for PostgREST paginated sync fetches (below 1,000 server cap).
  static const int syncPageSize = 500;

  static const String databaseFileName = 'elara_vocab.sqlite';
  static const String webDatabaseName = 'elara_vocab_db';
  static const String sqliteWasmPath = '/sqlite3.wasm';

  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: '',
  );

  /// Public anon key only. Never embed a service-role key in client builds.
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: '',
  );

  static bool isValidRemoteConfig(String url, String anonKey) {
    final cleanUrl = url.trim();
    final cleanKey = anonKey.trim();
    if (cleanUrl.isEmpty || cleanKey.isEmpty) return false;
    final uri = Uri.tryParse(cleanUrl);
    return uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty;
  }

  static bool get isRemoteConfigured =>
      isValidRemoteConfig(supabaseUrl, supabaseAnonKey);

  static const String seedAssetPath = 'assets/data/seed_vocabulary.json';
  static const String privacyPolicyAssetPath = 'docs/PRIVACY_POLICY.md';
}
