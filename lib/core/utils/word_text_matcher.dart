import 'dart:ui' show TextRange;

/// Single-source-of-truth token & English morphological matcher used for both
/// editorial target-word highlighting and offline fill-in-the-blank / usage
/// sanitization.
///
/// Replaces ad-hoc regex stem slicing with:
/// 1. Explicit `[[...]]` inline span markers when present in editorial copy.
/// 2. Deterministic Unicode-aware tokenization + English inflection generation
///    (handling silent-e, consonant+y, CVC doubling, multi-word idioms where
///    the leading verb inflects, and common irregular forms) without false-
///    positive prefix matches (e.g. `candid` will never match `candidate`).
abstract final class WordTextMatcher {
  static const String blankToken = '_____';

  /// Parses explicit `[[highlighted]]` markers if present, returning clean
  /// display text alongside exact [TextRange] spans.
  static ({String cleanText, List<TextRange> explicitSpans}) parseMarkedText(
    String raw,
  ) {
    if (!raw.contains('[[')) {
      return (cleanText: raw, explicitSpans: const []);
    }

    final buffer = StringBuffer();
    final spans = <TextRange>[];
    var cursor = 0;

    while (cursor < raw.length) {
      final open = raw.indexOf('[[', cursor);
      if (open == -1) {
        buffer.write(raw.substring(cursor));
        break;
      }
      final close = raw.indexOf(']]', open + 2);
      if (close == -1) {
        buffer.write(raw.substring(cursor));
        break;
      }
      buffer.write(raw.substring(cursor, open));
      final start = buffer.length;
      final inner = raw.substring(open + 2, close);
      buffer.write(inner);
      final end = buffer.length;
      if (end > start) {
        spans.add(TextRange(start: start, end: end));
      }
      cursor = close + 2;
    }

    return (cleanText: buffer.toString(), explicitSpans: spans);
  }

  /// Finds all non-overlapping occurrences of [targetWord] (including valid
  /// English inflections and inflected multi-word expressions) inside [text].
  static ({String displayText, List<TextRange> spans}) matchSpans({
    required String text,
    required String targetWord,
  }) {
    final parsed = parseMarkedText(text);
    final displayText = parsed.cleanText;
    if (parsed.explicitSpans.isNotEmpty) {
      return (displayText: displayText, spans: parsed.explicitSpans);
    }

    final targetTokens = _tokenize(targetWord);
    if (targetTokens.isEmpty) {
      return (displayText: displayText, spans: const []);
    }

    final textTokens = _tokenize(displayText);
    if (textTokens.length < targetTokens.length) {
      return (displayText: displayText, spans: const []);
    }

    final targetForms = targetTokens
        .map((t) => _inflectedForms(t.lower))
        .toList(growable: false);

    final matches = <TextRange>[];
    final windowSize = targetTokens.length;
    var i = 0;

    while (i <= textTokens.length - windowSize) {
      var allMatched = true;
      for (var j = 0; j < windowSize; j++) {
        final candidate = textTokens[i + j];
        if (!targetForms[j].contains(candidate.lower)) {
          allMatched = false;
          break;
        }
        // Ensure multi-word spans don't leap across sentence-ending punctuation.
        if (j > 0) {
          final between = displayText.substring(
            textTokens[i + j - 1].end,
            candidate.start,
          );
          if (_containsClauseBreak(between)) {
            allMatched = false;
            break;
          }
        }
      }

      if (allMatched) {
        matches.add(
          TextRange(
            start: textTokens[i].start,
            end: textTokens[i + windowSize - 1].end,
          ),
        );
        i += windowSize;
      } else {
        i++;
      }
    }

    return (displayText: displayText, spans: matches);
  }

  /// Replaces EVERY matched occurrence of [targetWord] in [sentence] with
  /// [blankToken], returning `null` if no occurrence was found.
  static String? blankAllOccurrences({
    required String sentence,
    required String targetWord,
  }) {
    final result = matchSpans(text: sentence, targetWord: targetWord);
    if (result.spans.isEmpty) return null;

    var out = result.displayText;
    for (var i = result.spans.length - 1; i >= 0; i--) {
      final span = result.spans[i];
      out = out.replaceRange(span.start, span.end, blankToken);
    }
    return out;
  }

