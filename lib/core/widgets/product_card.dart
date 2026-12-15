import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'price_tag.dart';
import 'product_image.dart';

/// Product tile for grids and carousels: image, wishlist heart, vendor,
/// name and price. Takes plain values so any feature can use it.
class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.name,
    required this.vendorName,
    required this.pricePaise,
    required this.imagePlaceholderLabel,
    this.mrpPaise,
    this.imageUrl,
    this.isWishlisted = false,
    this.onWishlistToggle,
    this.onTap,
    this.badge,
  });

  final String name;
  final String vendorName;
  final int pricePaise;
  final int? mrpPaise;
  final String imagePlaceholderLabel;
  final String? imageUrl;
  final bool isWishlisted;
  final VoidCallback? onWishlistToggle;
  final VoidCallback? onTap;

  /// Short label over the image, such as "New" or "Sold out".
  final String? badge;

  static final TextStyle vendorStyle = AppTypography.overline.copyWith(
    fontSize: 10,
    letterSpacing: 1.2,
  );
  static final TextStyle nameStyle = AppTypography.labelMedium.copyWith(
    height: 1.3,
  );
  static const double _imageGap = AppSpacing.xs;
  static const double _vendorGap = 2;
  static const double _priceGap = AppSpacing.xxs;

  /// Height of everything under the image: the vendor line, two lines of
  /// name and the price line. Measured with the real text styles and the
  /// reader's text size, so a grid sized with it never overflows.
  static double detailsHeight(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    double linesHeight(TextStyle style, int lines) {
      final painter = TextPainter(
        text: TextSpan(text: List.filled(lines, 'Ag').join('\n'), style: style),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
      )..layout();
      final height = painter.height;
      painter.dispose();
      return height;
    }

    return _imageGap +
        linesHeight(vendorStyle, 1) +
        _vendorGap +
        linesHeight(nameStyle, 2) +
        _priceGap +
        linesHeight(AppTypography.titleSmall, 1) +
        1; // rounding slack
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onTap != null,
      label: name,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProductImage(
              placeholderLabel: imagePlaceholderLabel,
              imageUrl: imageUrl,
              semanticLabel: name,
              overlay: Stack(
                children: [
                  if (badge != null)
                    Positioned(
                      left: AppSpacing.xs,
                      top: AppSpacing.xs,
                      child: _Badge(label: badge!),
                    ),
                  if (onWishlistToggle != null)
                    Positioned(
                      right: AppSpacing.xxs,
                      top: AppSpacing.xxs,
                      child: WishlistHeartButton(
                        isWishlisted: isWishlisted,
                        onPressed: onWishlistToggle!,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: _imageGap),
            Text(
              vendorName.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: vendorStyle,
            ),
            const SizedBox(height: _vendorGap),
            Text(
              name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: nameStyle,
            ),
            const SizedBox(height: _priceGap),
            PriceTag(
              pricePaise: pricePaise,
              mrpPaise: mrpPaise,
              singleLine: true,
            ),
          ],
        ),
      ),
    );
  }
}

/// Round ivory heart button used over product imagery.
class WishlistHeartButton extends StatelessWidget {
  const WishlistHeartButton({
    super.key,
    required this.isWishlisted,
    required this.onPressed,
  });

  final bool isWishlisted;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      toggled: isWishlisted,
      label: isWishlisted ? 'Remove from wishlist' : 'Add to wishlist',
      excludeSemantics: true,
      child: IconButton(
        onPressed: onPressed,
        style: IconButton.styleFrom(
          backgroundColor: AppColors.ivory.withValues(alpha: 0.92),
          minimumSize: const Size.square(36),
          fixedSize: const Size.square(36),
          padding: EdgeInsets.zero,
        ),
        icon: Icon(
          isWishlisted ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          size: 20,
          color: isWishlisted ? AppColors.maroon : AppColors.charcoal,
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.maroon,
        borderRadius: BorderRadius.all(Radius.circular(4)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        child: Text(
          label.toUpperCase(),
          style: AppTypography.overline.copyWith(
            color: AppColors.ivory,
            fontSize: 9,
            letterSpacing: 1.2,
          ),
        ),
      ),
    );
  }
}
