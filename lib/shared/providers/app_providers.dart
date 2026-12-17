import 'package:drift/drift.dart' show TableUpdateQuery;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/theme/app_theme.dart';
import '../../core/database/app_database.dart';
import '../../core/database/database_seeder.dart';
import '../../core/network/api_client.dart';
import '../../core/network/network_info.dart';
import '../../core/notifications/notification_service.dart';
import '../../core/sync/sync_service.dart';
import '../../core/utils/pronunciation_service.dart';
import '../../features/bookmarks/data/drift_bookmark_repository.dart';
import '../../features/bookmarks/domain/bookmark_repository.dart';
import '../../features/learning/data/drift_daily_learning_repository.dart';
import '../../features/learning/domain/daily_learning_repository.dart';
import '../../features/progress/data/drift_progress_repository.dart';
import '../../features/progress/domain/progress_models.dart';
import '../../features/progress/domain/progress_repository.dart';
import '../../features/quiz/data/drift_quiz_repository.dart';
import '../../features/quiz/domain/quiz_generator.dart';
import '../../features/quiz/domain/quiz_repository.dart';
import '../../features/revision/data/drift_revision_repository.dart';
import '../../features/revision/domain/revision_repository.dart';
import '../../features/settings/data/shared_prefs_preferences_repository.dart';
import '../../features/settings/domain/preferences_repository.dart';
import '../../features/vocabulary/data/drift_vocabulary_repository.dart';
import '../../features/vocabulary/domain/vocabulary_repository.dart';
import '../models/sync_models.dart';
import '../models/user_preferences.dart';
import '../models/vocabulary_models.dart';

/// Overridden in `main.dart` with the initialized SharedPreferences instance.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) =>
      throw UnimplementedError('sharedPreferencesProvider must be overridden'),
);

/// Overridden in `main.dart` (or in tests with an in-memory AppDatabase).
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final databaseSeederProvider = Provider<DatabaseSeeder>((ref) {
  return DatabaseSeeder(ref.watch(appDatabaseProvider));
});

final networkInfoProvider = Provider<NetworkInfo>((ref) {
  return ConnectivityNetworkInfo();
});

final remoteContentClientProvider = Provider<RemoteContentClient>((ref) {
  final client = SupabaseApiClient();
  ref.onDispose(client.close);
  return client;
});

final syncServiceProvider = Provider<SyncService>((ref) {
  return SyncService(
    db: ref.watch(appDatabaseProvider),
    remoteClient: ref.watch(remoteContentClientProvider),
    networkInfo: ref.watch(networkInfoProvider),
  );
});

final notificationServiceProvider = Provider<ReminderNotificationService>((ref) {
  return LocalReminderNotificationService();
});

final pronunciationServiceProvider = Provider<PronunciationService>((ref) {
  final service = PronunciationService();
  ref.onDispose(service.dispose);
  return service;
});

// Repositories
final preferencesRepositoryProvider = Provider<PreferencesRepository>((ref) {
  return SharedPrefsPreferencesRepository(ref.watch(sharedPreferencesProvider));
});

final vocabularyRepositoryProvider = Provider<VocabularyRepository>((ref) {
  return DriftVocabularyRepository(ref.watch(appDatabaseProvider));
});

final bookmarkRepositoryProvider = Provider<BookmarkRepository>((ref) {
  return DriftBookmarkRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(vocabularyRepositoryProvider),
  );
});

final dailyLearningRepositoryProvider = Provider<DailyLearningRepository>((ref) {
  return DriftDailyLearningRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(vocabularyRepositoryProvider),
  );
});

final revisionRepositoryProvider = Provider<RevisionRepository>((ref) {
  return DriftRevisionRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(vocabularyRepositoryProvider),
  );
});

final quizRepositoryProvider = Provider<QuizRepository>((ref) {
  return DriftQuizRepository(ref.watch(appDatabaseProvider));
});

final quizGeneratorProvider = Provider<QuizGenerator>((ref) {
  return QuizGenerator();
});

final progressRepositoryProvider = Provider<ProgressRepository>((ref) {
  return DriftProgressRepository(ref.watch(appDatabaseProvider));
});

