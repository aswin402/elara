import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:hugeicons/styles/stroke_rounded.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_style_tokens.dart';
import '../../shared/models/user_preferences.dart';

/// Semantic icon catalog shared across ELARA so switching between HugeIcons,
/// Lucide, Fine Line, and Classic icon packs updates every screen seamlessly.
enum ElaraIconId {
  home,
  explore,
  profile,
  settings,
  search,
  bookmark,
  bookmarks,
  themeToggle,
  sun,
  moon,
  audio,
  hearing,
  arrowForward,
  arrowBack,
  chevronRight,
  close,
  check,
  checkCircle,
  sync,
  reset,
  book,
  sparkles,
  filter,
  bell,
  clock,
  info,
  shield,
  error,
  streak,
  palette,
  typography,
  shapes,
  compassOff,
  searchOff,
}

/// Customizable, micro-animated vector icon widget combining HugeIcons
/// Stroke Rounded, Lucide, Fine Line hairline strokes, and Classic Material
/// with state-morphing and hover/tap micro-motion inspired by MorphIcons,
/// HugeIcons Animated, Lucide Animated, and ItsHover.
class ElaraIcon extends StatefulWidget {
  const ElaraIcon(
    this.id, {
    super.key,
    this.size = 22,
    this.color,
    this.active = false,
    this.spinning = false,
    this.semanticLabel,
    this.packOverride,
    this.motionOverride,
  });

  final ElaraIconId id;
  final double size;
  final Color? color;
  final bool active;
  final bool spinning;
  final String? semanticLabel;
  final IconPackPreset? packOverride;
  final IconMotionPreset? motionOverride;

  @override
  State<ElaraIcon> createState() => _ElaraIconState();
}

