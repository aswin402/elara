import 'dart:io';

import 'package:drift/native.dart';
import 'package:elara/core/database/app_database.dart';
import 'package:elara/core/database/database_seeder.dart';
import 'package:elara/features/bookmarks/data/drift_bookmark_repository.dart';
import 'package:elara/features/learning/data/drift_daily_learning_repository.dart';
import 'package:elara/features/progress/data/drift_progress_repository.dart';
import 'package:elara/features/quiz/data/drift_quiz_repository.dart';
import 'package:elara/features/quiz/domain/quiz_models.dart';
import 'package:elara/features/revision/data/drift_revision_repository.dart';
import 'package:elara/features/revision/domain/revision_repository.dart';
import 'package:elara/features/revision/domain/spaced_repetition_engine.dart';
import 'package:elara/features/vocabulary/data/drift_vocabulary_repository.dart';
import 'package:elara/shared/models/user_preferences.dart';
import 'package:elara/shared/models/vocabulary_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as raw_sqlite;

void main() {
  late String seedJson;

  setUpAll(() {
    seedJson = File('assets/data/seed_vocabulary.json').readAsStringSync();
  });

  group('Offline fresh install & repository workflows (Scenarios 1 & 3)', () {
    late AppDatabase db;
    late DriftVocabularyRepository vocabRepo;
    late DriftBookmarkRepository bookmarkRepo;
    late DriftDailyLearningRepository learningRepo;
    late DriftRevisionRepository revisionRepo;
    late DriftQuizRepository quizRepo;
    late DriftProgressRepository progressRepo;

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      await DatabaseSeeder(db).seedFromJsonString(seedJson);
      vocabRepo = DriftVocabularyRepository(db);
      bookmarkRepo = DriftBookmarkRepository(db, vocabRepo);
      learningRepo = DriftDailyLearningRepository(db, vocabRepo);
      revisionRepo = DriftRevisionRepository(db, vocabRepo);
      quizRepo = DriftQuizRepository(db);
      progressRepo = DriftProgressRepository(db);
    });

    tearDown(() async {
      await db.close();
    });

    test('seeds all 12 categories and 60 words offline with idempotency', () async {
      final categories = await vocabRepo.getCategories();
      final totalWords = await vocabRepo.countPublishedWords();
      expect(categories.length, 12);
      expect(totalWords, 60);

      // Seeding again when non-empty is a safe no-op.
      final seededAgain = await DatabaseSeeder(db).seedIfEmpty();
      expect(seededAgain, isFalse);
      expect(await vocabRepo.countPublishedWords(), 60);
    });

    test('supports offline search, category, difficulty, A-Z, and pagination', () async {
      final resilientResults = await vocabRepo.searchWords(query: 'resilient');
      expect(resilientResults.length, 1);
      expect(resilientResults.first.word, 'Resilient');

      final personalityWords =
          await vocabRepo.searchWords(categoryId: 'cat_personality');
      expect(personalityWords.length, 5);

      final advancedWords = await vocabRepo.searchWords(
        difficulty: DifficultyLevel.advanced,
      );
      expect(advancedWords, isNotEmpty);
      expect(
        advancedWords.every((w) => w.difficulty == DifficultyLevel.advanced),
        isTrue,
      );

      final letterS = await vocabRepo.searchWords(startsWithLetter: 'S');
      expect(letterS, isNotEmpty);
      expect(letterS.every((w) => w.word.toUpperCase().startsWith('S')), isTrue);

      final page1 = await vocabRepo.searchWords(limit: 10, offset: 0);
      final page2 = await vocabRepo.searchWords(limit: 10, offset: 10);
      expect(page1.length, 10);
      expect(page2.length, 10);
      expect(
        page1.map((w) => w.id).toSet().intersection(page2.map((w) => w.id).toSet()),
        isEmpty,
      );
    });

    test('persists daily session, bookmarks, revision, quizzes, and streaks offline', () async {
      const prefs = UserPreferences(
        onboardingCompleted: true,
        englishLevel: DifficultyLevel.intermediate,
        dailyWordGoal: 3,
      );
      final day1 = DateTime(2026, 12, 15, 9, 0);
      final day2 = DateTime(2026, 12, 16, 9, 0);

      // Day 1 session generated & completed offline
      final session1 = await learningRepo.getTodaySession(prefs, now: day1);
      expect(session1.items.length, 3);
      for (final item in session1.items) {
        await learningRepo.markWordLearned(
          wordId: item.word.id,
          dailyGoal: 3,
          now: day1,
        );
      }

      // Bookmark a word and search bookmarks offline
      final firstWordId = session1.items.first.word.id;
      expect(await bookmarkRepo.toggleBookmark(firstWordId), isTrue);
      expect(await bookmarkRepo.countBookmarks(), 1);
      final bookmarked = await bookmarkRepo.getBookmarkedWords(
        query: session1.items.first.word.word,
      );
      expect(bookmarked.length, 1);

      // Day 2: words learned on Day 1 are now due for spaced repetition!
      final overview = await revisionRepo.getOverview(now: day2);
      expect(overview.dueCount, 3);

      // Mark one word Forgot -> appears in Forgotten & Difficult buckets
      await revisionRepo.recordReview(
        wordId: firstWordId,
        rating: ReviewConfidence.forgot,
        now: day2,
      );
      final forgotten =
          await revisionRepo.getWordsForBucket(RevisionBucket.forgotten, now: day2);
      expect(forgotten.map((w) => w.id), contains(firstWordId));

      // Complete Day 2 session -> 2-day streak!
      final session2 = await learningRepo.getTodaySession(prefs, now: day2);
      for (final item in session2.items) {
        await learningRepo.markWordLearned(
          wordId: item.word.id,
          dailyGoal: 3,
          now: day2,
        );
      }

      // Save a quiz result offline
      await quizRepo.saveQuizResult(
        quizType: QuizType.meaning,
        score: 4,
        totalQuestions: 5,
        wordOutcomes: {firstWordId: true},
        completedAt: day2,
      );

      final stats = await progressRepo.getProgressStats(dailyGoal: 3, now: day2);
      expect(stats.currentStreak, 2);
      expect(stats.longestStreak, 2);
      expect(stats.totalWordsLearned, greaterThanOrEqualTo(5));
      expect(stats.quizAccuracy, closeTo(80.0, 0.1));
      expect(stats.bookmarkCount, 1);
    });

    test('escapes SQLite LIKE wildcards (% and _) in search queries', () async {
      final percentMatches = await vocabRepo.searchWords(query: '%');
      final underscoreMatches = await vocabRepo.searchWords(query: '_');
      expect(percentMatches, isEmpty);
      expect(underscoreMatches, isEmpty);
    });

    test('handles >1000 IDs in getWordDetailsByIds via chunking without SQLite error', () async {
      final ids = List<String>.generate(
        1100,
        (i) => i == 0 ? 'word_001' : 'missing_word_$i',
      );
      final details = await vocabRepo.getWordDetailsByIds(ids);
      expect(details.length, 1);
      expect(details.first.id, 'word_001');
    });

    test('saveQuizResult supports rapid calls at identical timestamp via UUID PKs', () async {
      final sameMoment = DateTime(2026, 12, 16, 10, 0, 0);
      await quizRepo.saveQuizResult(
        quizType: QuizType.meaning,
        score: 5,
        totalQuestions: 5,
        wordOutcomes: {'word_001': true},
        dailyGoal: 5,
        completedAt: sameMoment,
      );
      await quizRepo.saveQuizResult(
        quizType: QuizType.meaning,
        score: 4,
        totalQuestions: 5,
        wordOutcomes: {'word_002': true},
        dailyGoal: 5,
        completedAt: sameMoment,
      );
      final recent = await quizRepo.getRecentResults();
      expect(recent.length, 2);
    });
  });

  group('Database migration v1 -> v2 (Scenario 7)', () {
    test('upgrades a v1 database to v2 while preserving bookmarks and user progress', () async {
      final tempDir = Directory.systemTemp.createTempSync('elara_mig_test_');
      final dbFile = File('${tempDir.path}/elara_v1.sqlite');

      // 1. Create a realistic v1 SQLite database manually.
      final rawDb = raw_sqlite.sqlite3.open(dbFile.path);
      rawDb.execute('PRAGMA user_version = 1;');
      rawDb.execute('''
        CREATE TABLE categories (
          id TEXT NOT NULL PRIMARY KEY,
          name TEXT NOT NULL,
          description TEXT NOT NULL,
          sort_order INTEGER NOT NULL DEFAULT 0,
          updated_at INTEGER NOT NULL DEFAULT (strftime('%s', 'now')),
          deleted_at INTEGER
        );
        CREATE TABLE words (
          id TEXT NOT NULL PRIMARY KEY,
          word TEXT NOT NULL,
          pronunciation TEXT NOT NULL,
          phonetic TEXT NOT NULL,
          part_of_speech TEXT NOT NULL,
          definition TEXT NOT NULL,
          usage TEXT NOT NULL,
          difficulty TEXT NOT NULL,
          category_id TEXT NOT NULL REFERENCES categories(id),
          created_at INTEGER NOT NULL DEFAULT (strftime('%s', 'now')),
          updated_at INTEGER NOT NULL DEFAULT (strftime('%s', 'now')),
          published INTEGER NOT NULL DEFAULT 1
        );
        CREATE TABLE synonyms (
          id TEXT NOT NULL PRIMARY KEY,
          word_id TEXT NOT NULL REFERENCES words(id) ON DELETE CASCADE,
          synonym TEXT NOT NULL
        );
        CREATE TABLE antonyms (
          id TEXT NOT NULL PRIMARY KEY,
          word_id TEXT NOT NULL REFERENCES words(id) ON DELETE CASCADE,
          antonym TEXT NOT NULL
        );
        CREATE TABLE examples (
          id TEXT NOT NULL PRIMARY KEY,
          word_id TEXT NOT NULL REFERENCES words(id) ON DELETE CASCADE,
          sentence TEXT NOT NULL,
          explanation TEXT NOT NULL DEFAULT ''
        );
        CREATE TABLE phrases (
          id TEXT NOT NULL PRIMARY KEY,
          word_id TEXT NOT NULL REFERENCES words(id) ON DELETE CASCADE,
          phrase TEXT NOT NULL,
          meaning TEXT NOT NULL DEFAULT '',
          example TEXT NOT NULL DEFAULT ''
        );
        CREATE TABLE daily_lessons (
          id TEXT NOT NULL PRIMARY KEY,
          date TEXT NOT NULL,
          word_id TEXT NOT NULL REFERENCES words(id) ON DELETE CASCADE,
          difficulty TEXT NOT NULL,
          position INTEGER NOT NULL,
          completed INTEGER NOT NULL DEFAULT 0,
          completed_at INTEGER
        );
        CREATE TABLE user_progress (
          id TEXT NOT NULL PRIMARY KEY,
          word_id TEXT NOT NULL UNIQUE REFERENCES words(id) ON DELETE CASCADE,
          status TEXT NOT NULL DEFAULT 'new',
          review_count INTEGER NOT NULL DEFAULT 0,
          correct_count INTEGER NOT NULL DEFAULT 0,
          incorrect_count INTEGER NOT NULL DEFAULT 0,
          last_reviewed_at INTEGER,
          next_review_at INTEGER
        );
        CREATE TABLE bookmarks (
          id TEXT NOT NULL PRIMARY KEY,
          word_id TEXT NOT NULL UNIQUE REFERENCES words(id) ON DELETE CASCADE,
          created_at INTEGER NOT NULL DEFAULT (strftime('%s', 'now'))
        );
        CREATE TABLE quiz_results (
          id TEXT NOT NULL PRIMARY KEY,
          quiz_type TEXT NOT NULL,
          score INTEGER NOT NULL,
          total_questions INTEGER NOT NULL,
          completed_at INTEGER NOT NULL DEFAULT (strftime('%s', 'now'))
        );
        CREATE TABLE app_metadata (
          id INTEGER NOT NULL PRIMARY KEY DEFAULT 1,
          content_version INTEGER NOT NULL DEFAULT 1,
          last_sync_at INTEGER,
          schema_version INTEGER NOT NULL DEFAULT 1
        );
      ''');

      rawDb.execute('''
        INSERT INTO categories (id, name, description, sort_order)
        VALUES ('cat_personality', 'Personality', 'Character words', 1);
        INSERT INTO words (id, word, pronunciation, phonetic, part_of_speech, definition, usage, difficulty, category_id)
        VALUES ('word_011', 'Resilient', 'ri-ZIL-yuhnt', '/rɪˈzɪliənt/', 'Adjective', 'Able to recover quickly.', 'For setbacks.', 'intermediate', 'cat_personality');
        INSERT INTO user_progress (id, word_id, status, review_count, correct_count, incorrect_count)
        VALUES ('up_word_011', 'word_011', 'learned', 3, 3, 0);
        INSERT INTO bookmarks (id, word_id)
        VALUES ('bm_word_011', 'word_011');
        INSERT INTO app_metadata (id, content_version, schema_version)
        VALUES (1, 1, 1);
      ''');
      rawDb.dispose();

      // 2. Open with Drift AppDatabase (schemaVersion == 2) to trigger v1 -> v2 migration.
      final migratedDb = AppDatabase.forTesting(NativeDatabase(dbFile));
      try {
        final vocabRepo = DriftVocabularyRepository(migratedDb);
        final detail = await vocabRepo.getWordDetail('word_011');
        expect(detail, isNotNull);
        expect(detail!.word, 'Resilient');
        expect(detail.isBookmarked, isTrue);
        expect(detail.progress?.status, LearningStatus.learned);
        expect(detail.progress?.reviewCount, 3);
        expect(detail.progress?.easeFactor, 2.5);

        // Verify new v2 daily_activity table exists and works.
        final activities = await migratedDb.select(migratedDb.dailyActivity).get();
        expect(activities, isEmpty);

        final meta = await migratedDb.select(migratedDb.appMetadata).getSingle();
        expect(meta.schemaVersion, 2);
      } finally {
        await migratedDb.close();
        tempDir.deleteSync(recursive: true);
      }
    });
  });
}
