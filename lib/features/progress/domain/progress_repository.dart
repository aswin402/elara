import 'progress_models.dart';

abstract interface class ProgressRepository {
  Future<ProgressStats> getProgressStats({
    required int dailyGoal,
    DateTime? now,
  });
}
