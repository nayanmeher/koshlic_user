import '../../../cart/domain/repositories/cart_repository.dart';
import '../../../catalog/domain/entities/product.dart';
import '../../../catalog/domain/entities/product_variant.dart';
import '../repositories/wishlist_repository.dart';

/// Adds one of [variant] to the bag, then takes the product off the
/// wishlist. If adding fails the wishlist is left as it was.
class MoveWishlistItemToBag {
  MoveWishlistItemToBag(this._wishlist, this._cart);

  final WishlistRepository _wishlist;
  final CartRepository _cart;

  Future<void> call(Product product, ProductVariant variant) async {
    await _cart.add(product, variant);
    await _wishlist.remove(product.id);
  }
}
