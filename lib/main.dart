import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'app/theme/app_theme.dart';
import 'core/database/app_database.dart';
import 'core/database/database_seeder.dart';
import 'core/notifications/notification_service.dart';
import 'features/settings/data/shared_prefs_preferences_repository.dart';
import 'shared/providers/app_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  debugPrint('[ELARA] Boot 1/4: binding initialized');

  try {
    // 1. Load local preferences synchronously before first frame (no theme/route flash).
    final prefs = await SharedPreferences.getInstance();
    final prefsRepo = SharedPrefsPreferencesRepository(prefs);
    final initialPreferences = await prefsRepo.loadPreferences();
    debugPrint('[ELARA] Boot 2/4: preferences loaded');

    // 2. Open local SQLite database and seed bundled offline vocabulary on fresh install.
    final database = AppDatabase();
    final seeder = DatabaseSeeder(database);
    await seeder.seedIfEmpty();
    debugPrint('[ELARA] Boot 3/4: database seeded');

    // 3. Initialize local reminder notification channel without blocking startup.
    final notifications = LocalReminderNotificationService();
    await notifications.initialize();
    debugPrint('[ELARA] Boot 4/4: launching UI');

    runApp(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          initialPreferencesProvider.overrideWithValue(initialPreferences),
          appDatabaseProvider.overrideWithValue(database),
          notificationServiceProvider.overrideWithValue(notifications),
        ],
        child: const ElaraApp(),
      ),
    );
  } catch (error, stackTrace) {
    debugPrint('[ELARA] Boot error: $error\n$stackTrace');
    runApp(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: Scaffold(
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: SelectableText(
                  'ELARA startup failed:\n\n$error',
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
