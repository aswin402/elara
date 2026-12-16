import 'package:drift/drift.dart';

import '../../../app/constants/app_constants.dart';
import '../../../core/database/app_database.dart';
import '../../../shared/models/vocabulary_models.dart';
import '../domain/vocabulary_repository.dart';

/// Escapes SQLite `LIKE` wildcards (`\`, `%`, `_`) for use with `ESCAPE '\'`.
String escapeSqlLikePattern(String raw) {
  return raw
      .replaceAll(r'\', r'\\')
      .replaceAll('%', r'\%')
      .replaceAll('_', r'\_');
}

/// Offline-first Drift implementation reading directly from local SQLite.
class DriftVocabularyRepository implements VocabularyRepository {
  DriftVocabularyRepository(this._db);

  final AppDatabase _db;

  static const String _fallbackCategoryName = 'General';

  @override
  Future<List<CategoryModel>> getCategories() async {
    final cats = await (_db.select(_db.categories)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .get();
    if (cats.isEmpty) return const [];

    // Aggregate counts in SQL instead of loading all full Word rows into Dart.
    final countExp = _db.words.id.count();
    final countQuery = _db.selectOnly(_db.words)
      ..addColumns([_db.words.categoryId, countExp])
      ..where(_db.words.published.equals(true) & _db.words.deletedAt.isNull())
      ..groupBy([_db.words.categoryId]);

    final countRows = await countQuery.get();
    final countByCat = <String, int>{
      for (final row in countRows)
        row.read(_db.words.categoryId)!: row.read(countExp) ?? 0,
    };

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
  Future<WordDetailModel?> getWordDetail(
    String wordId, {
    bool includeUnpublished = false,
  }) async {
    final details = await getWordDetailsByIds(
      [wordId],
      includeUnpublished: includeUnpublished,
    );
    return details.isEmpty ? null : details.first;
  }

  @override
  Future<List<WordDetailModel>> getWordDetailsByIds(
    List<String> wordIds, {
    bool includeUnpublished = false,
  }) async {
    if (wordIds.isEmpty) return const [];

    // Deduplicate while keeping order, then chunk to stay strictly below
    // SQLite's SQLITE_MAX_VARIABLE_NUMBER (999 on older Android builds).
    final uniqueIds = <String>[];
    final seenIds = <String>{};
    for (final id in wordIds) {
      if (seenIds.add(id)) uniqueIds.add(id);
    }

    final wordRows = <Word>[];
    for (final chunk in _chunked(uniqueIds)) {
      final rows = await (_db.select(_db.words)
            ..where((t) {
              Expression<bool> pred = t.id.isIn(chunk);
              if (!includeUnpublished) {
                pred = pred & t.published.equals(true) & t.deletedAt.isNull();
              }
              return pred;
            }))
          .get();
      wordRows.addAll(rows);
    }
    if (wordRows.isEmpty) return const [];

    final catIds = wordRows.map((w) => w.categoryId).toSet().toList();
    final catMap = <String, Category>{};
    for (final chunk in _chunked(catIds)) {
      final cats = await (_db.select(_db.categories)
            ..where((t) => t.id.isIn(chunk)))
          .get();
      for (final c in cats) {
        catMap[c.id] = c;
      }
    }

    // Filter out words belonging to soft-deleted categories when unpublished
    // entries are excluded.
    final visibleWords = includeUnpublished
        ? wordRows
        : wordRows
            .where((w) => catMap[w.categoryId]?.deletedAt == null)
            .toList();
    if (visibleWords.isEmpty) return const [];

    final foundIds = visibleWords.map((w) => w.id).toList();
    final synMap = <String, List<String>>{};
    final antMap = <String, List<String>>{};
    final exMap = <String, List<WordExampleModel>>{};
    final phMap = <String, List<WordPhraseModel>>{};
    final bookmarkSet = <String>{};
    final progressMap = <String, WordProgressModel>{};

    for (final chunk in _chunked(foundIds)) {
      final results = await Future.wait([
        (_db.select(_db.synonyms)
              ..where((t) => t.wordId.isIn(chunk))
              ..orderBy([(t) => OrderingTerm.asc(t.id)]))
            .get(),
        (_db.select(_db.antonyms)
              ..where((t) => t.wordId.isIn(chunk))
              ..orderBy([(t) => OrderingTerm.asc(t.id)]))
            .get(),
        (_db.select(_db.examples)
              ..where((t) => t.wordId.isIn(chunk))
              ..orderBy([(t) => OrderingTerm.asc(t.id)]))
            .get(),
        (_db.select(_db.phrases)
              ..where((t) => t.wordId.isIn(chunk))
              ..orderBy([(t) => OrderingTerm.asc(t.id)]))
            .get(),
        (_db.select(_db.bookmarks)..where((t) => t.wordId.isIn(chunk))).get(),
        (_db.select(_db.userProgressTable)..where((t) => t.wordId.isIn(chunk)))
            .get(),
      ]);

      for (final s in results[0] as List<Synonym>) {
        (synMap[s.wordId] ??= []).add(s.synonym);
      }
      for (final a in results[1] as List<Antonym>) {
        (antMap[a.wordId] ??= []).add(a.antonym);
      }
      for (final e in results[2] as List<Example>) {
        (exMap[e.wordId] ??= []).add(
          WordExampleModel(
            id: e.id,
            sentence: e.sentence,
            explanation: e.explanation,
          ),
        );
      }
      for (final p in results[3] as List<Phrase>) {
        (phMap[p.wordId] ??= []).add(
          WordPhraseModel(
            id: p.id,
            phrase: p.phrase,
            meaning: p.meaning,
            example: p.example,
          ),
        );
      }
      for (final b in results[4] as List<Bookmark>) {
        bookmarkSet.add(b.wordId);
      }
      for (final pr in results[5] as List<UserProgressTableData>) {
        progressMap[pr.wordId] = WordProgressModel(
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
        );
      }
    }

    final byId = <String, WordDetailModel>{};
    for (final w in visibleWords) {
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
        categoryName: catMap[w.categoryId]?.name ?? _fallbackCategoryName,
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

    final joined = _db.select(_db.words).join([
      innerJoin(
        _db.categories,
        _db.categories.id.equalsExp(_db.words.categoryId) &
            _db.categories.deletedAt.isNull(),
      ),
      leftOuterJoin(
        _db.bookmarks,
        _db.bookmarks.wordId.equalsExp(_db.words.id),
      ),
      leftOuterJoin(
        _db.userProgressTable,
        _db.userProgressTable.wordId.equalsExp(_db.words.id),
      ),
    ]);

    Expression<bool> predicate =
        _db.words.published.equals(true) & _db.words.deletedAt.isNull();
    if (categoryId != null && categoryId.isNotEmpty) {
      predicate = predicate & _db.words.categoryId.equals(categoryId);
    }
    if (difficulty != null) {
      predicate = predicate & _db.words.difficulty.equals(difficulty.dbValue);
    }
    if (trimmed.isNotEmpty) {
      final escaped = escapeSqlLikePattern(trimmed);
      final pattern = '%$escaped%';
      predicate = predicate &
          (_db.words.word.lower().like(pattern, escapeChar: r'\') |
              _db.words.definition.lower().like(pattern, escapeChar: r'\'));
    }
    if (letter.isNotEmpty) {
      final escapedLetter = escapeSqlLikePattern(letter);
      predicate = predicate &
          _db.words.word.lower().like('$escapedLetter%', escapeChar: r'\');
    }

    joined
      ..where(predicate)
      ..orderBy([OrderingTerm.asc(_db.words.word.lower())])
      ..limit(limit, offset: offset);

    final rows = await joined.get();
    return rows.map((row) {
      final w = row.readTable(_db.words);
      final c = row.readTable(_db.categories);
      final b = row.readTableOrNull(_db.bookmarks);
      final p = row.readTableOrNull(_db.userProgressTable);
      return WordSummaryModel(
        id: w.id,
        word: w.word,
        phonetic: w.phonetic,
        partOfSpeech: w.partOfSpeech,
        definition: w.definition,
        difficulty: DifficultyLevel.fromString(w.difficulty),
        categoryId: w.categoryId,
        categoryName: c.name,
        isBookmarked: b != null,
        status: p == null
            ? LearningStatus.newWord
            : LearningStatus.fromString(p.status),
      );
    }).toList();
  }

  @override
  Future<List<WordDetailModel>> getAllPublishedWordDetails() async {
    final joined = _db.selectOnly(_db.words).join([
      innerJoin(
        _db.categories,
        _db.categories.id.equalsExp(_db.words.categoryId) &
            _db.categories.deletedAt.isNull(),
      ),
    ])
      ..addColumns([_db.words.id])
      ..where(_db.words.published.equals(true) & _db.words.deletedAt.isNull())
      ..orderBy([OrderingTerm.asc(_db.words.word.lower())]);

    final rows = await joined.get();
    final ids = [for (final r in rows) r.read(_db.words.id)!];
    return getWordDetailsByIds(ids);
  }

  @override
  Future<int> countPublishedWords() async {
    final countExp = _db.words.id.count();
    final joined = _db.selectOnly(_db.words).join([
      innerJoin(
        _db.categories,
        _db.categories.id.equalsExp(_db.words.categoryId) &
            _db.categories.deletedAt.isNull(),
      ),
    ])
      ..addColumns([countExp])
      ..where(_db.words.published.equals(true) & _db.words.deletedAt.isNull());
    final row = await joined.getSingle();
    return row.read(countExp) ?? 0;
  }

  Iterable<List<String>> _chunked(List<String> ids) sync* {
    const size = AppConstants.sqlInClauseChunkSize;
    for (var i = 0; i < ids.length; i += size) {
      yield ids.sublist(i, (i + size).clamp(0, ids.length));
    }
  }
}
