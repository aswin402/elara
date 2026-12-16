import 'dart:math';

import 'package:elara/features/quiz/domain/quiz_generator.dart';
import 'package:elara/features/quiz/domain/quiz_models.dart';
import 'package:elara/shared/models/vocabulary_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final samplePool = [
    const WordDetailModel(
      id: 'w1',
      word: 'Resilient',
      pronunciation: 'ri-ZIL-yuhnt',
      phonetic: '/rɪˈzɪliənt/',
      partOfSpeech: 'Adjective',
      definition: 'Able to recover quickly from difficult situations.',
      usage: 'Describes someone who stays resilient under setbacks.',
      difficulty: DifficultyLevel.intermediate,
      categoryId: 'cat_personality',
      categoryName: 'Personality',
      synonyms: ['Strong', 'Adaptable'],
      antonyms: ['Fragile', 'Vulnerable'],
      examples: [
        WordExampleModel(
          id: 'e1',
          sentence: 'She remained resilient during difficult times.',
        ),
      ],
    ),
    const WordDetailModel(
      id: 'w2',
      word: 'Serene',
      pronunciation: 'suh-REEN',
      phonetic: '/səˈriːn/',
      partOfSpeech: 'Adjective',
      definition: 'Calm, peaceful, and untroubled.',
      usage: 'Describes tranquil places or composed minds.',
      difficulty: DifficultyLevel.intermediate,
      categoryId: 'cat_emotions',
      categoryName: 'Emotions',
      synonyms: ['Tranquil', 'Peaceful'],
      antonyms: ['Agitated', 'Frantic'],
      examples: [
        WordExampleModel(
          id: 'e2',
          sentence: 'The lake looked serene before sunrise.',
        ),
      ],
    ),
    const WordDetailModel(
      id: 'w3',
      word: 'Concise',
      pronunciation: 'kuhn-SYSE',
      phonetic: '/kənˈsaɪs/',
      partOfSpeech: 'Adjective',
      definition: 'Giving information clearly in just a few words.',
      usage: 'Ideal for praising clear emails and summaries.',
      difficulty: DifficultyLevel.beginner,
      categoryId: 'cat_communication',
      categoryName: 'Communication',
      synonyms: ['Brief', 'Succinct'],
      antonyms: ['Wordy', 'Verbose'],
      examples: [
        WordExampleModel(
          id: 'e3',
          sentence: 'A concise note carries more weight.',
        ),
      ],
    ),
    const WordDetailModel(
      id: 'w4',
      word: 'Lucid',
      pronunciation: 'LOO-sid',
      phonetic: '/ˈluːsɪd/',
      partOfSpeech: 'Adjective',
      definition: 'Expressed clearly and easy to understand.',
      usage: 'Compliments remarkably clear prose or thought.',
      difficulty: DifficultyLevel.advanced,
      categoryId: 'cat_thinking',
      categoryName: 'Thinking and Ideas',
      synonyms: ['Clear', 'Coherent'],
      antonyms: ['Obscure', 'Muddled'],
      examples: [
        WordExampleModel(
          id: 'e4',
          sentence: 'His thinking felt lucid after a walk.',
        ),
      ],
    ),
    const WordDetailModel(
      id: 'w5',
      word: 'Synthesize',
      pronunciation: 'SIN-thuh-size',
      phonetic: '/ˈsɪnθəsaɪz/',
      partOfSpeech: 'Verb',
      definition: 'Combine ideas into a coherent whole.',
      usage: 'Used when blending research insights.',
      difficulty: DifficultyLevel.advanced,
      categoryId: 'cat_academic',
      categoryName: 'Academic English',
      synonyms: ['Integrate', 'Blend'],
      antonyms: ['Separate', 'Divide'],
      examples: [
        WordExampleModel(
          id: 'e5',
          sentence: 'Her essay synthesizes psychology and design.',
        ),
      ],
    ),
  ];

  group('QuizGenerator (all 6 quiz types)', () {
    final generator = QuizGenerator(random: Random(42));

    for (final type in [
      QuizType.meaning,
      QuizType.synonym,
      QuizType.antonym,
      QuizType.fillInBlank,
      QuizType.correctUsage,
    ]) {
      test('generates valid 4-option multiple choice questions for $type', () {
        final questions = generator.generateMultipleChoice(
          type: type,
          pool: samplePool,
          count: 5,
        );
        expect(questions.length, 5);
        for (final q in questions) {
          expect(q.options.length, 4);
          expect(q.options.toSet().length, 4);
          expect(q.correctIndex, inInclusiveRange(0, 3));
          expect(q.explanation, isNotEmpty);
          if (type == QuizType.fillInBlank) {
            expect(q.prompt, contains('_____'));
          }
          if (type == QuizType.correctUsage) {
            final answer = q.options[q.correctIndex].toLowerCase();
            expect(q.prompt.toLowerCase(), isNot(contains(answer)));
          }
        }
      });
    }

    test('prioritizes same-POS distractors before falling back to other POS', () {
      final questions = generator.generateMultipleChoice(
        type: QuizType.fillInBlank,
        pool: samplePool,
        count: 5,
      );
      // All 4 Adjective targets have 3 other Adjectives available -> Verb 'Synthesize'
      // should never appear as a distractor for an Adjective question!
      for (final q in questions.where((q) => q.wordId != 'w5')) {
        expect(q.options, isNot(contains('Synthesize')));
      }
    });

    test('generates deterministically deranged match round', () {
      final round = generator.generateMatchRound(pool: samplePool, pairCount: 4);
      expect(round.pairs.length, 4);
      expect(round.shuffledMeanings.length, 4);
      expect(round.pairs.map((p) => p.wordId).toSet().length, 4);
      final identicalOrder = List.generate(
        round.pairs.length,
        (i) => round.pairs[i].wordId == round.shuffledMeanings[i].wordId,
      ).every((same) => same);
      expect(identicalOrder, isFalse);
    });
  });
}