class _ElaraIconState extends State<ElaraIcon> with TickerProviderStateMixin {
  late final AnimationController _spinController;
  late final AnimationController _impulseController;
  bool _hovered = false;

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    );
    _impulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    if (widget.spinning) {
      _spinController.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant ElaraIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.spinning != oldWidget.spinning) {
      if (widget.spinning) {
        _spinController.repeat();
      } else {
        _spinController.stop();
        _spinController.reset();
      }
    }
    if (widget.active != oldWidget.active || widget.id != oldWidget.id) {
      _impulseController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _spinController.dispose();
    _impulseController.dispose();
    super.dispose();
  }

  bool get _usesRotationalMorph =>
      widget.id == ElaraIconId.themeToggle ||
      widget.id == ElaraIconId.sun ||
      widget.id == ElaraIconId.moon ||
      widget.id == ElaraIconId.settings ||
      widget.id == ElaraIconId.sync ||
      widget.id == ElaraIconId.reset;

  bool get _usesLiftMorph =>
      widget.id == ElaraIconId.bookmark ||
      widget.id == ElaraIconId.bookmarks ||
      widget.id == ElaraIconId.home ||
      widget.id == ElaraIconId.streak ||
      widget.id == ElaraIconId.sparkles;

  Widget _buildGlyph(
    BuildContext context, {
    required IconPackPreset pack,
    required Color resolvedColor,
  }) {
    return switch (pack) {
      IconPackPreset.hugeRounded => HugeIcon(
          icon: _hugeIconFor(widget.id, widget.active),
          size: widget.size,
          color: resolvedColor,
          strokeWidth: widget.active ? 2.1 : 1.7,
        ),
      IconPackPreset.editorialThin => HugeIcon(
          icon: _hugeIconFor(widget.id, widget.active),
          size: widget.size,
          color: resolvedColor,
          strokeWidth: widget.active ? 1.55 : 1.2,
        ),
      IconPackPreset.lucideMinimal => Icon(
          _lucideIconFor(widget.id, widget.active),
          size: widget.size,
          color: resolvedColor,
          semanticLabel: widget.semanticLabel,
        ),
      IconPackPreset.classicMaterial => Icon(
          _materialIconFor(widget.id, widget.active),
          size: widget.size,
          color: resolvedColor,
          semanticLabel: widget.semanticLabel,
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final styles = context.elaraStyles;
    final pack = widget.packOverride ?? styles.iconPack;
    final motion = MediaQuery.disableAnimationsOf(context)
        ? IconMotionPreset.still
        : (widget.motionOverride ?? styles.iconMotion);

    final resolvedColor =
        widget.color ?? IconTheme.of(context).color ?? Colors.black;

    final glyph = KeyedSubtree(
      key: ValueKey('${pack.name}_${widget.id.name}_${widget.active}'),
      child: _buildGlyph(
        context,
        pack: pack,
        resolvedColor: resolvedColor,
      ),
    );

    Widget content;
    if (motion == IconMotionPreset.still) {
      content = glyph;
    } else {
      final duration = switch (motion) {
        IconMotionPreset.morph => const Duration(milliseconds: 260),
        IconMotionPreset.lively => const Duration(milliseconds: 320),
        IconMotionPreset.subtle => const Duration(milliseconds: 160),
        IconMotionPreset.still => Duration.zero,
      };

      content = AnimatedSwitcher(
        duration: AppSpacing.motion(context, duration),
        switchInCurve: motion == IconMotionPreset.lively
            ? Curves.easeOutBack
            : Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          if (motion == IconMotionPreset.subtle) {
            return FadeTransition(
              opacity: animation,
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.90, end: 1.0).animate(animation),
                child: child,
              ),
            );
          }

          final scale = Tween<double>(
            begin: motion == IconMotionPreset.lively ? 0.62 : 0.76,
            end: 1.0,
          ).animate(animation);

          if (_usesRotationalMorph) {
            final turns = Tween<double>(
              begin: motion == IconMotionPreset.lively ? -0.22 : -0.14,
              end: 0.0,
            ).animate(animation);
            return FadeTransition(
              opacity: animation,
              child: RotationTransition(
                turns: turns,
                child: ScaleTransition(scale: scale, child: child),
              ),
            );
          }

          return FadeTransition(
            opacity: animation,
            child: ScaleTransition(scale: scale, child: child),
          );
        },
        child: glyph,
      );

      // Lively micro-bounce / subtle tilt impulse on state activation
      if (motion == IconMotionPreset.lively) {
        content = AnimatedBuilder(
          animation: _impulseController,
          builder: (context, child) {
            final t = _impulseController.value;
            if (t == 0 || t == 1) return child!;
            final wave = math.sin(t * math.pi * 2) * (1 - t);
            final dy = _usesLiftMorph ? -3.0 * math.sin(t * math.pi) : 0.0;
            final angle = _usesRotationalMorph ? wave * 0.20 : wave * 0.09;
            return Transform.translate(
              offset: Offset(0, dy),
              child: Transform.rotate(angle: angle, child: child),
            );
          },
          child: content,
        );
      }
    }

    if (widget.spinning) {
      content = RotationTransition(turns: _spinController, child: content);
    }

    // Interactive desktop/web hover micro-motion inspired by ItsHover
    if (motion == IconMotionPreset.lively || motion == IconMotionPreset.morph) {
      final hoverScale = _hovered
          ? (motion == IconMotionPreset.lively ? 1.12 : 1.06)
          : 1.0;
      final hoverOffset = _hovered && motion == IconMotionPreset.lively
          ? const Offset(0, -1.5)
          : Offset.zero;
      content = MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: AnimatedScale(
          scale: hoverScale,
          duration: AppSpacing.motion(context, AppSpacing.motionFast),
          curve: Curves.easeOutBack,
          child: AnimatedSlide(
            offset: Offset(hoverOffset.dx / widget.size, hoverOffset.dy / widget.size),
            duration: AppSpacing.motion(context, AppSpacing.motionFast),
            curve: Curves.easeOut,
            child: content,
          ),
        ),
      );
    }

    if (widget.semanticLabel != null &&
        (pack == IconPackPreset.hugeRounded ||
            pack == IconPackPreset.editorialThin)) {
      content = Semantics(label: widget.semanticLabel, child: content);
    }

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Center(child: content),
    );
  }

  static List<List<dynamic>> _hugeIconFor(ElaraIconId id, bool active) {
    return switch (id) {
      ElaraIconId.home =>
        active ? HugeIconsStrokeRounded.home03 : HugeIconsStrokeRounded.home01,
      ElaraIconId.explore => HugeIconsStrokeRounded.search01,
      ElaraIconId.profile => active
          ? HugeIconsStrokeRounded.userCircle
          : HugeIconsStrokeRounded.user02,
      ElaraIconId.settings => HugeIconsStrokeRounded.slidersHorizontal,
      ElaraIconId.search => HugeIconsStrokeRounded.search01,
      ElaraIconId.bookmark => active
          ? HugeIconsStrokeRounded.bookmarkCheck02
          : HugeIconsStrokeRounded.bookmarkAdd01,
      ElaraIconId.bookmarks => HugeIconsStrokeRounded.allBookmark,
      ElaraIconId.themeToggle => active
          ? HugeIconsStrokeRounded.sun03
          : HugeIconsStrokeRounded.moon02,
      ElaraIconId.sun => HugeIconsStrokeRounded.sun03,
      ElaraIconId.moon => HugeIconsStrokeRounded.moon02,
      ElaraIconId.audio => HugeIconsStrokeRounded.volumeHigh,
      ElaraIconId.hearing => HugeIconsStrokeRounded.headphones,
      ElaraIconId.arrowForward => HugeIconsStrokeRounded.arrowRight02,
      ElaraIconId.arrowBack => HugeIconsStrokeRounded.arrowLeft02,
      ElaraIconId.chevronRight => HugeIconsStrokeRounded.chevronRight,
      ElaraIconId.close => HugeIconsStrokeRounded.cancel01,
      ElaraIconId.check => HugeIconsStrokeRounded.tick02,
      ElaraIconId.checkCircle => HugeIconsStrokeRounded.checkmarkCircle02,
      ElaraIconId.sync => HugeIconsStrokeRounded.refresh,
      ElaraIconId.reset => HugeIconsStrokeRounded.reload,
      ElaraIconId.book => HugeIconsStrokeRounded.bookOpen01,
      ElaraIconId.sparkles => HugeIconsStrokeRounded.sparkles,
      ElaraIconId.filter => HugeIconsStrokeRounded.filterHorizontal,
      ElaraIconId.bell => HugeIconsStrokeRounded.notification01,
      ElaraIconId.clock => HugeIconsStrokeRounded.clock01,
      ElaraIconId.info => HugeIconsStrokeRounded.informationCircle,
      ElaraIconId.shield => HugeIconsStrokeRounded.shield01,
      ElaraIconId.error => HugeIconsStrokeRounded.alertCircle,
      ElaraIconId.streak => HugeIconsStrokeRounded.fire,
      ElaraIconId.palette => HugeIconsStrokeRounded.paintBoard,
      ElaraIconId.typography => HugeIconsStrokeRounded.textFont,
      ElaraIconId.shapes => HugeIconsStrokeRounded.shapes,
      ElaraIconId.compassOff => HugeIconsStrokeRounded.compass01,
      ElaraIconId.searchOff => HugeIconsStrokeRounded.search02,
    };
  }

  static IconData _lucideIconFor(ElaraIconId id, bool active) {
    return switch (id) {
      ElaraIconId.home => LucideIcons.house,
      ElaraIconId.explore => LucideIcons.search,
      ElaraIconId.profile => LucideIcons.userRound,
      ElaraIconId.settings => LucideIcons.slidersHorizontal,
      ElaraIconId.search => LucideIcons.search,
      ElaraIconId.bookmark =>
        active ? LucideIcons.bookmarkCheck : LucideIcons.bookmarkPlus,
      ElaraIconId.bookmarks => LucideIcons.bookMarked,
      ElaraIconId.themeToggle => active ? LucideIcons.sun : LucideIcons.moon,
      ElaraIconId.sun => LucideIcons.sun,
      ElaraIconId.moon => LucideIcons.moon,
      ElaraIconId.audio => LucideIcons.volume2,
      ElaraIconId.hearing => LucideIcons.headphones,
      ElaraIconId.arrowForward => LucideIcons.arrowRight,
      ElaraIconId.arrowBack => LucideIcons.arrowLeft,
      ElaraIconId.chevronRight => LucideIcons.chevronRight,
      ElaraIconId.close => LucideIcons.x,
      ElaraIconId.check => LucideIcons.check,
      ElaraIconId.checkCircle => LucideIcons.circleCheck,
      ElaraIconId.sync => LucideIcons.refreshCw,
      ElaraIconId.reset => LucideIcons.rotateCcw,
      ElaraIconId.book => LucideIcons.bookOpen,
      ElaraIconId.sparkles => LucideIcons.sparkles,
      ElaraIconId.filter => LucideIcons.listFilter,
      ElaraIconId.bell => LucideIcons.bell,
      ElaraIconId.clock => LucideIcons.clock,
      ElaraIconId.info => LucideIcons.info,
      ElaraIconId.shield => LucideIcons.shield,
      ElaraIconId.error => LucideIcons.circleAlert,
      ElaraIconId.streak => LucideIcons.flame,
      ElaraIconId.palette => LucideIcons.palette,
      ElaraIconId.typography => LucideIcons.type,
      ElaraIconId.shapes => LucideIcons.shapes,
      ElaraIconId.compassOff => LucideIcons.compass,
      ElaraIconId.searchOff => LucideIcons.search,
    };
  }

  static IconData _materialIconFor(ElaraIconId id, bool active) {
    return switch (id) {
      ElaraIconId.home => active ? Icons.home_rounded : Icons.home_outlined,
      ElaraIconId.explore =>
        active ? Icons.search_rounded : Icons.search_outlined,
      ElaraIconId.profile =>
        active ? Icons.person_rounded : Icons.person_outline_rounded,
      ElaraIconId.settings => Icons.tune_rounded,
      ElaraIconId.search => Icons.search_rounded,
      ElaraIconId.bookmark =>
        active ? Icons.bookmark_rounded : Icons.bookmark_add_outlined,
      ElaraIconId.bookmarks => Icons.bookmarks_outlined,
      ElaraIconId.themeToggle =>
        active ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
      ElaraIconId.sun => Icons.light_mode_outlined,
      ElaraIconId.moon => Icons.dark_mode_outlined,
      ElaraIconId.audio => Icons.volume_up_rounded,
      ElaraIconId.hearing => Icons.hearing_outlined,
      ElaraIconId.arrowForward => Icons.arrow_forward_rounded,
      ElaraIconId.arrowBack => Icons.arrow_back_rounded,
      ElaraIconId.chevronRight => Icons.chevron_right_rounded,
      ElaraIconId.close => Icons.close_rounded,
      ElaraIconId.check => Icons.check_rounded,
      ElaraIconId.checkCircle => Icons.check_circle_rounded,
      ElaraIconId.sync => Icons.sync_rounded,
      ElaraIconId.reset => Icons.refresh_rounded,
      ElaraIconId.book => Icons.menu_book_outlined,
      ElaraIconId.sparkles => Icons.auto_awesome_outlined,
      ElaraIconId.filter => Icons.filter_list_rounded,
      ElaraIconId.bell => Icons.notifications_none_rounded,
      ElaraIconId.clock => Icons.schedule_rounded,
      ElaraIconId.info => Icons.info_outline_rounded,
      ElaraIconId.shield => Icons.shield_outlined,
      ElaraIconId.error => Icons.error_outline_rounded,
      ElaraIconId.streak => Icons.local_fire_department_outlined,
      ElaraIconId.palette => Icons.palette_outlined,
      ElaraIconId.typography => Icons.text_fields_rounded,
      ElaraIconId.shapes => Icons.category_outlined,
      ElaraIconId.compassOff => Icons.explore_off_outlined,
      ElaraIconId.searchOff => Icons.search_off_rounded,
    };
  }
}
