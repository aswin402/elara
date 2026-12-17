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
import '../../../core/widgets/elara_widgets.dart';
import '../../../shared/models/user_preferences.dart';
import '../../../shared/models/vocabulary_models.dart';
import '../../../shared/providers/app_providers.dart';

enum _OnboardingStep {
  welcome('Begin'),
  level('Continue'),
  dailyGoal('Continue'),
  learningGoal('Start learning');

  const _OnboardingStep(this.ctaLabel);

  final String ctaLabel;
}

/// Calm, organic-minimalist onboarding with tonal choice cards, back-gesture
/// support, and zero clutter.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _stepIndex = 0;
  bool _submitting = false;

  DifficultyLevel _selectedLevel = DifficultyLevel.intermediate;
  int _selectedDailyGoal = AppConstants.defaultDailyGoal;
  LearningGoal _selectedGoal = LearningGoal.everydayCommunication;

  _OnboardingStep get _currentStep => _OnboardingStep.values[_stepIndex];
  bool get _isLastStep => _stepIndex == _OnboardingStep.values.length - 1;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToStep(int next) {
    if (next < 0 || next >= _OnboardingStep.values.length) return;
    HapticFeedback.selectionClick();
    setState(() => _stepIndex = next);
    if (_pageController.hasClients) {
      _pageController.animateToPage(
        next,
        duration: AppSpacing.motion(context, AppSpacing.motionNormal),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _finish() async {
    if (_submitting) return;
    setState(() => _submitting = true);
    HapticFeedback.mediumImpact();
    try {
      await ref.read(userPreferencesProvider.notifier).completeOnboarding(
            englishLevel: _selectedLevel,
            dailyWordGoal: _selectedDailyGoal,
            primaryGoal: _selectedGoal,
          );
      if (!mounted) return;
      bumpDataRefresh(ref);
      context.go(AppRoutes.home);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _skip() async {
    if (_submitting) return;
    setState(() => _submitting = true);
    HapticFeedback.selectionClick();
    try {
      await ref.read(userPreferencesProvider.notifier).skipOnboarding();
      if (!mounted) return;
      bumpDataRefresh(ref);
      context.go(AppRoutes.home);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;

    return PopScope(
      canPop: _stepIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _stepIndex > 0) {
          _goToStep(_stepIndex - 1);
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              // Minimal top progress bar
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                child: Row(
                  children: [
                    if (_stepIndex > 0)
                      IconButton(
                        onPressed:
                            _submitting ? null : () => _goToStep(_stepIndex - 1),
                        icon: const Icon(Icons.arrow_back_rounded),
                        tooltip: 'Previous step',
                      )
                    else
                      const SizedBox(width: AppSpacing.minTouchTarget),
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          _OnboardingStep.values.length,
                          (index) {
                            final active = index == _stepIndex;
                            final done = index < _stepIndex;
                            return AnimatedContainer(
                              duration: AppSpacing.motion(
                                context,
                                AppSpacing.motionFast,
                              ),
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              height: 4,
                              width: active ? 26 : 8,
                              decoration: BoxDecoration(
                                color: active || done
                                    ? colors.accent
                                    : colors.surfaceHigh,
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.radiusPill,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: _submitting ? null : _skip,
                      child: const Text('Skip'),
                    ),
                  ],
                ),
              ),

              // Steps
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _WelcomeStep(colors: colors),
                    _LevelStep(
                      selected: _selectedLevel,
                      onSelect: (level) {
                        HapticFeedback.selectionClick();
                        setState(() => _selectedLevel = level);
                      },
                    ),
                    _DailyGoalStep(
                      selected: _selectedDailyGoal,
                      onSelect: (goal) {
                        HapticFeedback.selectionClick();
                        setState(() => _selectedDailyGoal = goal);
                      },
                    ),
                    _LearningGoalStep(
                      selected: _selectedGoal,
                      onSelect: (goal) {
                        HapticFeedback.selectionClick();
                        setState(() => _selectedGoal = goal);
                      },
                    ),
                  ],
                ),
              ),

              // Silk-gradient pill CTA in thumb zone
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenHorizontal,
                  AppSpacing.sm,
                  AppSpacing.screenHorizontal,
                  AppSpacing.lg,
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: ElaraPrimaryButton(
                    label: _currentStep.ctaLabel,
                    onPressed: _submitting
                        ? null
                        : (_isLastStep
                            ? _finish
                            : () => _goToStep(_stepIndex + 1)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WelcomeStep extends StatelessWidget {
  const _WelcomeStep({required this.colors});

  final ElaraColors colors;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl,
            vertical: AppSpacing.lg,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (constraints.maxHeight - AppSpacing.lg * 2)
                  .clamp(0.0, double.infinity),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: colors.accentSoft,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.auto_stories_outlined,
                    color: colors.onAccentSoft,
                    size: 26,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  AppConstants.appName,
                  style: AppTypography.wordmark(
                    colors,
                    preset: context.elaraStyles.typographyStyle,
                  ).copyWith(fontSize: 22),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  AppConstants.tagline,
                  style: context.textTheme.displayMedium,
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'A quiet daily reading ritual to truly understand English words in context—completely offline, with no account required.',
                  style: context.textTheme.bodyLarge?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _LevelStep extends StatelessWidget {
  const _LevelStep({required this.selected, required this.onSelect});

  final DifficultyLevel selected;
  final ValueChanged<DifficultyLevel> onSelect;

  static const Map<DifficultyLevel, String> _descriptions = {
    DifficultyLevel.beginner:
        'Essential everyday words with clear, practical examples.',
    DifficultyLevel.intermediate:
        'Nuanced language for richer speaking, reading, and writing.',
    DifficultyLevel.advanced:
        'Precise literary and analytical vocabulary for mastery.',
  };

  @override
  Widget build(BuildContext context) {
    return _QuestionLayout(
      eyebrow: 'Step 1 of 3',
      question: 'What is your current English level?',
      subtitle: 'You can adjust this anytime in settings.',
      children: DifficultyLevel.values
          .map(
            (level) => _ChoiceCard(
              title: level.label,
              subtitle: _descriptions[level] ?? '',
              selected: selected == level,
              onTap: () => onSelect(level),
            ),
          )
          .toList(),
    );
  }
}

class _DailyGoalStep extends StatelessWidget {
  const _DailyGoalStep({required this.selected, required this.onSelect});

  final int selected;
  final ValueChanged<int> onSelect;

  static String _descriptionFor(int count) {
    return switch (count) {
      3 => 'A calm 2-minute habit to build consistency.',
      5 => 'Recommended — balanced daily depth in 5 minutes.',
      10 => 'An ambitious pace for rapid expansion.',
      _ => 'A focused daily reading target.',
    };
  }

  @override
  Widget build(BuildContext context) {
    return _QuestionLayout(
      eyebrow: 'Step 2 of 3',
      question: 'How many words would you like to learn daily?',
      subtitle: 'Small, steady sessions build lasting recall.',
      children: AppConstants.dailyGoalOptions
          .map(
            (goal) => _ChoiceCard(
              title: '${pluralize(goal, 'word')} a day',
              subtitle: _descriptionFor(goal),
              selected: selected == goal,
              onTap: () => onSelect(goal),
            ),
          )
          .toList(),
    );
  }
}

class _LearningGoalStep extends StatelessWidget {
  const _LearningGoalStep({required this.selected, required this.onSelect});

  final LearningGoal selected;
  final ValueChanged<LearningGoal> onSelect;

  @override
  Widget build(BuildContext context) {
    return _QuestionLayout(
      eyebrow: 'Step 3 of 3',
      question: 'What is your primary learning goal?',
      subtitle: 'We use this to curate your daily sessions.',
      children: LearningGoal.values
          .map(
            (goal) => _ChoiceCard(
              title: goal.label,
              subtitle: goal.description,
              selected: selected == goal,
              onTap: () => onSelect(goal),
            ),
          )
          .toList(),
    );
  }
}

class _QuestionLayout extends StatelessWidget {
  const _QuestionLayout({
    required this.eyebrow,
    required this.question,
    required this.subtitle,
    required this.children,
  });

  final String eyebrow;
  final String question;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        AppSpacing.md,
        AppSpacing.screenHorizontal,
        AppSpacing.lg,
      ),
      children: [
        ElaraSectionLabel(eyebrow),
        const SizedBox(height: AppSpacing.xs),
        Text(
          question,
          style: context.textTheme.displayMedium?.copyWith(fontSize: 28),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          subtitle,
          style: context.textTheme.bodyMedium?.copyWith(
            color: colors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        ...children.map(
          (child) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: child,
          ),
        ),
      ],
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;
    return Semantics(
      container: true,
      selected: selected,
      button: true,
      label: '$title. $subtitle',
      excludeSemantics: true,
      child: ElaraCard(
        tier: selected ? ElaraSurfaceTier.low : ElaraSurfaceTier.elevated,
        onTap: onTap,
        backgroundColor: selected ? colors.accentSoft : null,
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: context.textTheme.titleMedium?.copyWith(
                      color:
                          selected ? colors.onAccentSoft : colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: selected
                          ? colors.onAccentSoft.withValues(alpha: 0.85)
                          : colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            AnimatedContainer(
              duration: AppSpacing.motion(context, AppSpacing.motionFast),
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? colors.accent : colors.surfaceLow,
              ),
              child: selected
                  ? Icon(
                      Icons.check_rounded,
                      size: 15,
                      color: colors.background,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
