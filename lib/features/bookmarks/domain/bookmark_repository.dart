import '../../../shared/models/vocabulary_models.dart';

abstract interface class BookmarkRepository {
  Future<List<WordSummaryModel>> getBookmarkedWords({String? query});

  Future<List<WordDetailModel>> getBookmarkedWordDetails();

  Future<bool> isBookmarked(String wordId);

  /// Toggles bookmark state offline and returns true if now bookmarked.
  Future<bool> toggleBookmark(String wordId);

  Future<int> countBookmarks();
}
