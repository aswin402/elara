import 'dart:math';

import '../../../core/utils/word_text_matcher.dart';
import '../../../shared/models/vocabulary_models.dart';
import 'quiz_models.dart';

/// Generates rich, deterministic or randomized quizzes completely offline from
/// locally stored [WordDetailModel] entries.
class QuizGenerator {
  QuizGenerator({Random? random}) : _random = random ?? Random();

  static const int defaultQuestionCount = 5;
  static const int defaultMatchPairCount = 4;
  static const int _distractorCount = 3;
  static const int _minMultipleChoicePool = _distractorCount + 1;

  final Random _random;

  List<QuizQuestion> generateMultipleChoice({
    required QuizType type,
    required List<WordDetailModel> pool,
    int count = defaultQuestionCount,
  }) {
    if (pool.length < _minMultipleChoicePool || count <= 0) return const [];

    final eligible = pool.where((w) => _isEligible(w, type)).toList()
      ..shuffle(_random);

    // Pull from the full eligible pool until we reach `count` valid questions
    // so a target lacking enough distinct distractors doesn't shorten the quiz.
    final questions = <QuizQuestion>[];
    for (final target in eligible) {
      if (questions.length >= count) break;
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
    int pairCount = defaultMatchPairCount,
  }) {
    if (pool.length < 2 || pairCount < 2) return const [];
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

  /// Generates match pairs along with deterministically shuffled meanings
  /// (deranged when possible so cards aren't trivially aligned row-for-row).
  MatchQuizRound generateMatchRound({
    required List<WordDetailModel> pool,
    int pairCount = defaultMatchPairCount,
  }) {
    final pairs = generateMatchPairs(pool: pool, pairCount: pairCount);
    if (pairs.length < 2) {
      return MatchQuizRound(pairs: pairs, shuffledMeanings: pairs);
    }

    final meanings = List<MatchPairItem>.from(pairs);
    for (var attempt = 0; attempt < 6; attempt++) {
      meanings.shuffle(_random);
      final allAligned = List.generate(
        pairs.length,
        (i) => pairs[i].wordId == meanings[i].wordId,
      ).every((same) => same);
      if (!allAligned) break;
    }

    // Guarantee non-identical order for >=2 items even on an unlikely RNG streak.
    if (meanings.length >= 2 &&
        List.generate(
          pairs.length,
          (i) => pairs[i].wordId == meanings[i].wordId,
        ).every((same) => same)) {
      final first = meanings.removeAt(0);
      meanings.add(first);
    }

    return MatchQuizRound(pairs: pairs, shuffledMeanings: meanings);
  }

  bool _isEligible(WordDetailModel w, QuizType type) {
    return switch (type) {
      QuizType.meaning => w.definition.trim().isNotEmpty,
      QuizType.synonym => w.synonyms.isNotEmpty,
      QuizType.antonym => w.antonyms.isNotEmpty,
      QuizType.fillInBlank => w.examples.any(
          (e) =>
              WordTextMatcher.blankAllOccurrences(
                sentence: e.sentence,
                targetWord: w.word,
              ) !=
              null,
        ),
      QuizType.correctUsage => w.usage.trim().isNotEmpty,
      QuizType.matchPairs => w.definition.trim().isNotEmpty,
    };
  }

  QuizQuestion? _buildMeaningQuestion(
    WordDetailModel target,
    List<WordDetailModel> pool,
  ) {
    final distractors = _pickDistinctCaseInsensitive(
      pool.where((w) => w.id != target.id).map((w) => w.definition).toList(),
      excludeLower: {target.definition.trim().toLowerCase()},
      count: _distractorCount,
    );
    if (distractors.length < _distractorCount) return null;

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
    final correct = target.synonyms[_random.nextInt(target.synonyms.length)];
    final candidateSyns = <String>[];
    for (final w in pool) {
      if (w.id == target.id) continue;
      candidateSyns.addAll(w.synonyms);
    }
    final exclude = {
      ...target.synonyms.map((s) => s.trim().toLowerCase()),
      target.word.trim().toLowerCase(),
    };
    final distractors = _pickDistinctCaseInsensitive(
      candidateSyns,
      excludeLower: exclude,
      count: _distractorCount,
    );
    if (distractors.length < _distractorCount) return null;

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
    final correct = target.antonyms[_random.nextInt(target.antonyms.length)];
    final candidateWords = <String>[];
    for (final w in pool) {
      if (w.id == target.id) continue;
      candidateWords.addAll(w.synonyms);
      candidateWords.addAll(w.antonyms);
    }
    final exclude = {
      ...target.antonyms.map((s) => s.trim().toLowerCase()),
      ...target.synonyms.map((s) => s.trim().toLowerCase()),
      target.word.trim().toLowerCase(),
    };
    final distractors = _pickDistinctCaseInsensitive(
      candidateWords,
      excludeLower: exclude,
      count: _distractorCount,
    );
    if (distractors.length < _distractorCount) return null;

    final options = [correct, ...distractors]..shuffle(_random);
    return QuizQuestion(
      wordId: target.id,
      type: QuizType.antonym,
      prompt: target.word,
      subtitle: 'Select the opposite meaning',
      options: options,
      correctIndex: options.indexOf(correct),
      explanation:
          '"$correct" is the opposite of "${target.word}" — ${target.definition}',
    );
  }

  QuizQuestion? _buildFillInBlankQuestion(
    WordDetailModel target,
    List<WordDetailModel> pool,
  ) {
    final candidates = <({String blanked, String original})>[];
    for (final ex in target.examples) {
      final attempt = WordTextMatcher.blankAllOccurrences(
        sentence: ex.sentence,
        targetWord: target.word,
      );
      if (attempt != null) {
        candidates.add((
          blanked: attempt,
          original: WordTextMatcher.parseMarkedText(ex.sentence).cleanText,
        ));
      }
    }
    if (candidates.isEmpty) return null;

    final chosen = candidates[_random.nextInt(candidates.length)];

    // Prefer distractors sharing the same part of speech FIRST, then top up
    // from the remaining pool only if fewer than 3 same-POS words exist.
    final samePos = pool
        .where(
          (w) =>
              w.id != target.id &&
              w.partOfSpeech.toLowerCase() == target.partOfSpeech.toLowerCase(),
        )
        .map((w) => w.word)
        .toList();
    final otherPos = pool
        .where(
          (w) =>
              w.id != target.id &&
              w.partOfSpeech.toLowerCase() != target.partOfSpeech.toLowerCase(),
        )
        .map((w) => w.word)
        .toList();

    final targetLower = target.word.trim().toLowerCase();
    final distractors = _pickPrioritizedDistinct(
      preferred: samePos,
      fallback: otherPos,
      excludeLower: {targetLower},
      count: _distractorCount,
    );
    if (distractors.length < _distractorCount) return null;

    final options = [target.word, ...distractors]..shuffle(_random);
    return QuizQuestion(
      wordId: target.id,
      type: QuizType.fillInBlank,
      prompt: chosen.blanked,
      subtitle: 'Choose the word that completes the sentence',
      options: options,
      correctIndex: options.indexOf(target.word),
      explanation: '"${chosen.original}" — ${target.word}: ${target.definition}',
    );
  }

  QuizQuestion? _buildCorrectUsageQuestion(
    WordDetailModel target,
    List<WordDetailModel> pool,
  ) {
    final samePos = pool
        .where(
          (w) =>
              w.id != target.id &&
              w.partOfSpeech.toLowerCase() == target.partOfSpeech.toLowerCase(),
        )
        .map((w) => w.word)
        .toList();
    final otherPos = pool
        .where(
          (w) =>
              w.id != target.id &&
              w.partOfSpeech.toLowerCase() != target.partOfSpeech.toLowerCase(),
        )
        .map((w) => w.word)
        .toList();

    final distractors = _pickPrioritizedDistinct(
      preferred: samePos,
      fallback: otherPos,
      excludeLower: {target.word.trim().toLowerCase()},
      count: _distractorCount,
    );
    if (distractors.length < _distractorCount) return null;

    // Sanitize usage notes so target words embedded inside the note never leak.
    final sanitizedPrompt = WordTextMatcher.sanitizeUsagePrompt(
      usage: target.usage,
      targetWord: target.word,
    );

    final options = [target.word, ...distractors]..shuffle(_random);
    return QuizQuestion(
      wordId: target.id,
      type: QuizType.correctUsage,
      prompt: sanitizedPrompt,
      subtitle: 'Which word matches this usage note?',
      options: options,
      correctIndex: options.indexOf(target.word),
      explanation: '${target.word} — ${target.definition}',
    );
  }

  List<String> _pickPrioritizedDistinct({
    required List<String> preferred,
    required List<String> fallback,
    required Set<String> excludeLower,
    required int count,
  }) {
    final result = _pickDistinctCaseInsensitive(
      preferred,
      excludeLower: excludeLower,
      count: count,
    );
    if (result.length >= count) return result;

    final nextExclude = {
      ...excludeLower,
      ...result.map((e) => e.trim().toLowerCase()),
    };
    final extras = _pickDistinctCaseInsensitive(
      fallback,
      excludeLower: nextExclude,
      count: count - result.length,
    );
    return [...result, ...extras];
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
