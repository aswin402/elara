import 'package:drift/drift.dart';

import '../../app/constants/app_constants.dart';
import '../../shared/models/sync_models.dart';
import '../database/app_database.dart';
import '../errors/app_exception.dart';

/// Validates and transactionally applies incremental vocabulary updates
/// to the local SQLite database while preserving all user progress & bookmarks.
class ContentSyncApplier {
  ContentSyncApplier(this._db);

  final AppDatabase _db;

  Future<({int categoriesUpserted, int wordsUpserted, int wordsUnpublished})>
      applyIncrementalUpdate({
    required List<RemoteCategoryDto> categories,
    required List<RemoteWordDto> words,
    required int targetVersion,
    required DateTime syncedAt,
  }) async {
    _validateIncoming(categories: categories, words: words);

    var categoriesUpserted = 0;
    var wordsUpserted = 0;
    var wordsUnpublished = 0;

    await _db.transaction(() async {
      for (final category in categories) {
        await _db.into(_db.categories).insertOnConflictUpdate(
              CategoriesCompanion.insert(
                id: category.id.trim(),
                name: category.name.trim(),
                description: category.description.trim(),
                sortOrder: Value(category.sortOrder),
                updatedAt: Value(category.updatedAt ?? syncedAt),
                deletedAt: Value(category.deletedAt),
              ),
            );
        categoriesUpserted++;
      }

      final existingCategoryIds = (await _db.select(_db.categories).get())
          .map((c) => c.id)
          .toSet();

      for (final word in words) {
        final wordId = word.id.trim();
        final categoryId = word.categoryId.trim();
        if (!existingCategoryIds.contains(categoryId)) {
          throw ValidationException(
            'Incoming word "$wordId" references unknown category "$categoryId".',
          );
        }

        final isSoftDeleted = !word.published || word.deletedAt != null;

        // Upsert preserves the primary key so foreign keys from bookmarks and
        // user_progress stay intact (never DELETE + INSERT on words!).
        final existing = await (_db.select(_db.words)
              ..where((t) => t.id.equals(wordId)))
            .getSingleOrNull();

        if (existing == null) {
          await _db.into(_db.words).insert(
                WordsCompanion.insert(
                  id: wordId,
                  word: word.word.trim(),
                  pronunciation: word.pronunciation.trim(),
                  phonetic: word.phonetic.trim(),
                  partOfSpeech: word.partOfSpeech.trim(),
                  definition: word.definition.trim(),
                  detailedMeaning: Value(word.detailedMeaning.trim()),
                  usage: word.usage.trim(),
                  difficulty: word.difficulty.trim(),
                  categoryId: categoryId,
                  audioUrl: Value(word.audioUrl),
                  createdAt: Value(word.createdAt ?? syncedAt),
                  updatedAt: Value(word.updatedAt ?? syncedAt),
                  published: Value(!isSoftDeleted),
                  deletedAt: Value(word.deletedAt),
                ),
              );
        } else {
          await (_db.update(_db.words)..where((t) => t.id.equals(wordId)))
              .write(
            WordsCompanion(
              word: Value(word.word.trim()),
              pronunciation: Value(word.pronunciation.trim()),
              phonetic: Value(word.phonetic.trim()),
              partOfSpeech: Value(word.partOfSpeech.trim()),
              definition: Value(word.definition.trim()),
              detailedMeaning: Value(word.detailedMeaning.trim()),
              usage: Value(word.usage.trim()),
              difficulty: Value(word.difficulty.trim()),
              categoryId: Value(categoryId),
              audioUrl: Value(word.audioUrl),
              updatedAt: Value(word.updatedAt ?? syncedAt),
              published: Value(!isSoftDeleted),
              deletedAt: Value(word.deletedAt),
            ),
          );
        }

        if (isSoftDeleted) {
          wordsUnpublished++;
        } else {
          wordsUpserted++;
        }

        // Replace only linguistic child rows; user_progress and bookmarks remain untouched.
        await (_db.delete(_db.synonyms)..where((t) => t.wordId.equals(wordId)))
            .go();
        await (_db.delete(_db.antonyms)..where((t) => t.wordId.equals(wordId)))
            .go();
        await (_db.delete(_db.examples)..where((t) => t.wordId.equals(wordId)))
            .go();
        await (_db.delete(_db.phrases)..where((t) => t.wordId.equals(wordId)))
            .go();

        for (var i = 0; i < word.synonyms.length; i++) {
          final val = word.synonyms[i].trim();
          if (val.isEmpty) continue;
          await _db.into(_db.synonyms).insertOnConflictUpdate(
                SynonymsCompanion.insert(
                  id: '${wordId}_syn_$i',
                  wordId: wordId,
                  synonym: val,
                ),
              );
        }

        for (var i = 0; i < word.antonyms.length; i++) {
          final val = word.antonyms[i].trim();
          if (val.isEmpty) continue;
          await _db.into(_db.antonyms).insertOnConflictUpdate(
                AntonymsCompanion.insert(
                  id: '${wordId}_ant_$i',
                  wordId: wordId,
                  antonym: val,
                ),
              );
        }

        for (var i = 0; i < word.examples.length; i++) {
          final ex = word.examples[i];
          final sentence = ex.sentence.trim();
          if (sentence.isEmpty) continue;
          await _db.into(_db.examples).insertOnConflictUpdate(
                ExamplesCompanion.insert(
                  id: ex.id.trim().isEmpty ? '${wordId}_ex_$i' : ex.id.trim(),
                  wordId: wordId,
                  sentence: sentence,
                  explanation: Value(ex.explanation.trim()),
                ),
              );
        }

        for (var i = 0; i < word.phrases.length; i++) {
          final ph = word.phrases[i];
          final phrase = ph.phrase.trim();
          if (phrase.isEmpty) continue;
          await _db.into(_db.phrases).insertOnConflictUpdate(
                PhrasesCompanion.insert(
                  id: ph.id.trim().isEmpty ? '${wordId}_ph_$i' : ph.id.trim(),
                  wordId: wordId,
                  phrase: phrase,
                  meaning: Value(ph.meaning.trim()),
                  example: Value(ph.example.trim()),
                ),
              );
        }
      }

      await _db.into(_db.appMetadata).insertOnConflictUpdate(
            AppMetadataCompanion.insert(
              id: const Value(1),
              contentVersion: Value(targetVersion),
              lastSyncAt: Value(syncedAt),
              schemaVersion: const Value(AppConstants.databaseSchemaVersion),
            ),
          );
    });

    return (
      categoriesUpserted: categoriesUpserted,
      wordsUpserted: wordsUpserted,
      wordsUnpublished: wordsUnpublished,
    );
  }

  void _validateIncoming({
    required List<RemoteCategoryDto> categories,
    required List<RemoteWordDto> words,
  }) {
    final seenWordIds = <String>{};
    for (final c in categories) {
      if (c.id.trim().isEmpty || c.name.trim().isEmpty) {
        throw const ValidationException(
          'Incoming category has an empty id or name.',
        );
      }
    }
    for (final w in words) {
      final id = w.id.trim();
      if (id.isEmpty || w.word.trim().isEmpty || w.definition.trim().isEmpty) {
        throw ValidationException(
          'Incoming word "$id" is missing required fields.',
        );
      }
      if (!seenWordIds.add(id)) {
        throw ValidationException(
          'Duplicate word ID "$id" detected in sync payload.',
        );
      }
      if (!const {'beginner', 'intermediate', 'advanced'}
          .contains(w.difficulty.trim().toLowerCase())) {
        throw ValidationException(
          'Word "$id" has unsupported difficulty "${w.difficulty}".',
        );
      }
    }
  }
}
