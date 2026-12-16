import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../shared/models/vocabulary_models.dart';
import '../../vocabulary/domain/vocabulary_repository.dart';
import '../domain/bookmark_repository.dart';

class DriftBookmarkRepository implements BookmarkRepository {
  DriftBookmarkRepository(this._db, this._vocabularyRepo);

  final AppDatabase _db;
  final VocabularyRepository _vocabularyRepo;

  @override
  Future<List<WordSummaryModel>> getBookmarkedWords({String? query}) async {
    final bookmarks = await (_db.select(_db.bookmarks)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .get();
    if (bookmarks.isEmpty) return const [];

    final wordIds = bookmarks.map((b) => b.wordId).toList();
    final details = await _vocabularyRepo.getWordDetailsByIds(wordIds);

    final trimmed = query?.trim().toLowerCase() ?? '';
    return details
        .where((d) {
          if (trimmed.isEmpty) return true;
          return d.word.toLowerCase().contains(trimmed) ||
              d.definition.toLowerCase().contains(trimmed) ||
              d.categoryName.toLowerCase().contains(trimmed);
        })
        .map(
          (d) => WordSummaryModel(
            id: d.id,
            word: d.word,
            phonetic: d.phonetic,
            partOfSpeech: d.partOfSpeech,
            definition: d.definition,
            difficulty: d.difficulty,
            categoryId: d.categoryId,
            categoryName: d.categoryName,
            isBookmarked: true,
            status: d.progress?.status ?? LearningStatus.newWord,
          ),
        )
        .toList();
  }

  @override
  Future<List<WordDetailModel>> getBookmarkedWordDetails() async {
    final bookmarks = await (_db.select(_db.bookmarks)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .get();
    if (bookmarks.isEmpty) return const [];
    return _vocabularyRepo.getWordDetailsByIds(
      bookmarks.map((b) => b.wordId).toList(),
    );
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
    final existing = await (_db.select(_db.bookmarks)
          ..where((t) => t.wordId.equals(wordId)))
        .getSingleOrNull();
    if (existing != null) {
      await (_db.delete(_db.bookmarks)..where((t) => t.id.equals(existing.id)))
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
  }

  @override
  Future<int> countBookmarks() async {
    final countExp = _db.bookmarks.id.count();
    final q = _db.selectOnly(_db.bookmarks)..addColumns([countExp]);
    final row = await q.getSingle();
    return row.read(countExp) ?? 0;
  }
}