  /// Sanitizes a usage note for `QuizType.correctUsage` so the target word
  /// (and any inflections of it) never leak inside the prompt text.
  static String sanitizeUsagePrompt({
    required String usage,
    required String targetWord,
  }) {
    return blankAllOccurrences(sentence: usage, targetWord: targetWord) ??
        parseMarkedText(usage).cleanText;
  }

  /// Appends a terminal period only if [text] does not already end with
  /// sentence-closing punctuation.
  static String ensureTerminalPunctuation(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return trimmed;
    final last = trimmed[trimmed.length - 1];
    if (last == '.' || last == '!' || last == '?' || last == '…') {
      return trimmed;
    }
    return '$trimmed.';
  }

  static List<_WordToken> _tokenize(String input) {
    final tokens = <_WordToken>[];
    final len = input.length;
    var i = 0;

    while (i < len) {
      if (!_isWordChar(input.codeUnitAt(i))) {
        i++;
        continue;
      }
      final start = i;
      i++;
      while (i < len) {
        final code = input.codeUnitAt(i);
        if (_isWordChar(code)) {
          i++;
        } else if ((code == 0x27 || code == 0x2019 || code == 0x2D) &&
            i + 1 < len &&
            _isWordChar(input.codeUnitAt(i + 1))) {
          // Keep internal apostrophes/hyphens (e.g. "don't", "well-known").
          i++;
        } else {
          break;
        }
      }
      final raw = input.substring(start, i);
      tokens.add(_WordToken(start: start, end: i, lower: raw.toLowerCase()));
    }
    return tokens;
  }

  static bool _isWordChar(int codeUnit) {
    // ASCII letters & digits
    if ((codeUnit >= 0x41 && codeUnit <= 0x5A) ||
        (codeUnit >= 0x61 && codeUnit <= 0x7A) ||
        (codeUnit >= 0x30 && codeUnit <= 0x39)) {
      return true;
    }
    // Extended Latin letters (accented words like naïve, café, résumé)
    if ((codeUnit >= 0x00C0 && codeUnit <= 0x024F) &&
        codeUnit != 0x00D7 &&
        codeUnit != 0x00F7) {
      return true;
    }
    return false;
  }

  static bool _containsClauseBreak(String separator) {
    for (var i = 0; i < separator.length; i++) {
      final ch = separator[i];
      if (ch == '.' || ch == '!' || ch == '?' || ch == ';' || ch == '\n') {
        return true;
      }
    }
    return false;
  }

  static Set<String> _inflectedForms(String lemma) {
    final forms = <String>{
      lemma,
      "$lemma's",
      '$lemma’s',
      "${lemma}s'",
      '${lemma}s’',
      '${lemma}s',
      '${lemma}es',
      '${lemma}ed',
      '${lemma}d',
      '${lemma}ing',
      '${lemma}er',
      '${lemma}est',
      '${lemma}ly',
      '${lemma}ness',
      '${lemma}ment',
    };

    // Irregular forms (critical for idioms like "read between the lines", "take stock").
    final irregular = _irregularForms[lemma];
    if (irregular != null) {
      forms.addAll(irregular);
    }

    // Silent -e rules: synthesize -> synthesizing/synthesized; subtle -> subtly.
    if (lemma.endsWith('e') && lemma.length >= 3) {
      final base = lemma.substring(0, lemma.length - 1);
      forms.addAll([
        '${base}ing',
        '${base}ed',
        '${base}er',
        '${base}est',
        '${base}es',
        '${base}y',
      ]);
      if (lemma.endsWith('le') && lemma.length >= 4) {
        forms.add('${lemma.substring(0, lemma.length - 1)}y');
      }
    }

    // Consonant + y rules: cozy -> cozier/coziest/cozily/coziness; clarify -> clarifies/clarified.
    if (lemma.endsWith('y') &&
        lemma.length >= 3 &&
        !_isVowel(lemma.codeUnitAt(lemma.length - 2))) {
      final base = lemma.substring(0, lemma.length - 1);
      forms.addAll([
        '${base}ies',
        '${base}ied',
        '${base}ier',
        '${base}iest',
        '${base}ily',
        '${base}iness',
      ]);
    }

    // CVC consonant doubling: stop -> stopped/stopping; plan -> planned/planning.
    if (lemma.length >= 3) {
      final last = lemma.codeUnitAt(lemma.length - 1);
      final prev = lemma.codeUnitAt(lemma.length - 2);
      final prev2 = lemma.codeUnitAt(lemma.length - 3);
      if (!_isVowel(last) &&
          last != 0x77 && // w
          last != 0x78 && // x
          last != 0x79 && // y
          _isVowel(prev) &&
          !_isVowel(prev2)) {
        final doubled = '$lemma${lemma[lemma.length - 1]}';
        forms.addAll([
          '${doubled}ed',
          '${doubled}ing',
          '${doubled}er',
          '${doubled}est',
        ]);
      }
    }

    // -ic -> -ically (pragmatic -> pragmatically).
    if (lemma.endsWith('ic') && lemma.length >= 4) {
      forms.add('${lemma}ally');
    }

    // -nt / -t -> -nce / -ncy (resilient -> resilience, eloquent -> eloquence).
    if (lemma.endsWith('nt') && lemma.length >= 5) {
      final base = lemma.substring(0, lemma.length - 1);
      forms.addAll(['${base}ce', '${base}cy']);
    }

    return forms;
  }

