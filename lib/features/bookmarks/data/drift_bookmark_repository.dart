import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../shared/models/vocabulary_models.dart';
import '../../vocabulary/data/drift_vocabulary_repository.dart';
import '../../vocabulary/domain/vocabulary_repository.dart';
import '../domain/bookmark_repository.dart';

class DriftBookmarkRepository implements BookmarkRepository {
  DriftBookmarkRepository(this._db, this._vocabularyRepo);

  final AppDatabase _db;
  final VocabularyRepository _vocabularyRepo;

  @override
  Future<List<WordSummaryModel>> getBookmarkedWords({String? query}) async {
    final trimmed = query?.trim().toLowerCase() ?? '';

    // Single SQL JOIN query instead of hydrating all 7 detail tables into Dart
    // only to discard synonyms/antonyms/examples/phrases.
    final joined = _db.select(_db.bookmarks).join([
      innerJoin(
        _db.words,
        _db.words.id.equalsExp(_db.bookmarks.wordId) &
            _db.words.published.equals(true) &
            _db.words.deletedAt.isNull(),
      ),
      innerJoin(
        _db.categories,
        _db.categories.id.equalsExp(_db.words.categoryId) &
            _db.categories.deletedAt.isNull(),
      ),
      leftOuterJoin(
        _db.userProgressTable,
        _db.userProgressTable.wordId.equalsExp(_db.words.id),
      ),
    ]);

    if (trimmed.isNotEmpty) {
      final escaped = escapeSqlLikePattern(trimmed);
      final pattern = '%$escaped%';
      joined.where(
        _db.words.word.lower().like(pattern, escapeChar: r'\') |
            _db.words.definition.lower().like(pattern, escapeChar: r'\') |
            _db.categories.name.lower().like(pattern, escapeChar: r'\'),
      );
    }

    joined.orderBy([OrderingTerm.desc(_db.bookmarks.createdAt)]);

    final rows = await joined.get();
    return rows.map((row) {
      final w = row.readTable(_db.words);
      final c = row.readTable(_db.categories);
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
        isBookmarked: true,
        status: p == null
            ? LearningStatus.newWord
            : LearningStatus.fromString(p.status),
      );
    }).toList();
  }

  @override
  Future<List<WordDetailModel>> getBookmarkedWordDetails() async {
    final joined = _db.selectOnly(_db.bookmarks).join([
      innerJoin(
        _db.words,
        _db.words.id.equalsExp(_db.bookmarks.wordId) &
            _db.words.published.equals(true) &
            _db.words.deletedAt.isNull(),
      ),
      innerJoin(
        _db.categories,
        _db.categories.id.equalsExp(_db.words.categoryId) &
            _db.categories.deletedAt.isNull(),
      ),
    ])
      ..addColumns([_db.bookmarks.wordId])
      ..orderBy([OrderingTerm.desc(_db.bookmarks.createdAt)]);

    final rows = await joined.get();
    final ids = [for (final r in rows) r.read(_db.bookmarks.wordId)!];
    if (ids.isEmpty) return const [];
    return _vocabularyRepo.getWordDetailsByIds(ids);
  }

  @override
  Future<bool> isBookmarked(String wordId) async {
    final row = await (_db.select(_db.bookmarks)
          ..where((t) => t.wordId.equals(wordId)))
        .getSingleOrNull();
    return row != null;
  }

  @override
  Future<bool> toggleBookmark(String wordId) async {
    return _db.transaction(() async {
      final existing = await (_db.select(_db.bookmarks)
            ..where((t) => t.wordId.equals(wordId)))
          .getSingleOrNull();
      if (existing != null) {
        await (_db.delete(_db.bookmarks)
              ..where((t) => t.id.equals(existing.id)))
            .go();
        return false;
      }

      await _db.into(_db.bookmarks).insertOnConflictUpdate(
            BookmarksCompanion.insert(
              id: 'bm_$wordId',
              wordId: wordId,
              createdAt: Value(DateTime.now()),
            ),
          );
      return true;
    });
  }

  @override
  Future<int> countBookmarks() async {
    final countExp = _db.bookmarks.id.count();
    final joined = _db.selectOnly(_db.bookmarks).join([
      innerJoin(
        _db.words,
        _db.words.id.equalsExp(_db.bookmarks.wordId) &
            _db.words.published.equals(true) &
            _db.words.deletedAt.isNull(),
      ),
      innerJoin(
        _db.categories,
        _db.categories.id.equalsExp(_db.words.categoryId) &
            _db.categories.deletedAt.isNull(),
      ),
    ])
      ..addColumns([countExp]);
    final row = await joined.getSingle();
    return row.read(countExp) ?? 0;
  }
}
