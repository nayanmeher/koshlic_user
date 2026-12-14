import 'package:material_ui/material_ui.dart';

import '../constants/brand.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// The KOSHALIC wordmark with a gold rule and optional tagline.
class BrandWordmark extends StatelessWidget {
  const BrandWordmark({super.key, this.showTagline = true, this.scale = 1});

  final bool showTagline;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          Brand.name,
          textAlign: TextAlign.center,
          style: AppTypography.wordmark.copyWith(
            fontSize: AppTypography.wordmark.fontSize! * scale,
            letterSpacing: AppTypography.wordmark.letterSpacing! * scale,
          ),
        ),
        if (showTagline) ...[
          const SizedBox(height: AppSpacing.md),
          Container(width: 40 * scale, height: 1, color: AppColors.gold),
          const SizedBox(height: AppSpacing.md),
          Text(
            Brand.tagline,
            textAlign: TextAlign.center,
            style: AppTypography.bodyMedium.copyWith(
              fontStyle: FontStyle.italic,
              fontFamily: AppTypography.displayFamily,
              fontSize: 15 * scale,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}
