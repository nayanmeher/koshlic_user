import '../../../cart/domain/repositories/cart_repository.dart';
import '../repositories/order_repository.dart';

/// Places an order for the bag, then brings the bag on the device up to
/// date: emptied by the order, or with the new prices that stopped it.
class PlaceOrder {
  PlaceOrder(this._orders, this._cart);

  final OrderRepository _orders;
  final CartRepository _cart;

  /// Returns the order's id. See [OrderRepository.placeOrder].
  Future<String> call({
    required String addressId,
    required int expectedTotalPaise,
    required String requestId,
  }) async {
    try {
      return await _orders.placeOrder(
        addressId: addressId,
        expectedTotalPaise: expectedTotalPaise,
        requestId: requestId,
      );
    } finally {
      // Not waited for, and not an error: the order itself is settled.
      _cart.refresh().ignore();
    }
  }
}
