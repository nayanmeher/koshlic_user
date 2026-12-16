import '../../../catalog/domain/entities/product.dart';
import '../../../catalog/domain/entities/product_variant.dart';
import '../entities/cart.dart';

/// The customer's shopping bag. Methods throw a `Failure` on error.
abstract interface class CartRepository {
  /// Emits the current bag on listen and again after every change.
  Stream<Cart> watchCart();

  Future<Cart> getCart();

  /// Reads the saved bag again with today's prices and stock. Does nothing
  /// for a guest.
  Future<void> refresh();

  /// Adds [quantity] of [variant], merging with an existing line. The line
  /// is capped at the stock and at `CartItem.maxQuantity`.
  Future<Cart> add(Product product, ProductVariant variant, {int quantity = 1});

  /// Sets a line's quantity; 0 or less removes it.
  Future<Cart> updateQuantity(String variantId, int quantity);

  Future<Cart> remove(String variantId);
}
