import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/constants/app_constants.dart';
import '../../../app/constants/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_style_tokens.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/utils/word_text_matcher.dart';
import '../../../core/widgets/elara_widgets.dart';
import '../../../shared/models/user_preferences.dart';
import '../../../shared/models/vocabulary_models.dart';
import '../../../shared/providers/app_providers.dart';
import '../../../shared/widgets/atmospheric_mood_card.dart';
import '../../../shared/widgets/word_reading_view.dart';

/// Home gallery modeled on "The Lexical Curator" editorial exhibit:
/// opens straight onto today's featured word using [ElaraWordExhibitContent]
/// with Meaning, Usage, responsive Atmospheric Visual Context, Synonyms &
/// Antonyms, Curator Note, and a sleek floating bookmark pill above the dock.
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
    final visualPlateVariant = ref.watch(
      userPreferencesProvider.select((p) => p.visualPlateVariant),
    );
    // Inside _ElaraNavigationShell(extendBody: true), bottomInset already
    // accounts for both the OS gesture bar and the bottom navigation bar height.
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    final featuredItem = sessionAsync.valueOrNull?.items
            .where((i) => !i.completed)
            .firstOrNull ??
        sessionAsync.valueOrNull?.items.firstOrNull;
    final activeWord = featuredItem?.word;

    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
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
                      bottomInset + 68,
                    ),
                    children: [
                      _EditorialTopBar(
                        isDark: isDark,
                        onSearch: () => context.go(AppRoutes.explore),
                        onToggleTheme: () {
                          HapticFeedback.selectionClick();
                          unawaited(
                            ref
                                .read(userPreferencesProvider.notifier)
                                .updateTheme(
                                  isDark
                                      ? ThemePreference.light
                                      : ThemePreference.dark,
                                ),
                          );
                        },
                        onSettings: () => context.push(AppRoutes.settings),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      if (featuredItem == null)
                        const ElaraEmptyState(
                          icon: Icons.menu_book_outlined,
                          title: 'No words available',
                          subtitle: 'Your offline catalog appears empty.',
                        )
                      else
                        ElaraWordExhibitContent(
                          key: ValueKey(featuredItem.word.id),
                          word: featuredItem.word,
                          heroFontSize: 52,
                          showPronunciation: false,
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
                            variant: visualPlateVariant,
                            onAction: () {
                              HapticFeedback.lightImpact();
                              context.push(AppRoutes.learn);
                            },
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
          if (activeWord != null)
            Positioned(
              right: AppSpacing.screenHorizontal,
              bottom: bottomInset + 10,
              child: _FloatingBookmarkPill(
                isBookmarked: activeWord.isBookmarked,
                wordLabel: activeWord.word,
                onTap: () => _toggleBookmark(activeWord),
              ),
            ),
        ],
      ),
    );
  }
}

class _EditorialTopBar extends StatelessWidget {
  const _EditorialTopBar({
    required this.isDark,
    required this.onSearch,
    required this.onToggleTheme,
    required this.onSettings,
  });

  final bool isDark;
  final VoidCallback onSearch;
  final VoidCallback onToggleTheme;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;
    final styles = context.elaraStyles;
    return Row(
      children: [
        Text(
          AppConstants.appName,
          style: AppTypography.wordmark(
            colors,
            preset: styles.typographyStyle,
          ),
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
          onPressed: onSettings,
          icon: const Icon(Icons.tune_rounded, size: 21),
          tooltip: 'Settings',
        ),
      ],
    );
  }
}

/// Compact frosted/dark floating bookmark pill positioned directly above the
/// bottom navigation bar for effortless one-thumb bookmarking.
class _FloatingBookmarkPill extends StatelessWidget {
  const _FloatingBookmarkPill({
    required this.isBookmarked,
    required this.wordLabel,
    required this.onTap,
  });

  final bool isBookmarked;
  final String wordLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;
    final styles = context.elaraStyles;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(styles.buttonRadius);

    final bgColor = isBookmarked
        ? colors.accentSoft.withValues(alpha: 0.96)
        : (isDark
            ? colors.card.withValues(alpha: 0.90)
            : colors.textPrimary.withValues(alpha: 0.90));
    final fgColor = isBookmarked
        ? colors.onAccentSoft
        : (isDark ? colors.textPrimary : colors.background);
    final borderColor = isBookmarked
        ? colors.accent.withValues(alpha: 0.34)
        : (isDark
            ? colors.ghostBorder
            : colors.background.withValues(alpha: 0.14));

    return Tooltip(
      message: isBookmarked ? 'Remove bookmark' : 'Bookmark word',
      child: Semantics(
        container: true,
        button: true,
        toggled: isBookmarked,
        label: isBookmarked
            ? 'Remove bookmark for $wordLabel'
            : 'Bookmark $wordLabel',
        excludeSemantics: true,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: colors.elevatedShadow,
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: AnimatedContainer(
                duration: AppSpacing.motion(context, AppSpacing.motionFast),
                curve: Curves.easeOut,
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: radius,
                  border: Border.all(color: borderColor, width: 1.0),
                ),
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    onTap: onTap,
                    borderRadius: radius,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: AppSpacing.minTouchTarget,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 11,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AnimatedSwitcher(
                              duration: AppSpacing.motion(
                                context,
                                AppSpacing.motionFast,
                              ),
                              child: Icon(
                                isBookmarked
                                    ? Icons.bookmark_rounded
                                    : Icons.bookmark_add_outlined,
                                key: ValueKey(isBookmarked),
                                size: 19,
                                color: fgColor,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              isBookmarked ? 'Bookmarked' : 'Bookmark',
                              style: context.textTheme.labelLarge?.copyWith(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: fgColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
