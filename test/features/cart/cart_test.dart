import 'package:flutter_test/flutter_test.dart';
import 'package:koshilc_user/core/error/failures.dart';
import 'package:koshilc_user/features/cart/data/repositories/in_memory_cart_repository.dart';
import 'package:koshilc_user/features/cart/domain/entities/cart.dart';
import 'package:koshilc_user/features/cart/domain/entities/cart_item.dart';
import 'package:koshilc_user/features/catalog/data/datasources/catalog_sample_data.dart';
import 'package:koshilc_user/features/catalog/domain/entities/product.dart';

Product product(String id) =>
    CatalogSampleData.products.firstWhere((p) => p.id == id);

void main() {
  // sbp-001: ₹4,250 (MRP ₹4,900), Bargarh. sbp-003: ₹24,800, Sonepur.
  // sbp-018: ₹850 stole, Barpali.
  final saree = product('sbp-001');
  final silk = product('sbp-003');
  final stole = product('sbp-018');

  group('Cart', () {
    test('an empty bag costs nothing and has no delivery fee', () {
      expect(Cart.empty.totalPaise, 0);
      expect(Cart.empty.deliveryFeePaise, 0);
      expect(Cart.empty.amountToFreeShippingPaise, 0);
    });

    test('adds up MRP, discount and subtotal', () {
      final cart = Cart(
        items: [
          CartItem(product: saree, variant: saree.variants.first, quantity: 2),
          CartItem(product: silk, variant: silk.variants.first, quantity: 1),
        ],
      );
      expect(cart.itemCount, 3);
      expect(cart.subtotalPaise, 425000 * 2 + 2480000);
      expect(cart.totalMrpPaise, 490000 * 2 + 2480000);
      expect(cart.discountPaise, 65000 * 2);
      expect(cart.deliveryFeePaise, 0);
      expect(cart.totalPaise, cart.subtotalPaise);
    });

    test('charges delivery below the free-shipping threshold', () {
      final cart = Cart(
        items: [
          CartItem(product: stole, variant: stole.variants.first, quantity: 1),
        ],
      );
      expect(cart.deliveryFeePaise, Cart.shippingFeePaise);
      expect(cart.totalPaise, 85000 + Cart.shippingFeePaise);
      expect(
        cart.amountToFreeShippingPaise,
        Cart.freeShippingThresholdPaise - 85000,
      );
    });

    test('groups items by vendor in the order they were added', () {
      final cart = Cart(
        items: [
          CartItem(product: saree, variant: saree.variants[0], quantity: 1),
          CartItem(product: silk, variant: silk.variants[0], quantity: 1),
          CartItem(product: saree, variant: saree.variants[1], quantity: 1),
        ],
      );
      final groups = cart.vendorGroups;
      expect(groups.map((g) => g.vendorId), [
        CatalogSampleData.bargarhCollective,
        CatalogSampleData.sonepurLooms,
      ]);
      expect(groups.first.items, hasLength(2));
      expect(groups.first.vendorName, 'Bargarh Handloom Collective');
    });
  });

  group('InMemoryCartRepository', () {
    test('adding the same variant merges the line', () async {
      final repository = InMemoryCartRepository();
      await repository.add(saree, saree.variants.first);
      final cart = await repository.add(
        saree,
        saree.variants.first,
        quantity: 2,
      );
      expect(cart.items.single.quantity, 3);
    });

    test('caps quantity at stock and at the per-item maximum', () async {
      final repository = InMemoryCartRepository();
      final variant = silk.variants.first; // 1 in stock
      final cart = await repository.add(silk, variant, quantity: 5);
      expect(cart.items.single.quantity, 1);

      final updated = await repository.updateQuantity(variant.id, 4);
      expect(updated.items.single.quantity, 1);

      final stoleVariant = stole.variants.first; // 6 in stock
      final stoles = await repository.add(stole, stoleVariant, quantity: 20);
      expect(
        stoles.items.last.quantity,
        lessThanOrEqualTo(CartItem.maxQuantity),
      );
      expect(stoles.items.last.quantity, stoleVariant.stock);
    });

    test('quantity of zero removes the line', () async {
      final repository = InMemoryCartRepository();
      await repository.add(saree, saree.variants.first);
      final cart = await repository.updateQuantity(saree.variants.first.id, 0);
      expect(cart.isEmpty, isTrue);
    });

    test('refuses a sold-out variant', () async {
      final tussar = product('sbp-008'); // no stock
      expect(
        () => InMemoryCartRepository().add(tussar, tussar.variants.first),
        throwsA(isA<NotFoundFailure>()),
      );
    });

    test('watchCart emits the current bag and every change', () async {
      final repository = InMemoryCartRepository();
      final emitted = <int>[];
      final subscription = repository.watchCart().listen(
        (cart) => emitted.add(cart.itemCount),
      );
      await pumpEventQueue();
      await repository.add(saree, saree.variants.first);
      await repository.remove(saree.variants.first.id);
      await pumpEventQueue();
      expect(emitted, [0, 1, 0]);
      await subscription.cancel();
    });
  });
}
