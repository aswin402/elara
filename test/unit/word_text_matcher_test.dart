import 'dart:convert';
import 'dart:io';

import 'package:elara/core/utils/word_text_matcher.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('WordTextMatcher morphological & span matching', () {
    test('highlights multi-word idiom with inflected leading verb', () {
      const sentence =
          'Reading between the lines of her polite email, he realized she needed more time.';
      final res = WordTextMatcher.matchSpans(
        text: sentence,
        targetWord: 'Read between the lines',
      );
      expect(res.spans.length, 1);
      expect(
        res.displayText.substring(res.spans.first.start, res.spans.first.end),
        'Reading between the lines',
      );
    });

    test('matches silent-e, consonant-y, and -nt/-nce inflections accurately', () {
      expect(
        WordTextMatcher.blankAllOccurrences(
          sentence: 'Her essay synthesizes psychology and design.',
          targetWord: 'Synthesize',
        ),
        'Her essay _____ psychology and design.',
      );
      expect(
        WordTextMatcher.blankAllOccurrences(
          sentence: 'They leveraged local partnerships to grow.',
          targetWord: 'Leverage',
        ),
        'They _____ local partnerships to grow.',
      );
      expect(
        WordTextMatcher.blankAllOccurrences(
          sentence: 'The cabin felt cozier after dusk.',
          targetWord: 'Cozy',
        ),
        'The cabin felt _____ after dusk.',
      );
      expect(
        WordTextMatcher.blankAllOccurrences(
          sentence: 'Streamlining your checklist saves energy.',
          targetWord: 'Streamline',
        ),
        '_____ your checklist saves energy.',
      );
    });

    test('avoids false-positive prefix matches from naive stem slicing', () {
      final candid = WordTextMatcher.matchSpans(
        text: 'The candidate shared candies before the interview.',
        targetWord: 'Candid',
      );
      expect(candid.spans, isEmpty);

      final serene = WordTextMatcher.matchSpans(
        text: 'A midnight serenade echoed across the courtyard.',
        targetWord: 'Serene',
      );
      expect(serene.spans, isEmpty);
    });

    test('blanks ALL occurrences in a sentence so answers never leak', () {
      final blanked = WordTextMatcher.blankAllOccurrences(
        sentence: 'Be mindful of time, and stay mindful of others.',
        targetWord: 'Mindful',
      );
      expect(blanked, 'Be _____ of time, and stay _____ of others.');
    });

    test('supports explicit [[...]] editorial span markers', () {
      final res = WordTextMatcher.matchSpans(
        text: 'She showed [[quiet grit]] under pressure.',
        targetWord: 'Grit',
      );
      expect(res.displayText, 'She showed quiet grit under pressure.');
      expect(res.spans.length, 1);
      expect(
        res.displayText.substring(res.spans.first.start, res.spans.first.end),
        'quiet grit',
      );
    });

    test('matches at least one example for EVERY word in bundled seed catalog', () {
      final decoded = jsonDecode(
        File('assets/data/seed_vocabulary.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      final words = decoded['words'] as List<dynamic>;

      for (final raw in words) {
        final w = raw as Map<String, dynamic>;
        final wordText = w['word'] as String;
        final examples = w['examples'] as List<dynamic>;
        final anyMatched = examples.any((e) {
          final sentence = (e as Map<String, dynamic>)['sentence'] as String;
          return WordTextMatcher.blankAllOccurrences(
                sentence: sentence,
                targetWord: wordText,
              ) !=
              null;
        });
        expect(
          anyMatched,
          isTrue,
          reason: 'No example matched "$wordText" via WordTextMatcher',
        );
      }
    });

    test('sanitizes usage prompts so zero bundled words leak into correctUsage quizzes', () {
      final decoded = jsonDecode(
        File('assets/data/seed_vocabulary.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      final words = decoded['words'] as List<dynamic>;

      for (final raw in words) {
        final w = raw as Map<String, dynamic>;
        final wordText = w['word'] as String;
        final usage = w['usage'] as String;
        final sanitized = WordTextMatcher.sanitizeUsagePrompt(
          usage: usage,
          targetWord: wordText,
        );
        final leaked = WordTextMatcher.matchSpans(
          text: sanitized,
          targetWord: wordText,
        );
        expect(
          leaked.spans,
          isEmpty,
          reason: 'Sanitized usage for "$wordText" still leaked: $sanitized',
        );
      }
    });

    test('ensureTerminalPunctuation avoids double punctuation', () {
      expect(WordTextMatcher.ensureTerminalPunctuation('Calm mind'), 'Calm mind.');
      expect(WordTextMatcher.ensureTerminalPunctuation('Calm mind.'), 'Calm mind.');
      expect(WordTextMatcher.ensureTerminalPunctuation('Why wait?'), 'Why wait?');
    });
  });
}
