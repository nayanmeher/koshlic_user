import 'dart:math' as math;

import '../../../../core/error/failures.dart';
import '../../../../core/network/supabase_guard.dart';
import '../../../../core/utils/account_synced.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../../catalog/domain/entities/product.dart';
import '../../../catalog/domain/entities/product_variant.dart';
import '../../../catalog/domain/repositories/product_repository.dart';
import '../../domain/entities/cart.dart';
import '../../domain/entities/cart_item.dart';
import '../../domain/repositories/cart_repository.dart';
import '../datasources/cart_remote_data_source.dart';

/// Keeps a signed-in customer's bag in their account. A guest's bag stays on
/// the device and joins the account when they sign in.
///
/// The account stores variants and quantities only. Prices, stock and names
/// come from the catalogue each time the bag is loaded.
class CartRepositoryImpl implements CartRepository {
  CartRepositoryImpl(this._remote, this._products, AuthRepository auth) {
    _cart = AccountSynced(
      empty: Cart.empty,
      load: _load,
      userId: auth.currentUser?.id,
      userIdChanges: auth.watchUser().map((user) => user?.id),
    );
  }

  final CartRemoteDataSource _remote;
  final ProductRepository _products;
  late final AccountSynced<Cart> _cart;

  @override
  Stream<Cart> watchCart() => _cart.watch();

  @override
  Future<Cart> getCart() async {
    await _cart.ready();
    return _cart.value;
  }

  @override
  Future<void> refresh() => _cart.refresh();

  @override
  Future<Cart> add(
    Product product,
    ProductVariant variant, {
    int quantity = 1,
  }) async {
    if (!variant.isInStock) {
      throw const NotFoundFailure('This size or colour is sold out.');
    }
    await _cart.ready();
    final inBag = _find(variant.id)?.quantity ?? 0;
    return _setLine(
      CartItem(
        product: product,
        variant: variant,
        quantity: inBag + quantity,
      ).withinLimits(),
    );
  }

  @override
  Future<Cart> updateQuantity(String variantId, int quantity) async {
    if (quantity <= 0) return remove(variantId);
    await _cart.ready();
    final item = _find(variantId);
    // A sold-out line can only be removed.
    if (item == null || !item.variant.isInStock) return _cart.value;
    return _setLine(item.copyWith(quantity: quantity).withinLimits());
  }

  @override
  Future<Cart> remove(String variantId) async {
    await _cart.ready();
    if (_find(variantId) == null) return _cart.value;
    await _cart.change(
      (cart) => Cart(
        items: List.unmodifiable(
          cart.items.where((item) => item.variant.id != variantId),
        ),
      ),
      (userId) => SupabaseGuard.run(() => _remote.remove(userId, variantId)),
    );
    return _cart.value;
  }

  CartItem? _find(String variantId) => _cart.value.items
      .where((item) => item.variant.id == variantId)
      .firstOrNull;

  Future<Cart> _setLine(CartItem line) async {
    await _cart.change(
      (cart) => _withLine(cart, line),
      (userId) => SupabaseGuard.run(
        () => _remote.setQuantity(userId, line.variant.id, line.quantity),
      ),
    );
    return _cart.value;
  }

  static Cart _withLine(Cart cart, CartItem line) {
    final items = [...cart.items];
    final index = items.indexWhere((i) => i.variant.id == line.variant.id);
    if (index == -1) {
      items.add(line);
    } else {
      items[index] = line;
    }
    return Cart(items: List.unmodifiable(items));
  }

  Future<Cart> _load(String userId, Cart guest) => SupabaseGuard.run(() async {
    final rows = await _remote.getRows(userId);
    final products = await _products.getProductsByIds(
      {
        for (final row in rows) ?row.productId,
        for (final item in guest.items) item.product.id,
      }.toList(),
    );
    final lines = {
      for (final product in products)
        for (final variant in product.variants)
          variant.id: CartItem(product: product, variant: variant, quantity: 0),
    };

    // Lines whose product is off sale are not shown, but stay in the account
    // in case it comes back.
    var cart = Cart(
      items: List.unmodifiable([
        for (final row in rows)
          ?lines[row.variantId]
              ?.copyWith(quantity: row.quantity)
              .withinLimits(),
      ]),
    );
    final saved = {for (final row in rows) row.variantId: row.quantity};
    for (final item in guest.items) {
      final line = lines[item.variant.id];
      if (line == null || !line.variant.isInStock) continue;
      // The larger quantity, not the sum: the same piece added on two
      // devices usually means one purchase.
      final merged = line
          .copyWith(
            quantity: math.max(item.quantity, saved[item.variant.id] ?? 0),
          )
          .withinLimits();
      if (merged.quantity > (saved[item.variant.id] ?? 0)) {
        await _remote.setQuantity(userId, item.variant.id, merged.quantity);
      }
      cart = _withLine(cart, merged);
    }
    return cart;
  });
}
