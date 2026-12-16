import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/widgets/elara_widgets.dart';
import '../features/bookmarks/presentation/bookmark_review_screen.dart';
import '../features/bookmarks/presentation/bookmarks_screen.dart';
import '../features/explore/presentation/explore_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/learning/presentation/daily_learning_screen.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/progress/presentation/profile_screen.dart';
import '../features/quiz/domain/quiz_models.dart';
import '../features/quiz/presentation/quiz_screen.dart';
import '../features/revision/domain/revision_repository.dart';
import '../features/revision/presentation/revision_hub_screen.dart';
import '../features/revision/presentation/revision_session_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/vocabulary/presentation/word_detail_screen.dart';
import '../shared/providers/app_providers.dart';
import 'constants/app_routes.dart';
import 'theme/app_colors.dart';
import 'theme/app_spacing.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'elara_root');
  final onboardingNotifier = ValueNotifier<bool>(
    ref.read(userPreferencesProvider).onboardingCompleted,
  );

  ref.listen<bool>(
    userPreferencesProvider.select((p) => p.onboardingCompleted),
    (_, completed) => onboardingNotifier.value = completed,
  );

  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation:
        onboardingNotifier.value ? AppRoutes.home : AppRoutes.onboarding,
    refreshListenable: onboardingNotifier,
    redirect: (context, state) {
      final done = onboardingNotifier.value;
      final location = state.matchedLocation;

      if (location == AppRoutes.root) {
        return done ? AppRoutes.home : AppRoutes.onboarding;
      }
      if (!done && location != AppRoutes.onboarding) {
        return AppRoutes.onboarding;
      }
      if (done && location == AppRoutes.onboarding) {
        return AppRoutes.home;
      }
      return null;
    },
    errorBuilder: (context, state) => Scaffold(
      body: SafeArea(
        child: ElaraEmptyState(
          icon: Icons.explore_off_outlined,
          title: 'Page not found',
          subtitle: 'This reading path is unavailable.',
          actionLabel: 'Return home',
          onAction: () => context.go(AppRoutes.home),
        ),
      ),
    ),
    routes: [
      GoRoute(
        path: AppRoutes.root,
        redirect: (_, __) =>
            onboardingNotifier.value ? AppRoutes.home : AppRoutes.onboarding,
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return _ElaraNavigationShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.explore,
                builder: (context, state) => const ExploreScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.revision,
                builder: (context, state) => const RevisionHubScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.learn,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const DailyLearningScreen(),
      ),
      GoRoute(
        path: AppRoutes.wordDetailPattern,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => WordDetailScreen(
          wordId: Uri.decodeComponent(state.pathParameters['id'] ?? ''),
        ),
      ),
      GoRoute(
        path: AppRoutes.bookmarks,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const BookmarksScreen(),
      ),
      GoRoute(
        path: AppRoutes.bookmarksReview,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const BookmarkReviewScreen(),
      ),
      GoRoute(
        path: AppRoutes.revisionSessionPattern,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final bucket = RevisionBucket.fromString(
            state.pathParameters['bucket'] ?? '',
          );
          return RevisionSessionScreen(bucket: bucket);
        },
      ),
      GoRoute(
        path: AppRoutes.quizPattern,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final type = QuizType.fromString(
            state.pathParameters['type'] ?? '',
          );
          return QuizScreen(quizType: type);
        },
      ),
      GoRoute(
        path: AppRoutes.settings,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    onboardingNotifier.dispose();
  });

  return router;
});

/// Floating glassmorphic bottom navigation bar with pill-shaped book-highlighter
/// active state and zero hard divider lines.
class _ElaraNavigationShell extends StatelessWidget {
  const _ElaraNavigationShell({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const _items = [
    (Icons.home_outlined, Icons.home_rounded, 'Home'),
    (Icons.search_outlined, Icons.search_rounded, 'Explore'),
    (Icons.history_outlined, Icons.history_rounded, 'Revision'),
    (Icons.person_outline_rounded, Icons.person_rounded, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;

    return Scaffold(
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: ClipRRect(
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusXl),
        ),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colors.card.withValues(alpha: 0.84),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppSpacing.radiusXl),
              ),
              boxShadow: colors.dockShadow,
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    for (var i = 0; i < _items.length; i++)
                      Expanded(
                        child: _GlassNavItem(
                          icon: _items[i].$1,
                          selectedIcon: _items[i].$2,
                          label: _items[i].$3,
                          selected: navigationShell.currentIndex == i,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            navigationShell.goBranch(
                              i,
                              initialLocation:
                                  i == navigationShell.currentIndex,
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassNavItem extends StatelessWidget {
  const _GlassNavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;

    return Semantics(
      selected: selected,
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          child: AnimatedContainer(
            duration: AppSpacing.motion(context, AppSpacing.motionFast),
            curve: Curves.easeOut,
            constraints: const BoxConstraints(
              minHeight: AppSpacing.minTouchTarget,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
            decoration: BoxDecoration(
              color: selected ? colors.accentSoft : Colors.transparent,
              borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  selected ? selectedIcon : icon,
                  size: 22,
                  color: selected ? colors.onAccentSoft : colors.outline,
                ),
                const SizedBox(height: 3),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.labelSmall?.copyWith(
                    fontSize: 10.5,
                    letterSpacing: 0.4,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected ? colors.onAccentSoft : colors.outline,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
