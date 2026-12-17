import 'dart:io';

import 'package:drift/native.dart';
import 'package:elara/app/app.dart';
import 'package:elara/app/theme/app_spacing.dart';
import 'package:elara/core/database/app_database.dart';
import 'package:elara/core/database/database_seeder.dart';
import 'package:elara/core/notifications/notification_service.dart';
import 'package:elara/shared/models/user_preferences.dart';
import 'package:elara/shared/providers/app_providers.dart';
import 'package:elara/shared/widgets/atmospheric_mood_card.dart';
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

  testWidgets(
      'Fresh offline launch flows through Onboarding -> Home -> Explore -> Profile -> Settings',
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

    // 2. Arrives on Home with 3-tab bottom bar (no Revision tab),
    // top navbar Settings button (no Profile button), no pronunciation audio row,
    // and floating Bookmark pill positioned tightly above the bottom nav bar.
    expect(find.text('Meaning'), findsOneWidget);
    expect(find.text('Revision'), findsNothing);
    expect(find.byIcon(Icons.volume_up_rounded), findsNothing);
    expect(find.byTooltip('Profile and progress'), findsNothing);
    expect(find.byTooltip('Settings'), findsOneWidget);
    expect(find.text('Bookmark'), findsOneWidget);

    // Verify floating Bookmark pill sits closely above the bottom navigation bar
    // (no excessive gap).
    final bookmarkPillBottom = tester
        .getRect(find.ancestor(
          of: find.text('Bookmark'),
          matching: find.byType(AnimatedContainer),
        ).first)
        .bottom;
    final navBarTop = tester.getRect(find.byType(BackdropFilter).last).top;
    final gapToNavBar = navBarTop - bookmarkPillBottom;
    expect(gapToNavBar, inInclusiveRange(6.0, 20.0));

    // Toggle bookmark directly from the Home floating bookmark pill.
    await tester.tap(find.text('Bookmark'));
    await tester.pumpAndSettle();
    expect(find.text('Bookmarked'), findsOneWidget);

    // Scroll to the responsive AtmosphericMoodCard and verify full width.
    await tester.scrollUntilVisible(
      find.text('Continue learning'),
      250,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.drag(find.byType(Scrollable).last, const Offset(0, -160));
    await tester.pumpAndSettle();

    final viewportWidth = tester.getSize(find.byType(MaterialApp)).width;
    final cardWidth = tester.getSize(find.byType(AtmosphericMoodCard)).width;
    expect(
      cardWidth,
      closeTo(viewportWidth - (AppSpacing.screenHorizontal * 2), 1.0),
    );
    expect(find.text('Continue learning'), findsOneWidget);

    // Open full-screen Daily Learning session and mark first word learned.
    await tester.tap(find.text('Continue learning'));
    await tester.pumpAndSettle();
    expect(find.text('Word 1 of 3'), findsOneWidget);

    await tester.tap(find.text('Mark as learned'));
    await tester.pumpAndSettle();
    expect(find.text('Word 2 of 3'), findsOneWidget);

    // Close Daily Learning back to Home.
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

    // 4. Navigate to Profile: displays stats only (no Settings or Library links).
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Current streak'), findsOneWidget);
    expect(find.text('Library & Preferences'), findsNothing);
    expect(find.text('Settings & synchronization'), findsNothing);
    expect(find.byTooltip('Settings'), findsNothing);

    // 5. Return to Home, scroll back to top bar, and open dedicated Settings.
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byTooltip('Settings'),
      -300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Saved bookmarks'), findsOneWidget);
    expect(find.text('Dark'), findsOneWidget);

    // Switch to Dark theme in Settings.
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
  });
}