/// Bumped whenever local vocabulary, progress, bookmarks, or sync data changes
/// so dependent async providers refresh instantaneously from SQLite.
/// Also stays synced automatically with Drift's reactive table update stream.
final dataRefreshTickProvider = StateProvider<int>((ref) => 0);

/// Table-scoped invalidation ticks driven directly by Drift's reactive SQLite
/// stream so bookmarking one word doesn't force unrelated screens to reload.
final catalogRefreshTickProvider = StreamProvider<int>((ref) async* {
  final db = ref.watch(appDatabaseProvider);
  var tick = 0;
  yield tick;
  await for (final _ in db.tableUpdates(
    TableUpdateQuery.onAllTables([db.words, db.categories]),
  )) {
    yield ++tick;
  }
});

final bookmarksRefreshTickProvider = StreamProvider<int>((ref) async* {
  final db = ref.watch(appDatabaseProvider);
  var tick = 0;
  yield tick;
  await for (final _ in db.tableUpdates(
    TableUpdateQuery.onAllTables([db.bookmarks, db.words, db.categories]),
  )) {
    yield ++tick;
  }
});

final progressRefreshTickProvider = StreamProvider<int>((ref) async* {
  final db = ref.watch(appDatabaseProvider);
  var tick = 0;
  yield tick;
  await for (final _ in db.tableUpdates(
    TableUpdateQuery.onAllTables([
      db.userProgressTable,
      db.dailyActivity,
      db.dailyLessons,
      db.quizResults,
      db.bookmarks,
      db.words,
    ]),
  )) {
    yield ++tick;
  }
});

void bumpDataRefresh(WidgetRef ref) {
  ref.read(dataRefreshTickProvider.notifier).state++;
}

/// Manages user preferences synchronously after bootstrap and persists edits.
class UserPreferencesNotifier extends StateNotifier<UserPreferences> {
  UserPreferencesNotifier(
    this._repo,
    this._notifications,
    UserPreferences initial,
  ) : super(initial);

  final PreferencesRepository _repo;
  final ReminderNotificationService _notifications;

  Future<void> completeOnboarding({
    required DifficultyLevel englishLevel,
    required int dailyWordGoal,
    required LearningGoal primaryGoal,
  }) async {
    final updated = state.copyWith(
      onboardingCompleted: true,
      englishLevel: englishLevel,
      dailyWordGoal: dailyWordGoal,
      primaryGoal: primaryGoal,
    );
    state = updated;
    await _repo.savePreferences(updated);
  }

  Future<void> skipOnboarding() async {
    final updated = state.copyWith(onboardingCompleted: true);
    state = updated;
    await _repo.savePreferences(updated);
  }

  Future<void> updateDailyGoal(int goal) async {
    final updated = state.copyWith(dailyWordGoal: goal);
    state = updated;
    await _repo.savePreferences(updated);
  }

  Future<void> updateEnglishLevel(DifficultyLevel level) async {
    final updated = state.copyWith(englishLevel: level);
    state = updated;
    await _repo.savePreferences(updated);
  }

  Future<void> updatePrimaryGoal(LearningGoal goal) async {
    final updated = state.copyWith(primaryGoal: goal);
    state = updated;
    await _repo.savePreferences(updated);
  }

  Future<void> toggleInterestCategory(String categoryId) async {
    final current = List<String>.from(state.interestCategoryIds);
    if (current.contains(categoryId)) {
      current.remove(categoryId);
    } else {
      current.add(categoryId);
    }
    final updated = state.copyWith(interestCategoryIds: current);
    state = updated;
    await _repo.savePreferences(updated);
  }

  Future<void> updateTheme(ThemePreference preference) async {
    final updated = state.copyWith(themePreference: preference);
    state = updated;
    await _repo.savePreferences(updated);
  }

  Future<void> updateColorPalette(ColorPalettePreset palette) async {
    final updated = state.copyWith(colorPalette: palette);
    state = updated;
    await _repo.savePreferences(updated);
  }

  Future<void> updateCardStyle(CardStylePreset cardStyle) async {
    final updated = state.copyWith(cardStyle: cardStyle);
    state = updated;
    await _repo.savePreferences(updated);
  }

