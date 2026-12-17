import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_style_tokens.dart';
import '../../app/theme/app_typography.dart';
import '../../core/widgets/elara_icons.dart';
import '../../core/widgets/elara_widgets.dart';
import '../models/vocabulary_models.dart';
import '../providers/app_providers.dart';

/// Organic Minimalist word exhibit inspired by "The Lexical Curator":
/// - Bold serif hero word directly on warm fine-paper canvas
/// - Inline IPA phonetic + circular book-highlighter audio button
/// - Borderless tonal cards (`#FFFFFF` Meaning, `#F2F4F2` Usage, `#ECEFEC` Related)
/// - Highlighted target word inside italic serif usage quotes via [WordTextMatcher]
///
/// Reused across Home, Daily Learning, Word Detail, and Bookmark Review.
class WordReadingView extends StatelessWidget {
  const WordReadingView({
    super.key,
    required this.word,
    this.padding = const EdgeInsets.fromLTRB(
      AppSpacing.screenHorizontal,
      AppSpacing.md,
      AppSpacing.screenHorizontal,
      AppSpacing.xxl,
    ),
    this.showStudyInsights = false,
  });

  final WordDetailModel word;
  final EdgeInsetsGeometry padding;
  final bool showStudyInsights;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: padding,
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      child: ElaraWordExhibitContent(
        key: ValueKey(word.id),
        word: word,
        showStudyInsights: showStudyInsights,
      ),
    );
  }
}

/// Non-scrolling composable editorial exhibit used both inside [WordReadingView]
/// and directly inside `HomeScreen`'s `ListView` (with an optional visual plate
/// inserted between Usage and Synonyms/Antonyms).
class ElaraWordExhibitContent extends ConsumerStatefulWidget {
  const ElaraWordExhibitContent({
    super.key,
    required this.word,
    this.heroFontSize = 48,
    this.showPronunciation = true,
    this.showCategoryMeta = true,
    this.metaTrailing,
    this.showPhrases = true,
    this.showExampleExplanations = true,
    this.showStudyInsights = false,
    this.betweenUsageAndRelated,
  });

  final WordDetailModel word;
  final double heroFontSize;
  final bool showPronunciation;
  final bool showCategoryMeta;
  final Widget? metaTrailing;
  final bool showPhrases;
  final bool showExampleExplanations;
  final bool showStudyInsights;
  final Widget? betweenUsageAndRelated;

  @override
  ConsumerState<ElaraWordExhibitContent> createState() =>
      _ElaraWordExhibitContentState();
}

