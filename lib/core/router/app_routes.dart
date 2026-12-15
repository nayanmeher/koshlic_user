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
  static const String search = '/search';
  static const String notifications = '/notifications';

  /// Pattern registered with the router.
  static const String productDetails = '/product/:$productIdParam';
  static const String productIdParam = 'productId';

  /// Concrete location for a product, e.g. `/product/sbp-001`.
  static String productDetailsPath(String productId) =>
      '/product/${Uri.encodeComponent(productId)}';

  /// Pattern registered with the router.
  static const String vendorStorefront = '/vendor/:$vendorIdParam';
  static const String vendorIdParam = 'vendorId';

  /// Concrete location for a vendor's storefront.
  static String vendorStorefrontPath(String vendorId) =>
      '/vendor/${Uri.encodeComponent(vendorId)}';

  /// Product grid. Scoped by the query parameters below.
  static const String productListing = '/products';
  static const String categoryParam = 'category';
  static const String editParam = 'edit';
  static const String sortParam = 'sort';
  static const String titleParam = 'title';

  /// Concrete location for a product grid, e.g.
  /// `/products?category=c-sarees&title=Sarees`.
  static String productListingPath({
    required String title,
    String? categoryId,
    String? editId,
    String? sort,
  }) => Uri(
    path: productListing,
    queryParameters: {
      titleParam: title,
      categoryParam: ?categoryId,
      editParam: ?editId,
      sortParam: ?sort,
    },
  ).toString();

  /// Tabs shown in the bottom navigation, in display order.
  static const List<String> tabs = [home, explore, wishlist, cart, profile];
}
