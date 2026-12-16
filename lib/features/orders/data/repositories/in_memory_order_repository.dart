import '../../../../core/error/failures.dart';
import '../../../addresses/domain/repositories/address_repository.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../../cart/domain/repositories/cart_repository.dart';
import '../../domain/entities/order.dart';
import '../../domain/repositories/order_repository.dart';

/// Keeps orders in memory, for tests and builds without Supabase keys. Like
/// the real one, it needs a signed-in customer.
class InMemoryOrderRepository implements OrderRepository {
  InMemoryOrderRepository(this._auth, this._addresses, this._cart);

  final AuthRepository _auth;
  final AddressRepository _addresses;
  final CartRepository _cart;

  final List<Order> _orders = [];
  final Map<String, String> _idsByRequest = {};

  @override
  Future<List<Order>> getOrders() async {
    _checkSignedIn();
    return _orders.reversed.toList();
  }

  @override
  Future<Order> getOrder(String orderId) async {
    _checkSignedIn();
    return _orders.firstWhere(
      (order) => order.id == orderId,
      orElse: () =>
          throw const NotFoundFailure('We could not find this order.'),
    );
  }

  @override
  Future<String> placeOrder({
    required String addressId,
    required int expectedTotalPaise,
    required String requestId,
  }) async {
    _checkSignedIn();
    if (_idsByRequest[requestId] case final id?) return id;
    final addresses = await _addresses.getAddresses();
    final cart = await _cart.getCart();
    final items = cart.items.where((item) => item.quantity > 0).toList();
    if (items.isEmpty) {
      throw const NotFoundFailure(
        'The pieces in your bag are no longer available.',
      );
    }
    final number = _orders.length + 1;
    final order = Order(
      id: 'order-$number',
      number: 'KSH-${100000 + number}',
      status: OrderStatus.pending,
      placedAt: DateTime.now(),
      address: addresses.firstWhere((a) => a.id == addressId),
      lines: [
        for (final (index, item) in items.indexed)
          OrderLine(
            id: 'order-$number-$index',
            productId: item.product.id,
            productName: item.product.name,
            variantLabel: item.variant.label,
            vendorName: item.product.vendorName,
            unitPricePaise: item.unitPricePaise,
            quantity: item.quantity,
          ),
      ],
      subtotalPaise: cart.subtotalPaise,
      deliveryFeePaise: cart.deliveryFeePaise,
      totalPaise: cart.totalPaise,
    );
    _orders.add(order);
    _idsByRequest[requestId] = order.id;
    for (final item in items) {
      await _cart.remove(item.variant.id);
    }
    return order.id;
  }

  void _checkSignedIn() {
    if (_auth.currentUser == null) {
      throw const AuthFailure('Sign in to see your orders.');
    }
  }
}
