import '../entities/order.dart';

/// The signed-in customer's orders. Methods throw a `Failure` on error, and
/// an `AuthFailure` when nobody is signed in.
abstract interface class OrderRepository {
  /// Newest first.
  Future<List<Order>> getOrders();

  Future<Order> getOrder(String orderId);

  /// Orders everything in the customer's saved bag that is in stock, empties
  /// those pieces from the bag, and returns the new order's id.
  ///
  /// The backend works out the price. It refuses the order if the total is
  /// not [expectedTotalPaise], so nobody pays a price they were not shown.
  /// Sending the same [requestId] again returns the order already placed.
  Future<String> placeOrder({
    required String addressId,
    required int expectedTotalPaise,
    required String requestId,
  });
}
