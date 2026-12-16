import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import '../utils/price_formatter.dart';

/// One amount in a [PriceBreakdownCard].
class PriceLine {
  const PriceLine(this.label, this.value, {this.isSaving = false});

  /// The delivery fee, or "Free".
  PriceLine.delivery(int feePaise)
    : this(
        'Delivery',
        feePaise == 0 ? 'Free' : PriceFormatter.format(feePaise),
        isSaving: feePaise == 0,
      );

  final String label;
  final String value;

  /// Shown in green: money the customer keeps.
  final bool isSaving;
}

/// Price lines and a total, for the bag, checkout and orders.
class PriceBreakdownCard extends StatelessWidget {
  const PriceBreakdownCard({
    super.key,
    required this.title,
    required this.lines,
    required this.totalPaise,
    this.footnote,
  });

  final String title;
  final List<PriceLine> lines;
  final int totalPaise;

  /// A saving to point out under the total.
  final String? footnote;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: AppTypography.titleMedium),
          const SizedBox(height: AppSpacing.md),
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Row(
                children: [
                  Expanded(
                    child: Text(line.label, style: AppTypography.bodyMedium),
                  ),
                  Text(
                    line.value,
                    style: AppTypography.bodyMedium.copyWith(
                      color: line.isSaving
                          ? AppColors.success
                          : AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          const Divider(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(child: Text('Total', style: AppTypography.titleMedium)),
              Text(
                PriceFormatter.format(totalPaise),
                style: AppTypography.titleMedium,
              ),
            ],
          ),
          if (footnote != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              footnote!,
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.success,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