  static bool _isVowel(int code) {
    return code == 0x61 || // a
        code == 0x65 || // e
        code == 0x69 || // i
        code == 0x6F || // o
        code == 0x75; // u
  }

  static const Map<String, List<String>> _irregularForms = {
    'be': ['am', 'is', 'are', 'was', 'were', 'been', 'being'],
    'have': ['has', 'had', 'having'],
    'do': ['does', 'did', 'done', 'doing'],
    'go': ['goes', 'went', 'gone', 'going'],
    'take': ['takes', 'took', 'taken', 'taking'],
    'make': ['makes', 'made', 'making'],
    'break': ['breaks', 'broke', 'broken', 'breaking'],
    'cut': ['cuts', 'cutting'],
    'keep': ['keeps', 'kept', 'keeping'],
    'read': ['reads', 'reading'],
    'speak': ['speaks', 'spoke', 'spoken', 'speaking'],
    'draw': ['draws', 'drew', 'drawn', 'drawing'],
    'bite': ['bites', 'bit', 'bitten', 'biting'],
    'come': ['comes', 'came', 'coming'],
    'get': ['gets', 'got', 'gotten', 'getting'],
    'give': ['gives', 'gave', 'given', 'giving'],
    'think': ['thinks', 'thought', 'thinking'],
    'bring': ['brings', 'brought', 'bringing'],
    'see': ['sees', 'saw', 'seen', 'seeing'],
    'run': ['runs', 'ran', 'running'],
    'put': ['puts', 'putting'],
    'set': ['sets', 'setting'],
    'hit': ['hits', 'hitting'],
    'fall': ['falls', 'fell', 'fallen', 'falling'],
    'hold': ['holds', 'held', 'holding'],
    'stand': ['stands', 'stood', 'standing'],
    'strike': ['strikes', 'struck', 'striking'],
    'bear': ['bears', 'bore', 'borne', 'bearing'],
    'find': ['finds', 'found', 'finding'],
    'leave': ['leaves', 'left', 'leaving'],
    'lead': ['leads', 'led', 'leading'],
    'pay': ['pays', 'paid', 'paying'],
    'say': ['says', 'said', 'saying'],
    'show': ['shows', 'shown', 'showing'],
    'throw': ['throws', 'threw', 'thrown', 'throwing'],
    'write': ['writes', 'wrote', 'written', 'writing'],
    'grow': ['grows', 'grew', 'grown', 'growing'],
    'know': ['knows', 'knew', 'known', 'knowing'],
  };
}

class _WordToken {
  const _WordToken({
    required this.start,
    required this.end,
    required this.lower,
  });

  final int start;
  final int end;
  final String lower;
}
