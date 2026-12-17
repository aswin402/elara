import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/constants/app_constants.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/widgets/elara_widgets.dart';
import '../../../shared/providers/app_providers.dart';
import '../domain/progress_models.dart';

/// Organic Minimalist Profile & Progress gallery focused strictly on personal
/// learning statistics, streaks, and weekly activity.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.elaraColors;
    final statsAsync = ref.watch(progressStatsProvider);
    final prefs = ref.watch(userPreferencesProvider);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: colors.accent,
          onRefresh: () async {
            try {
              bumpDataRefresh(ref);
              await ref.read(progressStatsProvider.future);
            } catch (_) {
              // Error state is rendered by progressStatsProvider.
            }
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              AppSpacing.screenHorizontal,
              AppSpacing.md,
              AppSpacing.screenHorizontal,
              bottomInset + AppSpacing.md,
            ),
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Profile', style: context.textTheme.displayMedium),
                  const SizedBox(height: 4),
                  Text(
                    '${prefs.englishLevel.label} · ${pluralize(prefs.dailyWordGoal, 'word')} daily',
                    style: context.textTheme.bodySmall,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              statsAsync.when(
                skipLoadingOnReload: true,
                skipLoadingOnRefresh: true,
                loading: () => const SizedBox(
                  height: 260,
                  child: ElaraLoadingState(),
                ),
                error: (err, _) => ElaraErrorState(
                  message: err.toString(),
                  onRetry: () => bumpDataRefresh(ref),
                ),
                data: (stats) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            label: 'Current streak',
                            value: '${stats.currentStreak}',
                            unit: stats.currentStreak == 1 ? 'day' : 'days',
                            highlight: stats.currentStreak > 0,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: _StatCard(
                            label: 'Longest streak',
                            value: '${stats.longestStreak}',
                            unit: stats.longestStreak == 1 ? 'day' : 'days',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            label: 'Words learned',
                            value: '${stats.totalWordsLearned}',
                            unit: stats.totalWordsMastered > 0
                                ? '${stats.totalWordsMastered} mastered'
                                : 'of ${stats.totalCatalogWords}',
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: _StatCard(
                            label: 'Saved words',
                            value: '${stats.bookmarkCount}',
                            unit: stats.bookmarkCount == 1
                                ? 'bookmark'
                                : 'bookmarks',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            label: 'Quiz accuracy',
                            value: stats.totalQuizzesCompleted == 0
                                ? '—'
                                : '${stats.quizAccuracy.round()}%',
                            unit: stats.totalQuizzesCompleted == 0
                                ? 'no quizzes yet'
                                : pluralize(
                                    stats.totalQuizzesCompleted,
                                    'quiz',
                                    'quizzes',
                                  ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: _StatCard(
                            label: 'Consistency',
                            value: '${stats.consistencyPercent.round()}%',
                            unit:
                                'recent ${AppConstants.consistencyWindowDays}d',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _WeeklyActivityChart(stats: stats),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.unit,
    this.highlight = false,
  });

  final String label;
  final String value;
  final String unit;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;
    return ElaraCard(
      tier: highlight ? ElaraSurfaceTier.low : ElaraSurfaceTier.elevated,
      backgroundColor: highlight ? colors.accentSoft : null,
      borderRadius: AppSpacing.radiusMd,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.bodySmall?.copyWith(
              color: highlight ? colors.onAccentSoft : colors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: context.textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color:
                          highlight ? colors.onAccentSoft : colors.textPrimary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  unit,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: highlight
                        ? colors.onAccentSoft.withValues(alpha: 0.85)
                        : colors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WeeklyActivityChart extends StatelessWidget {
  const _WeeklyActivityChart({required this.stats});

  final ProgressStats stats;

  static const double _barTrackHeight = 68.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;

    if (stats.weeklyActivity.isEmpty) {
      return ElaraCard(
        tier: ElaraSurfaceTier.elevated,
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ElaraAccentHeading('Weekly Activity'),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Complete your first daily word to start tracking activity.',
              style: context.textTheme.bodySmall,
            ),
          ],
        ),
      );
    }

    final maxTouches = stats.weeklyActivity
        .map((d) => d.totalTouches)
        .fold<int>(stats.dailyGoal, (a, b) => a > b ? a : b);

    return ElaraCard(
      tier: ElaraSurfaceTier.elevated,
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ElaraAccentHeading('Weekly Activity'),
          const SizedBox(height: AppSpacing.lg),
          // Unconstrained outer height with a dedicated fixed bar track so count
          // and weekday labels never clip or overflow at any OS font scale.
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: stats.weeklyActivity.map((day) {
              final ratio = maxTouches == 0
                  ? 0.0
                  : (day.totalTouches / maxTouches).clamp(0.0, 1.0);
              final barHeight = day.totalTouches == 0
                  ? 8.0
                  : (14.0 + ratio * (_barTrackHeight - 14.0));
              final barColor = _barColorFor(day, colors);
              return Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      day.totalTouches > 0 ? '${day.totalTouches}' : '',
                      maxLines: 1,
                      style: context.textTheme.labelSmall?.copyWith(
                        letterSpacing: 0,
                      ),
                    ),
                    const SizedBox(height: 6),
                    SizedBox(
                      height: _barTrackHeight,
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: AnimatedContainer(
                          duration: AppSpacing.motion(
                            context,
                            AppSpacing.motionNormal,
                          ),
                          width: 22,
                          height: barHeight,
                          decoration: BoxDecoration(
                            color: barColor,
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusPill),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      day.weekdayLabel,
                      maxLines: 1,
                      style: context.textTheme.labelSmall?.copyWith(
                        letterSpacing: 0.4,
                        color: day.isToday
                            ? colors.textPrimary
                            : colors.outline,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Color _barColorFor(DayActivityPoint day, ElaraColors colors) {
    if (day.goalMet) return colors.accent;
    if (day.totalTouches > 0) return colors.accentSoft;
    return colors.surfaceMid;
  }
}
