import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/price_formatter.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/cart.dart';

/// Total MRP, discount, delivery and amount to pay.
class PriceSummaryCard extends StatelessWidget {
  const PriceSummaryCard({super.key, required this.cart});

  final Cart cart;

  @override
  Widget build(BuildContext context) {
    final discount = PriceFormatter.format(cart.discountPaise);
    final hasDiscount = cart.discountPaise > 0;
    return PriceBreakdownCard(
      title:
          'Price details (${cart.itemCount} '
          '${cart.itemCount == 1 ? 'item' : 'items'})',
      lines: [
        PriceLine('Total MRP', PriceFormatter.format(cart.totalMrpPaise)),
        if (hasDiscount) PriceLine('Discount', '-$discount', isSaving: true),
        PriceLine.delivery(cart.deliveryFeePaise),
      ],
      totalPaise: cart.totalPaise,
      footnote: hasDiscount ? 'You save $discount on this order' : null,
    );
  }
}
