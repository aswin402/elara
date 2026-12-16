import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/widgets/elara_widgets.dart';
import '../../../shared/providers/app_providers.dart';
import '../../quiz/domain/quiz_models.dart';
import '../domain/revision_repository.dart';

/// Organic Minimalist Revision & Quiz hub with tonal stacking and zero borders.
class RevisionHubScreen extends ConsumerWidget {
  const RevisionHubScreen({super.key});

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
            bumpDataRefresh(ref);
            await ref.read(revisionOverviewProvider.future);
          },
          child: ListView(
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
                    _RevisionBucketTile(
                      bucket: RevisionBucket.due,
                      count: overview.dueCount,
                      icon: Icons.schedule_rounded,
                      onTap: () => context.push('/revision/session/due'),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _RevisionBucketTile(
                      bucket: RevisionBucket.forgotten,
                      count: overview.forgottenCount,
                      icon: Icons.replay_rounded,
                      onTap: () => context.push('/revision/session/forgotten'),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _RevisionBucketTile(
                      bucket: RevisionBucket.difficult,
                      count: overview.difficultCount,
                      icon: Icons.psychology_outlined,
                      onTap: () => context.push('/revision/session/difficult'),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _RevisionBucketTile(
                      bucket: RevisionBucket.learned,
                      count: overview.learnedCount,
                      icon: Icons.check_circle_outline_rounded,
                      onTap: () => context.push('/revision/session/learned'),
                    ),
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
                      context.push('/quiz/${type.name}');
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

class _DueHeroCard extends StatelessWidget {
  const _DueHeroCard({required this.overview});

  final RevisionOverview overview;

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;
    final hasDue = overview.dueCount > 0;
    final hasLearned = overview.learnedCount > 0;

    return ElaraCard(
      tier: ElaraSurfaceTier.elevated,
      padding: const EdgeInsets.all(26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ElaraAccentHeading('Spaced Repetition'),
          const SizedBox(height: AppSpacing.md),
          Text(
            hasDue
                ? '${overview.dueCount} ${overview.dueCount == 1 ? 'word' : 'words'} due now'
                : hasLearned
                    ? 'All caught up'
                    : 'Build your review deck',
            style: context.textTheme.displaySmall,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            hasDue
                ? 'Revisiting these words today strengthens long-term memory.'
                : hasLearned
                    ? 'No overdue words right now. You can still refresh learned vocabulary anytime.'
                    : 'Complete your first daily session to schedule words for spaced repetition.',
            style: context.textTheme.bodyMedium?.copyWith(
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            width: double.infinity,
            child: ElaraPrimaryButton(
              label: hasDue
                  ? 'Start revision session'
                  : hasLearned
                      ? 'Refresh learned words'
                      : 'Start today’s words',
              onPressed: () {
                HapticFeedback.lightImpact();
                if (hasDue) {
                  context.push('/revision/session/due');
                } else if (hasLearned) {
                  context.push('/revision/session/learned');
                } else {
                  context.push('/learn');
                }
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
    return ElaraCard(
      tier: ElaraSurfaceTier.low,
      onTap: count > 0 ? onTap : null,
      borderRadius: AppSpacing.radiusMd,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: count > 0 ? colors.accentSoft : colors.card,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 20,
              color: count > 0 ? colors.onAccentSoft : colors.outline,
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
            backgroundColor: count > 0 ? colors.accentSoft : colors.card,
            foregroundColor: count > 0 ? colors.onAccentSoft : colors.outline,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          ),
          if (count > 0) ...[
            const SizedBox(width: 4),
            Icon(Icons.chevron_right_rounded, size: 20, color: colors.outline),
          ],
        ],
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
