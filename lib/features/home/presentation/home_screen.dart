import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/constants/app_constants.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/elara_widgets.dart';
import '../../../shared/models/user_preferences.dart';
import '../../../shared/models/vocabulary_models.dart';
import '../../../shared/providers/app_providers.dart';
import '../../../shared/widgets/atmospheric_mood_card.dart';
import '../../learning/domain/daily_learning_repository.dart';

/// Home gallery modeled directly on "The Lexical Curator" editorial exhibit:
/// opens straight onto today's featured word with Meaning, Usage, Atmospheric
/// Visual Context, Synonyms/Antonyms, Curator Note, and a floating quick action.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _playingAudio = false;
  bool _showPronunciationGuide = false;
  String? _lastWordId;

  Future<void> _handlePronunciation(WordDetailModel word) async {
    HapticFeedback.selectionClick();
    final audioUrl = word.audioUrl;
    if (audioUrl != null && audioUrl.trim().isNotEmpty) {
      setState(() => _playingAudio = true);
      final played =
          await ref.read(pronunciationServiceProvider).playAudio(audioUrl);
      if (mounted) {
        setState(() => _playingAudio = false);
        if (!played) setState(() => _showPronunciationGuide = true);
      }
      return;
    }
    setState(() => _showPronunciationGuide = !_showPronunciationGuide);
  }

  Future<void> _toggleBookmark(WordDetailModel word) async {
    HapticFeedback.selectionClick();
    final saved =
        await ref.read(bookmarkRepositoryProvider).toggleBookmark(word.id);
    bumpDataRefresh(ref);
    if (mounted) {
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
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sessionAsync = ref.watch(todaySessionProvider);
    final statsAsync = ref.watch(progressStatsProvider);

    final activeWord = sessionAsync.valueOrNull?.items
            .where((i) => !i.completed)
            .firstOrNull
            ?.word ??
        sessionAsync.valueOrNull?.items.firstOrNull?.word;

    if (activeWord != null && activeWord.id != _lastWordId) {
      _lastWordId = activeWord.id;
      _showPronunciationGuide = false;
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: colors.accent,
          onRefresh: () async {
            bumpDataRefresh(ref);
            await ref.read(todaySessionProvider.future);
          },
          child: sessionAsync.when(
            skipLoadingOnReload: true,
            skipLoadingOnRefresh: true,
            loading: () =>
                const ElaraLoadingState(message: 'Opening today’s word…'),
            error: (err, _) => ElaraErrorState(
              message: err.toString(),
              onRetry: () => bumpDataRefresh(ref),
            ),
            data: (session) {
              final featuredItem =
                  session.items.where((i) => !i.completed).firstOrNull ??
                      session.items.firstOrNull;
              final stats = statsAsync.valueOrNull;

              return ListView(
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenHorizontal,
                  AppSpacing.xs,
                  AppSpacing.screenHorizontal,
                  AppSpacing.floatingNavBottomClearance + 28,
                ),
                children: [
                  // 1. Minimal Top Bar matching Lexical Curator
                  _EditorialTopBar(
                    isDark: isDark,
                    onSearch: () => context.go('/explore'),
                    onToggleTheme: () {
                      HapticFeedback.selectionClick();
                      ref.read(userPreferencesProvider.notifier).updateTheme(
                            isDark
                                ? ThemePreference.light
                                : ThemePreference.dark,
                          );
                    },
                    onProfile: () => context.go('/profile'),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  if (featuredItem == null)
                    const ElaraEmptyState(
                      icon: Icons.menu_book_outlined,
                      title: 'No words available',
                      subtitle: 'Your offline catalog appears empty.',
                    )
                  else ...[
                    // 2. Hero Entry Header directly on canvas
                    _HeroWordHeader(
                      word: featuredItem.word,
                      session: session,
                      streakDays: stats?.currentStreak ?? 0,
                      playingAudio: _playingAudio,
                      showPronunciation: _showPronunciationGuide,
                      onPronunciationTap: () =>
                          _handlePronunciation(featuredItem.word),
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    // 3. Elevated Pure White Meaning Card (01. / 02.)
                    _MeaningCard(word: featuredItem.word),
                    const SizedBox(height: AppSpacing.lg),

                    // 4. Soft Recessed Usage Card with highlighted serif examples
                    if (featuredItem.word.examples.isNotEmpty) ...[
                      _UsageCard(word: featuredItem.word),
                      const SizedBox(height: AppSpacing.lg),
                    ],

                    // 5. Atmospheric Visual Context Plate + Continue Learning CTA
                    AtmosphericMoodCard(
                      eyebrow:
                          'Today’s session · ${session.completedCount} of ${session.totalCount}',
                      caption: _visualCaptionFor(featuredItem.word),
                      actionLabel: session.isCompleted
                          ? 'Review today’s words'
                          : 'Continue learning',
                      seed: featuredItem.word.id.hashCode.abs(),
                      onAction: () {
                        HapticFeedback.lightImpact();
                        context.push('/learn');
                      },
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // 6. Tonal Synonyms & Antonyms Card
                    if (featuredItem.word.synonyms.isNotEmpty ||
                        featuredItem.word.antonyms.isNotEmpty) ...[
                      _RelatedWordsCard(word: featuredItem.word),
                      const SizedBox(height: AppSpacing.xl),
                    ],

                    // 7. Editorial Curator Usage Note (left slate rule, italic serif)
                    if (featuredItem.word.usage.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.fromLTRB(18, 6, 8, 6),
                        decoration: BoxDecoration(
                          border: Border(
                            left: BorderSide(
                              color: colors.accent.withValues(alpha: 0.28),
                              width: 2,
                            ),
                          ),
                        ),
                        child: Text(
                          featuredItem.word.usage,
                          style: AppTypography.exampleQuote(colors).copyWith(
                            fontSize: 14.5,
                          ),
                        ),
                      ),

                    // Quiet revision nudge only when words are actually due
                    if (stats != null && stats.dueRevisionCount > 0) ...[
                      const SizedBox(height: AppSpacing.xl),
                      _QuietRevisionStrip(
                        dueCount: stats.dueRevisionCount,
                        onTap: () => context.push('/revision/session/due'),
                      ),
                    ],
                  ],
                ],
              );
            },
          ),
        ),
      ),

      // Contextual floating dark circular button (just like the bottom-right FAB in screen.png)
      floatingActionButton: activeWord == null
          ? null
          : Padding(
              padding: const EdgeInsets.only(bottom: 76),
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
                      : Icons.add_rounded,
                  size: 24,
                ),
              ),
            ),
    );
  }

  String _visualCaptionFor(WordDetailModel word) {
    if (word.phrases.isNotEmpty) {
      return '${word.phrases.first.phrase}.';
    }
    return AppConstants.tagline;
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

class _HeroWordHeader extends StatelessWidget {
  const _HeroWordHeader({
    required this.word,
    required this.session,
    required this.streakDays,
    required this.playingAudio,
    required this.showPronunciation,
    required this.onPronunciationTap,
  });

  final WordDetailModel word;
  final DailySession session;
  final int streakDays;
  final bool playingAudio;
  final bool showPronunciation;
  final VoidCallback onPronunciationTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            word.word,
            style: AppTypography.featuredWord(colors).copyWith(fontSize: 52),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            if (word.phonetic.isNotEmpty) ...[
              Flexible(
                child: Text(
                  word.phonetic,
                  style: AppTypography.phonetic(colors).copyWith(fontSize: 18),
                ),
              ),
              const SizedBox(width: 12),
            ],
            Semantics(
              container: true,
              button: true,
              label: word.audioUrl != null
                  ? 'Listen to pronunciation of ${word.word}'
                  : 'Show spoken pronunciation guide for ${word.word}',
              excludeSemantics: true,
              child: Material(
                color: colors.accentSoft,
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: playingAudio ? null : onPronunciationTap,
                  customBorder: const CircleBorder(),
                  child: SizedBox(
                    width: 42,
                    height: 42,
                    child: Center(
                      child: playingAudio
                          ? SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: colors.onAccentSoft,
                              ),
                            )
                          : Icon(
                              Icons.volume_up_rounded,
                              size: 20,
                              color: colors.onAccentSoft,
                            ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        AnimatedSize(
          duration: AppSpacing.motion(context, AppSpacing.motionFast),
          child: showPronunciation && word.pronunciation.isNotEmpty
              ? Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: ElaraPillBadge(
                    label: 'Say: ${word.pronunciation}',
                    backgroundColor: colors.surfaceLow,
                    foregroundColor: colors.textSecondary,
                    icon: Icons.hearing_outlined,
                  ),
                )
              : const SizedBox.shrink(),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: Text(
                word.partOfSpeech.toUpperCase(),
                style: context.textTheme.labelSmall?.copyWith(
                  letterSpacing: 2.4,
                  color: colors.outline,
                ),
              ),
            ),
            Text(
              '${session.completedCount} of ${session.totalCount}${streakDays > 0 ? '  ·  ${streakDays}d streak' : ''}',
              style: context.textTheme.bodySmall?.copyWith(
                color: colors.outline,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _MeaningCard extends StatelessWidget {
  const _MeaningCard({required this.word});

  final WordDetailModel word;

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;

    return ElaraCard(
      tier: ElaraSurfaceTier.elevated,
      padding: const EdgeInsets.all(26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ElaraAccentHeading('Meaning'),
          const SizedBox(height: 22),
          Text(
            '01.',
            style: context.textTheme.labelLarge?.copyWith(
              color: colors.accent,
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            word.definition,
            style: context.textTheme.bodyLarge?.copyWith(
              fontSize: 19,
              height: 1.56,
            ),
          ),
          if (word.detailedMeaning.isNotEmpty) ...[
            const SizedBox(height: 24),
            Container(height: 1, color: colors.surfaceMid),
            const SizedBox(height: 24),
            Text(
              '02.',
              style: context.textTheme.labelLarge?.copyWith(
                color: colors.accent,
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              word.detailedMeaning,
              style: context.textTheme.bodyLarge?.copyWith(
                fontSize: 18,
                height: 1.56,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _UsageCard extends StatelessWidget {
  const _UsageCard({required this.word});

  final WordDetailModel word;

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;
    final baseStyle = AppTypography.exampleQuote(colors);
    final highlightStyle = baseStyle.copyWith(
      color: colors.textPrimary,
      fontWeight: FontWeight.w700,
      decoration: TextDecoration.underline,
      decorationColor: colors.accentSoft,
      decorationThickness: 4.5,
    );

    return ElaraCard(
      tier: ElaraSurfaceTier.low,
      padding: const EdgeInsets.all(26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ElaraAccentHeading('Usage', usePrimaryBar: true),
          const SizedBox(height: 22),
          for (var i = 0; i < word.examples.length; i++) ...[
            if (i > 0) const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 1, right: 12),
                  child: Text(
                    '“',
                    style: TextStyle(
                      fontFamily: AppTypography.serifFamily,
                      fontSize: 22,
                      fontStyle: FontStyle.italic,
                      height: 1.1,
                      color: colors.outline.withValues(alpha: 0.6),
                    ),
                  ),
                ),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      children: _highlightTargetWord(
                        sentence: word.examples[i].sentence,
                        target: word.word,
                        baseStyle: baseStyle,
                        highlightStyle: highlightStyle,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  List<TextSpan> _highlightTargetWord({
    required String sentence,
    required String target,
    required TextStyle baseStyle,
    required TextStyle highlightStyle,
  }) {
    final clean = target.trim();
    if (clean.isEmpty) return [TextSpan(text: sentence, style: baseStyle)];

    final stem =
        clean.length > 5 ? clean.substring(0, clean.length - 1) : clean;
    final pattern = RegExp(
      '\\b(${RegExp.escape(clean)}|${RegExp.escape(stem)}[a-zA-Z]*)\\b',
      caseSensitive: false,
    );
    final matches = pattern.allMatches(sentence).toList();
    if (matches.isEmpty) return [TextSpan(text: sentence, style: baseStyle)];

    final spans = <TextSpan>[];
    var cursor = 0;
    for (final m in matches) {
      if (m.start > cursor) {
        spans.add(
          TextSpan(
            text: sentence.substring(cursor, m.start),
            style: baseStyle,
          ),
        );
      }
      spans.add(
        TextSpan(
          text: sentence.substring(m.start, m.end),
          style: highlightStyle,
        ),
      );
      cursor = m.end;
    }
    if (cursor < sentence.length) {
      spans.add(TextSpan(text: sentence.substring(cursor), style: baseStyle));
    }
    return spans;
  }
}

class _RelatedWordsCard extends StatelessWidget {
  const _RelatedWordsCard({required this.word});

  final WordDetailModel word;

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;

    return ElaraCard(
      tier: ElaraSurfaceTier.mid,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (word.synonyms.isNotEmpty) ...[
            const ElaraSectionLabel('Synonyms'),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: word.synonyms
                  .map(
                    (s) => ElaraPillBadge(
                      label: s,
                      backgroundColor: colors.accentSoft,
                      foregroundColor: colors.onAccentSoft,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 9,
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
          if (word.synonyms.isNotEmpty && word.antonyms.isNotEmpty)
            const SizedBox(height: 28),
          if (word.antonyms.isNotEmpty) ...[
            const ElaraSectionLabel('Antonyms'),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: word.antonyms
                  .map(
                    (a) => ElaraPillBadge(
                      label: a,
                      backgroundColor: colors.card,
                      foregroundColor: colors.textSecondary,
                      borderColor: colors.ghostBorder,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 9,
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ],
      ),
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
              '$dueCount ${dueCount == 1 ? 'word' : 'words'} ready for revision',
              style: context.textTheme.titleMedium,
            ),
          ),
          Icon(Icons.chevron_right_rounded, size: 20, color: colors.outline),
        ],
      ),
    );
  }
}
