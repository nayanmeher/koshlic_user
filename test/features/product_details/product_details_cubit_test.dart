import 'package:flutter_test/flutter_test.dart';
import 'package:koshilc_user/core/error/failures.dart';
import 'package:koshilc_user/features/cart/data/repositories/in_memory_cart_repository.dart';
import 'package:koshilc_user/features/catalog/data/repositories/in_memory_product_repository.dart';
import 'package:koshilc_user/features/catalog/data/repositories/in_memory_vendor_repository.dart';
import 'package:koshilc_user/features/product_details/presentation/cubit/product_details_cubit.dart';
import 'package:koshilc_user/features/wishlist/data/repositories/in_memory_wishlist_repository.dart';

void main() {
  late InMemoryCartRepository cart;
  late InMemoryWishlistRepository wishlist;

  ProductDetailsCubit build(String productId) => ProductDetailsCubit(
    products: InMemoryProductRepository(),
    vendors: InMemoryVendorRepository(),
    cart: cart,
    wishlist: wishlist,
    productId: productId,
  );

  setUp(() {
    cart = InMemoryCartRepository();
    wishlist = InMemoryWishlistRepository();
  });

  test('loads the product, its vendor and the first colour', () async {
    final cubit = build('sbp-001');
    await cubit.load();
    expect(cubit.state.status, ProductDetailsStatus.ready);
    expect(cubit.state.product!.name, 'Maroon Bandha Cotton Saree');
    expect(cubit.state.vendor!.name, 'Bargarh Handloom Collective');
    expect(cubit.state.selectedColour, 'Maroon');
    expect(cubit.state.selectedVariant!.id, 'sbp-001-maroon');
    await cubit.close();
  });

  test('an unknown product shows a not-found failure', () async {
    final cubit = build('missing');
    await cubit.load();
    expect(cubit.state.status, ProductDetailsStatus.failure);
    expect(cubit.state.errorMessage, 'This product is no longer available.');
    await cubit.close();
  });

  test('sized products need a size before adding to the bag', () async {
    final cubit = build('sbp-011'); // kurti, sizes S to XL
    await cubit.load();
    expect(cubit.state.selectedSize, isNull);
    await cubit.addToBag();
    expect(cubit.state.notice, 'Please select a size');
    expect((await cart.getCart()).isEmpty, isTrue);

    cubit.selectSize('XL'); // sold out in the sample data
    expect(cubit.state.selectedSize, isNull);

    cubit.selectSize('M');
    await cubit.addToBag();
    expect(cubit.state.addedToBagCount, 1);
    expect((await cart.getCart()).items.single.variant.label, 'Maroon · M');
    await cubit.close();
  });

  test('changing colour keeps the size when it is in stock', () async {
    final cubit = build('sbp-011');
    await cubit.load();
    cubit
      ..selectSize('M')
      ..selectColour('Indigo');
    expect(cubit.state.selectedSize, 'M');
    expect(cubit.state.selectedVariant!.id, 'sbp-011-indigo-m');
    await cubit.close();
  });

  test('the same notice shows again when repeated', () async {
    final cubit = build('sbp-011');
    await cubit.load();
    final notices = <String?>[];
    final subscription = cubit.stream.listen((s) => notices.add(s.notice));
    await cubit.addToBag();
    await cubit.addToBag();
    await pumpEventQueue();
    expect(notices.where((n) => n == 'Please select a size'), hasLength(2));
    await subscription.cancel();
    await cubit.close();
  });

  test('toggles the wishlist', () async {
    final cubit = build('sbp-001');
    await cubit.load();
    final notices = <String?>[];
    final subscription = cubit.stream.listen((s) => notices.add(s.notice));
    await cubit.toggleWishlist();
    await pumpEventQueue();
    await subscription.cancel();
    expect(cubit.state.isWishlisted, isTrue);
    expect(notices, contains('Saved to your wishlist'));
    expect(await wishlist.getProductIds(), ['sbp-001']);
    await cubit.close();
  });

  test('a sold-out product cannot be added', () async {
    final cubit = build('sbp-008');
    await cubit.load();
    await cubit.addToBag();
    expect(cubit.state.notice, 'This colour is sold out');
    expect((await cart.getCart()).isEmpty, isTrue);
    await cubit.close();
  });

  test('NotFoundFailure from the vendor does not block the page', () async {
    final cubit = ProductDetailsCubit(
      products: InMemoryProductRepository(),
      vendors: InMemoryVendorRepository(vendors: const []),
      cart: cart,
      wishlist: wishlist,
      productId: 'sbp-001',
    );
    await cubit.load();
    expect(cubit.state.status, ProductDetailsStatus.ready);
    expect(cubit.state.vendor, isNull);
    expect(const NotFoundFailure().message, isNotEmpty);
    await cubit.close();
  });
}
