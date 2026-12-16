import 'package:flutter_test/flutter_test.dart';
import 'package:koshilc_user/core/router/app_routes.dart';

void main() {
  group('AppRoutes', () {
    test('defines a unique, absolute path for every screen', () {
      const paths = [
        AppRoutes.splash,
        AppRoutes.onboarding,
        AppRoutes.home,
        AppRoutes.explore,
        AppRoutes.productDetails,
        AppRoutes.wishlist,
        AppRoutes.cart,
        AppRoutes.profile,
        AppRoutes.signIn,
        AppRoutes.search,
        AppRoutes.notifications,
        AppRoutes.vendorStorefront,
        AppRoutes.productListing,
        AppRoutes.addresses,
        AppRoutes.addressForm,
        AppRoutes.checkout,
        AppRoutes.orders,
        AppRoutes.orderDetails,
      ];
      expect(paths.toSet(), hasLength(paths.length));
      expect(paths.every((p) => p.startsWith('/')), isTrue);
    });

    test('product details pattern uses the productId parameter', () {
      expect(AppRoutes.productDetails, '/product/:productId');
    });

    test('productDetailsPath builds and encodes the location', () {
      expect(AppRoutes.productDetailsPath('sbp-001'), '/product/sbp-001');
      expect(
        AppRoutes.productDetailsPath('saree 01/red'),
        '/product/saree%2001%2Fred',
      );
    });

    test('vendorStorefrontPath builds and encodes the location', () {
      expect(AppRoutes.vendorStorefront, '/vendor/:vendorId');
      expect(AppRoutes.vendorStorefrontPath('v-1'), '/vendor/v-1');
      expect(AppRoutes.vendorStorefrontPath('a b'), '/vendor/a%20b');
    });

    test('address form and order paths', () {
      expect(AppRoutes.addressFormPath(), AppRoutes.addressForm);
      expect(
        AppRoutes.addressFormPath(addressId: 'a-1'),
        '/addresses/form?id=a-1',
      );
      expect(AppRoutes.orderDetails, '/orders/:orderId');
      expect(AppRoutes.orderDetailsPath('o-1'), '/orders/o-1');
    });

    test('productListingPath carries only the parameters given', () {
      expect(
        AppRoutes.productListingPath(title: 'Sarees', categoryId: 'c-sarees'),
        '/products?title=Sarees&category=c-sarees',
      );
      final uri = Uri.parse(
        AppRoutes.productListingPath(
          title: 'Festive & bridal',
          editId: 'e-1',
          sort: 'newest',
        ),
      );
      expect(uri.path, AppRoutes.productListing);
      expect(uri.queryParameters, {
        AppRoutes.titleParam: 'Festive & bridal',
        AppRoutes.editParam: 'e-1',
        AppRoutes.sortParam: 'newest',
      });
    });

    test('tabs are listed in bottom navigation order', () {
      expect(AppRoutes.tabs, [
        AppRoutes.home,
        AppRoutes.explore,
        AppRoutes.wishlist,
        AppRoutes.cart,
        AppRoutes.profile,
      ]);
    });
  });
}
