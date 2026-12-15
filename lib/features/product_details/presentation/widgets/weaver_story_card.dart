import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../catalog/domain/entities/vendor.dart';

/// The vendor behind a product, with a link to their storefront.
class WeaverStoryCard extends StatelessWidget {
  const WeaverStoryCard({
    super.key,
    required this.vendor,
    required this.onVisitStorefront,
  });

  final Vendor vendor;
  final VoidCallback onVisitStorefront;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: AppRadius.lgAll,
      child: ColoredBox(
        color: AppColors.beigeLight,
        child: IkatPattern(
          opacity: 0.08,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('THE WEAVER', style: AppTypography.overline),
                const SizedBox(height: AppSpacing.xs),
                Text(vendor.name, style: AppTypography.headlineSmall),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  '${vendor.location} · weaving since ${vendor.weavingSince}',
                  style: AppTypography.bodySmall,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(vendor.story, style: AppTypography.bodyMedium),
                const SizedBox(height: AppSpacing.md),
                AppButton.secondary(
                  label: 'Visit storefront',
                  icon: Icons.arrow_forward_rounded,
                  expand: false,
                  onPressed: onVisitStorefront,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
