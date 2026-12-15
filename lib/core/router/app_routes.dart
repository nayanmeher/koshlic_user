/// Route paths and names. Use these instead of string literals.
abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String home = '/home';
  static const String explore = '/explore';
  static const String wishlist = '/wishlist';
  static const String cart = '/cart';
  static const String profile = '/profile';
  static const String signIn = '/sign-in';

  /// Pattern registered with the router.
  static const String productDetails = '/product/:$productIdParam';
  static const String productIdParam = 'productId';

  /// Concrete location for a product, e.g. `/product/sbp-001`.
  static String productDetailsPath(String productId) =>
      '/product/${Uri.encodeComponent(productId)}';

  /// Tabs shown in the bottom navigation, in display order.
  static const List<String> tabs = [home, explore, wishlist, cart, profile];
}
