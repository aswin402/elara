/// Supported offline quiz formats.
enum QuizType {
  meaning(
    'Choose the Meaning',
    'Match each word to its true definition.',
  ),
  synonym(
    'Choose the Synonym',
    'Recognize words with closely aligned meaning.',
  ),
  antonym(
    'Choose the Antonym',
    'Identify the clear opposite of each word.',
  ),
  fillInBlank(
    'Fill in the Blank',
    'Complete real-world sentences in context.',
  ),
  correctUsage(
    'Identify Correct Usage',
    'Spot which word fits the real-world nuance.',
  ),
  matchPairs(
    'Match Words & Meanings',
    'Pair four words with their matching definitions.',
  );

  const QuizType(this.title, this.subtitle);

  final String title;
  final String subtitle;

  /// True when the question prompt is a full sentence/note rather than a single
  /// display vocabulary word.
  bool get usesSentencePrompt =>
      this == QuizType.fillInBlank || this == QuizType.correctUsage;

  static QuizType fromString(String value) {
    final normalized = value.trim();
    for (final q in QuizType.values) {
      if (q.name == normalized) return q;
    }
    return QuizType.meaning;
  }
}

class QuizQuestion {
  const QuizQuestion({
    required this.wordId,
    required this.type,
    required this.prompt,
    this.subtitle,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String wordId;
  final QuizType type;
  final String prompt;
  final String? subtitle;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}

class MatchPairItem {
  const MatchPairItem({
    required this.wordId,
    required this.word,
    required this.meaning,
  });

  final String wordId;
  final String word;
  final String meaning;
}

class MatchQuizRound {
  const MatchQuizRound({
    required this.pairs,
    required this.shuffledMeanings,
  });

  final List<MatchPairItem> pairs;
  final List<MatchPairItem> shuffledMeanings;
}

class QuizResultSummary {
  const QuizResultSummary({
    required this.id,
    required this.quizType,
    required this.score,
    required this.totalQuestions,
    required this.completedAt,
  });

  final String id;
  final QuizType quizType;
  final int score;
  final int totalQuestions;
  final DateTime completedAt;

  double get accuracy => totalQuestions == 0 ? 0 : score / totalQuestions;
}
