import 'dart:ui';

import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_style_tokens.dart';
import '../../shared/models/user_preferences.dart';
import '../utils/word_text_matcher.dart';
import 'elara_icons.dart';

/// Shared grammatical pluralization helper to avoid ad-hoc ternaries and
/// `"1 words"` bugs across screens.
String pluralize(int count, String singular, [String? plural]) {
  final word = count == 1 ? singular : (plural ?? '${singular}s');
  return '$count $word';
}

/// Tonal surface tier following "The Lexical Curator" No-Line architecture.
enum ElaraSurfaceTier {
  /// Floating elevated card (`#FFFFFF` light / `#262A28` dark) with soft ambient glow.
  elevated,

  /// Soft recessed tonal block (`#F2F4F2` light / `#1B1E1D` dark).
  low,

  /// Mid tonal grouping block (`#ECEFEC` light / `#222624` dark).
  mid,
}

/// Borderless tonal surface card that achieves depth through color stacking
/// and whisper-soft ambient shadow rather than 1px lines.
class ElaraCard extends StatelessWidget {
  const ElaraCard({
    super.key,
    required this.child,
    this.tier = ElaraSurfaceTier.elevated,
    this.padding = const EdgeInsets.all(AppSpacing.cardPadding),
    this.onTap,
    this.backgroundColor,
    this.borderColor,
    this.borderRadius = AppSpacing.radiusLg,
    this.showShadow,
  });

  final Widget child;
  final ElaraSurfaceTier tier;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final Color? borderColor;
  final double borderRadius;
  final bool? showShadow;

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;
    final styles = context.elaraStyles;
    final radius = BorderRadius.circular(styles.resolveCardRadius(borderRadius));

    final bg = backgroundColor ??
        switch (tier) {
          ElaraSurfaceTier.elevated => colors.card,
          ElaraSurfaceTier.low => colors.surfaceLow,
          ElaraSurfaceTier.mid => colors.surfaceMid,
        };

    final effectiveBorder = switch (styles.cardStyle) {
      CardStylePreset.outlined => Border.all(
          color: borderColor ?? colors.ghostBorder,
          width: borderColor != null ? 1.2 : 1.0,
        ),
      _ => borderColor != null
          ? Border.all(color: borderColor!, width: 1.2)
          : null,
    };

    final shadows = switch (styles.cardStyle) {
      CardStylePreset.tonal =>
        (showShadow ?? (tier == ElaraSurfaceTier.elevated))
            ? colors.ambientShadow
            : const <BoxShadow>[],
      CardStylePreset.outlined => const <BoxShadow>[],
      CardStylePreset.elevated => (showShadow ?? true)
          ? (tier == ElaraSurfaceTier.elevated
              ? colors.elevatedShadow
              : colors.ambientShadow)
          : const <BoxShadow>[],
      CardStylePreset.flat => const <BoxShadow>[],
    };

    final card = DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: radius,
        border: effectiveBorder,
        boxShadow: shadows,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: onTap != null
            ? InkWell(
                onTap: onTap,
                borderRadius: radius,
                child: Padding(padding: padding, child: child),
              )
            : Padding(padding: padding, child: child),
      ),
    );

    if (onTap == null) return card;
    return Semantics(button: true, child: card);
  }
}

/// Unified frosted-glass bottom action bar shared across full-screen flows
/// (Daily Learning, Word Detail, Quiz, Revision Session, Bookmark Review).
class ElaraGlassBottomBar extends StatelessWidget {
  const ElaraGlassBottomBar({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(
      AppSpacing.screenHorizontal,
      AppSpacing.sm,
      AppSpacing.screenHorizontal,
      AppSpacing.md,
    ),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;
    final styles = context.elaraStyles;

    if (styles.navBarStyle == NavBarStylePreset.solidMinimal) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: colors.card,
          border: Border(top: BorderSide(color: colors.ghostBorder)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(padding: padding, child: child),
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(styles.radiusXl),
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.card.withValues(alpha: 0.88),
            boxShadow: colors.dockShadow,
          ),
          child: SafeArea(
            top: false,
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
  }
}

/// Renders text with soft book-highlighter accenting on target-word matches
/// using [WordTextMatcher], active [HighlightStylePreset], and [Text.rich]
/// (honoring OS Dynamic Type scaling).
class ElaraHighlightedText extends StatelessWidget {
  const ElaraHighlightedText({
    super.key,
    required this.text,
    required this.targetWord,
    required this.baseStyle,
    this.highlightStyle,
    this.highlightPreset,
    this.prefix = '',
    this.suffix = '',
  });

  final String text;
  final String targetWord;
  final TextStyle baseStyle;
  final TextStyle? highlightStyle;
  final HighlightStylePreset? highlightPreset;
  final String prefix;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;
    final effectivePreset =
        highlightPreset ?? context.elaraStyles.highlightStyle;
    final effectiveHighlight = highlightStyle ??
        switch (effectivePreset) {
          HighlightStylePreset.underline => baseStyle.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w700,
              decoration: TextDecoration.underline,
              decorationColor: colors.accentSoft,
              decorationThickness: 4.5,
            ),
          HighlightStylePreset.pillFill => baseStyle.copyWith(
              color: colors.onAccentSoft,
              fontWeight: FontWeight.w700,
              backgroundColor: colors.accentSoft,
            ),
          HighlightStylePreset.boldAccent => baseStyle.copyWith(
              color: colors.accent,
              fontWeight: FontWeight.w700,
              decoration: TextDecoration.none,
            ),
        };

    final matched = WordTextMatcher.matchSpans(
      text: text,
      targetWord: targetWord,
    );
    final display = matched.displayText;

    final children = <TextSpan>[
      if (prefix.isNotEmpty) TextSpan(text: prefix, style: baseStyle),
    ];

    if (matched.spans.isEmpty) {
      children.add(TextSpan(text: display, style: baseStyle));
    } else {
      var cursor = 0;
      for (final span in matched.spans) {
        if (span.start > cursor) {
          children.add(
            TextSpan(
              text: display.substring(cursor, span.start),
              style: baseStyle,
            ),
          );
        }
        children.add(
          TextSpan(
            text: display.substring(span.start, span.end),
            style: effectiveHighlight,
          ),
        );
        cursor = span.end;
      }
      if (cursor < display.length) {
        children.add(
          TextSpan(text: display.substring(cursor), style: baseStyle),
        );
      }
    }

    if (suffix.isNotEmpty) {
      children.add(TextSpan(text: suffix, style: baseStyle));
    }

    return Text.rich(TextSpan(children: children));
  }
}

