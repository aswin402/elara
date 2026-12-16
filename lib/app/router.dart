import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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
import 'theme/app_colors.dart';
import 'theme/app_spacing.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final appRouterProvider = Provider<GoRouter>((ref) {
  final initialOnboardingDone =
      ref.read(userPreferencesProvider).onboardingCompleted;

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: initialOnboardingDone ? '/home' : '/onboarding',
    routes: [
      GoRoute(
        path: '/onboarding',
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
                path: '/home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/explore',
                builder: (context, state) => const ExploreScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/revision',
                builder: (context, state) => const RevisionHubScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/learn',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const DailyLearningScreen(),
      ),
      GoRoute(
        path: '/word/:wordId',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => WordDetailScreen(
          wordId: state.pathParameters['wordId']!,
        ),
      ),
      GoRoute(
        path: '/bookmarks',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const BookmarksScreen(),
      ),
      GoRoute(
        path: '/bookmarks/review',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const BookmarkReviewScreen(),
      ),
      GoRoute(
        path: '/revision/session/:bucket',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final raw = state.pathParameters['bucket'] ?? 'due';
          final bucket = RevisionBucket.values.firstWhere(
            (b) => b.name == raw,
            orElse: () => RevisionBucket.due,
          );
          return RevisionSessionScreen(bucket: bucket);
        },
      ),
      GoRoute(
        path: '/quiz/:type',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final type = QuizType.fromString(
            state.pathParameters['type'] ?? 'meaning',
          );
          return QuizScreen(quizType: type);
        },
      ),
      GoRoute(
        path: '/settings',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );
});

/// Floating glassmorphic bottom navigation bar with pill-shaped book-highlighter
/// active state and zero hard divider lines.
class _ElaraNavigationShell extends StatelessWidget {
  const _ElaraNavigationShell({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const _items = [
    (Icons.home_outlined, Icons.home_rounded, 'Home'),
    (Icons.search_rounded, Icons.search_rounded, 'Explore'),
    (Icons.history_rounded, Icons.history_rounded, 'Revision'),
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
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 32,
                  offset: const Offset(0, -10),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    for (var i = 0; i < _items.length; i++)
                      _GlassNavItem(
                        icon: _items[i].$1,
                        selectedIcon: _items[i].$2,
                        label: _items[i].$3,
                        selected: navigationShell.currentIndex == i,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          navigationShell.goBranch(
                            i,
                            initialLocation: i == navigationShell.currentIndex,
                          );
                        },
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
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        child: AnimatedContainer(
          duration: AppSpacing.motion(context, AppSpacing.motionFast),
          curve: Curves.easeOut,
          constraints: const BoxConstraints(minWidth: 68, minHeight: 50),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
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
    );
  }
}
