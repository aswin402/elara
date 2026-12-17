import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/constants/app_constants.dart';
import '../../../app/constants/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_style_tokens.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/notifications/notification_service.dart';
import '../../../core/widgets/elara_icons.dart';
import '../../../core/widgets/elara_widgets.dart';
import '../../../shared/models/sync_models.dart';
import '../../../shared/models/user_preferences.dart';
import '../../../shared/models/vocabulary_models.dart';
import '../../../shared/providers/app_providers.dart';
import '../../../shared/widgets/atmospheric_mood_card.dart';

/// Dedicated Settings & Customization studio covering Library (Bookmarks),
/// Theme & Color Palettes, Curated Fonts (Apple/Luxury/OpenMono), Icon Packs &
/// Motion, Home Visual Card variants, Component Styles, Learning Preferences,
/// Notifications, Sync, and About.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _syncing = false;
  bool _iconPreviewActive = false;

  bool _hasCustomVisuals(UserPreferences prefs) {
    return prefs.colorPalette != ColorPalettePreset.slateEditorial ||
        prefs.cardStyle != CardStylePreset.tonal ||
        prefs.cornerStyle != CornerStylePreset.balanced ||
        prefs.typographyStyle != TypographyStylePreset.editorialSerif ||
        prefs.iconPack != IconPackPreset.hugeRounded ||
        prefs.iconMotion != IconMotionPreset.morph ||
        prefs.highlightStyle != HighlightStylePreset.underline ||
        prefs.navBarStyle != NavBarStylePreset.frostedGlass ||
        prefs.visualPlateVariant != VisualPlateVariant.mistyValley;
  }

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
    final styles = context.elaraStyles;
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
              Text(
                AppConstants.appName,
                style: AppTypography.wordmark(
                  colors,
                  preset: styles.typographyStyle,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                AppConstants.tagline,
                style: context.textTheme.headlineMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'ELARA is designed like a calm reading gallery. Learn a few meaningful English words every day, explore how they live in natural sentences, and customize your reading environment—even completely offline.',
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
    final brightness = Theme.of(context).brightness;
    final prefs = ref.watch(userPreferencesProvider);
    final notifier = ref.read(userPreferencesProvider.notifier);
    final statsAsync = ref.watch(progressStatsProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final metadataAsync = ref.watch(syncMetadataProvider);
    final lastSync = ref.watch(lastSyncResultProvider);
    final bookmarkCount = statsAsync.valueOrNull?.bookmarkCount;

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
          // 1. Library (Saved Bookmarks moved cleanly from Profile)
          const ElaraSectionLabel('Library'),
          const SizedBox(height: AppSpacing.sm),
          ElaraCard(
            tier: ElaraSurfaceTier.elevated,
            onTap: () => context.push(AppRoutes.bookmarks),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              children: [
                ElaraIcon(
                  ElaraIconId.bookmarks,
                  size: 21,
                  color: colors.accent,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Saved bookmarks',
                        style: context.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Browse, search, and review favourite words offline',
                        style: context.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                if (bookmarkCount != null) ...[
                  ElaraPillBadge(
                    label: '$bookmarkCount',
                    backgroundColor: colors.accentSoft,
                    foregroundColor: colors.onAccentSoft,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                ElaraIcon(
                  ElaraIconId.chevronRight,
                  size: 18,
                  color: colors.outline,
                ),
              ],
            ),
          ),

          // 2. Theme & Color Palette
          const SizedBox(height: AppSpacing.xl),
          ElaraSectionLabel(
            'Theme & Palette',
            trailing: _hasCustomVisuals(prefs)
                ? TextButton(
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      notifier.resetVisualCustomization();
                    },
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: const Size(0, 32),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text('Reset defaults'),
                  )
                : null,
          ),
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
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: 92,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: ColorPalettePreset.values.length,
              separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.xs),
              itemBuilder: (context, index) {
                final preset = ColorPalettePreset.values[index];
                final swatch = AppColors.previewFor(preset, brightness);
                return _PaletteSwatchCard(
                  label: preset.label,
                  paperColor: swatch.paper,
                  softColor: swatch.soft,
                  accentColor: swatch.accent,
                  selected: prefs.colorPalette == preset,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    notifier.updateColorPalette(preset);
                  },
                );
              },
            ),
          ),

          // 3. Fonts & Typography (Apple, Luxury Editorial, Minimal & OpenMono)
          const SizedBox(height: AppSpacing.xl),
          const ElaraSectionLabel('Fonts & Typography'),
          const SizedBox(height: AppSpacing.sm),
          const _LiveStylePreviewCard(),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: 112,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: TypographyStylePreset.values.length,
              separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.xs),
              itemBuilder: (context, index) {
                final preset = TypographyStylePreset.values[index];
                return _FontSpecimenCard(
                  preset: preset,
                  selected: prefs.typographyStyle == preset,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    notifier.updateTypographyStyle(preset);
                  },
                );
              },
            ),
          ),

          // 4. Icons & Micro-Motion (HugeIcons, Lucide, Fine Line, Morph & Lively)
          const SizedBox(height: AppSpacing.xl),
          ElaraSectionLabel(
            'Icons & Motion',
            trailing: TextButton(
              onPressed: () {
                HapticFeedback.selectionClick();
                setState(() => _iconPreviewActive = !_iconPreviewActive);
              },
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: const Size(0, 32),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text('Preview motion'),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            height: 108,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: IconPackPreset.values.length,
              separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.xs),
              itemBuilder: (context, index) {
                final pack = IconPackPreset.values[index];
                return _IconPackCard(
                  pack: pack,
                  selected: prefs.iconPack == pack,
                  previewActive: _iconPreviewActive,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    notifier.updateIconPack(pack);
                    setState(() => _iconPreviewActive = !_iconPreviewActive);
                  },
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          _StyleGroupCard(
            title: 'Icon animation',
            subtitle: 'State morphs, hover lift, and tap micro-motion',
            child: Row(
              children: IconMotionPreset.values.map((motion) {
                return Expanded(
                  child: _SegmentedPill(
                    label: motion.label,
                    selected: prefs.iconMotion == motion,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      notifier.updateIconMotion(motion);
                      setState(() => _iconPreviewActive = !_iconPreviewActive);
                    },
                  ),
                );
              }).toList(),
            ),
          ),

          // 5. Home Visual Card Artwork Variants
          const SizedBox(height: AppSpacing.xl),
          const ElaraSectionLabel('Home visual card'),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            height: 118,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: VisualPlateVariant.values.length,
              separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
              itemBuilder: (context, index) {
                final variant = VisualPlateVariant.values[index];
                return _VisualVariantTile(
                  variant: variant,
                  selected: prefs.visualPlateVariant == variant,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    notifier.updateVisualPlateVariant(variant);
                  },
                );
              },
            ),
          ),

          // 6. Component Styles
          const SizedBox(height: AppSpacing.xl),
          const ElaraSectionLabel('Component styles'),
          const SizedBox(height: AppSpacing.sm),

          _StyleGroupCard(
            title: 'Card surface',
            subtitle: 'Applied to vocabulary, stats, and explorer cards',
            child: Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: CardStylePreset.values.map((style) {
                return _InteractivePill(
                  label: style.label,
                  selected: prefs.cardStyle == style,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    notifier.updateCardStyle(style);
                  },
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),

          _StyleGroupCard(
            title: 'Corner shape',
            subtitle: 'Cards, buttons, pills, inputs, and sheets',
            child: Row(
              children: CornerStylePreset.values.map((corner) {
                return Expanded(
                  child: _SegmentedPill(
                    label: corner.label,
                    selected: prefs.cornerStyle == corner,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      notifier.updateCornerStyle(corner);
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),

          _StyleGroupCard(
            title: 'Quote highlight',
            subtitle: 'How target words stand out in example sentences',
            child: Row(
              children: HighlightStylePreset.values.map((highlight) {
                return Expanded(
                  child: _SegmentedPill(
                    label: highlight.label,
                    selected: prefs.highlightStyle == highlight,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      notifier.updateHighlightStyle(highlight);
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),

          _StyleGroupCard(
            title: 'Navigation bar',
            subtitle: 'Bottom dock layout and translucency',
            child: Row(
              children: NavBarStylePreset.values.map((navStyle) {
                return Expanded(
                  child: _SegmentedPill(
                    label: navStyle.label,
                    selected: prefs.navBarStyle == navStyle,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      notifier.updateNavBarStyle(navStyle);
                    },
                  ),
                );
              }).toList(),
            ),
          ),

          // 7. Learning Preferences
          const SizedBox(height: AppSpacing.xl),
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

          // 8. Notifications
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

          // 9. Data synchronization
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
                    icon: ElaraIcon(
                      ElaraIconId.sync,
                      spinning: _syncing,
                      size: 18,
                      color: _syncing ? colors.accent : colors.textPrimary,
                    ),
                    label: Text(
                      _syncing ? 'Checking for updates…' : 'Sync vocabulary now',
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 10. About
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
                  trailing: ElaraIcon(
                    ElaraIconId.chevronRight,
                    size: 18,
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
                  trailing: ElaraIcon(
                    ElaraIconId.chevronRight,
                    size: 18,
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

/// Live preview card illustrating the active font, card style, corners,
/// palette, and quote highlight in real time.
class _LiveStylePreviewCard extends StatelessWidget {
  const _LiveStylePreviewCard();

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;
    final styles = context.elaraStyles;
    final quoteBase = AppTypography.exampleQuote(
      colors,
      preset: styles.typographyStyle,
    ).copyWith(fontSize: 15);

    return ElaraCard(
      tier: ElaraSurfaceTier.elevated,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Serene',
                  style: AppTypography.featuredWord(
                    colors,
                    fontSize: 28,
                    preset: styles.typographyStyle,
                  ),
                ),
              ),
              ElaraPillBadge(
                label: styles.typographyStyle.label,
                backgroundColor: colors.accentSoft,
                foregroundColor: colors.onAccentSoft,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ElaraHighlightedText(
            text: 'A serene evening settled quietly over the hillside.',
            targetWord: 'serene',
            prefix: '“',
            suffix: '”',
            baseStyle: quoteBase,
          ),
        ],
      ),
    );
  }
}

/// Interactive typographic specimen card rendered in its own actual bundled font.
class _FontSpecimenCard extends StatelessWidget {
  const _FontSpecimenCard({
    required this.preset,
    required this.selected,
    required this.onTap,
  });

  final TypographyStylePreset preset;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;
    final styles = context.elaraStyles;
    final radius = BorderRadius.circular(styles.radiusMd);
    final displayFam = AppTypography.displayFamilyFor(preset);

    return Semantics(
      selected: selected,
      button: true,
      label: '${preset.label} font',
      excludeSemantics: true,
      child: Material(
        color: selected ? colors.accentSoft : colors.surfaceLow,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: AnimatedContainer(
            duration: AppSpacing.motion(context, AppSpacing.motionFast),
            width: 148,
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: selected ? colors.accent : colors.ghostBorder,
                width: selected ? 1.6 : 1.0,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Aa',
                      style: TextStyle(
                        fontFamily: displayFam,
                        fontSize: 28 * AppTypography.displayScaleFor(preset),
                        fontWeight: FontWeight.w700,
                        height: 1.05,
                        color: selected
                            ? colors.onAccentSoft
                            : colors.textPrimary,
                      ),
                    ),
                    const Spacer(),
                    if (selected)
                      ElaraIcon(
                        ElaraIconId.checkCircle,
                        size: 16,
                        color: colors.accent,
                      ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      preset.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: displayFam,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: selected
                            ? colors.onAccentSoft
                            : colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      preset.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.bodySmall?.copyWith(
                        fontSize: 10.5,
                        color: selected
                            ? colors.onAccentSoft.withValues(alpha: 0.80)
                            : colors.outline,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Interactive icon pack preview card rendering live glyphs in that exact pack.
class _IconPackCard extends StatelessWidget {
  const _IconPackCard({
    required this.pack,
    required this.selected,
    required this.previewActive,
    required this.onTap,
  });

  final IconPackPreset pack;
  final bool selected;
  final bool previewActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;
    final styles = context.elaraStyles;
    final radius = BorderRadius.circular(styles.radiusMd);
    final iconColor = selected ? colors.onAccentSoft : colors.textPrimary;

    return Semantics(
      selected: selected,
      button: true,
      label: '${pack.label} icon pack',
      excludeSemantics: true,
      child: Material(
        color: selected ? colors.accentSoft : colors.surfaceLow,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: AnimatedContainer(
            duration: AppSpacing.motion(context, AppSpacing.motionFast),
            width: 152,
            padding: const EdgeInsets.fromLTRB(14, 13, 14, 12),
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: selected ? colors.accent : colors.ghostBorder,
                width: selected ? 1.6 : 1.0,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ElaraIcon(
                      ElaraIconId.home,
                      active: previewActive,
                      size: 19,
                      color: iconColor,
                      packOverride: pack,
                    ),
                    ElaraIcon(
                      ElaraIconId.bookmark,
                      active: previewActive,
                      size: 19,
                      color: iconColor,
                      packOverride: pack,
                    ),
                    ElaraIcon(
                      ElaraIconId.themeToggle,
                      active: previewActive,
                      size: 19,
                      color: iconColor,
                      packOverride: pack,
                    ),
                    ElaraIcon(
                      ElaraIconId.sparkles,
                      active: previewActive,
                      size: 19,
                      color: iconColor,
                      packOverride: pack,
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pack.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.titleSmall?.copyWith(
                        fontSize: 13,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w600,
                        color: selected
                            ? colors.onAccentSoft
                            : colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      pack.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.bodySmall?.copyWith(
                        fontSize: 10.5,
                        color: selected
                            ? colors.onAccentSoft.withValues(alpha: 0.80)
                            : colors.outline,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PaletteSwatchCard extends StatelessWidget {
  const _PaletteSwatchCard({
    required this.label,
    required this.paperColor,
    required this.softColor,
    required this.accentColor,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final Color paperColor;
  final Color softColor;
  final Color accentColor;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;
    final styles = context.elaraStyles;
    final radius = BorderRadius.circular(styles.radiusMd);

    return Semantics(
      selected: selected,
      button: true,
      label: '$label palette',
      excludeSemantics: true,
      child: Material(
        color: selected ? colors.accentSoft : colors.surfaceLow,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: AnimatedContainer(
            duration: AppSpacing.motion(context, AppSpacing.motionFast),
            width: 88,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: selected ? colors.accent : colors.ghostBorder,
                width: selected ? 1.6 : 1.0,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 48,
                  height: 22,
                  child: Stack(
                    alignment: Alignment.centerLeft,
                    children: [
                      Positioned(
                        left: 0,
                        child: _SwatchDot(
                          color: paperColor,
                          border: colors.ghostBorder,
                        ),
                      ),
                      Positioned(
                        left: 14,
                        child: _SwatchDot(color: softColor),
                      ),
                      Positioned(
                        left: 28,
                        child: _SwatchDot(color: accentColor),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodySmall?.copyWith(
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color:
                        selected ? colors.onAccentSoft : colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SwatchDot extends StatelessWidget {
  const _SwatchDot({required this.color, this.border});

  final Color color;
  final Color? border;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: border != null ? Border.all(color: border!, width: 1) : null,
      ),
    );
  }
}

class _VisualVariantTile extends StatelessWidget {
  const _VisualVariantTile({
    required this.variant,
    required this.selected,
    required this.onTap,
  });

  final VisualPlateVariant variant;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;
    final styles = context.elaraStyles;
    final radius = BorderRadius.circular(styles.radiusMd);

    return Semantics(
      selected: selected,
      button: true,
      label: '${variant.label} home visual card',
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: SizedBox(
            width: 122,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedContainer(
                  duration: AppSpacing.motion(context, AppSpacing.motionFast),
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    borderRadius: radius,
                    border: Border.all(
                      color: selected ? colors.accent : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: Stack(
                    children: [
                      VisualPlatePreview(
                        variant: variant,
                        width: 112,
                        height: 76,
                        borderRadius: (styles.radiusMd - 3).clamp(4.0, 28.0),
                      ),
                      if (selected)
                        Positioned(
                          right: 6,
                          top: 6,
                          child: Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              color: colors.accent,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: ElaraIcon(
                                ElaraIconId.check,
                                size: 12,
                                color:
                                    Theme.of(context).colorScheme.onSecondary,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    variant.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.bodySmall?.copyWith(
                      fontSize: 12,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color:
                          selected ? colors.textPrimary : colors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StyleGroupCard extends StatelessWidget {
  const _StyleGroupCard({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ElaraCard(
      tier: ElaraSurfaceTier.low,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: context.textTheme.titleMedium),
          const SizedBox(height: 2),
          Text(subtitle, style: context.textTheme.bodySmall),
          const SizedBox(height: AppSpacing.sm),
          child,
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
    final styles = context.elaraStyles;
    final radius = BorderRadius.circular(styles.buttonRadius);

    return Semantics(
      selected: selected,
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: selected ? colors.accentSoft : Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Container(
            constraints: const BoxConstraints(
              minHeight: AppSpacing.minTouchTarget,
            ),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.labelLarge?.copyWith(
                fontSize: 13,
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
    final styles = context.elaraStyles;
    final radius = BorderRadius.circular(styles.buttonRadius);

    return Semantics(
      selected: selected,
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: selected ? colors.accentSoft : colors.card,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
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
