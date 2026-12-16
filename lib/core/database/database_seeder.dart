import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/services.dart';

import '../../app/constants/app_constants.dart';
import '../errors/app_exception.dart';
import 'app_database.dart';

/// Seeds the bundled offline vocabulary database on fresh installation.
///
/// Runs transactionally and idempotently so an offline first launch can begin
/// learning immediately without touching any existing user progress or bookmarks.
class DatabaseSeeder {
  DatabaseSeeder(this._db, {AssetBundle? bundle})
      : _bundle = bundle ?? rootBundle;

  final AppDatabase _db;
  final AssetBundle _bundle;

  Future<bool> seedIfEmpty() async {
    final existingCount = await _countWords();
    if (existingCount > 0) {
      return false;
    }
    final jsonString = await _bundle.loadString(AppConstants.seedAssetPath);
    await seedFromJsonString(jsonString);
    return true;
  }

  Future<void> seedFromJsonString(String jsonString) async {
    final dynamic decoded = jsonDecode(jsonString);
    if (decoded is! Map<String, dynamic>) {
      throw const ValidationException('Seed vocabulary payload is malformed.');
    }

    final version = (decoded['content_version'] as num?)?.toInt() ??
        AppConstants.bundledContentVersion;
    final categories = decoded['categories'] as List<dynamic>? ?? const [];
    final words = decoded['words'] as List<dynamic>? ?? const [];

    if (categories.isEmpty || words.isEmpty) {
      throw const ValidationException(
        'Seed vocabulary must contain categories and words.',
      );
    }

    await _db.transaction(() async {
      final now = DateTime.now();

      for (var i = 0; i < categories.length; i++) {
        final raw = categories[i] as Map<String, dynamic>;
        final id = (raw['id'] as String?)?.trim() ?? '';
        final name = (raw['name'] as String?)?.trim() ?? '';
        final description = (raw['description'] as String?)?.trim() ?? '';
        if (id.isEmpty || name.isEmpty) continue;

        await _db.into(_db.categories).insertOnConflictUpdate(
              CategoriesCompanion.insert(
                id: id,
                name: name,
                description: description,
                sortOrder: Value((raw['sort_order'] as num?)?.toInt() ?? i),
                updatedAt: Value(now),
              ),
            );
      }

      for (final item in words) {
        final raw = item as Map<String, dynamic>;
        final id = (raw['id'] as String?)?.trim() ?? '';
        final wordText = (raw['word'] as String?)?.trim() ?? '';
        final categoryId = (raw['category_id'] as String?)?.trim() ?? '';
        if (id.isEmpty || wordText.isEmpty || categoryId.isEmpty) continue;

        await _db.into(_db.words).insertOnConflictUpdate(
              WordsCompanion.insert(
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
                difficulty:
                    (raw['difficulty'] as String? ?? 'intermediate').trim(),
                categoryId: categoryId,
                audioUrl: Value(raw['audio_url'] as String?),
                createdAt: Value(now),
                updatedAt: Value(now),
                published: Value(raw['published'] as bool? ?? true),
              ),
            );

        // Replace dependent linguistic metadata cleanly without altering user tables.
        await (_db.delete(_db.synonyms)..where((t) => t.wordId.equals(id)))
            .go();
        await (_db.delete(_db.antonyms)..where((t) => t.wordId.equals(id)))
            .go();
        await (_db.delete(_db.examples)..where((t) => t.wordId.equals(id)))
            .go();
        await (_db.delete(_db.phrases)..where((t) => t.wordId.equals(id)))
            .go();

        final synonyms = raw['synonyms'] as List<dynamic>? ?? const [];
        for (var i = 0; i < synonyms.length; i++) {
          final val = synonyms[i].toString().trim();
          if (val.isEmpty) continue;
          await _db.into(_db.synonyms).insertOnConflictUpdate(
                SynonymsCompanion.insert(
                  id: '${id}_syn_$i',
                  wordId: id,
                  synonym: val,
                ),
              );
        }

        final antonyms = raw['antonyms'] as List<dynamic>? ?? const [];
        for (var i = 0; i < antonyms.length; i++) {
          final val = antonyms[i].toString().trim();
          if (val.isEmpty) continue;
          await _db.into(_db.antonyms).insertOnConflictUpdate(
                AntonymsCompanion.insert(
                  id: '${id}_ant_$i',
                  wordId: id,
                  antonym: val,
                ),
              );
        }

        final examples = raw['examples'] as List<dynamic>? ?? const [];
        for (var i = 0; i < examples.length; i++) {
          final ex = examples[i] as Map<String, dynamic>;
          final sentence = (ex['sentence'] as String? ?? '').trim();
          if (sentence.isEmpty) continue;
          await _db.into(_db.examples).insertOnConflictUpdate(
                ExamplesCompanion.insert(
                  id: '${id}_ex_$i',
                  wordId: id,
                  sentence: sentence,
                  explanation: Value((ex['explanation'] as String? ?? '').trim()),
                ),
              );
        }

        final phrases = raw['phrases'] as List<dynamic>? ?? const [];
        for (var i = 0; i < phrases.length; i++) {
          final ph = phrases[i] as Map<String, dynamic>;
          final phrase = (ph['phrase'] as String? ?? '').trim();
          if (phrase.isEmpty) continue;
          await _db.into(_db.phrases).insertOnConflictUpdate(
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

      await _db.into(_db.appMetadata).insertOnConflictUpdate(
            AppMetadataCompanion.insert(
              id: const Value(1),
              contentVersion: Value(version),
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