class _ElaraWordExhibitContentState
    extends ConsumerState<ElaraWordExhibitContent> {
  bool _playingAudio = false;
  bool _showPronunciationGuide = false;
  int _audioRequestGen = 0;

  @override
  void didUpdateWidget(covariant ElaraWordExhibitContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.word.id != widget.word.id) {
      _audioRequestGen++;
      _playingAudio = false;
      _showPronunciationGuide = false;
      unawaited(ref.read(pronunciationServiceProvider).stop());
    }
  }

  @override
  void dispose() {
    _audioRequestGen++;
    super.dispose();
  }

  Future<void> _handlePronunciationTap() async {
    if (_playingAudio) return;
    HapticFeedback.selectionClick();

    final audioUrl = widget.word.audioUrl?.trim() ?? '';
    if (audioUrl.isNotEmpty) {
      final gen = ++_audioRequestGen;
      setState(() => _playingAudio = true);
      var played = false;
      try {
        played =
            await ref.read(pronunciationServiceProvider).playAudio(audioUrl);
      } finally {
        if (mounted && gen == _audioRequestGen) {
          setState(() {
            _playingAudio = false;
            if (!played && widget.word.pronunciation.trim().isNotEmpty) {
              _showPronunciationGuide = true;
            }
          });
        }
      }
      return;
    }

    if (widget.word.pronunciation.trim().isNotEmpty) {
      setState(() => _showPronunciationGuide = !_showPronunciationGuide);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;
    final styles = context.elaraStyles;
    final word = widget.word;
    final hasAudio = (word.audioUrl?.trim().isNotEmpty ?? false);
    final hasSpokenGuide = word.pronunciation.trim().isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Entry Header directly on the canvas (no boxing!)
        Semantics(
          header: true,
          child: Text(
            word.word,
            style: AppTypography.featuredWord(
              colors,
              fontSize: widget.heroFontSize,
              preset: styles.typographyStyle,
            ),
          ),
        ),
        if (widget.showPronunciation &&
            (word.phonetic.isNotEmpty || hasAudio || hasSpokenGuide)) ...[
          const SizedBox(height: AppSpacing.sm),

          // Phonetic + circular highlighter audio button
          Row(
            children: [
              if (word.phonetic.isNotEmpty) ...[
                Flexible(
                  child: Text(
                    word.phonetic,
                    style: AppTypography.phonetic(colors),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
              if (hasAudio || hasSpokenGuide)
                Semantics(
                  container: true,
                  button: true,
                  enabled: !_playingAudio,
                  label: hasAudio
                      ? 'Listen to pronunciation of ${word.word}'
                      : 'Show spoken pronunciation guide for ${word.word}',
                  excludeSemantics: true,
                  child: Material(
                    color: colors.accentSoft,
                    shape: const CircleBorder(),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: _playingAudio ? null : _handlePronunciationTap,
                      customBorder: const CircleBorder(),
                      child: SizedBox(
                        width: AppSpacing.minTouchTarget,
                        height: AppSpacing.minTouchTarget,
                        child: Center(
                          child: _playingAudio
                              ? SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: colors.onAccentSoft,
                                  ),
                                )
                              : ElaraIcon(
                                  ElaraIconId.audio,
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

          // Spoken pronunciation whisper pill when toggled
          AnimatedSize(
            duration: AppSpacing.motion(context, AppSpacing.motionFast),
            curve: Curves.easeOut,
            child: _showPronunciationGuide && hasSpokenGuide
                ? Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                    child: ElaraPillBadge(
                      label: 'Say: ${word.pronunciation}',
                      backgroundColor: colors.surfaceLow,
                      foregroundColor: colors.textSecondary,
                      elaraIcon: ElaraIconId.hearing,
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          const SizedBox(height: AppSpacing.md),
        ] else
          const SizedBox(height: AppSpacing.sm),

        // Uppercase tracked part of speech + optional category metadata or trailing status
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 4,
                children: [
                  Text(
                    word.partOfSpeech.toUpperCase(),
                    style: context.textTheme.labelSmall?.copyWith(
                      letterSpacing: 2.2,
                      color: colors.outline,
                    ),
                  ),
                  if (widget.showCategoryMeta) ...[
                    Text(
                      '·',
                      style: context.textTheme.bodySmall?.copyWith(
                        color: colors.outline,
                      ),
                    ),
                    Text(
                      '${word.categoryName} · ${word.difficulty.label}',
                      style: context.textTheme.bodySmall?.copyWith(
                        color: colors.outline,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (widget.metaTrailing != null) ...[
              const SizedBox(width: AppSpacing.sm),
              widget.metaTrailing!,
            ],
          ],
        ),

        const SizedBox(height: AppSpacing.xl),

        // 2. Primary Meaning Card
        _ElaraMeaningCard(word: word),

        // 3. Usage Card
        if (word.examples.isNotEmpty ||
            (widget.showPhrases && word.phrases.isNotEmpty)) ...[
          const SizedBox(height: AppSpacing.lg),
          _ElaraUsageCard(
            word: word,
            showPhrases: widget.showPhrases,
            showExampleExplanations: widget.showExampleExplanations,
          ),
        ],

        // Optional contextual plate slot (used on Home gallery exhibit)
        if (widget.betweenUsageAndRelated != null) ...[
          const SizedBox(height: AppSpacing.lg),
          widget.betweenUsageAndRelated!,
        ],

        // 4. Synonyms & Antonyms Card
        if (word.synonyms.isNotEmpty || word.antonyms.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          _ElaraRelatedWordsCard(word: word),
        ],

        // 5. Curator Usage Insight
        if (word.usage.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xl),
          Container(
            padding: const EdgeInsets.fromLTRB(18, 6, 8, 6),
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(
                  color: colors.accent.withValues(alpha: 0.32),
                  width: 2,
                ),
              ),
            ),
            child: Text(
              word.usage,
              style: AppTypography.exampleQuote(
                colors,
                preset: styles.typographyStyle,
              ).copyWith(
                fontSize: 14.5,
                color: colors.textSecondary,
              ),
            ),
          ),
        ],

        // Optional study insight footer
        if (widget.showStudyInsights && word.progress != null) ...[
          const SizedBox(height: AppSpacing.xl),
          ElaraCard(
            tier: ElaraSurfaceTier.low,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            child: Row(
              children: [
                Expanded(
                  child: _InsightStat(
                    label: 'Status',
                    value: word.progress!.status.label,
                  ),
                ),
                Expanded(
                  child: _InsightStat(
                    label: 'Reviews',
                    value: '${word.progress!.reviewCount}',
                  ),
                ),
                Expanded(
                  child: _InsightStat(
                    label: 'Interval',
                    value: '${word.progress!.intervalDays}d',
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _ElaraMeaningCard extends StatelessWidget {
  const _ElaraMeaningCard({required this.word});

  final WordDetailModel word;

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;
    return ElaraCard(
      tier: ElaraSurfaceTier.elevated,
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ElaraAccentHeading('Meaning'),
          const SizedBox(height: AppSpacing.lg),
          Text(
            '01.',
            style: context.textTheme.labelLarge?.copyWith(
              color: colors.accent,
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            word.definition,
            style: context.textTheme.bodyLarge?.copyWith(
              fontSize: 18.5,
              height: 1.56,
              color: colors.textPrimary,
            ),
          ),
          if (word.detailedMeaning.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            Container(height: 1, color: colors.surfaceMid),
            const SizedBox(height: AppSpacing.lg),
            Text(
              '02.',
              style: context.textTheme.labelLarge?.copyWith(
                color: colors.accent,
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              word.detailedMeaning,
              style: context.textTheme.bodyLarge?.copyWith(
                fontSize: 17.5,
                height: 1.58,
                color: colors.textPrimary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ElaraUsageCard extends StatelessWidget {
  const _ElaraUsageCard({
    required this.word,
    required this.showPhrases,
    required this.showExampleExplanations,
  });

  final WordDetailModel word;
  final bool showPhrases;
  final bool showExampleExplanations;

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;
    final styles = context.elaraStyles;
    final phraseQuoteBase = AppTypography.exampleQuote(
      colors,
      preset: styles.typographyStyle,
    ).copyWith(fontSize: 14.5);

    return ElaraCard(
      tier: ElaraSurfaceTier.low,
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ElaraAccentHeading('Usage', usePrimaryBar: true),
          const SizedBox(height: AppSpacing.lg),
          for (var i = 0; i < word.examples.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.lg),
            _HighlightedExampleQuote(
              sentence: word.examples[i].sentence,
              targetWord: word.word,
              explanation: showExampleExplanations
                  ? word.examples[i].explanation
                  : '',
            ),
          ],
          if (showPhrases && word.phrases.isNotEmpty) ...[
            if (word.examples.isNotEmpty) const SizedBox(height: AppSpacing.xl),
            const ElaraSectionLabel('Common phrases'),
            const SizedBox(height: AppSpacing.md),
            for (var i = 0; i < word.phrases.length; i++) ...[
              if (i > 0) const SizedBox(height: AppSpacing.md),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    word.phrases[i].phrase,
                    style: context.textTheme.titleMedium,
                  ),
                  if (word.phrases[i].meaning.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      word.phrases[i].meaning,
                      style: context.textTheme.bodySmall,
                    ),
                  ],
                  if (word.phrases[i].example.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    ElaraHighlightedText(
                      text: word.phrases[i].example,
                      targetWord: word.word,
                      prefix: '“',
                      suffix: '”',
                      baseStyle: phraseQuoteBase,
                    ),
                  ],
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _ElaraRelatedWordsCard extends StatelessWidget {
  const _ElaraRelatedWordsCard({required this.word});

  final WordDetailModel word;

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;
    return ElaraCard(
      tier: ElaraSurfaceTier.mid,
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (word.synonyms.isNotEmpty) ...[
            const ElaraSectionLabel('Synonyms'),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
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
            const SizedBox(height: AppSpacing.xl),
          if (word.antonyms.isNotEmpty) ...[
            const ElaraSectionLabel('Antonyms'),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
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

/// Renders an italic serif example quote with an opening curly quote and soft
/// book-highlighter underline beneath the target vocabulary word.
class _HighlightedExampleQuote extends StatelessWidget {
  const _HighlightedExampleQuote({
    required this.sentence,
    required this.targetWord,
    required this.explanation,
  });

  final String sentence;
  final String targetWord;
  final String explanation;

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;
    final styles = context.elaraStyles;
    final baseStyle = AppTypography.exampleQuote(
      colors,
      preset: styles.typographyStyle,
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1, right: 12),
          child: Text(
            '“',
            style: TextStyle(
              fontFamily: AppTypography.displayFamilyFor(styles.typographyStyle),
              fontSize: 22,
              fontStyle: FontStyle.italic,
              height: 1.1,
              color: colors.outline.withValues(alpha: 0.65),
            ),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ElaraHighlightedText(
                text: sentence,
                targetWord: targetWord,
                baseStyle: baseStyle,
              ),
              if (explanation.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  explanation,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: colors.outline,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _InsightStat extends StatelessWidget {
  const _InsightStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: context.textTheme.bodySmall),
        const SizedBox(height: 2),
        Text(value, style: context.textTheme.titleMedium),
      ],
    );
  }
}
