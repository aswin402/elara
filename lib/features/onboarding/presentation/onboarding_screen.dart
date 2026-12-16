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

/// Calm, organic-minimalist onboarding with tonal choice cards and zero clutter.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _step = 0;

  DifficultyLevel _selectedLevel = DifficultyLevel.intermediate;
  int _selectedDailyGoal = AppConstants.defaultDailyGoal;
  LearningGoal _selectedGoal = LearningGoal.everydayCommunication;

  static const int _totalSteps = 4;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToStep(int next) {
    HapticFeedback.selectionClick();
    setState(() => _step = next);
    _pageController.animateToPage(
      next,
      duration: AppSpacing.motion(context, AppSpacing.motionNormal),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _finish() async {
    HapticFeedback.mediumImpact();
    await ref.read(userPreferencesProvider.notifier).completeOnboarding(
          englishLevel: _selectedLevel,
          dailyWordGoal: _selectedDailyGoal,
          primaryGoal: _selectedGoal,
        );
    bumpDataRefresh(ref);
    if (mounted) {
      context.go('/home');
    }
  }

  Future<void> _skip() async {
    HapticFeedback.selectionClick();
    await ref.read(userPreferencesProvider.notifier).skipOnboarding();
    bumpDataRefresh(ref);
    if (mounted) {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;

    return Scaffold(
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
                  if (_step > 0)
                    IconButton(
                      onPressed: () => _goToStep(_step - 1),
                      icon: const Icon(Icons.arrow_back_rounded),
                      tooltip: 'Previous step',
                    )
                  else
                    const SizedBox(width: AppSpacing.minTouchTarget),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(_totalSteps, (index) {
                        final active = index == _step;
                        final done = index < _step;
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
                      }),
                    ),
                  ),
                  TextButton(
                    onPressed: _skip,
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
                  label: switch (_step) {
                    0 => 'Begin',
                    const (_totalSteps - 1) => 'Start learning',
                    _ => 'Continue',
                  },
                  onPressed: _step < _totalSteps - 1
                      ? () => _goToStep(_step + 1)
                      : _finish,
                ),
              ),
            ),
          ],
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
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.lg,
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
            style: AppTypography.wordmark(colors).copyWith(fontSize: 22),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            AppConstants.tagline,
            style: context.textTheme.displayMedium,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'A quiet, five-minute daily ritual to truly understand English words in context—completely offline, with no account required.',
            style: context.textTheme.bodyLarge?.copyWith(
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _LevelStep extends StatelessWidget {
  const _LevelStep({required this.selected, required this.onSelect});

  final DifficultyLevel selected;
  final ValueChanged<DifficultyLevel> onSelect;

  @override
  Widget build(BuildContext context) {
    final options = [
      (
        DifficultyLevel.beginner,
        'Beginner',
        'Essential everyday words with clear, practical examples.',
      ),
      (
        DifficultyLevel.intermediate,
        'Intermediate',
        'Nuanced language for richer speaking, reading, and writing.',
      ),
      (
        DifficultyLevel.advanced,
        'Advanced',
        'Precise literary and analytical vocabulary for mastery.',
      ),
    ];

    return _QuestionLayout(
      eyebrow: 'Step 1 of 3',
      question: 'What is your current English level?',
      subtitle: 'You can adjust this anytime in settings.',
      children: options
          .map(
            (opt) => _ChoiceCard(
              title: opt.$2,
              subtitle: opt.$3,
              selected: selected == opt.$1,
              onTap: () => onSelect(opt.$1),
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

  @override
  Widget build(BuildContext context) {
    final options = [
      (3, '3 words a day', 'A calm 2-minute habit to build consistency.'),
      (5, '5 words a day', 'Recommended — balanced daily depth in 5 minutes.'),
      (10, '10 words a day', 'An ambitious pace for rapid expansion.'),
    ];

    return _QuestionLayout(
      eyebrow: 'Step 2 of 3',
      question: 'How many words would you like to learn daily?',
      subtitle: 'Small, steady sessions build lasting recall.',
      children: options
          .map(
            (opt) => _ChoiceCard(
              title: opt.$2,
              subtitle: opt.$3,
              selected: selected == opt.$1,
              onTap: () => onSelect(opt.$1),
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
      selected: selected,
      button: true,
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
                      color: selected ? colors.onAccentSoft : colors.textPrimary,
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