  Future<void> updateCornerStyle(CornerStylePreset cornerStyle) async {
    final updated = state.copyWith(cornerStyle: cornerStyle);
    state = updated;
    await _repo.savePreferences(updated);
  }

  Future<void> updateTypographyStyle(
    TypographyStylePreset typographyStyle,
  ) async {
    final updated = state.copyWith(typographyStyle: typographyStyle);
    state = updated;
    await _repo.savePreferences(updated);
  }

  Future<void> updateIconPack(IconPackPreset iconPack) async {
    final updated = state.copyWith(iconPack: iconPack);
    state = updated;
    await _repo.savePreferences(updated);
  }

  Future<void> updateIconMotion(IconMotionPreset iconMotion) async {
    final updated = state.copyWith(iconMotion: iconMotion);
    state = updated;
    await _repo.savePreferences(updated);
  }

  Future<void> updateHighlightStyle(HighlightStylePreset highlightStyle) async {
    final updated = state.copyWith(highlightStyle: highlightStyle);
    state = updated;
    await _repo.savePreferences(updated);
  }

  Future<void> updateNavBarStyle(NavBarStylePreset navBarStyle) async {
    final updated = state.copyWith(navBarStyle: navBarStyle);
    state = updated;
    await _repo.savePreferences(updated);
  }

  Future<void> updateVisualPlateVariant(VisualPlateVariant variant) async {
    final updated = state.copyWith(visualPlateVariant: variant);
    state = updated;
    await _repo.savePreferences(updated);
  }

  Future<void> resetVisualCustomization() async {
    final updated = state.copyWith(
      colorPalette: ColorPalettePreset.slateEditorial,
      cardStyle: CardStylePreset.tonal,
      cornerStyle: CornerStylePreset.balanced,
      typographyStyle: TypographyStylePreset.editorialSerif,
      iconPack: IconPackPreset.hugeRounded,
      iconMotion: IconMotionPreset.morph,
      highlightStyle: HighlightStylePreset.underline,
      navBarStyle: NavBarStylePreset.frostedGlass,
      visualPlateVariant: VisualPlateVariant.mistyValley,
    );
    state = updated;
    await _repo.savePreferences(updated);
  }

  /// Updates reminder settings and schedules/cancels OS notifications cleanly.
  /// If OS scheduling fails or permission is denied, rolls back `notificationsEnabled`
  /// to `false` so the switch never misleads the user.
  Future<ReminderScheduleResult> updateNotifications({
    required bool enabled,
    int? hour,
    int? minute,
  }) async {
    final nextHour = hour ?? state.reminderHour;
    final nextMinute = minute ?? state.reminderMinute;

    if (!enabled) {
      await _notifications.cancelDailyReminder();
      final updated = state.copyWith(
        notificationsEnabled: false,
        reminderHour: nextHour,
        reminderMinute: nextMinute,
      );
      state = updated;
      await _repo.savePreferences(updated);
      return ReminderScheduleResult.scheduled;
    }

    final result = await _notifications.scheduleDailyReminder(
      hour: nextHour,
      minute: nextMinute,
    );
    final actuallyEnabled = result == ReminderScheduleResult.scheduled;
    final updated = state.copyWith(
      notificationsEnabled: actuallyEnabled,
      reminderHour: nextHour,
      reminderMinute: nextMinute,
    );
    state = updated;
    await _repo.savePreferences(updated);
    return result;
  }
}

/// Overridden in `main.dart` with preloaded preferences so startup has zero flicker.
final initialPreferencesProvider = Provider<UserPreferences>(
  (ref) => const UserPreferences(),
);

final userPreferencesProvider =
    StateNotifierProvider<UserPreferencesNotifier, UserPreferences>((ref) {
  return UserPreferencesNotifier(
    ref.watch(preferencesRepositoryProvider),
    ref.watch(notificationServiceProvider),
    ref.watch(initialPreferencesProvider),
  );
});

final themeModeProvider = Provider<ThemeMode>((ref) {
  return ref.watch(
    userPreferencesProvider.select((p) => p.themePreference.themeMode),
  );
});

