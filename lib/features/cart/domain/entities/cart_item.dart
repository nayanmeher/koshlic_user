import 'package:equatable/equatable.dart';

import '../../../catalog/domain/entities/product.dart';
import '../../../catalog/domain/entities/product_variant.dart';

/// One line in the bag: a product variant and how many.
class CartItem extends Equatable {
  const CartItem({
    required this.product,
    required this.variant,
    required this.quantity,
  });

  /// Most of one variant a customer can add, even when more is in stock.
  static const int maxQuantity = 10;

  final Product product;
  final ProductVariant variant;

  /// How many to buy; 0 for a line that has sold out since it was added.
  final int quantity;

  int get unitPricePaise => variant.pricePaise;

  int get lineTotalPaise => unitPricePaise * quantity;

  /// MRP for the line; the selling price when the product has no MRP.
  int get lineMrpPaise {
    final mrp = product.mrpPaise;
    final unitMrp = mrp != null && mrp > unitPricePaise ? mrp : unitPricePaise;
    return unitMrp * quantity;
  }

  /// Highest quantity allowed for this line, given stock.
  int get maxAllowedQuantity =>
      variant.stock < maxQuantity ? variant.stock : maxQuantity;

  /// This line with its quantity between 1 and [maxAllowedQuantity], or 0
  /// when the variant is sold out.
  CartItem withinLimits() => copyWith(
    quantity: variant.isInStock ? quantity.clamp(1, maxAllowedQuantity) : 0,
  );

  CartItem copyWith({int? quantity}) => CartItem(
    product: product,
    variant: variant,
    quantity: quantity ?? this.quantity,
  );

  @override
  List<Object?> get props => [product, variant, quantity];
}
