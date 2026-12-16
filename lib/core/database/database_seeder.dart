import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/services.dart';

import '../../app/constants/app_constants.dart';
import '../../shared/models/vocabulary_models.dart';
import '../errors/app_exception.dart';
import 'app_database.dart';

/// Seeds (and upgrades offline when a newer bundled content pack ships) the
/// local SQLite vocabulary database.
///
/// Runs transactionally using Drift batches without ever modifying user-owned
/// tables (`bookmarks`, `user_progress`, `daily_activity`, `quiz_results`).
class DatabaseSeeder {
  DatabaseSeeder(this._db, {AssetBundle? bundle})
      : _bundle = bundle ?? rootBundle;

  final AppDatabase _db;
  final AssetBundle _bundle;
  Future<bool>? _inFlightSeed;

  /// Seeds on fresh install or applies a newer bundled content version when
  /// running offline (`local content_version < AppConstants.bundledContentVersion`).
  Future<bool> seedIfEmpty() {
    return _inFlightSeed ??= _doSeedIfNeeded().whenComplete(() {
      _inFlightSeed = null;
    });
  }

  Future<bool> _doSeedIfNeeded() async {
    final existingCount = await _countWords();
    final meta = await (_db.select(_db.appMetadata)
          ..where((t) => t.id.equals(AppConstants.metadataSingletonId)))
        .getSingleOrNull();
    final localVersion = meta?.contentVersion ?? 0;

    if (existingCount > 0 &&
        localVersion >= AppConstants.bundledContentVersion) {
      return false;
    }

    final jsonString = await _bundle.loadString(AppConstants.seedAssetPath);
    await seedFromJsonString(jsonString);
    return true;
  }

