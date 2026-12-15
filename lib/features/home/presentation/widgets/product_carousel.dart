import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../catalog/domain/entities/product.dart';

/// Horizontally scrolling product cards.
class ProductCarousel extends StatelessWidget {
  const ProductCarousel({
    super.key,
    required this.products,
    required this.wishlistIds,
    required this.onProductTap,
    required this.onWishlistToggle,
    required this.padding,
    this.badge,
  });

  final List<Product> products;
  final Set<String> wishlistIds;
  final ValueChanged<Product> onProductTap;
  final ValueChanged<Product> onWishlistToggle;
  final EdgeInsets padding;

  /// Label shown on every card, such as "New".
  final String? badge;

  static const double cardWidth = 164;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      // Image (3:4) plus vendor, two-line name and price.
      height: cardWidth * 4 / 3 + ProductCard.detailsHeight(context),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: padding,
        itemCount: products.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
        itemBuilder: (context, index) {
          final product = products[index];
          return SizedBox(
            width: cardWidth,
            child: ProductCard(
              name: product.name,
              vendorName: product.vendorName,
              pricePaise: product.pricePaise,
              mrpPaise: product.mrpPaise,
              imagePlaceholderLabel: product.coverImage.placeholderLabel,
              imageUrl: product.coverImage.url,
              badge: badge,
              isWishlisted: wishlistIds.contains(product.id),
              onWishlistToggle: () => onWishlistToggle(product),
              onTap: () => onProductTap(product),
            ),
          );
        },
      ),
    );
  }
}
