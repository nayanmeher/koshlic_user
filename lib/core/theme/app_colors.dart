import 'package:material_ui/material_ui.dart';

/// Koshalic brand palette.
///
/// Only brand tokens and their derived tints live here. Widgets should read
/// colours from the theme where possible, and fall back to these tokens for
/// brand-specific accents.
abstract final class AppColors {
  // Brand core.
  static const Color maroon = Color(0xFF722D36);
  static const Color gold = Color(0xFFB78A54);
  static const Color beige = Color(0xFFE9DDC9);
  static const Color charcoal = Color(0xFF292725);
  static const Color ivory = Color(0xFFFAF7F1);

  // Derived tints and shades.
  static const Color maroonDeep = Color(0xFF5A222A);
  static const Color maroonSoft = Color(0xFFF3E6E4);
  static const Color goldSoft = Color(0xFFF2E8DA);
  static const Color beigeLight = Color(0xFFF3ECE0);
  static const Color white = Color(0xFFFFFFFF);

  // Text.
  static const Color textPrimary = charcoal;
  static const Color textSecondary = Color(0xFF6B6560);
  static const Color textMuted = Color(0xFF9A928A);
  static const Color textOnDark = ivory;

  // Lines and surfaces.
  static const Color divider = Color(0xFFE4DACB);
  static const Color surface = white;
  static const Color scrim = Color(0x99292725);

  // Feedback.
  static const Color error = Color(0xFFA23B3B);
  static const Color success = Color(0xFF4E7A55);

  /// Warm, low-opacity shadow tint (never pure black).
  static const Color shadow = Color(0x1A3B2A22);
}
