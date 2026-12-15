import 'package:flutter_test/flutter_test.dart';
import 'package:koshilc_user/features/cart/data/repositories/in_memory_cart_repository.dart';
import 'package:koshilc_user/features/catalog/data/datasources/catalog_sample_data.dart';
import 'package:koshilc_user/features/catalog/data/repositories/in_memory_product_repository.dart';
import 'package:koshilc_user/features/wishlist/data/repositories/in_memory_wishlist_repository.dart';
import 'package:koshilc_user/features/wishlist/domain/usecases/move_wishlist_item_to_bag.dart';
import 'package:koshilc_user/features/wishlist/presentation/cubit/wishlist_cubit.dart';

void main() {
  late InMemoryWishlistRepository wishlist;
  late InMemoryCartRepository cart;
  late WishlistCubit cubit;

  setUp(() {
    wishlist = InMemoryWishlistRepository(
      initialProductIds: ['sbp-003', 'sbp-001'],
    );
    cart = InMemoryCartRepository();
    cubit = WishlistCubit(
      products: InMemoryProductRepository(),
      wishlist: wishlist,
      moveToBag: MoveWishlistItemToBag(wishlist, cart),
    );
  });
  tearDown(() => cubit.close());

  test('shows saved products in wishlist order', () async {
    await cubit.watch();
    await pumpEventQueue();
    expect(cubit.state.status, WishlistStatus.ready);
    expect(cubit.state.products.map((p) => p.id), ['sbp-003', 'sbp-001']);
  });

  test('remove takes the product off the list', () async {
    await cubit.watch();
    await cubit.remove('sbp-003');
    await pumpEventQueue();
    expect(cubit.state.products.map((p) => p.id), ['sbp-001']);
  });

  test('moveToBag moves the product and confirms', () async {
    await cubit.watch();
    await pumpEventQueue();
    final notices = <String?>[];
    final subscription = cubit.stream.listen((s) => notices.add(s.notice));
    final saree = CatalogSampleData.products.first;
    await cubit.moveToBag(saree, saree.variants.first);
    await pumpEventQueue();
    await subscription.cancel();
    expect(cubit.state.products.map((p) => p.id), ['sbp-003']);
    expect(notices, contains('Moved to your bag'));
    expect(cubit.state.movingProductIds, isEmpty);
    expect((await cart.getCart()).itemCount, 1);
  });
}
