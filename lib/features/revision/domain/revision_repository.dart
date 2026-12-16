import '../../../shared/models/vocabulary_models.dart';
import 'spaced_repetition_engine.dart';

enum RevisionBucket {
  due('Due for review', 'Scheduled by spaced repetition'),
  forgotten('Forgotten words', 'Words that slipped during recall'),
  difficult('Difficult words', 'Words needing extra reinforcement'),
  learned('Learned words', 'Refresh words you already know');

  const RevisionBucket(this.title, this.subtitle);

  final String title;
  final String subtitle;

  static RevisionBucket fromString(String value) {
    final normalized = value.trim().toLowerCase();
    for (final bucket in RevisionBucket.values) {
      if (bucket.name == normalized) return bucket;
    }
    return RevisionBucket.due;
  }
}

class RevisionOverview {
  const RevisionOverview({
    required this.dueCount,
    required this.forgottenCount,
    required this.difficultCount,
    required this.learnedCount,
  });

  final int dueCount;
  final int forgottenCount;
  final int difficultCount;
  final int learnedCount;

  int countFor(RevisionBucket bucket) => switch (bucket) {
        RevisionBucket.due => dueCount,
        RevisionBucket.forgotten => forgottenCount,
        RevisionBucket.difficult => difficultCount,
        RevisionBucket.learned => learnedCount,
      };
}

abstract interface class RevisionRepository {
  Future<RevisionOverview> getOverview({DateTime? now});

  Future<List<WordDetailModel>> getWordsForBucket(
    RevisionBucket bucket, {
    DateTime? now,
  });

  Future<SpacedRepetitionUpdate> recordReview({
    required String wordId,
    required ReviewConfidence rating,
    int? dailyGoal,
    DateTime? now,
  });
}
