import 'dart:io';

import 'package:drift/native.dart';
import 'package:elara/core/database/app_database.dart';
import 'package:elara/core/database/database_seeder.dart';
import 'package:elara/core/errors/app_exception.dart';
import 'package:elara/core/network/api_client.dart';
import 'package:elara/core/network/network_info.dart';
import 'package:elara/core/sync/sync_service.dart';
import 'package:elara/features/bookmarks/data/drift_bookmark_repository.dart';
import 'package:elara/features/learning/data/drift_daily_learning_repository.dart';
import 'package:elara/features/revision/data/drift_revision_repository.dart';
import 'package:elara/features/revision/domain/spaced_repetition_engine.dart';
import 'package:elara/features/vocabulary/data/drift_vocabulary_repository.dart';
import 'package:elara/shared/models/sync_models.dart';
import 'package:elara/shared/models/vocabulary_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRemoteClient extends Mock implements RemoteContentClient {}

class _MockNetworkInfo extends Mock implements NetworkInfo {}

void main() {
  late String seedJson;

  setUpAll(() {
    seedJson = File('assets/data/seed_vocabulary.json').readAsStringSync();
  });

  group('Incremental content synchronization (Scenarios 2, 4, 5, 6, 8, 9)', () {
    late AppDatabase db;
    late DriftVocabularyRepository vocabRepo;
    late DriftBookmarkRepository bookmarkRepo;
    late DriftDailyLearningRepository learningRepo;
    late DriftRevisionRepository revisionRepo;
    late _MockRemoteClient remote;
    late _MockNetworkInfo network;
    late SyncService syncService;

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      await DatabaseSeeder(db).seedFromJsonString(seedJson);
      vocabRepo = DriftVocabularyRepository(db);
      bookmarkRepo = DriftBookmarkRepository(db, vocabRepo);
      learningRepo = DriftDailyLearningRepository(db, vocabRepo);
      revisionRepo = DriftRevisionRepository(db, vocabRepo);
      remote = _MockRemoteClient();
      network = _MockNetworkInfo();

      when(() => remote.isConfigured).thenReturn(true);
      when(() => network.isConnected).thenAnswer((_) async => true);

      syncService = SyncService(
        db: db,
        remoteClient: remote,
        networkInfo: network,
        clock: () => DateTime(2026, 12, 16, 12, 0),
      );
    });

    tearDown(() async {
      await db.close();
    });

    test('Scenario 2: first sync adds new words and advances content_version', () async {
      when(() => remote.fetchContentMetadata()).thenAnswer(
        (_) async => RemoteContentMetadata(
          contentVersion: 2,
          updatedAt: DateTime(2026, 12, 16, 10, 0),
        ),
      );
      when(() => remote.fetchCategories(updatedSince: any(named: 'updatedSince')))
          .thenAnswer((_) async => const []);
      when(() => remote.fetchWords(updatedSince: any(named: 'updatedSince')))
          .thenAnswer(
        (_) async => [
          const RemoteWordDto(
            id: 'word_061',
            word: 'Sanguine',
            pronunciation: 'SANG-gwin',
            phonetic: '/ˈsæŋɡwɪn/',
            partOfSpeech: 'Adjective',
            definition: 'Calmly optimistic even in a challenging situation.',
            usage: 'Used in thoughtful prose for steady optimism.',
            difficulty: 'advanced',
            categoryId: 'cat_personality',
            synonyms: ['Optimistic', 'Hopeful'],
            antonyms: ['Pessimistic'],
            examples: [
              RemoteExampleDto(
                id: 'word_061_ex_0',
                sentence: 'She stayed sanguine despite the tight schedule.',
              ),
            ],
          ),
        ],
      );

      final result = await syncService.syncContent();
      expect(result.status, SyncStatus.updated);
      expect(result.wordsUpserted, 1);
      expect(result.contentVersion, 2);

      final added = await vocabRepo.getWordDetail('word_061');
      expect(added, isNotNull);
      expect(added!.word, 'Sanguine');
      expect(await vocabRepo.countPublishedWords(), 61);
    });

    test('Scenario 4: interrupted download leaves local database and version intact', () async {
      when(() => remote.fetchContentMetadata()).thenAnswer(
        (_) async => RemoteContentMetadata(
          contentVersion: 3,
          updatedAt: DateTime(2026, 12, 16, 10, 0),
        ),
      );
      when(() => remote.fetchCategories(updatedSince: any(named: 'updatedSince')))
          .thenAnswer((_) async => const []);
      when(() => remote.fetchWords(updatedSince: any(named: 'updatedSince')))
          .thenThrow(const NetworkException('Connection reset mid-transfer'));

      final result = await syncService.syncContent();
      expect(result.status, SyncStatus.error);
      expect(result.contentVersion, 1);
      expect(await vocabRepo.countPublishedWords(), 60);

      final meta = await syncService.getMetadata();
      expect(meta?.contentVersion, 1);
    });

    test('Scenario 5: duplicate IDs in remote payload are rejected without partial writes', () async {
      when(() => remote.fetchContentMetadata()).thenAnswer(
        (_) async => RemoteContentMetadata(
          contentVersion: 2,
          updatedAt: DateTime(2026, 12, 16, 10, 0),
        ),
      );
      when(() => remote.fetchCategories(updatedSince: any(named: 'updatedSince')))
          .thenAnswer((_) async => const []);
      when(() => remote.fetchWords(updatedSince: any(named: 'updatedSince')))
          .thenAnswer(
        (_) async => const [
          RemoteWordDto(
            id: 'word_dup',
            word: 'Alpha',
            definition: 'First definition.',
            categoryId: 'cat_everyday',
          ),
          RemoteWordDto(
            id: 'word_dup',
            word: 'Alpha Duplicate',
            definition: 'Second definition.',
            categoryId: 'cat_everyday',
          ),
        ],
      );

      final result = await syncService.syncContent();
      expect(result.status, SyncStatus.error);
      expect(await vocabRepo.getWordDetail('word_dup'), isNull);
      expect(await vocabRepo.countPublishedWords(), 60);
    });

    test('Scenarios 6, 8, 9: updating an existing word preserves bookmarks and learning progress', () async {
      // User bookmarks and learns & reviews word_011 (Resilient).
      await bookmarkRepo.toggleBookmark('word_011');
      await learningRepo.markWordLearned(
        wordId: 'word_011',
        dailyGoal: 5,
        now: DateTime(2026, 12, 14, 9, 0),
      );
      await revisionRepo.recordReview(
        wordId: 'word_011',
        rating: ReviewConfidence.easy,
        now: DateTime(2026, 12, 15, 9, 0),
      );

      final before = await vocabRepo.getWordDetail('word_011');
      expect(before!.isBookmarked, isTrue);
      expect(before.progress!.reviewCount, 1);
      expect(before.progress!.correctCount, 1);

      // Remote pushes an updated definition, synonyms, and examples for word_011.
      when(() => remote.fetchContentMetadata()).thenAnswer(
        (_) async => RemoteContentMetadata(
          contentVersion: 2,
          updatedAt: DateTime(2026, 12, 16, 10, 0),
        ),
      );
      when(() => remote.fetchCategories(updatedSince: any(named: 'updatedSince')))
          .thenAnswer((_) async => const []);
      when(() => remote.fetchWords(updatedSince: any(named: 'updatedSince')))
          .thenAnswer(
        (_) async => const [
          RemoteWordDto(
            id: 'word_011',
            word: 'Resilient',
            pronunciation: 'ri-ZIL-yuhnt',
            phonetic: '/rɪˈzɪliənt/',
            partOfSpeech: 'Adjective',
            definition: 'Updated editorial definition: able to bounce back calmly.',
            usage: 'Updated usage note.',
            difficulty: 'intermediate',
            categoryId: 'cat_personality',
            synonyms: ['Strong', 'Adaptable', 'Buoyant'],
            antonyms: ['Fragile'],
            examples: [
              RemoteExampleDto(
                id: 'word_011_ex_new',
                sentence: 'A resilient reader returns each morning.',
              ),
            ],
          ),
        ],
      );

      final result = await syncService.syncContent();
      expect(result.status, SyncStatus.updated);
      expect(await vocabRepo.countPublishedWords(), 60); // No duplicates!

      final after = await vocabRepo.getWordDetail('word_011');
      expect(
        after!.definition,
        'Updated editorial definition: able to bounce back calmly.',
      );
      expect(after.synonyms, contains('Buoyant'));
      // Bookmark and user progress strictly preserved!
      expect(after.isBookmarked, isTrue);
      expect(after.progress!.reviewCount, 1);
      expect(after.progress!.correctCount, 1);
      expect(after.progress!.status, LearningStatus.learned);
    });

    test('soft-deleted remote word is hidden from catalog without deleting user records', () async {
      await bookmarkRepo.toggleBookmark('word_003');

      when(() => remote.fetchContentMetadata()).thenAnswer(
        (_) async => RemoteContentMetadata(
          contentVersion: 2,
          updatedAt: DateTime(2026, 12, 16, 10, 0),
        ),
      );
      when(() => remote.fetchCategories(updatedSince: any(named: 'updatedSince')))
          .thenAnswer((_) async => const []);
      when(() => remote.fetchWords(updatedSince: any(named: 'updatedSince')))
          .thenAnswer(
        (_) async => [
          RemoteWordDto(
            id: 'word_003',
            word: 'Cozy',
            definition: 'Warm and comfortable.',
            categoryId: 'cat_everyday',
            published: false,
            deletedAt: DateTime(2026, 12, 16, 9, 0),
          ),
        ],
      );

      final result = await syncService.syncContent();
      expect(result.status, SyncStatus.updated);
      expect(result.wordsUnpublished, 1);
      expect(await vocabRepo.countPublishedWords(), 59);
      // Underlying bookmark record is preserved for restoration, while active
      // user-facing counts/lists hide the retracted word.
      expect(await bookmarkRepo.isBookmarked('word_003'), isTrue);
      expect(await bookmarkRepo.countBookmarks(), 0);
      expect(await bookmarkRepo.getBookmarkedWords(), isEmpty);
    });

    test('normalizes mixed-case difficulty and stores server watermark on sync', () async {
      final serverTime = DateTime.utc(2026, 12, 16, 10, 30);
      when(() => remote.fetchContentMetadata()).thenAnswer(
        (_) async => RemoteContentMetadata(
          contentVersion: 2,
          updatedAt: serverTime,
        ),
      );
      when(() => remote.fetchCategories(updatedSince: any(named: 'updatedSince')))
          .thenAnswer((_) async => const []);
      when(() => remote.fetchWords(updatedSince: any(named: 'updatedSince')))
          .thenAnswer(
        (_) async => [
          RemoteWordDto(
            id: 'word_062',
            word: 'Candor',
            definition: 'Open, honest, and straightforward expression.',
            difficulty: 'Advanced', // Mixed-case input
            categoryId: 'cat_communication',
            updatedAt: serverTime,
          ),
        ],
      );

      final result = await syncService.syncContent();
      expect(result.status, SyncStatus.updated);
      expect(result.syncedAt, serverTime);

      final advancedResults = await vocabRepo.searchWords(
        query: 'Candor',
        difficulty: DifficultyLevel.advanced,
      );
      expect(advancedResults.length, 1);
    });

    test('guards concurrent syncContent calls synchronously and records upToDate check time', () async {
      when(() => remote.fetchContentMetadata()).thenAnswer((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 50));
        return RemoteContentMetadata(
          contentVersion: 1,
          updatedAt: DateTime.utc(2026, 12, 16, 8, 0),
        );
      });

      final firstFuture = syncService.syncContent();
      final secondResult = await syncService.syncContent();
      final firstResult = await firstFuture;

      expect(secondResult.status, SyncStatus.syncing);
      expect(firstResult.status, SyncStatus.upToDate);

      final meta = await syncService.getMetadata();
      expect(meta?.lastSyncAt, isNotNull);
    });
  });
}
