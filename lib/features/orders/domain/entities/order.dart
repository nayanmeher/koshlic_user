import 'package:equatable/equatable.dart';

import '../../../addresses/domain/entities/address.dart';

/// Where an order is, matching `order_status` in the database.
enum OrderStatus {
  /// Saved, but no payment has been taken.
  pending('Payment pending'),
  confirmed('Confirmed'),
  packed('Packed'),
  shipped('Shipped'),
  delivered('Delivered'),
  cancelled('Cancelled'),
  returned('Returned');

  const OrderStatus(this.label);

  final String label;
}

/// One piece in an order, as it was when the order was placed.
class OrderLine extends Equatable {
  const OrderLine({
    required this.id,
    required this.productName,
    required this.vendorName,
    required this.unitPricePaise,
    required this.quantity,
    this.productId,
    this.variantLabel,
  });

  final String id;

  /// Null once the product has been deleted.
  final String? productId;
  final String productName;
  final String? variantLabel;
  final String vendorName;
  final int unitPricePaise;
  final int quantity;

  int get totalPaise => unitPricePaise * quantity;

  @override
  List<Object?> get props => [
    id,
    productId,
    productName,
    variantLabel,
    vendorName,
    unitPricePaise,
    quantity,
  ];
}

/// A placed order. Prices are in paise, and the address is the one it was
/// placed with, even if the customer has changed it since.
class Order extends Equatable {
  const Order({
    required this.id,
    required this.number,
    required this.status,
    required this.placedAt,
    required this.address,
    required this.lines,
    required this.subtotalPaise,
    required this.deliveryFeePaise,
    required this.totalPaise,
  });

  final String id;

  /// What the customer quotes to support, e.g. "KSH-100001".
  final String number;
  final OrderStatus status;
  final DateTime placedAt;
  final Address address;
  final List<OrderLine> lines;
  final int subtotalPaise;
  final int deliveryFeePaise;
  final int totalPaise;

  /// Pieces in the order, counting quantities.
  int get itemCount => lines.fold(0, (sum, line) => sum + line.quantity);

  @override
  List<Object?> get props => [
    id,
    number,
    status,
    placedAt,
    address,
    lines,
    subtotalPaise,
    deliveryFeePaise,
    totalPaise,
  ];
}
