import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  (ref) => throw UnimplementedError('sharedPreferencesProvider must be overridden'),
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
  return SupabaseApiClient();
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
final dataRefreshTickProvider = StateProvider<int>((ref) => 0);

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

  Future<void> updateNotifications({
    required bool enabled,
    int? hour,
    int? minute,
  }) async {
    final nextHour = hour ?? state.reminderHour;
    final nextMinute = minute ?? state.reminderMinute;
    final updated = state.copyWith(
      notificationsEnabled: enabled,
      reminderHour: nextHour,
      reminderMinute: nextMinute,
    );
    state = updated;
    await _repo.savePreferences(updated);

    if (enabled) {
      await _notifications.scheduleDailyReminder(
        hour: nextHour,
        minute: nextMinute,
      );
    } else {
      await _notifications.cancelDailyReminder();
    }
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

// Core reactive data providers backed by local SQLite.
final categoriesProvider = FutureProvider<List<CategoryModel>>((ref) async {
  ref.watch(dataRefreshTickProvider);
  return ref.watch(vocabularyRepositoryProvider).getCategories();
});

final wordDetailProvider =
    FutureProvider.family<WordDetailModel?, String>((ref, wordId) async {
  ref.watch(dataRefreshTickProvider);
  return ref.watch(vocabularyRepositoryProvider).getWordDetail(wordId);
});

final todaySessionProvider = FutureProvider<DailySession>((ref) async {
  ref.watch(dataRefreshTickProvider);
  final prefs = ref.watch(userPreferencesProvider);
  return ref.watch(dailyLearningRepositoryProvider).getTodaySession(prefs);
});

final progressStatsProvider = FutureProvider<ProgressStats>((ref) async {
  ref.watch(dataRefreshTickProvider);
  final dailyGoal = ref.watch(
    userPreferencesProvider.select((p) => p.dailyWordGoal),
  );
  return ref.watch(progressRepositoryProvider).getProgressStats(
        dailyGoal: dailyGoal,
      );
});

final revisionOverviewProvider = FutureProvider<RevisionOverview>((ref) async {
  ref.watch(dataRefreshTickProvider);
  return ref.watch(revisionRepositoryProvider).getOverview();
});

final bookmarkedWordsProvider =
    FutureProvider.family<List<WordSummaryModel>, String>((ref, query) async {
  ref.watch(dataRefreshTickProvider);
  return ref.watch(bookmarkRepositoryProvider).getBookmarkedWords(query: query);
});

final syncMetadataProvider = FutureProvider<AppMetadataData?>((ref) async {
  ref.watch(dataRefreshTickProvider);
  return ref.watch(syncServiceProvider).getMetadata();
});

final lastSyncResultProvider = StateProvider<SyncResult?>((ref) => null);
