import '../../../shared/models/vocabulary_models.dart';

abstract interface class VocabularyRepository {
  Future<List<CategoryModel>> getCategories();

  Future<WordDetailModel?> getWordDetail(
    String wordId, {
    bool includeUnpublished = false,
  });

  Future<List<WordDetailModel>> getWordDetailsByIds(
    List<String> wordIds, {
    bool includeUnpublished = false,
  });

  Future<List<WordSummaryModel>> searchWords({
    String? query,
    String? categoryId,
    DifficultyLevel? difficulty,
    String? startsWithLetter,
    int limit = 30,
    int offset = 0,
  });

  Future<List<WordDetailModel>> getAllPublishedWordDetails();

  Future<int> countPublishedWords();
}
