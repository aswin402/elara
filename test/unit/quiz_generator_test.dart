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
      usage: 'Describes someone who handles setbacks calmly.',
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
          count: 4,
        );
        expect(questions, isNotEmpty);
        for (final q in questions) {
          expect(q.options.length, 4);
          expect(q.options.toSet().length, 4);
          expect(q.correctIndex, inInclusiveRange(0, 3));
          expect(q.explanation, isNotEmpty);
          if (type == QuizType.fillInBlank) {
            expect(q.prompt, contains('_____'));
          }
        }
      });
    }

    test('generates match pairs for QuizType.matchPairs', () {
      final pairs = generator.generateMatchPairs(pool: samplePool, pairCount: 4);
      expect(pairs.length, 4);
      expect(pairs.map((p) => p.wordId).toSet().length, 4);
    });
  });
}
