import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../app/constants/app_constants.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/notifications/notification_service.dart';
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
      if (!mounted) return;
      ref.read(lastSyncResultProvider.notifier).state = result;
      if (result.status == SyncStatus.updated ||
          result.status == SyncStatus.upToDate) {
        bumpDataRefresh(ref);
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(result.message)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Sync failed. Local vocabulary remains intact.'),
          ),
        );
    } finally {
      if (mounted) setState(() => _syncing = false);
    }
  }

  Future<void> _handleNotificationToggle(bool enabled) async {
    HapticFeedback.selectionClick();
    final result = await ref
        .read(userPreferencesProvider.notifier)
        .updateNotifications(enabled: enabled);
    if (!mounted || !enabled) return;

    final message = switch (result) {
      ReminderScheduleResult.scheduled => null,
      ReminderScheduleResult.permissionDenied =>
        'Notification permission was not granted. Enable it in device settings.',
      ReminderScheduleResult.unsupported =>
        'Daily reminders are available on Android and iOS devices.',
      ReminderScheduleResult.failed =>
        'Could not schedule reminder right now. Please try again.',
    };
    if (message != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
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
    if (!mounted || picked == null) return;
    final result = await ref
        .read(userPreferencesProvider.notifier)
        .updateNotifications(
          enabled: true,
          hour: picked.hour,
          minute: picked.minute,
        );
    if (!mounted) return;
    if (result != ReminderScheduleResult.scheduled) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Could not update reminder schedule.'),
          ),
        );
    }
  }

  void _showAboutSheet() {
    final colors = context.elaraColors;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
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

  Future<void> _showPrivacySheet() async {
    String policyText;
    try {
      policyText = await rootBundle.loadString(
        AppConstants.privacyPolicyAssetPath,
      );
    } catch (_) {
      policyText =
          'ELARA works completely offline without an account. Your progress, streaks, bookmarks, and preferences stay on your device.';
    }
    if (!mounted) return;

    final colors = context.elaraColors;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.72,
        minChildSize: 0.4,
        maxChildSize: 0.92,
        builder: (context, scrollController) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ElaraAccentHeading('Privacy Policy'),
                const SizedBox(height: AppSpacing.md),
                Expanded(
                  child: SingleChildScrollView(
                    controller: scrollController,
                    child: SelectableText(
                      policyText,
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: colors.textSecondary,
                        height: 1.65,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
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
      ),
    );
  }

  Color _syncStatusColor(SyncStatus status, ElaraColors colors) {
    return switch (status) {
      SyncStatus.error => colors.error,
      SyncStatus.offline || SyncStatus.unconfigured => colors.outline,
      SyncStatus.updated => colors.success,
      SyncStatus.upToDate || SyncStatus.syncing || SyncStatus.idle =>
        colors.accent,
    };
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
                    label: pluralize(goal, 'word'),
                    selected: selected,
                    onTap: () async {
                      HapticFeedback.selectionClick();
                      await notifier.updateDailyGoal(goal);
                      if (!mounted) return;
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
                      if (!mounted) return;
                      bumpDataRefresh(ref);
                    },
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: AppSpacing.xl),
          const ElaraSectionLabel('Primary learning goal'),
          const SizedBox(height: AppSpacing.sm),
          ElaraCard(
            tier: ElaraSurfaceTier.low,
            padding: const EdgeInsets.all(14),
            child: Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: LearningGoal.values.map((goal) {
                final selected = prefs.primaryGoal == goal;
                return _InteractivePill(
                  label: goal.label,
                  selected: selected,
                  onTap: () async {
                    HapticFeedback.selectionClick();
                    await notifier.updatePrimaryGoal(goal);
                    if (!mounted) return;
                    bumpDataRefresh(ref);
                  },
                );
              }).toList(),
            ),
          ),

          categoriesAsync.when(
            data: (categories) {
              if (categories.isEmpty) return const SizedBox.shrink();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: AppSpacing.xl),
                  const ElaraSectionLabel('Learning interests'),
                  const SizedBox(height: AppSpacing.sm),
                  ElaraCard(
                    tier: ElaraSurfaceTier.low,
                    padding: const EdgeInsets.all(14),
                    child: Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: categories.map((cat) {
                        final selected =
                            prefs.interestCategoryIds.contains(cat.id);
                        return _InteractivePill(
                          label: cat.name,
                          selected: selected,
                          onTap: () async {
                            HapticFeedback.selectionClick();
                            await notifier.toggleInterestCategory(cat.id);
                            if (!mounted) return;
                            bumpDataRefresh(ref);
                          },
                        );
                      }).toList(),
                    ),
                  ),
                ],
              );
            },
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
                  onChanged: _handleNotificationToggle,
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
                        ? 'Last synced ${DateFormat.MMMd().add_jm().format(meta!.lastSyncAt!.toLocal())}'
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
                      color: _syncStatusColor(lastSync.status, colors),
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
    return Semantics(
      selected: selected,
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: selected ? colors.accentSoft : Colors.transparent,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          child: Container(
            constraints: const BoxConstraints(
              minHeight: AppSpacing.minTouchTarget,
            ),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.labelLarge?.copyWith(
                fontSize: 13.5,
                color: selected ? colors.onAccentSoft : colors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InteractivePill extends StatelessWidget {
  const _InteractivePill({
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
    return Semantics(
      selected: selected,
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: selected ? colors.accentSoft : colors.card,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppSpacing.minTouchTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: selected
                            ? colors.onAccentSoft
                            : colors.textSecondary,
                        fontWeight:
                            selected ? FontWeight.w600 : FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
