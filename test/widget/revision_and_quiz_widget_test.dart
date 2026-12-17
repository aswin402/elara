import 'dart:io';

import 'package:drift/native.dart';
import 'package:elara/app/app.dart';
import 'package:elara/app/theme/app_spacing.dart';
import 'package:elara/app/theme/app_style_tokens.dart';
import 'package:elara/core/database/app_database.dart';
import 'package:elara/core/database/database_seeder.dart';
import 'package:elara/core/notifications/notification_service.dart';
import 'package:elara/features/learning/data/drift_daily_learning_repository.dart';
import 'package:elara/features/quiz/domain/quiz_models.dart';
import 'package:elara/features/quiz/presentation/quiz_screen.dart';
import 'package:elara/features/vocabulary/data/drift_vocabulary_repository.dart';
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

  testWidgets('Settings customization updates themes, components, and visual card live',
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

    // Open Settings from Home top navbar.
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    final settingsScroll = find
        .descendant(
          of: find.byType(Scaffold).last,
          matching: find.byType(Scrollable),
        )
        .first;

    Future<void> scrollAndTap(String label) async {
      final finder = find.text(label);
      await tester.scrollUntilVisible(
        finder,
        240,
        scrollable: settingsScroll,
      );
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    // Customize palette, font family (Luxury Couture), icon pack (Lucide),
    // icon motion (Lively), home visual card, and component styles.
    await scrollAndTap('Sage');
    await scrollAndTap('Luxury Couture');
    await scrollAndTap('Lucide');
    await scrollAndTap('Lively');
    await scrollAndTap('Coastal Mist');
    await scrollAndTap('Outlined');
    await scrollAndTap('Sharp');
    await scrollAndTap('Soft Fill');
    await scrollAndTap('Floating Pill');

    // Verify theme extension updated live on the widget tree.
    final ctx = tester.element(find.text('Floating Pill'));
    final styles = ctx.elaraStyles;
    expect(styles.cardStyle, CardStylePreset.outlined);
    expect(styles.cornerStyle, CornerStylePreset.sharp);
    expect(styles.typographyStyle, TypographyStylePreset.luxuryCouture);
    expect(styles.iconPack, IconPackPreset.lucideMinimal);
    expect(styles.iconMotion, IconMotionPreset.lively);
    expect(styles.highlightStyle, HighlightStylePreset.pillFill);
    expect(styles.navBarStyle, NavBarStylePreset.floatingCapsule);

    // Return to Home and verify visual card uses Coastal Mist & zero layout errors.
    await tester.pageBack();
    await tester.pumpAndSettle();
    final moodCard = tester.widget<AtmosphericMoodCard>(
      find.byType(AtmosphericMoodCard),
    );
    expect(moodCard.variant, VisualPlateVariant.coastalHorizon);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Offline Match Words & Meanings quiz renders interactively',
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
          initialPreferencesProvider.overrideWithValue(
            const UserPreferences(onboardingCompleted: true),
          ),
          appDatabaseProvider.overrideWithValue(db),
          notificationServiceProvider.overrideWithValue(_NoopNotifications()),
        ],
        child: const MaterialApp(
          home: QuizScreen(quizType: QuizType.matchPairs),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('DEFINITIONS'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'AtmosphericMoodCard expands to full available width on wide screens',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenHorizontal,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AtmosphericMoodCard(
                  eyebrow: 'Today’s session · 0 of 5',
                  caption: 'As a rule of thumb.',
                  actionLabel: 'Continue learning',
                  variant: VisualPlateVariant.rollingDunes,
                  onAction: () {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final screenWidth = tester.getSize(find.byType(Scaffold)).width;
    final cardSize = tester.getSize(find.byType(AtmosphericMoodCard));
    expect(
      cardSize.width,
      closeTo(screenWidth - (AppSpacing.screenHorizontal * 2), 1.0),
    );
    expect(cardSize.height, greaterThanOrEqualTo(208));
  });

  testWidgets(
      'ProfileScreen Weekly Activity chart renders peak day at 1.5x font scale with zero overflow',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    await DatabaseSeeder(db).seedFromJsonString(seedJson);

    // Complete 5 words today so today's bar hits 100% peak ratio on the chart.
    final vocabRepo = DriftVocabularyRepository(db);
    final learningRepo = DriftDailyLearningRepository(db, vocabRepo);
    final today = DateTime.now();
    for (final id in [
      'word_001',
      'word_002',
      'word_003',
      'word_004',
      'word_005',
    ]) {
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
    expect(find.text('Library & Preferences'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
