import 'dart:async';

import '../../../../core/error/failures.dart';
import '../../../../core/utils/current_then_changes.dart';
import '../../../catalog/domain/entities/product.dart';
import '../../../catalog/domain/entities/product_variant.dart';
import '../../domain/entities/cart.dart';
import '../../domain/entities/cart_item.dart';
import '../../domain/repositories/cart_repository.dart';

/// Keeps the bag in memory, for tests and builds without Supabase keys.
class InMemoryCartRepository implements CartRepository {
  InMemoryCartRepository({List<CartItem> initialItems = const []})
    : _cart = Cart(items: List.unmodifiable(initialItems));

  Cart _cart;
  final _changes = StreamController<Cart>.broadcast();

  @override
  Stream<Cart> watchCart() => currentThenChanges(() => _cart, _changes.stream);

  @override
  Future<Cart> getCart() async => _cart;

  @override
  Future<void> refresh() async {}

  @override
  Future<Cart> add(
    Product product,
    ProductVariant variant, {
    int quantity = 1,
  }) async {
    if (!variant.isInStock) {
      throw const NotFoundFailure('This size or colour is sold out.');
    }
    final items = [..._cart.items];
    final index = items.indexWhere((i) => i.variant.id == variant.id);
    if (index == -1) {
      final item = CartItem(product: product, variant: variant, quantity: 0);
      items.add(item.copyWith(quantity: quantity).withinLimits());
    } else {
      final item = items[index];
      items[index] = item
          .copyWith(quantity: item.quantity + quantity)
          .withinLimits();
    }
    return _set(items);
  }

  @override
  Future<Cart> updateQuantity(String variantId, int quantity) async {
    if (quantity <= 0) return remove(variantId);
    return _set([
      for (final item in _cart.items)
        item.variant.id == variantId
            ? item.copyWith(quantity: quantity).withinLimits()
            : item,
    ]);
  }

  @override
  Future<Cart> remove(String variantId) async =>
      _set([..._cart.items.where((i) => i.variant.id != variantId)]);

  Cart _set(List<CartItem> items) {
    _cart = Cart(items: List.unmodifiable(items));
    _changes.add(_cart);
    return _cart;
  }
}
