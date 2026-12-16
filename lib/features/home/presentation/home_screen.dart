import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/constants/app_constants.dart';
import '../../../app/constants/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/utils/word_text_matcher.dart';
import '../../../core/widgets/elara_widgets.dart';
import '../../../shared/models/user_preferences.dart';
import '../../../shared/models/vocabulary_models.dart';
import '../../../shared/providers/app_providers.dart';
import '../../../shared/widgets/atmospheric_mood_card.dart';
import '../../../shared/widgets/word_reading_view.dart';
import '../../revision/domain/revision_repository.dart';

/// Home gallery modeled directly on "The Lexical Curator" editorial exhibit:
/// opens straight onto today's featured word using the shared
/// [ElaraWordExhibitContent] with Meaning, Usage, Atmospheric Visual Context,
/// Synonyms/Antonyms, Curator Note, and a floating quick bookmark action.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _togglingBookmark = false;

  Future<void> _toggleBookmark(WordDetailModel word) async {
    if (_togglingBookmark) return;
    _togglingBookmark = true;
    HapticFeedback.selectionClick();
    try {
      final saved =
          await ref.read(bookmarkRepositoryProvider).toggleBookmark(word.id);
      if (!mounted) return;
      bumpDataRefresh(ref);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              saved
                  ? 'Saved "${word.word}" to bookmarks'
                  : 'Removed "${word.word}" from bookmarks',
            ),
            duration: const Duration(seconds: 2),
          ),
        );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Could not update bookmark. Please try again.'),
            duration: Duration(seconds: 2),
          ),
        );
    } finally {
      _togglingBookmark = false;
    }
  }

  Future<void> _handleRefresh() async {
    try {
      bumpDataRefresh(ref);
      await ref.read(todaySessionProvider.future);
    } catch (_) {
      // Error state is already surfaced by todaySessionProvider.
    }
  }

  String _visualCaptionFor(WordDetailModel word) {
    if (word.phrases.isNotEmpty) {
      return WordTextMatcher.ensureTerminalPunctuation(
        word.phrases.first.phrase,
      );
    }
    return AppConstants.tagline;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sessionAsync = ref.watch(todaySessionProvider);
    final statsAsync = ref.watch(progressStatsProvider);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    final featuredItem = sessionAsync.valueOrNull?.items
            .where((i) => !i.completed)
            .firstOrNull ??
        sessionAsync.valueOrNull?.items.firstOrNull;
    final activeWord = featuredItem?.word;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: colors.accent,
          onRefresh: _handleRefresh,
          child: sessionAsync.when(
            skipLoadingOnReload: true,
            skipLoadingOnRefresh: true,
            loading: () => ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(height: 180),
                ElaraLoadingState(message: 'Opening today’s word…'),
              ],
            ),
            error: (err, _) => ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                const SizedBox(height: 120),
                ElaraErrorState(
                  message: err.toString(),
                  onRetry: () => bumpDataRefresh(ref),
                ),
              ],
            ),
            data: (session) {
              final stats = statsAsync.valueOrNull;
              final streakDays = stats?.currentStreak ?? 0;

              return ListView(
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.screenHorizontal,
                  AppSpacing.xs,
                  AppSpacing.screenHorizontal,
                  AppSpacing.floatingNavBottomClearance + bottomInset + 28,
                ),
                children: [
                  _EditorialTopBar(
                    isDark: isDark,
                    onSearch: () => context.go(AppRoutes.explore),
                    onToggleTheme: () {
                      HapticFeedback.selectionClick();
                      unawaited(
                        ref.read(userPreferencesProvider.notifier).updateTheme(
                              isDark
                                  ? ThemePreference.light
                                  : ThemePreference.dark,
                            ),
                      );
                    },
                    onProfile: () => context.go(AppRoutes.profile),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (featuredItem == null)
                    const ElaraEmptyState(
                      icon: Icons.menu_book_outlined,
                      title: 'No words available',
                      subtitle: 'Your offline catalog appears empty.',
                    )
                  else ...[
                    ElaraWordExhibitContent(
                      key: ValueKey(featuredItem.word.id),
                      word: featuredItem.word,
                      heroFontSize: 52,
                      showCategoryMeta: false,
                      showPhrases: false,
                      showExampleExplanations: false,
                      metaTrailing: Text(
                        '${session.completedCount} of ${session.totalCount}${streakDays > 0 ? '  ·  ${streakDays}d streak' : ''}',
                        style: context.textTheme.bodySmall?.copyWith(
                          color: colors.outline,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      betweenUsageAndRelated: AtmosphericMoodCard(
                        eyebrow:
                            'Today’s session · ${session.completedCount} of ${session.totalCount}',
                        caption: _visualCaptionFor(featuredItem.word),
                        actionLabel: session.isCompleted
                            ? 'Review today’s words'
                            : 'Continue learning',
                        seedKey: featuredItem.word.id,
                        onAction: () {
                          HapticFeedback.lightImpact();
                          context.push(AppRoutes.learn);
                        },
                      ),
                    ),
                    if (stats != null && stats.dueRevisionCount > 0) ...[
                      const SizedBox(height: AppSpacing.xl),
                      _QuietRevisionStrip(
                        dueCount: stats.dueRevisionCount,
                        onTap: () => context.push(
                          AppRoutes.revisionSession(RevisionBucket.due),
                        ),
                      ),
                    ],
                  ],
                ],
              );
            },
          ),
        ),
      ),
      floatingActionButton: activeWord == null
          ? null
          : Padding(
              padding: EdgeInsets.only(bottom: 80 + bottomInset),
              child: FloatingActionButton(
                onPressed: () => _toggleBookmark(activeWord),
                backgroundColor: colors.textPrimary,
                foregroundColor: colors.background,
                elevation: 4,
                shape: const CircleBorder(),
                tooltip: activeWord.isBookmarked
                    ? 'Remove bookmark'
                    : 'Bookmark word',
                child: Icon(
                  activeWord.isBookmarked
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_add_outlined,
                  size: 24,
                ),
              ),
            ),
    );
  }
}

class _EditorialTopBar extends StatelessWidget {
  const _EditorialTopBar({
    required this.isDark,
    required this.onSearch,
    required this.onToggleTheme,
    required this.onProfile,
  });

  final bool isDark;
  final VoidCallback onSearch;
  final VoidCallback onToggleTheme;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;
    return Row(
      children: [
        Text(
          AppConstants.appName,
          style: AppTypography.wordmark(colors),
        ),
        const Spacer(),
        IconButton(
          onPressed: onSearch,
          icon: const Icon(Icons.search_rounded, size: 22),
          tooltip: 'Search vocabulary',
        ),
        IconButton(
          onPressed: onToggleTheme,
          icon: Icon(
            isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            size: 21,
          ),
          tooltip: isDark ? 'Switch to light theme' : 'Switch to dark theme',
        ),
        IconButton(
          onPressed: onProfile,
          icon: const Icon(Icons.account_circle_outlined, size: 22),
          tooltip: 'Profile and progress',
        ),
      ],
    );
  }
}

class _QuietRevisionStrip extends StatelessWidget {
  const _QuietRevisionStrip({
    required this.dueCount,
    required this.onTap,
  });

  final int dueCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;
    return ElaraCard(
      tier: ElaraSurfaceTier.low,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          Icon(Icons.history_rounded, size: 20, color: colors.accent),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '${pluralize(dueCount, 'word')} ready for revision',
              style: context.textTheme.titleMedium,
            ),
          ),
          Icon(Icons.chevron_right_rounded, size: 20, color: colors.outline),
        ],
      ),
    );
  }
}
