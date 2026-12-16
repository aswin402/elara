import 'dart:math';

import '../../../shared/models/vocabulary_models.dart';
import 'quiz_models.dart';

/// Generates rich, deterministic or randomized quizzes completely offline from
/// locally stored [WordDetailModel] entries.
class QuizGenerator {
  QuizGenerator({Random? random}) : _random = random ?? Random();

  final Random _random;

  List<QuizQuestion> generateMultipleChoice({
    required QuizType type,
    required List<WordDetailModel> pool,
    int count = 5,
  }) {
    if (pool.length < 4) return const [];

    final eligible = pool.where((w) => _isEligible(w, type)).toList()
      ..shuffle(_random);

    final selected = eligible.take(count).toList();
    final questions = <QuizQuestion>[];

    for (final target in selected) {
      final q = switch (type) {
        QuizType.meaning => _buildMeaningQuestion(target, pool),
        QuizType.synonym => _buildSynonymQuestion(target, pool),
        QuizType.antonym => _buildAntonymQuestion(target, pool),
        QuizType.fillInBlank => _buildFillInBlankQuestion(target, pool),
        QuizType.correctUsage => _buildCorrectUsageQuestion(target, pool),
        QuizType.matchPairs => null,
      };
      if (q != null) questions.add(q);
    }

    return questions;
  }

  List<MatchPairItem> generateMatchPairs({
    required List<WordDetailModel> pool,
    int pairCount = 4,
  }) {
    if (pool.length < 2) return const [];
    final shuffled = List<WordDetailModel>.from(pool)..shuffle(_random);
    return shuffled
        .take(min(pairCount, shuffled.length))
        .map(
          (w) => MatchPairItem(
            wordId: w.id,
            word: w.word,
            meaning: w.definition,
          ),
        )
        .toList();
  }

  bool _isEligible(WordDetailModel w, QuizType type) {
    return switch (type) {
      QuizType.meaning => w.definition.isNotEmpty,
      QuizType.synonym => w.synonyms.isNotEmpty,
      QuizType.antonym => w.antonyms.isNotEmpty,
      QuizType.fillInBlank => w.examples.any(
          (e) => _blankOutWord(e.sentence, w.word) != null,
        ),
      QuizType.correctUsage => w.usage.isNotEmpty,
      QuizType.matchPairs => w.definition.isNotEmpty,
    };
  }

  QuizQuestion _buildMeaningQuestion(
    WordDetailModel target,
    List<WordDetailModel> pool,
  ) {
    final distractors = _pickDistinct(
      pool.where((w) => w.id != target.id).map((w) => w.definition).toList(),
      exclude: {target.definition},
      count: 3,
    );
    final options = [target.definition, ...distractors]..shuffle(_random);
    return QuizQuestion(
      wordId: target.id,
      type: QuizType.meaning,
      prompt: target.word,
      subtitle: '${target.phonetic} · ${target.partOfSpeech}',
      options: options,
      correctIndex: options.indexOf(target.definition),
      explanation:
          '${target.word} (${target.partOfSpeech.toLowerCase()}) means: ${target.definition} ${target.usage}',
    );
  }

  QuizQuestion? _buildSynonymQuestion(
    WordDetailModel target,
    List<WordDetailModel> pool,
  ) {
    final correct = target.synonyms.first;
    final candidateSyns = <String>[];
    for (final w in pool) {
      if (w.id == target.id) continue;
      candidateSyns.addAll(w.synonyms);
    }
    final exclude = {
      ...target.synonyms.map((s) => s.toLowerCase()),
      target.word.toLowerCase(),
    };
    final distractors = _pickDistinctCaseInsensitive(
      candidateSyns,
      excludeLower: exclude,
      count: 3,
    );
    if (distractors.length < 3) return null;

    final options = [correct, ...distractors]..shuffle(_random);
    return QuizQuestion(
      wordId: target.id,
      type: QuizType.synonym,
      prompt: target.word,
      subtitle: 'Select the closest synonym',
      options: options,
      correctIndex: options.indexOf(correct),
      explanation:
          '"$correct" closely matches "${target.word}" — ${target.definition}',
    );
  }

