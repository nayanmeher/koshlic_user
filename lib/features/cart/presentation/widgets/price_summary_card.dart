import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/theme.dart';
import '../../../../core/utils/price_formatter.dart';
import '../../domain/entities/cart.dart';

/// Total MRP, discount, delivery and amount to pay.
class PriceSummaryCard extends StatelessWidget {
  const PriceSummaryCard({super.key, required this.cart});

  final Cart cart;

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
          Text(
            'Price details (${cart.itemCount} '
            '${cart.itemCount == 1 ? 'item' : 'items'})',
            style: AppTypography.titleMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          _Line(
            label: 'Total MRP',
            value: PriceFormatter.format(cart.totalMrpPaise),
          ),
          if (cart.discountPaise > 0)
            _Line(
              label: 'Discount',
              value: '-${PriceFormatter.format(cart.discountPaise)}',
              valueColour: AppColors.success,
            ),
          _Line(
            label: 'Delivery',
            value: cart.deliveryFeePaise == 0
                ? 'Free'
                : PriceFormatter.format(cart.deliveryFeePaise),
            valueColour: cart.deliveryFeePaise == 0 ? AppColors.success : null,
          ),
          const Divider(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(child: Text('Total', style: AppTypography.titleMedium)),
              Text(
                PriceFormatter.format(cart.totalPaise),
                style: AppTypography.titleMedium,
              ),
            ],
          ),
          if (cart.discountPaise > 0) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              'You save ${PriceFormatter.format(cart.discountPaise)} '
              'on this order',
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

class _Line extends StatelessWidget {
  const _Line({required this.label, required this.value, this.valueColour});

  final String label;
  final String value;
  final Color? valueColour;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(child: Text(label, style: AppTypography.bodyMedium)),
          Text(
            value,
            style: AppTypography.bodyMedium.copyWith(
              color: valueColour ?? AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
