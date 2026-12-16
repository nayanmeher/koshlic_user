import '../../../addresses/domain/entities/address.dart';
import '../../domain/entities/order.dart';

typedef _Json = Map<String, dynamic>;

/// A row of `orders` with its `order_items`.
extension type OrderRowModel(Map<String, dynamic> json) {
  static const columns =
      'id, order_number, status, shipping_address, subtotal, shipping_fee, '
      'total, created_at, order_items(id, product_id, product_name, '
      'variant_label, vendor_name, unit_price, quantity)';

  Order toEntity() => Order(
    id: json['id'] as String,
    number: json['order_number'] as String,
    status: OrderStatus.values.byName(json['status'] as String),
    placedAt: DateTime.parse(json['created_at'] as String),
    address: _address(json['shipping_address'] as _Json),
    lines: [
      for (final line in (json['order_items'] as List).cast<_Json>())
        OrderLine(
          id: line['id'] as String,
          productId: line['product_id'] as String?,
          productName: line['product_name'] as String,
          variantLabel: line['variant_label'] as String?,
          vendorName: line['vendor_name'] as String,
          unitPricePaise: _paise(line['unit_price']),
          quantity: line['quantity'] as int,
        ),
    ],
    subtotalPaise: _paise(json['subtotal']),
    deliveryFeePaise: _paise(json['shipping_fee']),
    totalPaise: _paise(json['total']),
  );

  static Address _address(_Json json) => Address(
    label: json['label'] as String?,
    fullName: json['full_name'] as String,
    phone: json['phone'] as String,
    line1: json['line1'] as String,
    line2: json['line2'] as String?,
    landmark: json['landmark'] as String?,
    city: json['city'] as String,
    state: json['state'] as String,
    postalCode: json['postal_code'] as String,
  );

  /// The database stores rupees; the app works in paise.
  static int _paise(Object? rupees) => ((rupees as num) * 100).round();
}
