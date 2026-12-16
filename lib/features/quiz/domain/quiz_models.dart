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

  static QuizType fromString(String value) {
    return QuizType.values.firstWhere(
      (q) => q.name == value,
      orElse: () => QuizType.meaning,
    );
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
