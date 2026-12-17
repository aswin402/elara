import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/constants/app_constants.dart';
import '../../../app/constants/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/widgets/elara_icons.dart';
import '../../../core/widgets/elara_widgets.dart';
import '../../../shared/providers/app_providers.dart';
import '../../../shared/widgets/word_reading_view.dart';
import '../../quiz/domain/quiz_models.dart';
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
  bool _togglingBookmark = false;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _scheduleInitialSync(DailySession session) {
    if (_initializedIndex || session.items.isEmpty) return;
    _initializedIndex = true;
    final firstUnfinished = session.items.indexWhere((i) => !i.completed);
    final initial = firstUnfinished >= 0 ? firstUnfinished : 0;
    if (initial == 0) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() => _currentIndex = initial);
      if (_pageController.hasClients) {
        _pageController.jumpToPage(initial);
      }
    });
  }

  void _goToPage(int index, int total) {
    if (!mounted || index < 0 || index >= total) return;
    HapticFeedback.selectionClick();
    if (_pageController.hasClients) {
      _pageController.animateToPage(
        index,
        duration: AppSpacing.motion(context, AppSpacing.motionNormal),
        curve: Curves.easeOutCubic,
      );
    } else {
      setState(() => _currentIndex = index);
    }
  }

  Future<void> _toggleBookmark(String wordId) async {
    if (_togglingBookmark) return;
    _togglingBookmark = true;
    HapticFeedback.selectionClick();
    try {
      final saved =
          await ref.read(bookmarkRepositoryProvider).toggleBookmark(wordId);
      if (!mounted) return;
      bumpDataRefresh(ref);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content:
                Text(saved ? 'Saved to bookmarks' : 'Removed from bookmarks'),
            duration: const Duration(seconds: 2),
          ),
        );
    } finally {
      _togglingBookmark = false;
    }
  }

  Future<void> _handlePrimaryAction(DailySession session) async {
    if (_marking || session.items.isEmpty) return;
    final safeIndex = _currentIndex.clamp(0, session.items.length - 1);
    final item = session.items[safeIndex];
    final isLast = safeIndex >= session.items.length - 1;

    // Avoid redundant SQLite transaction if the word is already learned.
    if (item.completed) {
      if (isLast) {
        final nextUnfinished = session.items.indexWhere((i) => !i.completed);
        if (nextUnfinished >= 0) {
          _goToPage(nextUnfinished, session.items.length);
        } else {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          setState(() => _showCompletion = true);
        }
      } else {
        _goToPage(safeIndex + 1, session.items.length);
      }
      return;
    }

    setState(() => _marking = true);
    try {
      HapticFeedback.mediumImpact();
      await ref.read(dailyLearningRepositoryProvider).markWordLearned(
            wordId: item.word.id,
            dailyGoal: session.dailyGoal,
          );
      if (!mounted) return;
      bumpDataRefresh(ref);

      // Check if any OTHER words in today's session are still unfinished before
      // declaring the entire session complete.
      final remainingIndex = session.items.indexWhere(
        (i) => i.word.id != item.word.id && !i.completed,
      );

      if (remainingIndex == -1) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        setState(() => _showCompletion = true);
      } else if (!isLast) {
        _goToPage(safeIndex + 1, session.items.length);
      } else {
        _goToPage(remainingIndex, session.items.length);
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Could not save progress. Please try again.'),
            duration: Duration(seconds: 2),
          ),
        );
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

        _scheduleInitialSync(session);

        if (_showCompletion) {
          return _SessionCompletedView(
            wordsCount: session.completedCount > 0
                ? session.completedCount
                : session.totalCount,
            onQuickQuiz: () =>
                context.pushReplacement(AppRoutes.quiz(QuizType.meaning)),
            onReturnHome: () => context.pop(),
          );
        }

        final safeIndex = _currentIndex.clamp(0, session.items.length - 1);
        final activeItem = session.items[safeIndex];
        final isLast = safeIndex == session.items.length - 1;
        final remainingOthers = session.items
            .where((i) => i.word.id != activeItem.word.id && !i.completed)
            .length;
        final primaryLabel = _resolvePrimaryLabel(
          completed: activeItem.completed,
          isLast: isLast,
          willFinishSession: remainingOthers == 0,
        );

        return Scaffold(
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 6, 12, 4),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => context.pop(),
                        icon: ElaraIcon(
                          ElaraIconId.close,
                          size: 22,
                          color: colors.textSecondary,
                        ),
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
                        icon: ElaraIcon(
                          ElaraIconId.bookmark,
                          active: activeItem.word.isBookmarked,
                          size: 22,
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
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: session.items.length,
                    onPageChanged: (index) {
                      if (mounted && index != _currentIndex) {
                        setState(() => _currentIndex = index);
                      }
                    },
                    itemBuilder: (context, index) {
                      final word = session.items[index].word;
                      return WordReadingView(
                        key: ValueKey(word.id),
                        word: word,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: ElaraGlassBottomBar(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
            child: Row(
              children: [
                _CircularStepButton(
                  icon: Icons.chevron_left_rounded,
                  tooltip: 'Previous word',
                  onPressed: safeIndex > 0
                      ? () => _goToPage(safeIndex - 1, session.items.length)
                      : null,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: ElaraPrimaryButton(
                    elaraIcon: ElaraIconId.check,
                    label: primaryLabel,
                    onPressed: _marking
                        ? null
                        : () => _handlePrimaryAction(session),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                _CircularStepButton(
                  icon: Icons.chevron_right_rounded,
                  tooltip: 'Next word',
                  onPressed: !isLast
                      ? () => _goToPage(safeIndex + 1, session.items.length)
                      : null,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _resolvePrimaryLabel({
    required bool completed,
    required bool isLast,
    required bool willFinishSession,
  }) {
    if (completed) {
      return willFinishSession && isLast ? 'Finish session' : 'Next word';
    }
    return willFinishSession ? 'Mark learned & finish' : 'Mark as learned';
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
                'You explored ${pluralize(wordsCount, 'word')} today.${stats != null && stats.currentStreak > 0 ? ' Your learning streak is now ${pluralize(stats.currentStreak, 'day')}.' : ''}',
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
