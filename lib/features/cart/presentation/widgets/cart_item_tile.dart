import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/cart_item.dart';
import 'quantity_stepper.dart';

/// One bag line: photo, name, variant, price, quantity and remove.
class CartItemTile extends StatelessWidget {
  const CartItemTile({
    super.key,
    required this.item,
    required this.onTap,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
  });

  final CartItem item;
  final VoidCallback onTap;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final product = item.product;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: onTap,
          child: SizedBox(
            width: 84,
            child: ProductImage(
              placeholderLabel: product.coverImage.placeholderLabel,
              imageUrl: product.coverImage.url,
              borderRadius: AppRadius.mdAll,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: onTap,
                      child: Text(
                        product.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.titleSmall,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Remove ${product.name}',
                    onPressed: onRemove,
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 20,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
              Text(item.variant.label, style: AppTypography.bodySmall),
              const SizedBox(height: AppSpacing.xs),
              PriceTag(
                pricePaise: item.unitPricePaise,
                mrpPaise: product.mrpPaise,
              ),
              const SizedBox(height: AppSpacing.sm),
              if (item.variant.isInStock)
                QuantityStepper(
                  quantity: item.quantity,
                  onDecrement: item.quantity > 1 ? onDecrement : null,
                  onIncrement: onIncrement,
                )
              else
                Text(
                  'Sold out',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.error,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
