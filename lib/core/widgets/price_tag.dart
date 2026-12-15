import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/price_formatter.dart';

/// Selling price, with the struck-through MRP and the discount when the
/// item is on offer. Prices are in paise.
class PriceTag extends StatelessWidget {
  const PriceTag({
    super.key,
    required this.pricePaise,
    this.mrpPaise,
    this.large = false,
    this.singleLine = false,
  });

  final int pricePaise;
  final int? mrpPaise;
  final bool large;

  /// Keeps everything on one line, cutting the end if it does not fit.
  final bool singleLine;

  @override
  Widget build(BuildContext context) {
    final mrp = mrpPaise;
    final onOffer = mrp != null && mrp > pricePaise;
    final priceStyle = large
        ? AppTypography.headlineSmall.copyWith(fontWeight: FontWeight.w600)
        : AppTypography.titleSmall;
    final secondaryStyle = large
        ? AppTypography.bodyMedium
        : AppTypography.bodySmall;
    final mrpStyle = secondaryStyle.copyWith(
      color: AppColors.textMuted,
      decoration: TextDecoration.lineThrough,
      decorationColor: AppColors.textMuted,
    );
    final discountStyle = secondaryStyle.copyWith(
      color: AppColors.success,
      fontWeight: FontWeight.w600,
    );
    if (singleLine) {
      // One line whatever the width, so grid cards keep a fixed height. The
      // discount is the first thing cut when space runs out.
      return Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: PriceFormatter.format(pricePaise),
              style: priceStyle,
            ),
            if (onOffer) ...[
              const TextSpan(text: '  '),
              TextSpan(text: PriceFormatter.format(mrp), style: mrpStyle),
              const TextSpan(text: '  '),
              TextSpan(
                text: '${discountPercent(pricePaise, mrp)}% off',
                style: discountStyle,
              ),
            ],
          ],
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.xs,
      children: [
        Text(PriceFormatter.format(pricePaise), style: priceStyle),
        if (onOffer) ...[
          Text(PriceFormatter.format(mrp), style: mrpStyle),
          Text(
            '${discountPercent(pricePaise, mrp)}% off',
            style: discountStyle,
          ),
        ],
      ],
    );
  }

  /// Whole-percent discount, rounded down so it is never overstated.
  static int discountPercent(int pricePaise, int mrpPaise) =>
      mrpPaise <= 0 ? 0 : ((mrpPaise - pricePaise) * 100) ~/ mrpPaise;
}
