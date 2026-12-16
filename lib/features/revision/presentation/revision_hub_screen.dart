import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/constants/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/widgets/elara_widgets.dart';
import '../../../shared/providers/app_providers.dart';
import '../../quiz/domain/quiz_models.dart';
import '../domain/revision_repository.dart';

/// Organic Minimalist Revision & Quiz hub with tonal stacking and zero borders.
class RevisionHubScreen extends ConsumerWidget {
  const RevisionHubScreen({super.key});

  static const Map<RevisionBucket, IconData> _bucketIcons = {
    RevisionBucket.due: Icons.schedule_rounded,
    RevisionBucket.forgotten: Icons.replay_rounded,
    RevisionBucket.difficult: Icons.psychology_outlined,
    RevisionBucket.learned: Icons.check_circle_outline_rounded,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.elaraColors;
    final overviewAsync = ref.watch(revisionOverviewProvider);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: colors.accent,
          onRefresh: () async {
            try {
              bumpDataRefresh(ref);
              await ref.read(revisionOverviewProvider.future);
            } catch (_) {
              // Error state is rendered by revisionOverviewProvider.
            }
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenHorizontal,
              AppSpacing.md,
              AppSpacing.screenHorizontal,
              AppSpacing.floatingNavBottomClearance,
            ),
            children: [
              Text('Revision', style: context.textTheme.displayMedium),
              const SizedBox(height: 4),
              Text(
                'Spaced repetition and gentle recall practice',
                style: context.textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.xl),
              overviewAsync.when(
                skipLoadingOnReload: true,
                skipLoadingOnRefresh: true,
                loading: () => const ElaraCard(
                  child: SizedBox(height: 160, child: ElaraLoadingState()),
                ),
                error: (err, _) => ElaraCard(
                  child: ElaraErrorState(
                    message: err.toString(),
                    onRetry: () => bumpDataRefresh(ref),
                  ),
                ),
                data: (overview) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _DueHeroCard(overview: overview),
                    const SizedBox(height: AppSpacing.xl),
                    const ElaraSectionLabel('Review queues'),
                    const SizedBox(height: AppSpacing.sm),
                    for (var i = 0; i < RevisionBucket.values.length; i++) ...[
                      if (i > 0) const SizedBox(height: AppSpacing.sm),
                      _RevisionBucketTile(
                        bucket: RevisionBucket.values[i],
                        count: overview.countFor(RevisionBucket.values[i]),
                        icon: _bucketIcons[RevisionBucket.values[i]] ??
                            Icons.history_rounded,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          context.push(
                            AppRoutes.revisionSession(RevisionBucket.values[i]),
                          );
                        },
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              const ElaraSectionLabel('Practice quizzes'),
              const SizedBox(height: 4),
              Text(
                'Generated offline from your local vocabulary library.',
                style: context.textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.md),
              ...QuizType.values.map(
                (type) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: _QuizTypeTile(
                    type: type,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      context.push(AppRoutes.quiz(type));
                    },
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

class _HeroDeckCopy {
  const _HeroDeckCopy({
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
    required this.route,
  });

  final String title;
  final String subtitle;
  final String ctaLabel;
  final String route;

  factory _HeroDeckCopy.fromOverview(RevisionOverview overview) {
    if (overview.dueCount > 0) {
      return _HeroDeckCopy(
        title: '${pluralize(overview.dueCount, 'word')} due now',
        subtitle:
            'Revisiting these words today strengthens long-term memory.',
        ctaLabel: 'Start revision session',
        route: AppRoutes.revisionSession(RevisionBucket.due),
      );
    }
    if (overview.forgottenCount > 0) {
      return _HeroDeckCopy(
        title: '${pluralize(overview.forgottenCount, 'word')} to revisit',
        subtitle:
            'Strengthen words that slipped recently while they are fresh.',
        ctaLabel: 'Review forgotten words',
        route: AppRoutes.revisionSession(RevisionBucket.forgotten),
      );
    }
    if (overview.difficultCount > 0) {
      return _HeroDeckCopy(
        title: pluralize(overview.difficultCount, 'challenging word'),
        subtitle:
            'Give tricky vocabulary an extra calm pass to cement recall.',
        ctaLabel: 'Practice difficult words',
        route: AppRoutes.revisionSession(RevisionBucket.difficult),
      );
    }
    if (overview.learnedCount > 0) {
      return _HeroDeckCopy(
        title: 'All caught up',
        subtitle:
            'No overdue words right now. You can still refresh learned vocabulary anytime.',
        ctaLabel: 'Refresh learned words',
        route: AppRoutes.revisionSession(RevisionBucket.learned),
      );
    }
    return const _HeroDeckCopy(
      title: 'Build your review deck',
      subtitle:
          'Complete your first daily session to schedule words for spaced repetition.',
      ctaLabel: 'Start today’s words',
      route: AppRoutes.learn,
    );
  }
}

class _DueHeroCard extends StatelessWidget {
  const _DueHeroCard({required this.overview});

  final RevisionOverview overview;

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;
    final copy = _HeroDeckCopy.fromOverview(overview);

    return ElaraCard(
      tier: ElaraSurfaceTier.elevated,
      padding: const EdgeInsets.all(26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ElaraAccentHeading('Spaced Repetition'),
          const SizedBox(height: AppSpacing.md),
          Text(copy.title, style: context.textTheme.displaySmall),
          const SizedBox(height: AppSpacing.xs),
          Text(
            copy.subtitle,
            style: context.textTheme.bodyMedium?.copyWith(
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            width: double.infinity,
            child: ElaraPrimaryButton(
              label: copy.ctaLabel,
              onPressed: () {
                HapticFeedback.lightImpact();
                context.push(copy.route);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _RevisionBucketTile extends StatelessWidget {
  const _RevisionBucketTile({
    required this.bucket,
    required this.count,
    required this.icon,
    required this.onTap,
  });

  final RevisionBucket bucket;
  final int count;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;
    final enabled = count > 0;
    return Semantics(
      enabled: enabled,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.65,
        child: ElaraCard(
          tier: ElaraSurfaceTier.low,
          onTap: enabled ? onTap : null,
          borderRadius: AppSpacing.radiusMd,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: enabled ? colors.accentSoft : colors.card,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 20,
                  color: enabled ? colors.onAccentSoft : colors.outline,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(bucket.title, style: context.textTheme.titleMedium),
                    Text(bucket.subtitle, style: context.textTheme.bodySmall),
                  ],
                ),
              ),
              ElaraPillBadge(
                label: '$count',
                backgroundColor: enabled ? colors.accentSoft : colors.card,
                foregroundColor:
                    enabled ? colors.onAccentSoft : colors.outline,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              ),
              if (enabled) ...[
                const SizedBox(width: 4),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: colors.outline,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _QuizTypeTile extends StatelessWidget {
  const _QuizTypeTile({required this.type, required this.onTap});

  final QuizType type;
  final VoidCallback onTap;

  IconData get _icon => switch (type) {
        QuizType.meaning => Icons.menu_book_outlined,
        QuizType.synonym => Icons.compare_arrows_rounded,
        QuizType.antonym => Icons.contrast_rounded,
        QuizType.fillInBlank => Icons.short_text_rounded,
        QuizType.correctUsage => Icons.chat_bubble_outline_rounded,
        QuizType.matchPairs => Icons.grid_view_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;
    return ElaraCard(
      tier: ElaraSurfaceTier.elevated,
      onTap: onTap,
      borderRadius: AppSpacing.radiusMd,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: colors.surfaceLow,
              shape: BoxShape.circle,
            ),
            child: Icon(_icon, size: 20, color: colors.textPrimary),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(type.title, style: context.textTheme.titleMedium),
                Text(type.subtitle, style: context.textTheme.bodySmall),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, size: 20, color: colors.outline),
        ],
      ),
    );
  }
}
