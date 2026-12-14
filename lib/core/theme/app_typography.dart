import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Koshalic type system.
///
/// Playfair Display carries editorial headings; Inter carries body copy and
/// labels. Both fonts are bundled as variable fonts, so every style sets the
/// `wght` axis explicitly alongside [FontWeight] to render the intended weight
/// on all Android versions.
abstract final class AppTypography {
  static const String displayFamily = 'PlayfairDisplay';
  static const String bodyFamily = 'Inter';

  static TextStyle _display(
    double size, {
    FontWeight weight = FontWeight.w500,
    double height = 1.2,
    double letterSpacing = 0,
  }) => TextStyle(
    fontFamily: displayFamily,
    fontSize: size,
    fontWeight: weight,
    fontVariations: [FontVariation.weight(weight.value.toDouble())],
    height: height,
    letterSpacing: letterSpacing,
    color: AppColors.textPrimary,
  );

  static TextStyle _body(
    double size, {
    FontWeight weight = FontWeight.w400,
    double height = 1.5,
    double letterSpacing = 0,
    Color color = AppColors.textPrimary,
  }) => TextStyle(
    fontFamily: bodyFamily,
    fontSize: size,
    fontWeight: weight,
    fontVariations: [FontVariation.weight(weight.value.toDouble())],
    height: height,
    letterSpacing: letterSpacing,
    color: color,
  );

  // Editorial display styles.
  static final TextStyle displayLarge = _display(
    44,
    weight: FontWeight.w600,
    height: 1.1,
    letterSpacing: -0.5,
  );
  static final TextStyle displayMedium = _display(
    34,
    weight: FontWeight.w500,
    height: 1.15,
    letterSpacing: -0.25,
  );
  static final TextStyle displaySmall = _display(28, height: 1.2);
  static final TextStyle headlineMedium = _display(24, height: 1.25);
  static final TextStyle headlineSmall = _display(20, height: 1.3);
  static final TextStyle titleLarge = _display(18, weight: FontWeight.w600);

  // Interface styles.
  static final TextStyle titleMedium = _body(16, weight: FontWeight.w600);
  static final TextStyle titleSmall = _body(14, weight: FontWeight.w600);
  static final TextStyle bodyLarge = _body(16, height: 1.6);
  static final TextStyle bodyMedium = _body(14, color: AppColors.textSecondary);
  static final TextStyle bodySmall = _body(12, color: AppColors.textMuted);
  static final TextStyle labelLarge = _body(
    15,
    weight: FontWeight.w600,
    letterSpacing: 0.3,
    height: 1.2,
  );
  static final TextStyle labelMedium = _body(
    13,
    weight: FontWeight.w500,
    letterSpacing: 0.2,
    height: 1.2,
  );

  /// Small uppercase eyebrow text above headings, e.g. "HANDLOOM HERITAGE".
  static final TextStyle overline = _body(
    11,
    weight: FontWeight.w600,
    letterSpacing: 2.4,
    height: 1.2,
    color: AppColors.gold,
  );

  /// Spaced-out wordmark used for the KOSHALIC brand name.
  static final TextStyle wordmark = _display(
    30,
    weight: FontWeight.w600,
    letterSpacing: 8,
    height: 1,
  ).copyWith(color: AppColors.maroon);

  static TextTheme get textTheme => TextTheme(
    displayLarge: displayLarge,
    displayMedium: displayMedium,
    displaySmall: displaySmall,
    headlineMedium: headlineMedium,
    headlineSmall: headlineSmall,
    titleLarge: titleLarge,
    titleMedium: titleMedium,
    titleSmall: titleSmall,
    bodyLarge: bodyLarge,
    bodyMedium: bodyMedium,
    bodySmall: bodySmall,
    labelLarge: labelLarge,
    labelMedium: labelMedium,
    labelSmall: overline,
  );
}
