import 'package:flutter/material.dart';

/// Generous editorial spacing, soft roundedness, touch targets, and motion.
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;

  static const double screenHorizontal = 24;
  static const double cardPadding = 24;
  static const double minTouchTarget = 48;
  static const double primaryButtonHeight = 54;

  static const double radiusSm = 12;
  static const double radiusMd = 18;
  static const double radiusLg = 24;
  static const double radiusXl = 30;
  static const double radiusPill = 999;

  /// Extra bottom clearance so scrollable pages clear the floating glass nav bar.
  static const double floatingNavBottomClearance = 112;

  static const EdgeInsets screenPadding = EdgeInsets.symmetric(
    horizontal: screenHorizontal,
    vertical: md,
  );

  static const Duration motionFast = Duration(milliseconds: 160);
  static const Duration motionNormal = Duration(milliseconds: 260);
  static const Duration motionSlow = Duration(milliseconds: 380);

  static Duration motion(BuildContext context, Duration base) {
    return MediaQuery.disableAnimationsOf(context) ? Duration.zero : base;
  }
}
