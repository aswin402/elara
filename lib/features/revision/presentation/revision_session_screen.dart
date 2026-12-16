import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/elara_widgets.dart';
import '../../../shared/models/vocabulary_models.dart';
import '../../../shared/providers/app_providers.dart';
import '../domain/revision_repository.dart';
import '../domain/spaced_repetition_engine.dart';

/// Gallery-grade spaced-repetition flashcard recall experience.
class RevisionSessionScreen extends ConsumerStatefulWidget {
  const RevisionSessionScreen({super.key, required this.bucket});

  final RevisionBucket bucket;

  @override
  ConsumerState<RevisionSessionScreen> createState() =>
      _RevisionSessionScreenState();
}

class _RevisionSessionScreenState extends ConsumerState<RevisionSessionScreen> {
  List<WordDetailModel>? _words;
  String? _error;
  int _index = 0;
  bool _revealed = false;
  bool _showHint = false;
  bool _submitting = false;
  int _recalledCount = 0;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _loadDeck();
  }

  Future<void> _loadDeck() async {
    try {
      final list = await ref
          .read(revisionRepositoryProvider)
          .getWordsForBucket(widget.bucket);
      if (mounted) setState(() => _words = list);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    }
  }

  Future<void> _rate(ReviewConfidence rating) async {
    final words = _words;
    if (_submitting || words == null || _index >= words.length) return;
    setState(() => _submitting = true);

    try {
      HapticFeedback.mediumImpact();
      final word = words[_index];
      final update = await ref.read(revisionRepositoryProvider).recordReview(
            wordId: word.id,
            rating: rating,
          );
      bumpDataRefresh(ref);

      if (rating.isCorrect) _recalledCount++;

      if (_index >= words.length - 1) {
        if (mounted) {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          setState(() => _completed = true);
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(
                  'Next review in ${update.intervalDays} ${update.intervalDays == 1 ? 'day' : 'days'}',
                ),
                duration: const Duration(milliseconds: 1400),
              ),
            );
          setState(() {
            _index++;
            _revealed = false;
            _showHint = false;
          });
        }
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;

    if (_error != null) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.bucket.title)),
        body: ElaraErrorState(message: _error!, onRetry: _loadDeck),
      );
    }

    final words = _words;
    if (words == null) {
      return const Scaffold(body: ElaraLoadingState(message: 'Loading cards…'));
    }

    if (words.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.bucket.title)),
        body: ElaraEmptyState(
          icon: Icons.check_circle_outline_rounded,
          title: 'Nothing due here',
          subtitle: 'You have no words in "${widget.bucket.title}" right now.',
          actionLabel: 'Back to revision',
          onAction: () => context.pop(),
        ),
      );
    }

    if (_completed) {
      return Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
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
                    Icons.auto_awesome_outlined,
                    size: 32,
                    color: colors.onAccentSoft,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'Revision complete',
                  style: context.textTheme.displayMedium?.copyWith(fontSize: 30),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Reviewed ${words.length} ${words.length == 1 ? 'word' : 'words'} · Recalled $_recalledCount cleanly.',
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: colors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: ElaraPrimaryButton(
                    label: 'Done',
                    onPressed: () => context.pop(),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final word = words[_index];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Top bar
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 4),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.close_rounded),
                    tooltip: 'Close revision',
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Column(
                        children: [
                          Text(
                            '${_index + 1} of ${words.length} · ${widget.bucket.title}',
                            style: context.textTheme.labelMedium,
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusPill,
                            ),
                            child: LinearProgressIndicator(
                              value: (_index + 1) / words.length,
                              minHeight: 3.5,
                              backgroundColor: colors.surfaceMid,
                              valueColor: AlwaysStoppedAnimation(colors.accent),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.minTouchTarget),
                ],
              ),
            ),

            // Flashcard exhibit
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenHorizontal,
                  AppSpacing.lg,
                  AppSpacing.screenHorizontal,
                  AppSpacing.xl,
                ),
                child: AnimatedSwitcher(
                  duration: AppSpacing.motion(context, AppSpacing.motionNormal),
                  child: Column(
                    key: ValueKey('${word.id}_$_revealed'),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        word.word,
                        style: AppTypography.featuredWord(colors),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      if (word.phonetic.isNotEmpty)
                        Text(
                          word.phonetic,
                          style: AppTypography.phonetic(colors),
                        ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        '${word.partOfSpeech.toUpperCase()}  ·  ${word.categoryName}',
                        style: context.textTheme.labelSmall?.copyWith(
                          letterSpacing: 1.8,
                          color: colors.outline,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),

                      if (!_revealed)
                        ElaraCard(
                          tier: ElaraSurfaceTier.low,
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Pause for a moment and recall the meaning and how you would use this word naturally.',
                                style: context.textTheme.bodyLarge?.copyWith(
                                  color: colors.textSecondary,
                                ),
                              ),
                              if (word.examples.isNotEmpty) ...[
                                const SizedBox(height: AppSpacing.md),
                                if (_showHint)
                                  Text(
                                    '“${word.examples.first.sentence}”',
                                    style: AppTypography.exampleQuote(colors),
                                  )
                                else
                                  TextButton.icon(
                                    onPressed: () =>
                                        setState(() => _showHint = true),
                                    icon: const Icon(
                                      Icons.lightbulb_outline_rounded,
                                      size: 18,
                                    ),
                                    label: const Text('Show context hint'),
                                  ),
                              ],
                            ],
                          ),
                        )
                      else ...[
                        ElaraCard(
                          tier: ElaraSurfaceTier.elevated,
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const ElaraAccentHeading('Meaning'),
                              const SizedBox(height: AppSpacing.md),
                              Text(
                                word.definition,
                                style: context.textTheme.bodyLarge?.copyWith(
                                  fontSize: 18,
                                  height: 1.55,
                                ),
                              ),
                              if (word.examples.isNotEmpty) ...[
                                const SizedBox(height: AppSpacing.lg),
                                Text(
                                  '“${word.examples.first.sentence}”',
                                  style: AppTypography.exampleQuote(colors),
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (word.synonyms.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.md),
                          ElaraCard(
                            tier: ElaraSurfaceTier.mid,
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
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
                                        ),
                                      )
                                      .toList(),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),

      // Glassmorphic bottom reveal / rating dock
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
                child: !_revealed
                    ? SizedBox(
                        width: double.infinity,
                        child: ElaraPrimaryButton(
                          label: 'Reveal meaning',
                          onPressed: () {
                            HapticFeedback.selectionClick();
                            setState(() => _revealed = true);
                          },
                        ),
                      )
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'How clearly did you remember this word?',
                            style: context.textTheme.bodySmall,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Row(
                            children: [
                              _RatingPill(
                                rating: ReviewConfidence.forgot,
                                bg: colors.errorSoft,
                                fg: colors.error,
                                onTap: _submitting
                                    ? null
                                    : () => _rate(ReviewConfidence.forgot),
                              ),
                              const SizedBox(width: 8),
                              _RatingPill(
                                rating: ReviewConfidence.hard,
                                bg: colors.warningSoft,
                                fg: colors.warning,
                                onTap: _submitting
                                    ? null
                                    : () => _rate(ReviewConfidence.hard),
                              ),
                              const SizedBox(width: 8),
                              _RatingPill(
                                rating: ReviewConfidence.good,
                                bg: colors.accentSoft,
                                fg: colors.onAccentSoft,
                                onTap: _submitting
                                    ? null
                                    : () => _rate(ReviewConfidence.good),
                              ),
                              const SizedBox(width: 8),
                              _RatingPill(
                                rating: ReviewConfidence.easy,
                                bg: colors.successSoft,
                                fg: colors.success,
                                onTap: _submitting
                                    ? null
                                    : () => _rate(ReviewConfidence.easy),
                              ),
                            ],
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

class _RatingPill extends StatelessWidget {
  const _RatingPill({
    required this.rating,
    required this.bg,
    required this.fg,
    required this.onTap,
  });

  final ReviewConfidence rating;
  final Color bg;
  final Color fg;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          child: Container(
            constraints: const BoxConstraints(minHeight: 50),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
            child: Text(
              rating.label,
              style: context.textTheme.labelLarge?.copyWith(
                color: fg,
                fontSize: 13.5,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
    );
  }
}
