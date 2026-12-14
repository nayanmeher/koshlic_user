import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Restrained, warm shadows for cards and floating surfaces.
abstract final class AppShadows {
  static const List<BoxShadow> card = [
    BoxShadow(color: AppColors.shadow, blurRadius: 24, offset: Offset(0, 8)),
  ];

  static const List<BoxShadow> floating = [
    BoxShadow(color: AppColors.shadow, blurRadius: 32, offset: Offset(0, 12)),
  ];
}
