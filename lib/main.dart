import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'app/theme/app_spacing.dart';
import 'app/theme/app_theme.dart';
import 'core/database/app_database.dart';
import 'core/database/database_seeder.dart';
import 'core/notifications/notification_service.dart';
import 'features/settings/data/shared_prefs_preferences_repository.dart';
import 'shared/providers/app_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LucideIcons.forceCompileTimeTreeShaking();
  await _bootstrapAndRun();
}

Future<void> _bootstrapAndRun() async {
  AppDatabase? database;
  try {
    // 1. Load local preferences before first frame so theme & initial route don't flash.
    final prefs = await SharedPreferences.getInstance();
    final prefsRepo = SharedPrefsPreferencesRepository(prefs);
    final initialPreferences = await prefsRepo.loadPreferences();

    // 2. Open local SQLite database and seed bundled offline vocabulary on fresh install.
    database = AppDatabase();
    final seeder = DatabaseSeeder(database);
    await seeder.seedIfEmpty();

    // 3. Defer timezone DB + notification channel setup so UI launches immediately.
    final notifications = LocalReminderNotificationService();
    unawaited(notifications.initialize());

    final readyDb = database;
    runApp(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          initialPreferencesProvider.overrideWithValue(initialPreferences),
          appDatabaseProvider.overrideWith((ref) {
            ref.onDispose(readyDb.close);
            return readyDb;
          }),
          notificationServiceProvider.overrideWithValue(notifications),
        ],
        child: const ElaraApp(),
      ),
    );
  } catch (error, stackTrace) {
    await database?.close();
    if (kDebugMode) {
      debugPrint('[ELARA] Boot error: $error\n$stackTrace');
    }
    runApp(_BootstrapErrorApp(error: error, onRetry: _bootstrapAndRun));
  }
}

class _BootstrapErrorApp extends StatelessWidget {
  const _BootstrapErrorApp({required this.error, required this.onRetry});

  final Object error;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      home: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline_rounded, size: 36),
                  const SizedBox(height: AppSpacing.md),
                  const Text(
                    'ELARA could not open its local library.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SelectableText(
                    '$error',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  FilledButton(
                    onPressed: onRetry,
                    child: const Text('Try again'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
