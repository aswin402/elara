import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';
import '../../core/widgets/elara_widgets.dart';
import '../models/vocabulary_models.dart';
import '../providers/app_providers.dart';

/// Organic Minimalist word exhibit inspired by "The Lexical Curator":
/// - Bold serif hero word directly on warm fine-paper canvas
/// - Inline italic IPA phonetic + circular book-highlighter audio button
/// - Borderless tonal cards (`#FFFFFF` Meaning, `#F2F4F2` Usage, `#ECEFEC` Related)
/// - Highlighted target word inside italic serif usage quotes
class WordReadingView extends ConsumerStatefulWidget {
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
  ConsumerState<WordReadingView> createState() => _WordReadingViewState();
}

class _WordReadingViewState extends ConsumerState<WordReadingView> {
  bool _playingAudio = false;
  bool _showPronunciationGuide = false;

  Future<void> _handlePronunciationTap() async {
    HapticFeedback.selectionClick();
    final audioUrl = widget.word.audioUrl;
    if (audioUrl != null && audioUrl.trim().isNotEmpty) {
      setState(() => _playingAudio = true);
      final played =
          await ref.read(pronunciationServiceProvider).playAudio(audioUrl);
      if (mounted) {
        setState(() => _playingAudio = false);
        if (!played) {
          setState(() => _showPronunciationGuide = true);
        }
      }
      return;
    }
    setState(() => _showPronunciationGuide = !_showPronunciationGuide);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;
    final word = widget.word;

    return SingleChildScrollView(
      padding: widget.padding,
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Entry Header directly on the canvas (no boxing!)
          Semantics(
            header: true,
            child: Text(
              word.word,
              style: AppTypography.featuredWord(colors),
            ),
          ),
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
              Semantics(
                button: true,
                label: word.audioUrl != null
                    ? 'Listen to pronunciation of ${word.word}'
                    : 'Show spoken pronunciation guide for ${word.word}',
                child: Material(
                  color: colors.accentSoft,
                  shape: const CircleBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: _playingAudio ? null : _handlePronunciationTap,
                    customBorder: const CircleBorder(),
                    child: SizedBox(
                      width: 44,
                      height: 44,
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

          // Spoken pronunciation whisper pill when toggled
          AnimatedSize(
            duration: AppSpacing.motion(context, AppSpacing.motionFast),
            curve: Curves.easeOut,
            child: _showPronunciationGuide && word.pronunciation.isNotEmpty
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

          const SizedBox(height: AppSpacing.md),

          // Uppercase tracked part of speech + subtle category metadata
          Wrap(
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
          ),

          const SizedBox(height: AppSpacing.xl),

          // 2. Primary Meaning Card (Elevated pure white card with numbered 01. / 02.)
          ElaraCard(
            tier: ElaraSurfaceTier.elevated,
            padding: const EdgeInsets.all(26),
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
          ),

          // 3. Usage Card (Soft recessed surfaceLow with highlighted serif examples)
          if (word.examples.isNotEmpty || word.phrases.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            ElaraCard(
              tier: ElaraSurfaceTier.low,
              padding: const EdgeInsets.all(26),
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
                      explanation: word.examples[i].explanation,
                    ),
                  ],
                  if (word.phrases.isNotEmpty) ...[
                    if (word.examples.isNotEmpty)
                      const SizedBox(height: AppSpacing.xl),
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
                            Text(
                              '“${word.phrases[i].example}”',
                              style: AppTypography.exampleQuote(colors)
                                  .copyWith(fontSize: 14.5),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ],

          // 4. Synonyms & Antonyms Card (Mid tonal container with highlighter pills)
          if (word.synonyms.isNotEmpty || word.antonyms.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            ElaraCard(
              tier: ElaraSurfaceTier.mid,
              padding: const EdgeInsets.all(24),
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
            ),
          ],

          // 5. Curator Usage Insight (editorial left-accented serif note)
          if (word.usage.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xl),
            Container(
              padding: const EdgeInsets.fromLTRB(18, 6, 8, 6),
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(
                    color: colors.accent.withValues(alpha: 0.35),
                    width: 2,
                  ),
                ),
              ),
              child: Text(
                word.usage,
                style: AppTypography.exampleQuote(colors).copyWith(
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
    final baseStyle = AppTypography.exampleQuote(colors);
    final highlightStyle = baseStyle.copyWith(
      color: colors.textPrimary,
      fontWeight: FontWeight.w700,
      decoration: TextDecoration.underline,
      decorationColor: colors.accentSoft,
      decorationThickness: 4.5,
    );

    final spans = _buildHighlightedSpans(
      sentence: sentence,
      target: targetWord,
      baseStyle: baseStyle,
      highlightStyle: highlightStyle,
    );

    return Row(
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
              color: colors.outline.withValues(alpha: 0.65),
            ),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RichText(text: TextSpan(children: spans)),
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

  List<TextSpan> _buildHighlightedSpans({
    required String sentence,
    required String target,
    required TextStyle baseStyle,
    required TextStyle highlightStyle,
  }) {
    final cleanTarget = target.trim();
    if (cleanTarget.isEmpty) {
      return [TextSpan(text: sentence, style: baseStyle)];
    }

    // Match the exact word or common inflections (e.g. streamline -> streamlining).
    final stem = cleanTarget.length > 5
        ? cleanTarget.substring(0, cleanTarget.length - 1)
        : cleanTarget;
    final pattern = RegExp(
      '\\b(${RegExp.escape(cleanTarget)}|${RegExp.escape(stem)}[a-zA-Z]*)\\b',
      caseSensitive: false,
    );

    final matches = pattern.allMatches(sentence).toList();
    if (matches.isEmpty) {
      return [TextSpan(text: sentence, style: baseStyle)];
    }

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
