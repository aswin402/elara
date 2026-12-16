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
    DateTime? now,
  });
}
