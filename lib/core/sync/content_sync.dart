import 'package:drift/drift.dart';

import '../../app/constants/app_constants.dart';
import '../../shared/models/sync_models.dart';
import '../../shared/models/vocabulary_models.dart';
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
    final normalizedDifficulties = _validateIncoming(
      categories: categories,
      words: words,
    );

    var categoriesUpserted = 0;
    var wordsUpserted = 0;
    var wordsUnpublished = 0;

    await _db.transaction(() async {
      if (categories.isNotEmpty) {
        await _db.batch((batch) {
          for (final category in categories) {
            batch.insert(
              _db.categories,
              CategoriesCompanion.insert(
                id: category.id.trim(),
                name: category.name.trim(),
                description: category.description.trim(),
                sortOrder: Value(category.sortOrder),
                updatedAt: Value(category.updatedAt ?? syncedAt),
                deletedAt: Value(category.deletedAt),
              ),
              onConflict: DoUpdate(
                (_) => CategoriesCompanion(
                  name: Value(category.name.trim()),
                  description: Value(category.description.trim()),
                  sortOrder: Value(category.sortOrder),
                  updatedAt: Value(category.updatedAt ?? syncedAt),
                  deletedAt: Value(category.deletedAt),
                ),
              ),
            );
            categoriesUpserted++;
          }
        });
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
      }

      final wordIds = words.map((w) => w.id.trim()).toList();

      // Atomic upsert preserves primary keys & original createdAt so bookmarks
      // and user_progress FKs stay untouched (never DELETE + INSERT on words!).
      await _db.batch((batch) {
        for (final word in words) {
          final wordId = word.id.trim();
          final categoryId = word.categoryId.trim();
          final difficulty = normalizedDifficulties[wordId]!.dbValue;
          final isSoftDeleted = !word.published || word.deletedAt != null;

          batch.insert(
            _db.words,
            WordsCompanion.insert(
              id: wordId,
              word: word.word.trim(),
              pronunciation: word.pronunciation.trim(),
              phonetic: word.phonetic.trim(),
              partOfSpeech: word.partOfSpeech.trim(),
              definition: word.definition.trim(),
              detailedMeaning: Value(word.detailedMeaning.trim()),
              usage: word.usage.trim(),
              difficulty: difficulty,
              categoryId: categoryId,
              audioUrl: Value(word.audioUrl?.trim()),
              createdAt: Value(word.createdAt ?? syncedAt),
              updatedAt: Value(word.updatedAt ?? syncedAt),
              published: Value(!isSoftDeleted),
              deletedAt: Value(word.deletedAt),
            ),
            onConflict: DoUpdate(
              (_) => WordsCompanion(
                word: Value(word.word.trim()),
                pronunciation: Value(word.pronunciation.trim()),
                phonetic: Value(word.phonetic.trim()),
                partOfSpeech: Value(word.partOfSpeech.trim()),
                definition: Value(word.definition.trim()),
                detailedMeaning: Value(word.detailedMeaning.trim()),
                usage: Value(word.usage.trim()),
                difficulty: Value(difficulty),
                categoryId: Value(categoryId),
                audioUrl: Value(word.audioUrl?.trim()),
                updatedAt: Value(word.updatedAt ?? syncedAt),
                published: Value(!isSoftDeleted),
                deletedAt: Value(word.deletedAt),
              ),
            ),
          );

          if (isSoftDeleted) {
            wordsUnpublished++;
          } else {
            wordsUpserted++;
          }
        }
      });

      // Replace only linguistic child rows for updated words in chunked batches;
      // user_progress and bookmarks remain completely untouched.
      for (var start = 0;
          start < wordIds.length;
          start += AppConstants.sqlInClauseChunkSize) {
        final chunk = wordIds.sublist(
          start,
          (start + AppConstants.sqlInClauseChunkSize).clamp(0, wordIds.length),
        );
        await (_db.delete(_db.synonyms)..where((t) => t.wordId.isIn(chunk)))
            .go();
        await (_db.delete(_db.antonyms)..where((t) => t.wordId.isIn(chunk)))
            .go();
        await (_db.delete(_db.examples)..where((t) => t.wordId.isIn(chunk)))
            .go();
        await (_db.delete(_db.phrases)..where((t) => t.wordId.isIn(chunk)))
            .go();
      }

      // Guard against cross-word child ID collisions by scoping child PKs cleanly.
      final seenExampleIds = <String>{};
      final seenPhraseIds = <String>{};

      await _db.batch((batch) {
        for (final word in words) {
          final wordId = word.id.trim();

          for (var i = 0; i < word.synonyms.length; i++) {
            final val = word.synonyms[i].trim();
            if (val.isEmpty) continue;
            batch.insert(
              _db.synonyms,
              SynonymsCompanion.insert(
                id: '${wordId}_syn_$i',
                wordId: wordId,
                synonym: val,
              ),
              mode: InsertMode.insertOrReplace,
            );
          }

          for (var i = 0; i < word.antonyms.length; i++) {
            final val = word.antonyms[i].trim();
            if (val.isEmpty) continue;
            batch.insert(
              _db.antonyms,
              AntonymsCompanion.insert(
                id: '${wordId}_ant_$i',
                wordId: wordId,
                antonym: val,
              ),
              mode: InsertMode.insertOrReplace,
            );
          }

          for (var i = 0; i < word.examples.length; i++) {
            final ex = word.examples[i];
            final sentence = ex.sentence.trim();
            if (sentence.isEmpty) continue;
            final rawId = ex.id.trim();
            final scopedId = rawId.isEmpty
                ? '${wordId}_ex_$i'
                : (rawId.startsWith('${wordId}_') ? rawId : '${wordId}_$rawId');
            if (!seenExampleIds.add(scopedId)) continue;
            batch.insert(
              _db.examples,
              ExamplesCompanion.insert(
                id: scopedId,
                wordId: wordId,
                sentence: sentence,
                explanation: Value(ex.explanation.trim()),
              ),
              mode: InsertMode.insertOrReplace,
            );
          }

          for (var i = 0; i < word.phrases.length; i++) {
            final ph = word.phrases[i];
            final phrase = ph.phrase.trim();
            if (phrase.isEmpty) continue;
            final rawId = ph.id.trim();
            final scopedId = rawId.isEmpty
                ? '${wordId}_ph_$i'
                : (rawId.startsWith('${wordId}_') ? rawId : '${wordId}_$rawId');
            if (!seenPhraseIds.add(scopedId)) continue;
            batch.insert(
              _db.phrases,
              PhrasesCompanion.insert(
                id: scopedId,
                wordId: wordId,
                phrase: phrase,
                meaning: Value(ph.meaning.trim()),
                example: Value(ph.example.trim()),
              ),
              mode: InsertMode.insertOrReplace,
            );
          }
        }
      });

      await _db.into(_db.appMetadata).insertOnConflictUpdate(
            AppMetadataCompanion.insert(
              id: const Value(AppConstants.metadataSingletonId),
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

  Map<String, DifficultyLevel> _validateIncoming({
    required List<RemoteCategoryDto> categories,
    required List<RemoteWordDto> words,
  }) {
    final seenCategoryIds = <String>{};
    for (final c in categories) {
      final id = c.id.trim();
      if (id.isEmpty || c.name.trim().isEmpty) {
        throw const ValidationException(
          'Incoming category has an empty id or name.',
        );
      }
      if (!seenCategoryIds.add(id)) {
        throw ValidationException(
          'Duplicate category ID "$id" detected in sync payload.',
        );
      }
    }

    final normalizedDifficulties = <String, DifficultyLevel>{};
    for (final w in words) {
      final id = w.id.trim();
      if (id.isEmpty || w.word.trim().isEmpty || w.definition.trim().isEmpty) {
        throw ValidationException(
          'Incoming word "$id" is missing required fields.',
        );
      }
      if (normalizedDifficulties.containsKey(id)) {
        throw ValidationException(
          'Duplicate word ID "$id" detected in sync payload.',
        );
      }
      final parsedDifficulty = DifficultyLevel.tryFromString(w.difficulty);
      if (parsedDifficulty == null) {
        throw ValidationException(
          'Word "$id" has unsupported difficulty "${w.difficulty}".',
        );
      }
      normalizedDifficulties[id] = parsedDifficulty;
    }
    return normalizedDifficulties;
  }
}
