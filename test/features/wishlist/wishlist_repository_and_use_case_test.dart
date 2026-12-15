import 'package:flutter_test/flutter_test.dart';
import 'package:koshilc_user/core/error/failures.dart';
import 'package:koshilc_user/features/cart/data/repositories/in_memory_cart_repository.dart';
import 'package:koshilc_user/features/catalog/data/datasources/catalog_sample_data.dart';
import 'package:koshilc_user/features/wishlist/data/repositories/in_memory_wishlist_repository.dart';
import 'package:koshilc_user/features/wishlist/domain/usecases/move_wishlist_item_to_bag.dart';

void main() {
  group('InMemoryWishlistRepository', () {
    test('toggle saves newest first, and toggling again removes', () async {
      final repository = InMemoryWishlistRepository();
      expect(await repository.toggle('a'), isTrue);
      expect(await repository.toggle('b'), isTrue);
      expect(await repository.getProductIds(), ['b', 'a']);
      expect(await repository.toggle('a'), isFalse);
      expect(await repository.getProductIds(), ['b']);
    });

    test('watchProductIds emits the current list and changes', () async {
      final repository = InMemoryWishlistRepository(initialProductIds: ['a']);
      final emitted = <List<String>>[];
      final subscription = repository.watchProductIds().listen(emitted.add);
      await pumpEventQueue();
      await repository.toggle('b');
      await repository.remove('a');
      await repository.remove('missing'); // no change, no event
      await pumpEventQueue();
      expect(emitted, [
        ['a'],
        ['b', 'a'],
        ['b'],
      ]);
      await subscription.cancel();
    });
  });

  group('MoveWishlistItemToBag', () {
    final saree = CatalogSampleData.products.first;

    test('adds to the bag and removes from the wishlist', () async {
      final wishlist = InMemoryWishlistRepository(
        initialProductIds: [saree.id],
      );
      final cart = InMemoryCartRepository();
      await MoveWishlistItemToBag(wishlist, cart)(saree, saree.variants.first);
      expect(await wishlist.getProductIds(), isEmpty);
      expect((await cart.getCart()).items.single.product.id, saree.id);
    });

    test('leaves the wishlist alone when the bag refuses', () async {
      final tussar = CatalogSampleData.products.firstWhere(
        (p) => p.id == 'sbp-008',
      );
      final wishlist = InMemoryWishlistRepository(
        initialProductIds: [tussar.id],
      );
      final move = MoveWishlistItemToBag(wishlist, InMemoryCartRepository());
      await expectLater(
        move(tussar, tussar.variants.first),
        throwsA(isA<NotFoundFailure>()),
      );
      expect(await wishlist.getProductIds(), [tussar.id]);
    });
  });
}