  Future<void> seedFromJsonString(String jsonString) async {
    final dynamic decoded;
    try {
      decoded = jsonDecode(jsonString);
    } catch (e) {
      throw ValidationException('Seed vocabulary JSON could not be parsed.', e);
    }

    if (decoded is! Map<String, dynamic>) {
      throw const ValidationException('Seed vocabulary payload is malformed.');
    }

    final version = (decoded['content_version'] as num?)?.toInt() ??
        AppConstants.bundledContentVersion;
    final rawCategories = decoded['categories'];
    final rawWords = decoded['words'];
    if (rawCategories is! List || rawWords is! List) {
      throw const ValidationException(
        'Seed vocabulary categories and words must be JSON arrays.',
      );
    }
    if (rawCategories.isEmpty || rawWords.isEmpty) {
      throw const ValidationException(
        'Seed vocabulary must contain categories and words.',
      );
    }

    final now = DateTime.now();
    final categoryCompanions = <CategoriesCompanion>[];
    final validCategoryIds = <String>{};

    for (var i = 0; i < rawCategories.length; i++) {
      final raw = rawCategories[i];
      if (raw is! Map<String, dynamic>) {
        throw ValidationException('Seed category at index $i is not an object.');
      }
      final id = (raw['id'] as String?)?.trim() ?? '';
      final name = (raw['name'] as String?)?.trim() ?? '';
      final description = (raw['description'] as String?)?.trim() ?? '';
      if (id.isEmpty || name.isEmpty) continue;
      validCategoryIds.add(id);
      categoryCompanions.add(
        CategoriesCompanion.insert(
          id: id,
          name: name,
          description: description,
          sortOrder: Value((raw['sort_order'] as num?)?.toInt() ?? i),
          updatedAt: Value(now),
          deletedAt: const Value(null),
        ),
      );
    }

    final wordEntries = <_ParsedSeedWord>[];
    for (var idx = 0; idx < rawWords.length; idx++) {
      final raw = rawWords[idx];
      if (raw is! Map<String, dynamic>) {
        throw ValidationException('Seed word at index $idx is not an object.');
      }
      final id = (raw['id'] as String?)?.trim() ?? '';
      final wordText = (raw['word'] as String?)?.trim() ?? '';
      final categoryId = (raw['category_id'] as String?)?.trim() ?? '';
      if (id.isEmpty || wordText.isEmpty || categoryId.isEmpty) continue;
      if (!validCategoryIds.contains(categoryId)) {
        throw ValidationException(
          'Seed word "$id" references missing category "$categoryId".',
        );
      }

      final difficulty = DifficultyLevel.fromString(
        (raw['difficulty'] as String?) ?? 'intermediate',
      ).dbValue;
      final published = raw['published'] as bool? ?? true;

      final synonyms = <SynonymsCompanion>[];
      final rawSyns = raw['synonyms'];
      if (rawSyns is List) {
        for (var i = 0; i < rawSyns.length; i++) {
          final val = rawSyns[i].toString().trim();
          if (val.isEmpty) continue;
          synonyms.add(
            SynonymsCompanion.insert(
              id: '${id}_syn_$i',
              wordId: id,
              synonym: val,
            ),
          );
        }
      }

      final antonyms = <AntonymsCompanion>[];
      final rawAnts = raw['antonyms'];
      if (rawAnts is List) {
        for (var i = 0; i < rawAnts.length; i++) {
          final val = rawAnts[i].toString().trim();
          if (val.isEmpty) continue;
          antonyms.add(
            AntonymsCompanion.insert(
              id: '${id}_ant_$i',
              wordId: id,
              antonym: val,
            ),
          );
        }
      }

      final examples = <ExamplesCompanion>[];
      final rawExamples = raw['examples'];
      if (rawExamples is List) {
        for (var i = 0; i < rawExamples.length; i++) {
          final ex = rawExamples[i];
          if (ex is! Map<String, dynamic>) continue;
          final sentence = (ex['sentence'] as String? ?? '').trim();
          if (sentence.isEmpty) continue;
          examples.add(
            ExamplesCompanion.insert(
              id: '${id}_ex_$i',
              wordId: id,
              sentence: sentence,
              explanation: Value((ex['explanation'] as String? ?? '').trim()),
            ),
          );
        }
      }

      final phrases = <PhrasesCompanion>[];
      final rawPhrases = raw['phrases'];
      if (rawPhrases is List) {
        for (var i = 0; i < rawPhrases.length; i++) {
          final ph = rawPhrases[i];
          if (ph is! Map<String, dynamic>) continue;
          final phrase = (ph['phrase'] as String? ?? '').trim();
          if (phrase.isEmpty) continue;
          phrases.add(
            PhrasesCompanion.insert(
              id: '${id}_ph_$i',
              wordId: id,
              phrase: phrase,
              meaning: Value((ph['meaning'] as String? ?? '').trim()),
              example: Value((ph['example'] as String? ?? '').trim()),
            ),
          );
        }
      }

      wordEntries.add(
        _ParsedSeedWord(
          id: id,
          insertCompanion: WordsCompanion.insert(
            id: id,
            word: wordText,
            pronunciation: (raw['pronunciation'] as String? ?? '').trim(),
            phonetic: (raw['phonetic'] as String? ?? '').trim(),
            partOfSpeech: (raw['part_of_speech'] as String? ?? '').trim(),
            definition: (raw['definition'] as String? ?? '').trim(),
            detailedMeaning: Value(
              (raw['detailed_meaning'] as String? ?? '').trim(),
            ),
            usage: (raw['usage'] as String? ?? '').trim(),
            difficulty: difficulty,
            categoryId: categoryId,
            audioUrl: Value((raw['audio_url'] as String?)?.trim()),
            createdAt: Value(now),
            updatedAt: Value(now),
            published: Value(published),
            deletedAt: Value(published ? null : now),
          ),
          updateCompanion: WordsCompanion(
            word: Value(wordText),
            pronunciation: Value((raw['pronunciation'] as String? ?? '').trim()),
            phonetic: Value((raw['phonetic'] as String? ?? '').trim()),
            partOfSpeech: Value((raw['part_of_speech'] as String? ?? '').trim()),
            definition: Value((raw['definition'] as String? ?? '').trim()),
            detailedMeaning: Value(
              (raw['detailed_meaning'] as String? ?? '').trim(),
            ),
            usage: Value((raw['usage'] as String? ?? '').trim()),
            difficulty: Value(difficulty),
            categoryId: Value(categoryId),
            audioUrl: Value((raw['audio_url'] as String?)?.trim()),
            updatedAt: Value(now),
            published: Value(published),
            deletedAt: Value(published ? null : now),
          ),
          synonyms: synonyms,
          antonyms: antonyms,
          examples: examples,
          phrases: phrases,
        ),
      );
    }

    await _db.transaction(() async {
      await _db.batch((batch) {
        for (final cat in categoryCompanions) {
          batch.insert(
            _db.categories,
            cat,
            onConflict: DoUpdate((_) => cat),
          );
        }
        for (final entry in wordEntries) {
          batch.insert(
            _db.words,
            entry.insertCompanion,
            onConflict: DoUpdate((_) => entry.updateCompanion),
          );
        }
      });

      final seededIds = wordEntries.map((e) => e.id).toList();
      for (var start = 0;
          start < seededIds.length;
          start += AppConstants.sqlInClauseChunkSize) {
        final chunk = seededIds.sublist(
          start,
          (start + AppConstants.sqlInClauseChunkSize)
              .clamp(0, seededIds.length),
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

      await _db.batch((batch) {
        for (final entry in wordEntries) {
          batch.insertAll(
            _db.synonyms,
            entry.synonyms,
            mode: InsertMode.insertOrReplace,
          );
          batch.insertAll(
            _db.antonyms,
            entry.antonyms,
            mode: InsertMode.insertOrReplace,
          );
          batch.insertAll(
            _db.examples,
            entry.examples,
            mode: InsertMode.insertOrReplace,
          );
          batch.insertAll(
            _db.phrases,
            entry.phrases,
            mode: InsertMode.insertOrReplace,
          );
        }
      });

      final existingMeta = await (_db.select(_db.appMetadata)
            ..where((t) => t.id.equals(AppConstants.metadataSingletonId)))
          .getSingleOrNull();
      final nextVersion =
          (existingMeta?.contentVersion ?? 0) > version
              ? existingMeta!.contentVersion
              : version;

      await _db.into(_db.appMetadata).insertOnConflictUpdate(
            AppMetadataCompanion.insert(
              id: const Value(AppConstants.metadataSingletonId),
              contentVersion: Value(nextVersion),
              lastSyncAt: Value(existingMeta?.lastSyncAt),
              schemaVersion: const Value(AppConstants.databaseSchemaVersion),
            ),
          );
    });
  }

  Future<int> _countWords() async {
    final countExp = _db.words.id.count();
    final query = _db.selectOnly(_db.words)..addColumns([countExp]);
    final row = await query.getSingle();
    return row.read(countExp) ?? 0;
  }
}

class _ParsedSeedWord {
  const _ParsedSeedWord({
    required this.id,
    required this.insertCompanion,
    required this.updateCompanion,
    required this.synonyms,
    required this.antonyms,
    required this.examples,
    required this.phrases,
  });

  final String id;
  final WordsCompanion insertCompanion;
  final WordsCompanion updateCompanion;
  final List<SynonymsCompanion> synonyms;
  final List<AntonymsCompanion> antonyms;
  final List<ExamplesCompanion> examples;
  final List<PhrasesCompanion> phrases;
}