final lightThemeProvider = Provider<ThemeData>((ref) {
  final style = ref.watch(
    userPreferencesProvider.select(
      (p) => (
        p.colorPalette,
        p.cardStyle,
        p.cornerStyle,
        p.typographyStyle,
        p.iconPack,
        p.iconMotion,
        p.highlightStyle,
        p.navBarStyle,
      ),
    ),
  );
  return AppTheme.build(
    brightness: Brightness.light,
    colorPalette: style.$1,
    cardStyle: style.$2,
    cornerStyle: style.$3,
    typographyStyle: style.$4,
    iconPack: style.$5,
    iconMotion: style.$6,
    highlightStyle: style.$7,
    navBarStyle: style.$8,
  );
});

final darkThemeProvider = Provider<ThemeData>((ref) {
  final style = ref.watch(
    userPreferencesProvider.select(
      (p) => (
        p.colorPalette,
        p.cardStyle,
        p.cornerStyle,
        p.typographyStyle,
        p.iconPack,
        p.iconMotion,
        p.highlightStyle,
        p.navBarStyle,
      ),
    ),
  );
  return AppTheme.build(
    brightness: Brightness.dark,
    colorPalette: style.$1,
    cardStyle: style.$2,
    cornerStyle: style.$3,
    typographyStyle: style.$4,
    iconPack: style.$5,
    iconMotion: style.$6,
    highlightStyle: style.$7,
    navBarStyle: style.$8,
  );
});

// Core reactive data providers backed by local SQLite & Drift table streams.
final categoriesProvider = FutureProvider<List<CategoryModel>>((ref) async {
  ref.watch(dataRefreshTickProvider);
  ref.watch(catalogRefreshTickProvider);
  return ref.watch(vocabularyRepositoryProvider).getCategories();
});

final wordDetailProvider =
    FutureProvider.autoDispose.family<WordDetailModel?, String>((ref, wordId) async {
  ref.watch(dataRefreshTickProvider);
  ref.watch(bookmarksRefreshTickProvider);
  ref.watch(progressRefreshTickProvider);
  return ref.watch(vocabularyRepositoryProvider).getWordDetail(wordId);
});

final todaySessionProvider = FutureProvider<DailySession>((ref) async {
  ref.watch(dataRefreshTickProvider);
  ref.watch(progressRefreshTickProvider);
  // Watch only session-shaping preferences so theme/notification edits never
  // trigger unnecessary SQLite reloads.
  final key = ref.watch(
    userPreferencesProvider.select(
      (p) => (
        p.dailyWordGoal,
        p.englishLevel,
        p.primaryGoal,
        p.interestCategoryIds.join(','),
      ),
    ),
  );
  // Read full preferences once the scoped selector fires.
  final prefs = ref.read(userPreferencesProvider);
  assert(prefs.dailyWordGoal == key.$1);
  return ref.watch(dailyLearningRepositoryProvider).getTodaySession(prefs);
});

final progressStatsProvider = FutureProvider<ProgressStats>((ref) async {
  ref.watch(dataRefreshTickProvider);
  ref.watch(progressRefreshTickProvider);
  final dailyGoal = ref.watch(
    userPreferencesProvider.select((p) => p.dailyWordGoal),
  );
  return ref.watch(progressRepositoryProvider).getProgressStats(
        dailyGoal: dailyGoal,
      );
});

final revisionOverviewProvider = FutureProvider<RevisionOverview>((ref) async {
  ref.watch(dataRefreshTickProvider);
  ref.watch(progressRefreshTickProvider);
  return ref.watch(revisionRepositoryProvider).getOverview();
});

/// Auto-disposing family provider so typing search queries in Bookmarks never
/// leaks stale provider instances in memory.
final bookmarkedWordsProvider = FutureProvider.autoDispose
    .family<List<WordSummaryModel>, String>((ref, query) async {
  ref.watch(dataRefreshTickProvider);
  ref.watch(bookmarksRefreshTickProvider);
  return ref.watch(bookmarkRepositoryProvider).getBookmarkedWords(query: query);
});

final syncMetadataProvider = FutureProvider<AppMetadataData?>((ref) async {
  ref.watch(dataRefreshTickProvider);
  ref.watch(catalogRefreshTickProvider);
  return ref.watch(syncServiceProvider).getMetadata();
});

final lastSyncResultProvider = StateProvider<SyncResult?>((ref) => null);
