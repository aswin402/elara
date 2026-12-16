/// Core application constants and build-time configuration.
///
/// Remote Supabase credentials are injected at build time via `--dart-define`
/// and NEVER embed a service-role key. When unconfigured, ELARA runs purely
/// offline against its bundled SQLite database.
abstract final class AppConstants {
  static const String appName = 'ELARA';
  static const String tagline = 'A little better every day.';
  static const String appVersion = '0.0.1';
  static const int bundledContentVersion = 1;
  static const int databaseSchemaVersion = 2;

  static const int defaultDailyGoal = 5;
  static const List<int> dailyGoalOptions = [3, 5, 10];

  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: '',
  );

  /// Public anon key only. Never embed a service-role key in client builds.
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: '',
  );

  static bool get isRemoteConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  static const String seedAssetPath = 'assets/data/seed_vocabulary.json';
}