  QuizQuestion? _buildAntonymQuestion(
    WordDetailModel target,
    List<WordDetailModel> pool,
  ) {
    final correct = target.antonyms.first;
    final candidateWords = <String>[];
    for (final w in pool) {
      if (w.id == target.id) continue;
      candidateWords.addAll(w.synonyms);
      candidateWords.addAll(w.antonyms);
    }
    final exclude = {
      ...target.antonyms.map((s) => s.toLowerCase()),
      ...target.synonyms.map((s) => s.toLowerCase()),
      target.word.toLowerCase(),
    };
    final distractors = _pickDistinctCaseInsensitive(
      candidateWords,
      excludeLower: exclude,
      count: 3,
    );
    if (distractors.length < 3) return null;

    final options = [correct, ...distractors]..shuffle(_random);
    return QuizQuestion(
      wordId: target.id,
      type: QuizType.antonym,
      prompt: target.word,
      subtitle: 'Select the opposite meaning',
      options: options,
      correctIndex: options.indexOf(correct),
      explanation:
          '"$correct" is the opposite of "${target.word}" (${target.definition.toLowerCase()}).',
    );
  }

  QuizQuestion? _buildFillInBlankQuestion(
    WordDetailModel target,
    List<WordDetailModel> pool,
  ) {
    String? blanked;
    String? original;
    for (final ex in target.examples) {
      final attempt = _blankOutWord(ex.sentence, target.word);
      if (attempt != null) {
        blanked = attempt;
        original = ex.sentence;
        break;
      }
    }
    if (blanked == null || original == null) return null;

    // Prefer distractors with the same part of speech for realistic challenge.
    final samePos = pool
        .where(
          (w) =>
              w.id != target.id &&
              w.partOfSpeech.toLowerCase() == target.partOfSpeech.toLowerCase(),
        )
        .map((w) => w.word)
        .toList();
    final fallback = pool
        .where((w) => w.id != target.id)
        .map((w) => w.word)
        .toList();

    final distractors = _pickDistinct(
      [...samePos, ...fallback],
      exclude: {target.word},
      count: 3,
    );
    if (distractors.length < 3) return null;

    final options = [target.word, ...distractors]..shuffle(_random);
    return QuizQuestion(
      wordId: target.id,
      type: QuizType.fillInBlank,
      prompt: blanked,
      subtitle: 'Choose the word that completes the sentence',
      options: options,
      correctIndex: options.indexOf(target.word),
      explanation: '"$original" — ${target.word}: ${target.definition}',
    );
  }

  QuizQuestion? _buildCorrectUsageQuestion(
    WordDetailModel target,
    List<WordDetailModel> pool,
  ) {
    final distractors = _pickDistinct(
      pool.where((w) => w.id != target.id).map((w) => w.word).toList(),
      exclude: {target.word},
      count: 3,
    );
    if (distractors.length < 3) return null;

    final options = [target.word, ...distractors]..shuffle(_random);
    return QuizQuestion(
      wordId: target.id,
      type: QuizType.correctUsage,
      prompt: target.usage,
      subtitle: 'Which word matches this usage note?',
      options: options,
      correctIndex: options.indexOf(target.word),
      explanation: '${target.word} — ${target.definition}',
    );
  }

  String? _blankOutWord(String sentence, String word) {
    final escaped = RegExp.escape(word.trim());
    final pattern = RegExp('\\b$escaped\\b', caseSensitive: false);
    if (!pattern.hasMatch(sentence)) return null;
    return sentence.replaceFirst(pattern, '_____');
  }

  List<String> _pickDistinct(
    List<String> items, {
    required Set<String> exclude,
    required int count,
  }) {
    final shuffled = List<String>.from(items)..shuffle(_random);
    final result = <String>[];
    final seen = Set<String>.from(exclude);
    for (final item in shuffled) {
      if (item.trim().isEmpty || seen.contains(item)) continue;
      seen.add(item);
      result.add(item);
      if (result.length == count) break;
    }
    return result;
  }

  List<String> _pickDistinctCaseInsensitive(
    List<String> items, {
    required Set<String> excludeLower,
    required int count,
  }) {
    final shuffled = List<String>.from(items)..shuffle(_random);
    final result = <String>[];
    final seen = Set<String>.from(excludeLower);
    for (final item in shuffled) {
      final lower = item.trim().toLowerCase();
      if (lower.isEmpty || seen.contains(lower)) continue;
      seen.add(lower);
      result.add(item);
      if (result.length == count) break;
    }
    return result;
  }
}
