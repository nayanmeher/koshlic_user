import 'package:equatable/equatable.dart';

import 'cart_item.dart';

/// Items from one vendor, shown together because each vendor ships
/// separately.
class VendorCartGroup extends Equatable {
  const VendorCartGroup({
    required this.vendorId,
    required this.vendorName,
    required this.items,
  });

  final String vendorId;
  final String vendorName;
  final List<CartItem> items;

  @override
  List<Object?> get props => [vendorId, vendorName, items];
}

/// The shopping bag and its price summary. Prices are in paise.
class Cart extends Equatable {
  const Cart({this.items = const []});

  static const empty = Cart();

  /// Orders at or above this subtotal ship free.
  static const int freeShippingThresholdPaise = 99900;

  /// Flat delivery fee below the threshold.
  static const int shippingFeePaise = 7900;

  final List<CartItem> items;

  bool get isEmpty => items.isEmpty;

  /// Pieces in the bag, counting quantities.
  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  int get totalMrpPaise =>
      items.fold(0, (sum, item) => sum + item.lineMrpPaise);

  /// What the items cost at their selling prices.
  int get subtotalPaise =>
      items.fold(0, (sum, item) => sum + item.lineTotalPaise);

  int get discountPaise => totalMrpPaise - subtotalPaise;

  int get deliveryFeePaise =>
      itemCount == 0 || subtotalPaise >= freeShippingThresholdPaise
      ? 0
      : shippingFeePaise;

  int get totalPaise => subtotalPaise + deliveryFeePaise;

  /// How much more to add for free delivery; 0 once it applies.
  int get amountToFreeShippingPaise =>
      itemCount == 0 || subtotalPaise >= freeShippingThresholdPaise
      ? 0
      : freeShippingThresholdPaise - subtotalPaise;

  /// Items grouped by vendor, in the order each vendor was first added.
  List<VendorCartGroup> get vendorGroups {
    final groups = <String, List<CartItem>>{};
    for (final item in items) {
      groups.putIfAbsent(item.product.vendorId, () => []).add(item);
    }
    return [
      for (final MapEntry(key: vendorId, value: groupItems) in groups.entries)
        VendorCartGroup(
          vendorId: vendorId,
          vendorName: groupItems.first.product.vendorName,
          items: groupItems,
        ),
    ];
  }

  @override
  List<Object?> get props => [items];
}
