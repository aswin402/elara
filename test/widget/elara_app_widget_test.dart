import 'dart:io';

import 'package:drift/native.dart';
import 'package:elara/app/app.dart';
import 'package:elara/core/database/app_database.dart';
import 'package:elara/core/database/database_seeder.dart';
import 'package:elara/core/notifications/notification_service.dart';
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

  testWidgets('Fresh offline launch flows through Onboarding -> Home -> Explore -> Revision -> Profile',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    await DatabaseSeeder(db).seedFromJsonString(seedJson);

    addTearDown(() async {
      await db.close();
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          initialPreferencesProvider.overrideWithValue(const UserPreferences()),
          appDatabaseProvider.overrideWithValue(db),
          notificationServiceProvider.overrideWithValue(_NoopNotifications()),
        ],
        child: const ElaraApp(enableBackgroundSync: false),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Starts on Onboarding with ELARA branding and tagline.
    expect(find.text('ELARA'), findsOneWidget);
    expect(find.text('A little better every day.'), findsOneWidget);

    // Step through Onboarding (Welcome -> Level -> Daily Goal -> Primary Goal).
    await tester.tap(find.text('Begin'));
    await tester.pumpAndSettle();
    expect(find.text('What is your current English level?'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(
      find.text('How many words would you like to learn daily?'),
      findsOneWidget,
    );

    await tester.tap(find.text('3 words a day'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('What is your primary learning goal?'), findsOneWidget);

    await tester.tap(find.text('Start learning'));
    await tester.pumpAndSettle();

    // 2. Arrives on the editorial Home word exhibit with Meaning & Continue learning.
    expect(find.text('Meaning'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Continue learning'),
      250,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.drag(find.byType(Scrollable).last, const Offset(0, -160));
    await tester.pumpAndSettle();
    expect(find.text('Continue learning'), findsOneWidget);

    // Open full-screen Daily Learning session and bookmark + learn a word.
    await tester.tap(find.text('Continue learning'));
    await tester.pumpAndSettle();
    expect(find.text('Word 1 of 3'), findsOneWidget);

    await tester.tap(find.byTooltip('Bookmark word'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mark as learned'));
    await tester.pumpAndSettle();
    expect(find.text('Word 2 of 3'), findsOneWidget);

    // Close Daily Learning back to Home (scroll back to top to see 1 of 3 progress).
    await tester.tap(find.byTooltip('Close session'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.textContaining('1 of 3'),
      -250,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.textContaining('1 of 3'), findsWidgets);

    // 3. Navigate to Explore and search offline for "Resilient".
    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Resilient');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.text('Resilient'), findsWidgets);

    // 4. Navigate to Revision hub, scroll to quizzes, and open a quiz offline.
    await tester.tap(find.text('Revision'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Choose the Meaning'),
      250,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.drag(find.byType(Scrollable).last, const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(find.text('Choose the Meaning'), findsOneWidget);

    await tester.tap(find.text('Choose the Meaning'));
    await tester.pumpAndSettle();
    expect(find.text('Question 1 of 5'), findsOneWidget);
    await tester.tap(find.byTooltip('Exit quiz'));
    await tester.pumpAndSettle();

    // 5. Navigate to Profile and open Settings to switch to Dark theme.
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Current streak'), findsOneWidget);

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Dark'),
      250,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
  });
}
