import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/theme.dart';
import '../../../../core/utils/price_formatter.dart';
import '../../../catalog/domain/entities/product.dart';
import '../../../catalog/domain/entities/product_variant.dart';

/// Asks which colour and size to move to the bag. Pops with the chosen
/// [ProductVariant].
class VariantChoiceSheet extends StatelessWidget {
  const VariantChoiceSheet({super.key, required this.product});

  final Product product;

  static Future<ProductVariant?> show(BuildContext context, Product product) =>
      showModalBottomSheet<ProductVariant>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (_) => VariantChoiceSheet(product: product),
      );

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.7,
        ),
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: Text(
                product.hasSizes ? 'Choose colour and size' : 'Choose colour',
                style: AppTypography.headlineSmall,
              ),
            ),
            for (final variant in product.variants)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                ),
                enabled: variant.isInStock,
                leading: CircleAvatar(
                  radius: 12,
                  backgroundColor: ColourSwatches.forName(variant.colour ?? ''),
                ),
                title: Text(variant.label),
                subtitle: variant.isInStock ? null : const Text('Sold out'),
                trailing: Text(
                  PriceFormatter.format(variant.pricePaise),
                  style: AppTypography.titleSmall,
                ),
                onTap: () => Navigator.of(context).pop(variant),
              ),
            const SizedBox(height: AppSpacing.md),
          ],
        ),
      ),
    );
  }
}