/// Signature vertical-pill-bar section heading (`| Meaning`, `| Usage`).
class ElaraAccentHeading extends StatelessWidget {
  const ElaraAccentHeading(
    this.title, {
    super.key,
    this.usePrimaryBar = false,
    this.trailing,
  });

  final String title;
  final bool usePrimaryBar;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;
    return Row(
      children: [
        Container(
          width: 4,
          height: 22,
          decoration: BoxDecoration(
            color: usePrimaryBar ? colors.primary : colors.accent,
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: context.textTheme.headlineMedium?.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

/// Silk-gradient pill CTA matching the Lexical Curator button treatment.
class ElaraPrimaryButton extends StatelessWidget {
  const ElaraPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.elaraIcon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final ElaraIconId? elaraIcon;

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;
    final styles = context.elaraStyles;
    final btnRadius = BorderRadius.circular(styles.buttonRadius);
    final disabled = onPressed == null;

    return Semantics(
      container: true,
      button: true,
      enabled: !disabled,
      label: label,
      excludeSemantics: true,
      child: AnimatedOpacity(
        duration: AppSpacing.motion(context, AppSpacing.motionFast),
        opacity: disabled ? 0.45 : 1.0,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: colors.primaryGradient,
            borderRadius: btnRadius,
            boxShadow: disabled ? const [] : colors.ambientShadow,
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: btnRadius,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onPressed,
              borderRadius: btnRadius,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minWidth: AppSpacing.minTouchTarget,
                  minHeight: AppSpacing.primaryButtonHeight,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 14,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (elaraIcon != null) ...[
                        ElaraIcon(elaraIcon!, size: 19, color: colors.onPrimary),
                        const SizedBox(width: 8),
                      ] else if (icon != null) ...[
                        Icon(icon, size: 19, color: colors.onPrimary),
                        const SizedBox(width: 8),
                      ],
                      Flexible(
                        child: Text(
                          label,
                          style: context.textTheme.labelLarge?.copyWith(
                            color: colors.onPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Subtle uppercase editorial section label.
class ElaraSectionLabel extends StatelessWidget {
  const ElaraSectionLabel(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;
    return Row(
      children: [
        Expanded(
          child: Text(
            text.toUpperCase(),
            style: context.textTheme.labelSmall?.copyWith(
              letterSpacing: 1.8,
              color: colors.outline,
            ),
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

/// Soft pill badge / book-highlighter chip.
class ElaraPillBadge extends StatelessWidget {
  const ElaraPillBadge({
    super.key,
    required this.label,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.icon,
    this.elaraIcon,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
  });

  final String label;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? borderColor;
  final IconData? icon;
  final ElaraIconId? elaraIcon;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;
    final styles = context.elaraStyles;
    final fg = foregroundColor ?? colors.textSecondary;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor ?? colors.surfaceMid,
        borderRadius: BorderRadius.circular(styles.buttonRadius),
        border: borderColor != null
            ? Border.all(color: borderColor!, width: 1)
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (elaraIcon != null) ...[
            ElaraIcon(elaraIcon!, size: 14, color: fg),
            const SizedBox(width: 6),
          ] else if (icon != null) ...[
            Icon(icon, size: 14, color: fg),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.bodySmall?.copyWith(
                color: fg,
                fontWeight: FontWeight.w500,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Quiet centered loading indicator.
class ElaraLoadingState extends StatelessWidget {
  const ElaraLoadingState({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                color: colors.accent,
              ),
            ),
            if (message != null) ...[
              const SizedBox(height: AppSpacing.md),
              Text(
                message!,
                style: context.textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Calm, gallery-like empty state with optional call to action.
class ElaraEmptyState extends StatelessWidget {
  const ElaraEmptyState({
    super.key,
    this.icon,
    this.elaraIcon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  }) : assert(icon != null || elaraIcon != null);

  final IconData? icon;
  final ElaraIconId? elaraIcon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: colors.surfaceMid,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: elaraIcon != null
                      ? ElaraIcon(
                          elaraIcon!,
                          size: 26,
                          color: colors.textSecondary,
                        )
                      : Icon(icon, size: 26, color: colors.textSecondary),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                title,
                style: context.textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                subtitle,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: colors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: AppSpacing.lg),
                ElaraPrimaryButton(label: actionLabel!, onPressed: onAction),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Recoverable error display with retry button.
class ElaraErrorState extends StatelessWidget {
  const ElaraErrorState({
    super.key,
    required this.message,
    this.onRetry,
  });

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.elaraColors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ElaraIcon(ElaraIconId.error, size: 32, color: colors.error),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Something went awry',
                style: context.textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                message,
                style: context.textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
              if (onRetry != null) ...[
                const SizedBox(height: AppSpacing.md),
                OutlinedButton(
                  onPressed: onRetry,
                  child: const Text('Try again'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
