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
import '../features/settings/presentation/settings_screen.dart';
import '../features/vocabulary/presentation/word_detail_screen.dart';
import '../shared/models/user_preferences.dart';
import '../shared/providers/app_providers.dart';
import 'constants/app_routes.dart';
import 'theme/app_colors.dart';
import 'theme/app_spacing.dart';
import 'theme/app_style_tokens.dart';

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

/// Customizable 3-tab bottom navigation shell supporting Frosted Glass,
/// Floating Pill, and Solid Bar styles.
class _ElaraNavigationShell extends StatelessWidget {
  const _ElaraNavigationShell({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const _items = [
    (Icons.home_outlined, Icons.home_rounded, 'Home'),
    (Icons.search_outlined, Icons.search_rounded, 'Explore'),
    (Icons.person_outline_rounded, Icons.person_rounded, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;
    final styles = context.elaraStyles;

    final navRow = Row(
      children: [
        for (var i = 0; i < _items.length; i++)
          Expanded(
            child: _NavDestinationItem(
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
          ),
      ],
    );

    final bottomBar = switch (styles.navBarStyle) {
      NavBarStylePreset.frostedGlass => ClipRRect(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(styles.radiusXl),
          ),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.card.withValues(alpha: 0.84),
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(styles.radiusXl),
                ),
                boxShadow: colors.dockShadow,
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: 10,
                  ),
                  child: navRow,
                ),
              ),
            ),
          ),
        ),
      NavBarStylePreset.floatingCapsule => SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(
                  styles.buttonRadius.clamp(14.0, 32.0),
                ),
                boxShadow: colors.elevatedShadow,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(
                  styles.buttonRadius.clamp(14.0, 32.0),
                ),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.card.withValues(alpha: 0.90),
                      borderRadius: BorderRadius.circular(
                        styles.buttonRadius.clamp(14.0, 32.0),
                      ),
                      border: Border.all(color: colors.ghostBorder),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: 8,
                      ),
                      child: navRow,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      NavBarStylePreset.solidMinimal => DecoratedBox(
          decoration: BoxDecoration(
            color: colors.card,
            border: Border(top: BorderSide(color: colors.ghostBorder)),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: 9,
              ),
              child: navRow,
            ),
          ),
        ),
    };

    return Scaffold(
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: bottomBar,
    );
  }
}

class _NavDestinationItem extends StatelessWidget {
  const _NavDestinationItem({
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
    final styles = context.elaraStyles;
    final pillRadius = BorderRadius.circular(styles.buttonRadius);

    return Semantics(
      selected: selected,
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: pillRadius,
          child: AnimatedContainer(
            duration: AppSpacing.motion(context, AppSpacing.motionFast),
            curve: Curves.easeOut,
            constraints: const BoxConstraints(
              minHeight: AppSpacing.minTouchTarget,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: selected ? colors.accentSoft : Colors.transparent,
              borderRadius: pillRadius,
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
