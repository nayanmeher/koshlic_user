import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:koshilc_user/core/error/failures.dart';
import 'package:koshilc_user/features/auth/domain/entities/auth_user.dart';
import 'package:koshilc_user/features/cart/data/datasources/cart_remote_data_source.dart';
import 'package:koshilc_user/features/cart/data/models/cart_row_model.dart';
import 'package:koshilc_user/features/cart/data/repositories/cart_repository_impl.dart';
import 'package:koshilc_user/features/cart/domain/entities/cart.dart';
import 'package:koshilc_user/features/catalog/data/datasources/catalog_sample_data.dart';
import 'package:koshilc_user/features/catalog/data/repositories/in_memory_product_repository.dart';
import 'package:koshilc_user/features/catalog/domain/entities/product.dart';

import '../../helpers/fake_auth_repository.dart';

Product product(String id) =>
    CatalogSampleData.products.firstWhere((p) => p.id == id);

/// Stands in for the `cart_items` table.
class _FakeRemote implements CartRemoteDataSource {
  final Map<String, Map<String, int>> saved = {'user-1': {}};
  Object? error;

  void _check() {
    if (error case final error?) throw error;
  }

  @override
  Future<List<CartRowModel>> getRows(String userId) async {
    _check();
    return [
      for (final MapEntry(:key, :value) in saved[userId]!.entries)
        CartRowModel({
          'variant_id': key,
          'quantity': value,
          'product_variants': switch (CatalogSampleData.products
              .where((p) => p.variants.any((v) => v.id == key))
              .firstOrNull) {
            final p? => {'product_id': p.id},
            null => null,
          },
        }),
    ];
  }

  @override
  Future<void> setQuantity(
    String userId,
    String variantId,
    int quantity,
  ) async {
    _check();
    saved[userId]![variantId] = quantity;
  }

  @override
  Future<void> remove(String userId, String variantId) async {
    _check();
    saved[userId]!.remove(variantId);
  }
}

void main() {
  final saree = product('sbp-001'); // Maroon: 6 in stock, Black: 3.
  final maroon = saree.variants.first;
  final black = saree.variants.last;
  final silk = product('sbp-003'); // Maroon: 1 in stock.
  final soldOut = product('sbp-008');

  late _FakeRemote remote;
  late FakeAuthRepository auth;

  CartRepositoryImpl create({bool signedIn = true}) {
    auth = FakeAuthRepository(
      signedInAs: signedIn ? const AuthUser(id: 'user-1') : null,
    );
    return CartRepositoryImpl(remote, InMemoryProductRepository(), auth);
  }

  Map<String, int> quantities(Cart cart) => {
    for (final item in cart.items) item.variant.id: item.quantity,
  };

  setUp(() => remote = _FakeRemote());

  test('loads the saved bag with products from the catalogue', () async {
    remote.saved['user-1'] = {maroon.id: 2, 'off-sale': 1};
    final cart = await create().getCart();
    expect(cart.items.single.product, saree);
    expect(cart.items.single.quantity, 2);
    expect(remote.saved['user-1'], contains('off-sale'));
  });

  test('stock that ran low or out is reflected, and costs nothing', () async {
    remote.saved['user-1'] = {
      soldOut.variants.first.id: 2,
      silk.variants.first.id: 4,
    };
    final repository = create();
    var cart = await repository.getCart();
    expect(cart.items.map((i) => i.quantity), [0, 1]);
    expect(cart.subtotalPaise, silk.pricePaise);

    // A sold-out line can't be increased, but can be removed.
    await repository.updateQuantity(soldOut.variants.first.id, 1);
    expect(remote.saved['user-1']![soldOut.variants.first.id], 2);
    cart = await repository.remove(soldOut.variants.first.id);
    expect(cart.items.single.product, silk);
    expect(remote.saved['user-1']!.keys, [silk.variants.first.id]);
  });

  test('a bag of only sold-out lines has nothing to deliver', () async {
    remote.saved['user-1'] = {soldOut.variants.first.id: 1};
    final cart = await create().getCart();
    expect(cart.totalPaise, 0);
    expect(cart.amountToFreeShippingPaise, 0);
  });

  test('add, change and remove are saved to the account', () async {
    final repository = create();
    await repository.add(saree, maroon);
    await repository.add(saree, maroon, quantity: 2);
    expect(remote.saved['user-1'], {maroon.id: 3});
    await repository.updateQuantity(maroon.id, 50);
    expect(remote.saved['user-1'], {maroon.id: maroon.stock});
    await repository.updateQuantity(maroon.id, 0);
    expect(remote.saved['user-1'], isEmpty);
  });

  test('refresh shows what the account holds now', () async {
    final repository = create();
    await repository.add(saree, maroon);
    remote.saved['user-1'] = {black.id: 1};
    await repository.refresh();
    expect(quantities(await repository.getCart()), {black.id: 1});
  });

  test('quick taps in a row all count', () async {
    final repository = create();
    await repository.getCart();
    await Future.wait([
      repository.add(saree, maroon),
      repository.add(saree, maroon),
      repository.add(saree, maroon),
    ]);
    expect(remote.saved['user-1'], {maroon.id: 3});
  });

  test('refuses a sold-out variant', () {
    expect(
      create().add(soldOut, soldOut.variants.first),
      throwsA(isA<NotFoundFailure>()),
    );
  });

  test('an offline change is undone and reported', () async {
    final repository = create();
    await repository.add(saree, maroon);
    remote.error = const SocketException('offline');
    await expectLater(
      repository.updateQuantity(maroon.id, 2),
      throwsA(isA<NetworkFailure>()),
    );
    expect(quantities(await repository.getCart()), {maroon.id: 1});
  });

  test(
    'signing in merges the guest bag, keeping the larger quantity',
    () async {
      remote.saved['user-1'] = {maroon.id: 3, black.id: 1};
      final repository = create(signedIn: false);
      await pumpEventQueue();
      await repository.add(saree, maroon, quantity: 2);
      await repository.add(saree, black, quantity: 2);
      await repository.add(silk, silk.variants.first);

      await auth.sendEmailCode('asha@example.com');
      await auth.verifyEmailCode(
        email: 'asha@example.com',
        code: FakeAuthRepository.validCode,
      );
      await pumpEventQueue();
      final merged = {maroon.id: 3, black.id: 2, silk.variants.first.id: 1};
      expect(quantities(await repository.getCart()), merged);
      expect(remote.saved['user-1'], merged);

      await auth.signOut();
      await pumpEventQueue();
      expect((await repository.getCart()).isEmpty, isTrue);
      expect(remote.saved['user-1'], merged);
    },
  );
}
