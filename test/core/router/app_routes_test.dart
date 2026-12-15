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
