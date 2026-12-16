import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/constants/app_constants.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/widgets/elara_widgets.dart';
import '../../../shared/providers/app_providers.dart';
import '../../../shared/widgets/word_reading_view.dart';
import '../domain/daily_learning_repository.dart';

/// Distraction-free full-screen Daily Vocabulary exhibit with glassmorphic
/// bottom controls and smooth book-like paging.
class DailyLearningScreen extends ConsumerStatefulWidget {
  const DailyLearningScreen({super.key});

  @override
  ConsumerState<DailyLearningScreen> createState() =>
      _DailyLearningScreenState();
}

class _DailyLearningScreenState extends ConsumerState<DailyLearningScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;
  bool _initializedIndex = false;
  bool _showCompletion = false;
  bool _marking = false;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _syncInitialPage(DailySession session) {
    if (_initializedIndex || session.items.isEmpty) return;
    _initializedIndex = true;
    final firstUnfinished = session.items.indexWhere((i) => !i.completed);
    final initial = firstUnfinished >= 0 ? firstUnfinished : 0;
    _currentIndex = initial;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_pageController.hasClients && initial > 0) {
        _pageController.jumpToPage(initial);
      }
    });
  }

  void _goToPage(int index, int total) {
    if (index < 0 || index >= total) return;
    HapticFeedback.selectionClick();
    setState(() => _currentIndex = index);
    if (_pageController.hasClients) {
      _pageController.animateToPage(
        index,
        duration: AppSpacing.motion(context, AppSpacing.motionNormal),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _toggleBookmark(String wordId) async {
    HapticFeedback.selectionClick();
    final saved =
        await ref.read(bookmarkRepositoryProvider).toggleBookmark(wordId);
    bumpDataRefresh(ref);
    if (mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content:
                Text(saved ? 'Saved to bookmarks' : 'Removed from bookmarks'),
            duration: const Duration(seconds: 2),
          ),
        );
    }
  }

  Future<void> _markCurrentLearned(DailySession session) async {
    if (_marking || session.items.isEmpty) return;
    final item = session.items[_currentIndex];

    setState(() => _marking = true);
    try {
      HapticFeedback.mediumImpact();
      await ref.read(dailyLearningRepositoryProvider).markWordLearned(
            wordId: item.word.id,
            dailyGoal: session.dailyGoal,
          );
      bumpDataRefresh(ref);

      final isLast = _currentIndex >= session.items.length - 1;
      if (isLast) {
        if (mounted) {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          setState(() => _showCompletion = true);
        }
      } else {
        _goToPage(_currentIndex + 1, session.items.length);
      }
    } finally {
      if (mounted) setState(() => _marking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;
    final sessionAsync = ref.watch(todaySessionProvider);

    return sessionAsync.when(
      skipLoadingOnReload: true,
      skipLoadingOnRefresh: true,
      loading: () => const Scaffold(
        body: ElaraLoadingState(message: 'Opening today’s words…'),
      ),
      error: (err, _) => Scaffold(
        appBar: AppBar(),
        body: ElaraErrorState(
          message: err.toString(),
          onRetry: () => bumpDataRefresh(ref),
        ),
      ),
      data: (session) {
        if (session.items.isEmpty) {
          return Scaffold(
            appBar: AppBar(),
            body: ElaraEmptyState(
              icon: Icons.menu_book_outlined,
              title: 'No words available',
              subtitle: 'Your local vocabulary catalog appears to be empty.',
              actionLabel: 'Back home',
              onAction: () => context.pop(),
            ),
          );
        }

        _syncInitialPage(session);

        if (_showCompletion) {
          return _SessionCompletedView(
            wordsCount: session.totalCount,
            onQuickQuiz: () {
              context.pop();
              context.push('/quiz/meaning');
            },
            onReturnHome: () => context.pop(),
          );
        }

        final safeIndex = _currentIndex.clamp(0, session.items.length - 1);
        final activeItem = session.items[safeIndex];
        final isLast = safeIndex == session.items.length - 1;

        return Scaffold(
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                // Airy header with slim progress indicator
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 6, 12, 4),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => context.pop(),
                        icon: const Icon(Icons.close_rounded),
                        tooltip: 'Close session',
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Column(
                            children: [
                              Text(
                                'Word ${safeIndex + 1} of ${session.items.length}',
                                style: context.textTheme.labelMedium?.copyWith(
                                  letterSpacing: 0.4,
                                ),
                              ),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.radiusPill,
                                ),
                                child: LinearProgressIndicator(
                                  value: (safeIndex + 1) / session.items.length,
                                  minHeight: 3.5,
                                  backgroundColor: colors.surfaceMid,
                                  valueColor:
                                      AlwaysStoppedAnimation(colors.accent),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => _toggleBookmark(activeItem.word.id),
                        icon: Icon(
                          activeItem.word.isBookmarked
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_outline_rounded,
                          color: activeItem.word.isBookmarked
                              ? colors.accent
                              : colors.textSecondary,
                        ),
                        tooltip: activeItem.word.isBookmarked
                            ? 'Remove bookmark'
                            : 'Bookmark word',
                      ),
                    ],
                  ),
                ),

                // Main word exhibit
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: session.items.length,
                    onPageChanged: (index) {
                      setState(() => _currentIndex = index);
                    },
                    itemBuilder: (context, index) {
                      return WordReadingView(word: session.items[index].word);
                    },
                  ),
                ),
              ],
            ),
          ),

          // Translucent glassmorphic bottom dock (borderless, floating feel)
          bottomNavigationBar: ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppSpacing.radiusXl),
            ),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.card.withValues(alpha: 0.88),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 28,
                      offset: const Offset(0, -8),
                    ),
                  ],
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
                    child: Row(
                      children: [
                        _CircularStepButton(
                          icon: Icons.chevron_left_rounded,
                          tooltip: 'Previous word',
                          onPressed: safeIndex > 0
                              ? () => _goToPage(
                                    safeIndex - 1,
                                    session.items.length,
                                  )
                              : null,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: ElaraPrimaryButton(
                            icon: activeItem.completed
                                ? Icons.check_rounded
                                : Icons.done_rounded,
                            label: activeItem.completed
                                ? (isLast ? 'Finish session' : 'Next word')
                                : (isLast
                                    ? 'Mark learned & finish'
                                    : 'Mark as learned'),
                            onPressed: _marking
                                ? null
                                : () => _markCurrentLearned(session),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        _CircularStepButton(
                          icon: Icons.chevron_right_rounded,
                          tooltip: 'Next word',
                          onPressed: !isLast
                              ? () => _goToPage(
                                    safeIndex + 1,
                                    session.items.length,
                                  )
                              : null,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CircularStepButton extends StatelessWidget {
  const _CircularStepButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;
    final enabled = onPressed != null;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: colors.surfaceLow,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 52,
            height: 52,
            child: Icon(
              icon,
              color: enabled
                  ? colors.textPrimary
                  : colors.outline.withValues(alpha: 0.35),
            ),
          ),
        ),
      ),
    );
  }
}

class _SessionCompletedView extends ConsumerWidget {
  const _SessionCompletedView({
    required this.wordsCount,
    required this.onQuickQuiz,
    required this.onReturnHome,
  });

  final int wordsCount;
  final VoidCallback onQuickQuiz;
  final VoidCallback onReturnHome;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.elaraColors;
    final stats = ref.watch(progressStatsProvider).valueOrNull;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: colors.accentSoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check_rounded,
                  size: 34,
                  color: colors.onAccentSoft,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Session complete',
                style: context.textTheme.displayMedium?.copyWith(fontSize: 30),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                AppConstants.tagline,
                style: context.textTheme.bodyLarge?.copyWith(
                  color: colors.accent,
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'You explored $wordsCount words today.${stats != null && stats.currentStreak > 0 ? ' Your learning streak is now ${stats.currentStreak} ${stats.currentStreak == 1 ? 'day' : 'days'}.' : ''}',
                style: context.textTheme.bodyMedium?.copyWith(
                  color: colors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElaraPrimaryButton(
                  label: 'Practice with a quick quiz',
                  onPressed: onQuickQuiz,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: onReturnHome,
                  child: const Text('Return home'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
