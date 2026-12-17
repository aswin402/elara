import '../../features/quiz/domain/quiz_models.dart';

/// Centralized, strongly-typed route definitions for ELARA.
abstract final class AppRoutes {
  static const String root = '/';
  static const String onboarding = '/onboarding';
  static const String home = '/home';
  static const String explore = '/explore';
  static const String profile = '/profile';
  static const String learn = '/learn';
  static const String wordDetailPattern = '/word/:id';
  static const String bookmarks = '/bookmarks';
  static const String bookmarksReview = '/bookmarks/review';
  static const String quizPattern = '/quiz/:type';
  static const String settings = '/settings';

  static String wordDetail(String wordId) =>
      '/word/${Uri.encodeComponent(wordId)}';

  static String quiz(QuizType type) => '/quiz/${type.name}';
}
