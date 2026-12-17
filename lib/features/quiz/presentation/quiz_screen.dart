import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_style_tokens.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/elara_widgets.dart';
import '../../../shared/providers/app_providers.dart';
import '../domain/quiz_generator.dart';
import '../domain/quiz_models.dart';

/// Organic Minimalist offline quiz screen supporting all 6 ELARA quiz formats,
/// delegating multiple-choice and match-pairs to dedicated focused views.
class QuizScreen extends ConsumerStatefulWidget {
  const QuizScreen({super.key, required this.quizType});

  final QuizType quizType;

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  bool _loading = true;
  String? _error;
  int _loadGen = 0;

  List<QuizQuestion> _questions = const [];
  MatchQuizRound? _matchRound;

  bool _finished = false;
  bool _saving = false;
  bool _savedResult = false;
  int _finalScore = 0;
  int _finalTotal = 0;

  @override
  void initState() {
    super.initState();
    _startQuiz();
  }

  @override
  void didUpdateWidget(covariant QuizScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.quizType != widget.quizType) {
      _startQuiz();
    }
  }

  Future<void> _startQuiz() async {
    final gen = ++_loadGen;
    setState(() {
      _loading = true;
      _error = null;
      _finished = false;
      _saving = false;
      _savedResult = false;
      _finalScore = 0;
      _finalTotal = 0;
      _questions = const [];
      _matchRound = null;
    });

    try {
      final pool = await ref
          .read(vocabularyRepositoryProvider)
          .getAllPublishedWordDetails();
      if (!mounted || gen != _loadGen) return;

      final generator = ref.read(quizGeneratorProvider);

      if (widget.quizType == QuizType.matchPairs) {
        final round = generator.generateMatchRound(
          pool: pool,
          pairCount: QuizGenerator.defaultMatchPairCount,
        );
        setState(() {
          _matchRound = round;
          _loading = false;
        });
      } else {
        final questions = generator.generateMultipleChoice(
          type: widget.quizType,
          pool: pool,
          count: QuizGenerator.defaultQuestionCount,
        );
        setState(() {
          _questions = questions;
          _loading = false;
        });
      }
    } catch (e) {
      if (!mounted || gen != _loadGen) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _completeAndPersist({
    required int score,
    required int total,
    required Map<String, bool> wordOutcomes,
  }) async {
    if (_saving || total <= 0) return;
    if (_savedResult) {
      if (mounted) {
        setState(() {
          _finalScore = score;
          _finalTotal = total;
          _finished = true;
        });
      }
      return;
    }

    setState(() => _saving = true);
    try {
      final dailyGoal = ref.read(userPreferencesProvider).dailyWordGoal;
      await ref.read(quizRepositoryProvider).saveQuizResult(
            quizType: widget.quizType,
            score: score,
            totalQuestions: total,
            wordOutcomes: Map<String, bool>.from(wordOutcomes),
            dailyGoal: dailyGoal,
          );
      if (!mounted) return;
      _savedResult = true;
      bumpDataRefresh(ref);
      setState(() {
        _finalScore = score;
        _finalTotal = total;
        _finished = true;
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Could not save quiz score. Tap again to retry.'),
            duration: Duration(seconds: 2),
          ),
        );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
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

    if (_finished) {
      return _QuizResultView(
        quizType: widget.quizType,
        score: _finalScore,
        total: _finalTotal,
        onPlayAgain: _startQuiz,
        onDone: () => context.pop(),
      );
    }

    if (widget.quizType == QuizType.matchPairs) {
      final round = _matchRound;
      if (round == null || round.pairs.isEmpty) {
        return _EmptyQuizScaffold(title: widget.quizType.title);
      }
      return _MatchPairsQuizView(
        key: ValueKey('match_$_loadGen'),
        title: widget.quizType.title,
        round: round,
        saving: _saving,
        onComplete: (score, outcomes) => _completeAndPersist(
          score: score,
          total: round.pairs.length,
          wordOutcomes: outcomes,
        ),
      );
    }

    if (_questions.isEmpty) {
      return _EmptyQuizScaffold(title: widget.quizType.title);
    }

    return _MultipleChoiceQuizView(
      key: ValueKey('mc_${widget.quizType.name}_$_loadGen'),
      quizType: widget.quizType,
      questions: _questions,
      saving: _saving,
      onComplete: (score, outcomes) => _completeAndPersist(
        score: score,
        total: _questions.length,
        wordOutcomes: outcomes,
      ),
    );
  }
}

class _EmptyQuizScaffold extends StatelessWidget {
  const _EmptyQuizScaffold({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ElaraEmptyState(
        icon: Icons.quiz_outlined,
        title: 'Not enough words yet',
        subtitle: 'More vocabulary entries are needed for this quiz format.',
        actionLabel: 'Back',
        onAction: () => context.pop(),
      ),
    );
  }
}

class _MultipleChoiceQuizView extends StatefulWidget {
  const _MultipleChoiceQuizView({
    super.key,
    required this.quizType,
    required this.questions,
    required this.saving,
    required this.onComplete,
  });

  final QuizType quizType;
  final List<QuizQuestion> questions;
  final bool saving;
  final Future<void> Function(int score, Map<String, bool> outcomes) onComplete;

  @override
  State<_MultipleChoiceQuizView> createState() =>
      _MultipleChoiceQuizViewState();
}

class _MultipleChoiceQuizViewState extends State<_MultipleChoiceQuizView> {
  int _currentIndex = 0;
  int? _selectedOption;
  int _score = 0;
  final Map<String, bool> _wordOutcomes = {};

  void _selectOption(int index) {
    if (_selectedOption != null) return;
    final question = widget.questions[_currentIndex];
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

  Future<void> _advance() async {
    if (widget.saving) return;
    HapticFeedback.selectionClick();
    if (_currentIndex >= widget.questions.length - 1) {
      await widget.onComplete(_score, _wordOutcomes);
      return;
    }
    setState(() {
      _currentIndex++;
      _selectedOption = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;
    final question = widget.questions[_currentIndex];
    final answered = _selectedOption != null;
    final isLast = _currentIndex == widget.questions.length - 1;
    final answeredCorrectly = _selectedOption == question.correctIndex;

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
                            'Question ${_currentIndex + 1} of ${widget.questions.length}',
                            style: context.textTheme.labelMedium,
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusPill,
                            ),
                            child: LinearProgressIndicator(
                              value:
                                  (_currentIndex + 1) / widget.questions.length,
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
                    style: widget.quizType.usesSentencePrompt
                        ? AppTypography.exampleQuote(
                            colors,
                            preset: context.elaraStyles.typographyStyle,
                          ).copyWith(
                            fontStyle: FontStyle.normal,
                            color: colors.textPrimary,
                            fontSize: 20,
                          )
                        : AppTypography.featuredWord(
                            colors,
                            fontSize: 38,
                            preset: context.elaraStyles.typographyStyle,
                          ),
                  ),
                  if (question.subtitle != null) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      question.subtitle!,
                      style: AppTypography.phonetic(colors, fontSize: 15),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xl),
                  for (var i = 0; i < question.options.length; i++) ...[
                    _QuizOptionCard(
                      label: question.options[i],
                      state: _resolveOptionState(
                        answered: answered,
                        isSelected: _selectedOption == i,
                        isCorrect: i == question.correctIndex,
                      ),
                      onTap: answered ? null : () => _selectOption(i),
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
                              showShadow: false,
                              backgroundColor: answeredCorrectly
                                  ? colors.successSoft
                                  : colors.errorSoft,
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    answeredCorrectly
                                        ? 'Correct'
                                        : 'Answer note',
                                    style:
                                        context.textTheme.titleSmall?.copyWith(
                                      color: answeredCorrectly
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
          ? ElaraGlassBottomBar(
              padding: const EdgeInsets.fromLTRB(24, 14, 24, 16),
              child: SizedBox(
                width: double.infinity,
                child: ElaraPrimaryButton(
                  label: isLast ? 'See score' : 'Next question',
                  onPressed: widget.saving ? null : _advance,
                ),
              ),
            )
          : null,
    );
  }

  _OptionVisualState _resolveOptionState({
    required bool answered,
    required bool isSelected,
    required bool isCorrect,
  }) {
    if (!answered) return _OptionVisualState.idle;
    if (isCorrect) return _OptionVisualState.correct;
    if (isSelected) return _OptionVisualState.wrongSelected;
    return _OptionVisualState.unselected;
  }
}

class _MatchPairsQuizView extends StatefulWidget {
  const _MatchPairsQuizView({
    super.key,
    required this.title,
    required this.round,
    required this.saving,
    required this.onComplete,
  });

  final String title;
  final MatchQuizRound round;
  final bool saving;
  final Future<void> Function(int score, Map<String, bool> outcomes) onComplete;

  @override
  State<_MatchPairsQuizView> createState() => _MatchPairsQuizViewState();
}

class _MatchPairsQuizViewState extends State<_MatchPairsQuizView> {
  String? _selectedWordId;
  String? _wrongMeaningWordId;
  final Set<String> _matchedWordIds = {};
  final Set<String> _hadMistakeWordIds = {};
  final Map<String, bool> _wordOutcomes = {};
  int _score = 0;
  String? _feedbackMessage;

  Future<void> _onMeaningTap(MatchPairItem meaningItem) async {
    if (widget.saving || _matchedWordIds.contains(meaningItem.wordId)) return;

    if (_selectedWordId == null) {
      HapticFeedback.selectionClick();
      setState(() {
        _feedbackMessage = 'Select a word above first, then tap its meaning.';
      });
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
        _wrongMeaningWordId = null;
        _feedbackMessage = null;
      });

      if (_matchedWordIds.length == widget.round.pairs.length) {
        await widget.onComplete(_score, _wordOutcomes);
      }
    } else {
      HapticFeedback.heavyImpact();
      _hadMistakeWordIds.add(_selectedWordId!);
      setState(() {
        _wrongMeaningWordId = meaningItem.wordId;
        _feedbackMessage = 'Not quite that match — try another definition.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;
    final pairs = widget.round.pairs;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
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
              'Select a word, then tap its matching definition (${_matchedWordIds.length} of ${pairs.length} matched).',
              style: context.textTheme.bodyMedium?.copyWith(
                color: colors.textSecondary,
              ),
            ),
            if (_feedbackMessage != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                _feedbackMessage!,
                style: context.textTheme.bodySmall?.copyWith(
                  color: _wrongMeaningWordId != null
                      ? colors.error
                      : colors.accent,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.xl),
            const ElaraSectionLabel('Words'),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: pairs.map((item) {
                final matched = _matchedWordIds.contains(item.wordId);
                final selected = _selectedWordId == item.wordId;
                return Semantics(
                  button: true,
                  selected: selected,
                  enabled: !matched,
                  label: matched ? '${item.word}, matched' : item.word,
                  excludeSemantics: true,
                  child: Material(
                    color: matched
                        ? colors.successSoft
                        : selected
                            ? colors.accentSoft
                            : colors.card,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                    elevation: 0,
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: matched
                          ? null
                          : () {
                              HapticFeedback.selectionClick();
                              setState(() {
                                _selectedWordId = selected ? null : item.wordId;
                                _wrongMeaningWordId = null;
                                _feedbackMessage = null;
                              });
                            },
                      borderRadius:
                          BorderRadius.circular(AppSpacing.radiusPill),
                      child: Container(
                        constraints: const BoxConstraints(
                          minHeight: AppSpacing.minTouchTarget,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusPill),
                          boxShadow: selected || matched
                              ? const []
                              : colors.ambientShadow,
                        ),
                        child: Text(
                          item.word,
                          style: context.textTheme.titleMedium?.copyWith(
                            fontFamily: AppTypography.displayFamilyFor(
                              context.elaraStyles.typographyStyle,
                            ),
                            fontWeight: FontWeight.w700,
                            color: matched
                                ? colors.success
                                : selected
                                    ? colors.onAccentSoft
                                    : colors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.xl),
            const ElaraSectionLabel('Definitions'),
            const SizedBox(height: AppSpacing.sm),
            ...widget.round.shuffledMeanings.map((item) {
              final matched = _matchedWordIds.contains(item.wordId);
              final isWrong = _wrongMeaningWordId == item.wordId;
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: ElaraCard(
                  tier: matched || isWrong
                      ? ElaraSurfaceTier.low
                      : ElaraSurfaceTier.elevated,
                  showShadow: !(matched || isWrong),
                  onTap: matched ? null : () => _onMeaningTap(item),
                  backgroundColor: matched
                      ? colors.successSoft
                      : isWrong
                          ? colors.errorSoft
                          : null,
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
                                : isWrong
                                    ? colors.error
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
                      ] else if (isWrong) ...[
                        const SizedBox(width: AppSpacing.xs),
                        Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: colors.error,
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

class _QuizResultView extends StatelessWidget {
  const _QuizResultView({
    required this.quizType,
    required this.score,
    required this.total,
    required this.onPlayAgain,
    required this.onDone,
  });

  final QuizType quizType;
  final int score;
  final int total;
  final VoidCallback onPlayAgain;
  final VoidCallback onDone;

  String _headlineFor(int percent) {
    if (percent >= 80) return 'Well remembered';
    if (percent >= 50) return 'Steady progress';
    return 'Good practice';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;
    final percent = total == 0 ? 0 : ((score / total) * 100).round();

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
                _headlineFor(percent),
                style: context.textTheme.displayMedium?.copyWith(fontSize: 30),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'You answered $score out of $total cleanly in ${quizType.title}.',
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
                  onPressed: onPlayAgain,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: onDone,
                  child: const Text('Done'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _OptionVisualState { idle, correct, wrongSelected, unselected }

class _QuizOptionCard extends StatelessWidget {
  const _QuizOptionCard({
    required this.label,
    required this.state,
    required this.onTap,
  });

  final String label;
  final _OptionVisualState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;
    final style = switch (state) {
      _OptionVisualState.idle => (
          bg: null,
          icon: null,
          iconColor: null,
          semanticSuffix: '',
          emphasized: false,
        ),
      _OptionVisualState.correct => (
          bg: colors.successSoft,
          icon: Icons.check_circle_outline_rounded,
          iconColor: colors.success,
          semanticSuffix: ', correct answer',
          emphasized: true,
        ),
      _OptionVisualState.wrongSelected => (
          bg: colors.errorSoft,
          icon: Icons.highlight_off_rounded,
          iconColor: colors.error,
          semanticSuffix: ', selected, incorrect',
          emphasized: true,
        ),
      _OptionVisualState.unselected => (
          bg: null,
          icon: null,
          iconColor: null,
          semanticSuffix: '',
          emphasized: false,
        ),
    };

    return Semantics(
      label: '$label${style.semanticSuffix}',
      child: ElaraCard(
        tier: style.bg != null
            ? ElaraSurfaceTier.low
            : ElaraSurfaceTier.elevated,
        showShadow: style.bg == null,
        onTap: onTap,
        backgroundColor: style.bg,
        borderRadius: AppSpacing.radiusMd,
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: context.textTheme.bodyLarge?.copyWith(
                  fontSize: 16,
                  fontWeight:
                      style.emphasized ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
            if (style.icon != null) ...[
              const SizedBox(width: AppSpacing.xs),
              Icon(style.icon, size: 20, color: style.iconColor),
            ],
          ],
        ),
      ),
    );
  }
}
