import 'dart:io';

import 'package:drift/native.dart';
import 'package:elara/app/app.dart';
import 'package:elara/core/database/app_database.dart';
import 'package:elara/core/database/database_seeder.dart';
import 'package:elara/core/notifications/notification_service.dart';
import 'package:elara/features/learning/data/drift_daily_learning_repository.dart';
import 'package:elara/features/vocabulary/data/drift_vocabulary_repository.dart';
import 'package:elara/shared/models/user_preferences.dart';
import 'package:elara/shared/providers/app_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _NoopNotifications implements ReminderNotificationService {
  @override
  Future<void> cancelDailyReminder() async {}

  @override
  Future<void> initialize() async {}

  @override
  Future<ReminderScheduleResult> scheduleDailyReminder({
    required int hour,
    required int minute,
  }) async =>
      ReminderScheduleResult.scheduled;
}

void main() {
  late String seedJson;

  setUpAll(() {
    seedJson = File('assets/data/seed_vocabulary.json').readAsStringSync();
  });

  testWidgets('Returning offline user can complete a Revision session and Match quiz',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    await DatabaseSeeder(db).seedFromJsonString(seedJson);

    // Seed one previously learned word that is now due for revision.
    final vocabRepo = DriftVocabularyRepository(db);
    final learningRepo = DriftDailyLearningRepository(db, vocabRepo);
    await learningRepo.markWordLearned(
      wordId: 'word_011',
      dailyGoal: 5,
      now: DateTime.now().subtract(const Duration(days: 2)),
    );

    addTearDown(() async {
      await db.close();
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          initialPreferencesProvider.overrideWithValue(
            const UserPreferences(onboardingCompleted: true),
          ),
          appDatabaseProvider.overrideWithValue(db),
          notificationServiceProvider.overrideWithValue(_NoopNotifications()),
        ],
        child: const ElaraApp(enableBackgroundSync: false),
      ),
    );
    await tester.pumpAndSettle();

    // Home shows 1 word ready for revision; open Revision tab.
    await tester.tap(find.text('Revision'));
    await tester.pumpAndSettle();
    expect(find.text('1 word due now'), findsOneWidget);

    // Start revision session -> reveal -> rate Good -> Revision complete!
    await tester.tap(find.text('Start revision session'));
    await tester.pumpAndSettle();
    expect(find.text('Resilient'), findsOneWidget);

    await tester.tap(find.text('Reveal meaning'));
    await tester.pumpAndSettle();
    expect(find.text('Good'), findsOneWidget);

    await tester.tap(find.text('Good'));
    await tester.pumpAndSettle();
    expect(find.text('Revision complete'), findsOneWidget);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    // Open Match Words & Meanings quiz and verify interactive UI loads offline.
    await tester.scrollUntilVisible(
      find.text('Match Words & Meanings'),
      250,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.drag(find.byType(Scrollable).last, const Offset(0, -200));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Match Words & Meanings'));
    await tester.pumpAndSettle();
    expect(find.text('DEFINITIONS'), findsOneWidget);
  });

  testWidgets('ProfileScreen Weekly Activity chart renders peak day at 1.5x font scale with zero overflow',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    await DatabaseSeeder(db).seedFromJsonString(seedJson);

    // Complete 5 words today so today's bar hits 100% peak ratio on the chart.
    final vocabRepo = DriftVocabularyRepository(db);
    final learningRepo = DriftDailyLearningRepository(db, vocabRepo);
    final today = DateTime.now();
    for (final id in ['word_001', 'word_002', 'word_003', 'word_004', 'word_005']) {
      await learningRepo.markWordLearned(wordId: id, dailyGoal: 5, now: today);
    }

    addTearDown(() async {
      await db.close();
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          initialPreferencesProvider.overrideWithValue(
            const UserPreferences(onboardingCompleted: true),
          ),
          appDatabaseProvider.overrideWithValue(db),
          notificationServiceProvider.overrideWithValue(_NoopNotifications()),
        ],
        child: const MediaQuery(
          data: MediaQueryData(
            size: Size(390, 844),
            textScaler: TextScaler.linear(1.5),
          ),
          child: ElaraApp(enableBackgroundSync: false),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Weekly Activity'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
