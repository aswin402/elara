import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../app/constants/app_constants.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/elara_widgets.dart';
import '../../../shared/models/sync_models.dart';
import '../../../shared/models/user_preferences.dart';
import '../../../shared/models/vocabulary_models.dart';
import '../../../shared/providers/app_providers.dart';

/// Organic Minimalist Settings screen with tonal pill selectors and clean sheets.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _syncing = false;

  Future<void> _syncNow() async {
    if (_syncing) return;
    HapticFeedback.selectionClick();
    setState(() => _syncing = true);
    try {
      final result = await ref.read(syncServiceProvider).syncContent();
      ref.read(lastSyncResultProvider.notifier).state = result;
      if (result.status == SyncStatus.updated) {
        bumpDataRefresh(ref);
      }
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(result.message)));
      }
    } finally {
      if (mounted) setState(() => _syncing = false);
    }
  }

  Future<void> _pickReminderTime(UserPreferences prefs) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: prefs.reminderHour,
        minute: prefs.reminderMinute,
      ),
    );
    if (picked != null) {
      await ref.read(userPreferencesProvider.notifier).updateNotifications(
            enabled: true,
            hour: picked.hour,
            minute: picked.minute,
          );
    }
  }

  void _showAboutSheet() {
    final colors = context.elaraColors;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(AppConstants.appName, style: AppTypography.wordmark(colors)),
              const SizedBox(height: AppSpacing.xs),
              Text(
                AppConstants.tagline,
                style: context.textTheme.headlineMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'ELARA is designed like a calm reading gallery. Learn a few meaningful English words every day, explore how they live in natural sentences, and retain them effortlessly with spaced repetition—even completely offline.',
                style: context.textTheme.bodyMedium?.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              SizedBox(
                width: double.infinity,
                child: ElaraPrimaryButton(
                  label: 'Close',
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showPrivacySheet() {
    final colors = context.elaraColors;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ElaraAccentHeading('Privacy Policy'),
              const SizedBox(height: AppSpacing.md),
              Text(
                '• No account required: ELARA works completely offline without sign-up.\n'
                '• Local-first data: Your learning progress, streaks, bookmarks, quiz scores, and preferences stay on your device in local SQLite storage.\n'
                '• Read-only content updates: When connected and configured, ELARA only checks for updated public vocabulary packages and never uploads your personal study history.\n'
                '• Zero tracking or ads: No behavioral advertising SDKs or third-party trackers.',
                style: context.textTheme.bodyMedium?.copyWith(
                  color: colors.textSecondary,
                  height: 1.65,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              SizedBox(
                width: double.infinity,
                child: ElaraPrimaryButton(
                  label: 'Understood',
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;
    final prefs = ref.watch(userPreferencesProvider);
    final notifier = ref.read(userPreferencesProvider.notifier);
    final categoriesAsync = ref.watch(categoriesProvider);
    final metadataAsync = ref.watch(syncMetadataProvider);
    final lastSync = ref.watch(lastSyncResultProvider);

    final formattedTime = TimeOfDay(
      hour: prefs.reminderHour,
      minute: prefs.reminderMinute,
    ).format(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          AppSpacing.sm,
          AppSpacing.screenHorizontal,
          AppSpacing.xxl,
        ),
        children: [
          const ElaraSectionLabel('Daily word goal'),
          const SizedBox(height: AppSpacing.sm),
          ElaraCard(
            tier: ElaraSurfaceTier.low,
            borderRadius: AppSpacing.radiusPill,
            padding: const EdgeInsets.all(6),
            child: Row(
              children: AppConstants.dailyGoalOptions.map((goal) {
                final selected = prefs.dailyWordGoal == goal;
                return Expanded(
                  child: _SegmentedPill(
                    label: '$goal words',
                    selected: selected,
                    onTap: () async {
                      HapticFeedback.selectionClick();
                      await notifier.updateDailyGoal(goal);
                      bumpDataRefresh(ref);
                    },
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: AppSpacing.xl),
          const ElaraSectionLabel('English proficiency'),
          const SizedBox(height: AppSpacing.sm),
          ElaraCard(
            tier: ElaraSurfaceTier.low,
            borderRadius: AppSpacing.radiusPill,
            padding: const EdgeInsets.all(6),
            child: Row(
              children: DifficultyLevel.values.map((level) {
                final selected = prefs.englishLevel == level;
                return Expanded(
                  child: _SegmentedPill(
                    label: level.label,
                    selected: selected,
                    onTap: () async {
                      HapticFeedback.selectionClick();
                      await notifier.updateEnglishLevel(level);
                      bumpDataRefresh(ref);
                    },
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: AppSpacing.xl),
          const ElaraSectionLabel('Learning interests'),
          const SizedBox(height: AppSpacing.sm),
          categoriesAsync.when(
            data: (categories) => ElaraCard(
              tier: ElaraSurfaceTier.low,
              padding: const EdgeInsets.all(18),
              child: Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: categories.map((cat) {
                  final selected = prefs.interestCategoryIds.contains(cat.id);
                  return InkWell(
                    onTap: () async {
                      HapticFeedback.selectionClick();
                      await notifier.toggleInterestCategory(cat.id);
                      bumpDataRefresh(ref);
                    },
                    borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                    child: ElaraPillBadge(
                      label: cat.name,
                      backgroundColor:
                          selected ? colors.accentSoft : colors.card,
                      foregroundColor:
                          selected ? colors.onAccentSoft : colors.textSecondary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),

          const SizedBox(height: AppSpacing.xl),
          const ElaraSectionLabel('Appearance'),
          const SizedBox(height: AppSpacing.sm),
          ElaraCard(
            tier: ElaraSurfaceTier.low,
            borderRadius: AppSpacing.radiusPill,
            padding: const EdgeInsets.all(6),
            child: Row(
              children: ThemePreference.values.map((themePref) {
                final selected = prefs.themePreference == themePref;
                return Expanded(
                  child: _SegmentedPill(
                    label: themePref.label,
                    selected: selected,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      notifier.updateTheme(themePref);
                    },
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: AppSpacing.xl),
          const ElaraSectionLabel('Notifications'),
          const SizedBox(height: AppSpacing.sm),
          ElaraCard(
            tier: ElaraSurfaceTier.elevated,
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                SwitchListTile(
                  value: prefs.notificationsEnabled,
                  activeThumbColor: colors.accent,
                  title: Text(
                    'Daily reminder',
                    style: context.textTheme.titleMedium,
                  ),
                  subtitle: Text(
                    'One calm reminder each day at $formattedTime',
                    style: context.textTheme.bodySmall,
                  ),
                  onChanged: (enabled) {
                    HapticFeedback.selectionClick();
                    notifier.updateNotifications(enabled: enabled);
                  },
                ),
                if (prefs.notificationsEnabled) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Container(height: 1, color: colors.surfaceMid),
                  ),
                  ListTile(
                    title: Text(
                      'Reminder time',
                      style: context.textTheme.titleMedium,
                    ),
                    trailing: Text(
                      formattedTime,
                      style: context.textTheme.titleSmall?.copyWith(
                        color: colors.accent,
                      ),
                    ),
                    onTap: () => _pickReminderTime(prefs),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.xl),
          const ElaraSectionLabel('Data synchronization'),
          const SizedBox(height: AppSpacing.sm),
          ElaraCard(
            tier: ElaraSurfaceTier.elevated,
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                metadataAsync.when(
                  data: (meta) {
                    final syncText = meta?.lastSyncAt != null
                        ? 'Last synced ${DateFormat('MMM d, HH:mm').format(meta!.lastSyncAt!.toLocal())}'
                        : 'Bundled offline catalog active';
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Library version ${meta?.contentVersion ?? AppConstants.bundledContentVersion}',
                          style: context.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 2),
                        Text(syncText, style: context.textTheme.bodySmall),
                      ],
                    );
                  },
                  loading: () => Text(
                    'Checking local catalog…',
                    style: context.textTheme.bodySmall,
                  ),
                  error: (_, __) => const SizedBox.shrink(),
                ),
                if (lastSync != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    lastSync.message,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: colors.accent,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _syncing ? null : _syncNow,
                    icon: _syncing
                        ? SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: colors.accent,
                            ),
                          )
                        : const Icon(Icons.sync_rounded, size: 19),
                    label: Text(
                      _syncing ? 'Checking for updates…' : 'Sync vocabulary now',
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.xl),
          const ElaraSectionLabel('About'),
          const SizedBox(height: AppSpacing.sm),
          ElaraCard(
            tier: ElaraSurfaceTier.low,
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  title: Text(
                    'About ELARA',
                    style: context.textTheme.titleMedium,
                  ),
                  trailing: Icon(
                    Icons.chevron_right_rounded,
                    color: colors.outline,
                  ),
                  onTap: _showAboutSheet,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(height: 1, color: colors.surfaceMid),
                ),
                ListTile(
                  title: Text(
                    'Privacy Policy',
                    style: context.textTheme.titleMedium,
                  ),
                  trailing: Icon(
                    Icons.chevron_right_rounded,
                    color: colors.outline,
                  ),
                  onTap: _showPrivacySheet,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(height: 1, color: colors.surfaceMid),
                ),
                ListTile(
                  title: Text(
                    'App version',
                    style: context.textTheme.titleMedium,
                  ),
                  trailing: Text(
                    AppConstants.appVersion,
                    style: context.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentedPill extends StatelessWidget {
  const _SegmentedPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      child: AnimatedContainer(
        duration: AppSpacing.motion(context, AppSpacing.motionFast),
        constraints: const BoxConstraints(minHeight: 44),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? colors.accentSoft : Colors.transparent,
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        ),
        child: Text(
          label,
          style: context.textTheme.labelLarge?.copyWith(
            fontSize: 13.5,
            color: selected ? colors.onAccentSoft : colors.textSecondary,
          ),
        ),
      ),
    );
  }
}
