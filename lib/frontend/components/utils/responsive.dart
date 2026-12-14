import 'package:flutter/material.dart';

extension ResponsiveContext on BuildContext {
  double get screenWidth => MediaQuery.sizeOf(this).width;
  double get screenHeight => MediaQuery.sizeOf(this).height;

  bool get isCompact => screenWidth < 360;
  bool get isTablet => screenWidth >= 600;

  /// Percentage of screen width (e.g., 0.3 = 30% of width)
  double wp(double fraction) => screenWidth * fraction;

  /// Percentage of screen height (e.g., 0.2 = 20% of height)
  double hp(double fraction) => screenHeight * fraction;

  /// Scales a base size gently across phone sizes with safe min/max bounds
  double rSize(double base, {double min = 0.85, double max = 1.25}) {
    final scale = (screenWidth / 390.0).clamp(min, max);
    return base * scale;
  }
}