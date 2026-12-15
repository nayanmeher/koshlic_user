import 'package:flutter_test/flutter_test.dart';
import 'package:koshilc_user/features/catalog/data/datasources/catalog_sample_data.dart';
import 'package:koshilc_user/features/catalog/data/repositories/in_memory_product_repository.dart';
import 'package:koshilc_user/features/catalog/data/repositories/in_memory_vendor_repository.dart';
import 'package:koshilc_user/features/vendor_storefront/presentation/cubit/vendor_storefront_cubit.dart';
import 'package:koshilc_user/features/wishlist/data/repositories/in_memory_wishlist_repository.dart';

void main() {
  VendorStorefrontCubit build(String vendorId) => VendorStorefrontCubit(
    vendors: InMemoryVendorRepository(),
    products: InMemoryProductRepository(),
    wishlist: InMemoryWishlistRepository(),
    vendorId: vendorId,
  );

  test('loads the vendor and only their products', () async {
    final cubit = build(CatalogSampleData.sonepurLooms);
    await cubit.load();
    expect(cubit.state.status, VendorStorefrontStatus.ready);
    expect(cubit.state.vendor!.name, 'Sonepur Silk Looms');
    expect(cubit.state.products, isNotEmpty);
    expect(
      cubit.state.products.every(
        (p) => p.vendorId == CatalogSampleData.sonepurLooms,
      ),
      isTrue,
    );
    await cubit.close();
  });

  test('an unknown vendor shows a failure', () async {
    final cubit = build('missing');
    await cubit.load();
    expect(cubit.state.status, VendorStorefrontStatus.failure);
    expect(cubit.state.errorMessage, 'This storefront is no longer available.');
    await cubit.close();
  });
}
