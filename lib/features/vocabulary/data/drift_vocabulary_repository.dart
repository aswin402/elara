import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../shared/models/vocabulary_models.dart';
import '../domain/vocabulary_repository.dart';

/// Offline-first Drift implementation reading directly from local SQLite.
class DriftVocabularyRepository implements VocabularyRepository {
  DriftVocabularyRepository(this._db);

  final AppDatabase _db;

  @override
  Future<List<CategoryModel>> getCategories() async {
    final cats = await (_db.select(_db.categories)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .get();

    final publishedWords = await (_db.select(_db.words)
          ..where((t) => t.published.equals(true) & t.deletedAt.isNull()))
        .get();

    final countByCat = <String, int>{};
    for (final w in publishedWords) {
      countByCat[w.categoryId] = (countByCat[w.categoryId] ?? 0) + 1;
    }

    return cats
        .map(
          (c) => CategoryModel(
            id: c.id,
            name: c.name,
            description: c.description,
            sortOrder: c.sortOrder,
            wordCount: countByCat[c.id] ?? 0,
          ),
        )
        .toList();
  }

  @override
  Future<WordDetailModel?> getWordDetail(String wordId) async {
    final details = await getWordDetailsByIds([wordId]);
    return details.isEmpty ? null : details.first;
  }

  @override
  Future<List<WordDetailModel>> getWordDetailsByIds(
    List<String> wordIds,
  ) async {
    if (wordIds.isEmpty) return const [];

    final wordRows = await (_db.select(_db.words)
          ..where((t) => t.id.isIn(wordIds)))
        .get();
    if (wordRows.isEmpty) return const [];

    final foundIds = wordRows.map((w) => w.id).toList();
    final catIds = wordRows.map((w) => w.categoryId).toSet().toList();

    final results = await Future.wait([
      (_db.select(_db.categories)..where((t) => t.id.isIn(catIds))).get(),
      (_db.select(_db.synonyms)..where((t) => t.wordId.isIn(foundIds))).get(),
      (_db.select(_db.antonyms)..where((t) => t.wordId.isIn(foundIds))).get(),
      (_db.select(_db.examples)..where((t) => t.wordId.isIn(foundIds))).get(),
      (_db.select(_db.phrases)..where((t) => t.wordId.isIn(foundIds))).get(),
      (_db.select(_db.bookmarks)..where((t) => t.wordId.isIn(foundIds))).get(),
      (_db.select(_db.userProgressTable)
            ..where((t) => t.wordId.isIn(foundIds)))
          .get(),
    ]);

    final catMap = {
      for (final c in results[0] as List<Category>) c.id: c.name,
    };

    final synMap = <String, List<String>>{};
    for (final s in results[1] as List<Synonym>) {
      (synMap[s.wordId] ??= []).add(s.synonym);
    }

    final antMap = <String, List<String>>{};
    for (final a in results[2] as List<Antonym>) {
      (antMap[a.wordId] ??= []).add(a.antonym);
    }

    final exMap = <String, List<WordExampleModel>>{};
    for (final e in results[3] as List<Example>) {
      (exMap[e.wordId] ??= []).add(
        WordExampleModel(
          id: e.id,
          sentence: e.sentence,
          explanation: e.explanation,
        ),
      );
    }

    final phMap = <String, List<WordPhraseModel>>{};
    for (final p in results[4] as List<Phrase>) {
      (phMap[p.wordId] ??= []).add(
        WordPhraseModel(
          id: p.id,
          phrase: p.phrase,
          meaning: p.meaning,
          example: p.example,
        ),
      );
    }

    final bookmarkSet =
        (results[5] as List<Bookmark>).map((b) => b.wordId).toSet();

    final progressMap = {
      for (final pr in results[6] as List<UserProgressTableData>)
        pr.wordId: WordProgressModel(
          wordId: pr.wordId,
          status: LearningStatus.fromString(pr.status),
          reviewCount: pr.reviewCount,
          correctCount: pr.correctCount,
          incorrectCount: pr.incorrectCount,
          confidence: pr.confidence,
          easeFactor: pr.easeFactor,
          intervalDays: pr.intervalDays,
          learnedAt: pr.learnedAt,
          lastReviewedAt: pr.lastReviewedAt,
          nextReviewAt: pr.nextReviewAt,
        ),
    };

    final byId = <String, WordDetailModel>{};
    for (final w in wordRows) {
      byId[w.id] = WordDetailModel(
        id: w.id,
        word: w.word,
        pronunciation: w.pronunciation,
        phonetic: w.phonetic,
        partOfSpeech: w.partOfSpeech,
        definition: w.definition,
        detailedMeaning: w.detailedMeaning,
        usage: w.usage,
        difficulty: DifficultyLevel.fromString(w.difficulty),
        categoryId: w.categoryId,
        categoryName: catMap[w.categoryId] ?? 'General',
        audioUrl: w.audioUrl,
        synonyms: synMap[w.id] ?? const [],
        antonyms: antMap[w.id] ?? const [],
        examples: exMap[w.id] ?? const [],
        phrases: phMap[w.id] ?? const [],
        isBookmarked: bookmarkSet.contains(w.id),
        progress: progressMap[w.id],
      );
    }

    // Preserve requested order.
    return [
      for (final id in wordIds)
        if (byId.containsKey(id)) byId[id]!,
    ];
  }

  @override
  Future<List<WordSummaryModel>> searchWords({
    String? query,
    String? categoryId,
    DifficultyLevel? difficulty,
    String? startsWithLetter,
    int limit = 30,
    int offset = 0,
  }) async {
    final trimmed = query?.trim().toLowerCase() ?? '';
    final letter = startsWithLetter?.trim().toLowerCase() ?? '';

    final selectQuery = _db.select(_db.words)
      ..where((t) {
        Expression<bool> predicate =
            t.published.equals(true) & t.deletedAt.isNull();
        if (categoryId != null && categoryId.isNotEmpty) {
          predicate = predicate & t.categoryId.equals(categoryId);
        }
        if (difficulty != null) {
          predicate = predicate & t.difficulty.equals(difficulty.dbValue);
        }
        if (trimmed.isNotEmpty) {
          final pattern = '%$trimmed%';
          predicate = predicate &
              (t.word.lower().like(pattern) |
                  t.definition.lower().like(pattern));
        }
        if (letter.isNotEmpty) {
          predicate = predicate & t.word.lower().like('$letter%');
        }
        return predicate;
      })
      ..orderBy([(t) => OrderingTerm.asc(t.word.lower())])
      ..limit(limit, offset: offset);

    final rows = await selectQuery.get();
    if (rows.isEmpty) return const [];

    final ids = rows.map((w) => w.id).toList();
    final catIds = rows.map((w) => w.categoryId).toSet().toList();

    final [cats, bookmarks, progresses] = await Future.wait([
      (_db.select(_db.categories)..where((t) => t.id.isIn(catIds))).get(),
      (_db.select(_db.bookmarks)..where((t) => t.wordId.isIn(ids))).get(),
      (_db.select(_db.userProgressTable)..where((t) => t.wordId.isIn(ids)))
          .get(),
    ]);

    final catMap = {
      for (final c in cats as List<Category>) c.id: c.name,
    };
    final bookmarkSet =
        (bookmarks as List<Bookmark>).map((b) => b.wordId).toSet();
    final statusMap = {
      for (final p in progresses as List<UserProgressTableData>)
        p.wordId: LearningStatus.fromString(p.status),
    };

    return rows
        .map(
          (w) => WordSummaryModel(
            id: w.id,
            word: w.word,
            phonetic: w.phonetic,
            partOfSpeech: w.partOfSpeech,
            definition: w.definition,
            difficulty: DifficultyLevel.fromString(w.difficulty),
            categoryId: w.categoryId,
            categoryName: catMap[w.categoryId] ?? 'General',
            isBookmarked: bookmarkSet.contains(w.id),
            status: statusMap[w.id] ?? LearningStatus.newWord,
          ),
        )
        .toList();
  }

  @override
  Future<List<WordDetailModel>> getAllPublishedWordDetails() async {
    final rows = await (_db.select(_db.words)
          ..where((t) => t.published.equals(true) & t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.word.lower())]))
        .get();
    return getWordDetailsByIds(rows.map((w) => w.id).toList());
  }

  @override
  Future<int> countPublishedWords() async {
    final countExp = _db.words.id.count();
    final q = _db.selectOnly(_db.words)
      ..addColumns([countExp])
      ..where(_db.words.published.equals(true) & _db.words.deletedAt.isNull());
    final row = await q.getSingle();
    return row.read(countExp) ?? 0;
  }
}
