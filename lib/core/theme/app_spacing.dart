import 'package:material_ui/material_ui.dart';

/// Spacing scale on a 4dp grid. Generous by default for an editorial feel.
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
  static const double xxxl = 64;

  /// Horizontal page gutter, scaled up on wider screens.
  static double pageGutter(double screenWidth) {
    if (screenWidth >= 840) return xxl;
    if (screenWidth >= 600) return xl;
    return lg;
  }

  /// Maximum width for reading content so text never stretches on tablets.
  static const double maxContentWidth = 560;

  static const EdgeInsets pagePadding = EdgeInsets.symmetric(horizontal: lg);

  static const SizedBox gapXs = SizedBox(height: xs, width: xs);
  static const SizedBox gapSm = SizedBox(height: sm, width: sm);
  static const SizedBox gapMd = SizedBox(height: md, width: md);
  static const SizedBox gapLg = SizedBox(height: lg, width: lg);
  static const SizedBox gapXl = SizedBox(height: xl, width: xl);
}
