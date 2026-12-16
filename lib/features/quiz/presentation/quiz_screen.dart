import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/elara_widgets.dart';
import '../../../shared/providers/app_providers.dart';
import '../domain/quiz_models.dart';

/// Organic Minimalist offline quiz screen supporting all 6 ELARA quiz formats.
class QuizScreen extends ConsumerStatefulWidget {
  const QuizScreen({super.key, required this.quizType});

  final QuizType quizType;

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  bool _loading = true;
  String? _error;

  List<QuizQuestion> _questions = const [];
  int _currentIndex = 0;
  int? _selectedOption;
  int _score = 0;
  final Map<String, bool> _wordOutcomes = {};

  List<MatchPairItem> _pairs = const [];
  List<MatchPairItem> _shuffledMeanings = const [];
  String? _selectedWordId;
  final Set<String> _matchedWordIds = {};
  final Set<String> _hadMistakeWordIds = {};
  String? _mismatchMessage;

  bool _finished = false;
  bool _savedResult = false;

  @override
  void initState() {
    super.initState();
    _startQuiz();
  }

  Future<void> _startQuiz() async {
    setState(() {
      _loading = true;
      _error = null;
      _finished = false;
      _savedResult = false;
      _currentIndex = 0;
      _selectedOption = null;
      _score = 0;
      _wordOutcomes.clear();
      _selectedWordId = null;
      _matchedWordIds.clear();
      _hadMistakeWordIds.clear();
      _mismatchMessage = null;
    });

    try {
      final pool = await ref
          .read(vocabularyRepositoryProvider)
          .getAllPublishedWordDetails();
      final generator = ref.read(quizGeneratorProvider);

      if (widget.quizType == QuizType.matchPairs) {
        final pairs = generator.generateMatchPairs(pool: pool, pairCount: 4);
        final shuffled = List<MatchPairItem>.from(pairs)..shuffle(Random());
        if (mounted) {
          setState(() {
            _pairs = pairs;
            _shuffledMeanings = shuffled;
            _loading = false;
          });
        }
      } else {
        final questions = generator.generateMultipleChoice(
          type: widget.quizType,
          pool: pool,
          count: 5,
        );
        if (mounted) {
          setState(() {
            _questions = questions;
            _loading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _loading = false;
        });
      }
    }
  }

  void _selectOption(int index) {
    if (_selectedOption != null) return;
    final question = _questions[_currentIndex];
    final isCorrect = index == question.correctIndex;
    if (isCorrect) {
      HapticFeedback.lightImpact();
      _score++;
    } else {
      HapticFeedback.heavyImpact();
    }
    _wordOutcomes[question.wordId] = isCorrect;
    setState(() => _selectedOption = index);
  }

  Future<void> _nextQuestion() async {
    HapticFeedback.selectionClick();
    if (_currentIndex >= _questions.length - 1) {
      await _persistResults(total: _questions.length);
      if (mounted) setState(() => _finished = true);
      return;
    }
    setState(() {
      _currentIndex++;
      _selectedOption = null;
    });
  }

  Future<void> _onMatchMeaningTap(MatchPairItem meaningItem) async {
    if (_selectedWordId == null || _matchedWordIds.contains(meaningItem.wordId)) {
      return;
    }

    if (_selectedWordId == meaningItem.wordId) {
      HapticFeedback.lightImpact();
      final wordId = meaningItem.wordId;
      final cleanMatch = !_hadMistakeWordIds.contains(wordId);
      if (cleanMatch) _score++;
      _wordOutcomes[wordId] = cleanMatch;

      setState(() {
        _matchedWordIds.add(wordId);
        _selectedWordId = null;
        _mismatchMessage = null;
      });

      if (_matchedWordIds.length == _pairs.length) {
        await _persistResults(total: _pairs.length);
        if (mounted) setState(() => _finished = true);
      }
    } else {
      HapticFeedback.heavyImpact();
      _hadMistakeWordIds.add(_selectedWordId!);
      setState(() {
        _mismatchMessage = 'Not quite that match — try another definition.';
      });
    }
  }

  Future<void> _persistResults({required int total}) async {
    if (_savedResult || total <= 0) return;
    _savedResult = true;
    await ref.read(quizRepositoryProvider).saveQuizResult(
          quizType: widget.quizType,
          score: _score,
          totalQuestions: total,
          wordOutcomes: Map<String, bool>.from(_wordOutcomes),
        );
    bumpDataRefresh(ref);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;

    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.quizType.title)),
        body: const ElaraLoadingState(message: 'Building offline quiz…'),
      );
    }

    if (_error != null) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.quizType.title)),
        body: ElaraErrorState(message: _error!, onRetry: _startQuiz),
      );
    }

    final isMatchMode = widget.quizType == QuizType.matchPairs;
    final total = isMatchMode ? _pairs.length : _questions.length;

    if (total == 0) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.quizType.title)),
        body: ElaraEmptyState(
          icon: Icons.quiz_outlined,
          title: 'Not enough words yet',
          subtitle: 'More vocabulary entries are needed for this quiz format.',
          actionLabel: 'Back',
          onAction: () => context.pop(),
        ),
      );
    }

    if (_finished) {
      final percent = ((_score / total) * 100).round();
      return Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              children: [
                const Spacer(),
                Container(
                  width: 78,
                  height: 78,
                  decoration: BoxDecoration(
                    color: colors.accentSoft,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '$percent%',
                    style: context.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colors.onAccentSoft,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  percent >= 80
                      ? 'Well remembered'
                      : percent >= 50
                          ? 'Steady progress'
                          : 'Good practice',
                  style: context.textTheme.displayMedium?.copyWith(fontSize: 30),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'You answered $_score out of $total cleanly in ${widget.quizType.title}.',
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: colors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: ElaraPrimaryButton(
                    label: 'Play another round',
                    onPressed: _startQuiz,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => context.pop(),
                    child: const Text('Done'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (isMatchMode) {
      return _buildMatchScaffold(context, colors);
    }
    return _buildMultipleChoiceScaffold(context, colors);
  }

  Widget _buildMultipleChoiceScaffold(
    BuildContext context,
    ElaraColors colors,
  ) {
    final question = _questions[_currentIndex];
    final answered = _selectedOption != null;
    final isLast = _currentIndex == _questions.length - 1;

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
                    icon: const Icon(Icons.close_rounded),
                    tooltip: 'Exit quiz',
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Column(
                        children: [
                          Text(
                            'Question ${_currentIndex + 1} of ${_questions.length}',
                            style: context.textTheme.labelMedium,
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusPill,
                            ),
                            child: LinearProgressIndicator(
                              value: (_currentIndex + 1) / _questions.length,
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

            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenHorizontal,
                  AppSpacing.lg,
                  AppSpacing.screenHorizontal,
                  AppSpacing.xl,
                ),
                children: [
                  ElaraSectionLabel(widget.quizType.title),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    question.prompt,
                    style: widget.quizType == QuizType.fillInBlank ||
                            widget.quizType == QuizType.correctUsage
                        ? AppTypography.exampleQuote(colors).copyWith(
                            fontStyle: FontStyle.normal,
                            color: colors.textPrimary,
                            fontSize: 20,
                          )
                        : AppTypography.featuredWord(colors)
                            .copyWith(fontSize: 38),
                  ),
                  if (question.subtitle != null) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      question.subtitle!,
                      style: AppTypography.phonetic(colors).copyWith(
                        fontSize: 15,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xl),

                  for (var i = 0; i < question.options.length; i++) ...[
                    _QuizOptionCard(
                      label: question.options[i],
                      answered: answered,
                      isSelected: _selectedOption == i,
                      isCorrect: i == question.correctIndex,
                      onTap: () => _selectOption(i),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],

                  AnimatedSize(
                    duration: AppSpacing.motion(context, AppSpacing.motionFast),
                    child: answered
                        ? Padding(
                            padding: const EdgeInsets.only(top: AppSpacing.sm),
                            child: ElaraCard(
                              tier: ElaraSurfaceTier.low,
                              backgroundColor:
                                  _selectedOption == question.correctIndex
                                      ? colors.successSoft
                                      : colors.errorSoft,
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _selectedOption == question.correctIndex
                                        ? 'Correct'
                                        : 'Answer note',
                                    style:
                                        context.textTheme.titleSmall?.copyWith(
                                      color: _selectedOption ==
                                              question.correctIndex
                                          ? colors.success
                                          : colors.error,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    question.explanation,
                                    style: context.textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: answered
          ? ClipRRect(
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
                      padding: const EdgeInsets.fromLTRB(24, 14, 24, 16),
                      child: SizedBox(
                        width: double.infinity,
                        child: ElaraPrimaryButton(
                          label: isLast ? 'See score' : 'Next question',
                          onPressed: _nextQuestion,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildMatchScaffold(BuildContext context, ElaraColors colors) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Match Words & Meanings'),
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.close_rounded),
          tooltip: 'Exit quiz',
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
          children: [
            Text(
              'Select a word, then tap its matching definition (${_matchedWordIds.length} of ${_pairs.length} matched).',
              style: context.textTheme.bodyMedium?.copyWith(
                color: colors.textSecondary,
              ),
            ),
            if (_mismatchMessage != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                _mismatchMessage!,
                style: context.textTheme.bodySmall?.copyWith(
                  color: colors.error,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.xl),
            const ElaraSectionLabel('Words'),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: _pairs.map((item) {
                final matched = _matchedWordIds.contains(item.wordId);
                final selected = _selectedWordId == item.wordId;
                return InkWell(
                  onTap: matched
                      ? null
                      : () {
                          HapticFeedback.selectionClick();
                          setState(() {
                            _selectedWordId = item.wordId;
                            _mismatchMessage = null;
                          });
                        },
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                  child: AnimatedContainer(
                    duration: AppSpacing.motion(context, AppSpacing.motionFast),
                    constraints: const BoxConstraints(minHeight: 48),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: matched
                          ? colors.successSoft
                          : selected
                              ? colors.accentSoft
                              : colors.card,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                      boxShadow: selected || matched
                          ? const []
                          : colors.ambientShadow,
                    ),
                    child: Text(
                      item.word,
                      style: context.textTheme.titleMedium?.copyWith(
                        fontFamily: AppTypography.serifFamily,
                        fontWeight: FontWeight.w700,
                        color: matched
                            ? colors.success
                            : selected
                                ? colors.onAccentSoft
                                : colors.textPrimary,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.xl),
            const ElaraSectionLabel('Definitions'),
            const SizedBox(height: AppSpacing.sm),
            ..._shuffledMeanings.map((item) {
              final matched = _matchedWordIds.contains(item.wordId);
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: ElaraCard(
                  tier: matched
                      ? ElaraSurfaceTier.low
                      : ElaraSurfaceTier.elevated,
                  onTap: matched ? null : () => _onMatchMeaningTap(item),
                  backgroundColor: matched ? colors.successSoft : null,
                  borderRadius: AppSpacing.radiusMd,
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.meaning,
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: matched
                                ? colors.success
                                : colors.textPrimary,
                          ),
                        ),
                      ),
                      if (matched) ...[
                        const SizedBox(width: AppSpacing.xs),
                        Icon(
                          Icons.check_rounded,
                          size: 18,
                          color: colors.success,
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _QuizOptionCard extends StatelessWidget {
  const _QuizOptionCard({
    required this.label,
    required this.answered,
    required this.isSelected,
    required this.isCorrect,
    required this.onTap,
  });

  final String label;
  final bool answered;
  final bool isSelected;
  final bool isCorrect;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;

    Color? bg;
    IconData? trailingIcon;
    Color? iconColor;

    if (answered) {
      if (isCorrect) {
        bg = colors.successSoft;
        trailingIcon = Icons.check_circle_outline_rounded;
        iconColor = colors.success;
      } else if (isSelected) {
        bg = colors.errorSoft;
        trailingIcon = Icons.highlight_off_rounded;
        iconColor = colors.error;
      }
    }

    return ElaraCard(
      tier: bg != null ? ElaraSurfaceTier.low : ElaraSurfaceTier.elevated,
      onTap: answered ? null : onTap,
      backgroundColor: bg,
      borderRadius: AppSpacing.radiusMd,
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: context.textTheme.bodyLarge?.copyWith(
                fontSize: 16,
                fontWeight: isSelected || (answered && isCorrect)
                    ? FontWeight.w600
                    : FontWeight.w400,
              ),
            ),
          ),
          if (trailingIcon != null) ...[
            const SizedBox(width: AppSpacing.xs),
            Icon(trailingIcon, size: 20, color: iconColor),
          ],
        ],
      ),
    );
  }
}
