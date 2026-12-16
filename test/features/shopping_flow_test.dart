import 'package:flutter_test/flutter_test.dart';
import 'package:koshilc_user/app/di/injection.dart';
import 'package:koshilc_user/core/router/app_routes.dart';
import 'package:koshilc_user/features/cart/data/repositories/in_memory_cart_repository.dart';
import 'package:koshilc_user/features/cart/domain/entities/cart_item.dart';
import 'package:koshilc_user/features/cart/presentation/pages/cart_screen.dart';
import 'package:koshilc_user/features/cart/presentation/widgets/quantity_stepper.dart';
import 'package:koshilc_user/features/catalog/data/datasources/catalog_sample_data.dart';
import 'package:koshilc_user/features/notifications/presentation/pages/notifications_screen.dart';
import 'package:koshilc_user/features/product_details/presentation/pages/product_details_screen.dart';
import 'package:koshilc_user/features/product_listing/presentation/pages/product_listing_screen.dart';
import 'package:koshilc_user/features/search/presentation/pages/search_screen.dart';
import 'package:koshilc_user/features/vendor_storefront/presentation/pages/vendor_storefront_screen.dart';
import 'package:koshilc_user/features/wishlist/data/repositories/in_memory_wishlist_repository.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';

const _settle = Duration(milliseconds: 600);

void main() {
  tearDown(resetDependencies);

  testWidgets('add a saree to the bag and open the bag', (tester) async {
    final cart = InMemoryCartRepository();
    registerTestDependencies(cartRepository: cart);
    await pumpKoshalicApp(
      tester,
      initialLocation: AppRoutes.productDetailsPath('sbp-001'),
    );
    await pumpFor(tester, _settle);
    expect(find.byType(ProductDetailsScreen), findsOneWidget);

    await tester.tap(find.text('Add to bag'));
    await pumpFor(tester, _settle);
    expect(find.text('Added to your bag'), findsOneWidget);
    expect((await cart.getCart()).itemCount, 1);

    await tester.tap(find.text('View bag'));
    await pumpFor(tester, _settle);
    expect(find.byType(CartScreen), findsOneWidget);
    expect(find.text('Maroon Bandha Cotton Saree'), findsOneWidget);
    expect(find.text('Checkout'), findsOneWidget);
  });

  testWidgets('a bag line that sold out says so and can be removed', (
    tester,
  ) async {
    final tussar = CatalogSampleData.products.firstWhere(
      (p) => p.id == 'sbp-008',
    );
    final cart = InMemoryCartRepository(
      initialItems: [
        CartItem(
          product: tussar,
          variant: tussar.variants.first,
          quantity: 1,
        ).withinLimits(),
      ],
    );
    registerTestDependencies(cartRepository: cart);
    await pumpKoshalicApp(tester, initialLocation: AppRoutes.cart);
    await pumpFor(tester, _settle);
    expect(find.text('Sold out'), findsOneWidget);
    expect(find.byType(QuantityStepper), findsNothing);

    await tester.tap(find.byTooltip('Remove ${tussar.name}'));
    await pumpFor(tester, _settle);
    expect(find.text('Your bag is empty'), findsOneWidget);
  });

  testWidgets('move a saved piece from the wishlist to the bag', (
    tester,
  ) async {
    final cart = InMemoryCartRepository();
    final wishlist = InMemoryWishlistRepository(initialProductIds: ['sbp-001']);
    registerTestDependencies(
      cartRepository: cart,
      wishlistRepository: wishlist,
    );
    await pumpKoshalicApp(tester, initialLocation: AppRoutes.wishlist);
    await pumpFor(tester, _settle);
    expect(find.text('Maroon Bandha Cotton Saree'), findsOneWidget);

    await tester.tap(find.text('Move to bag'));
    await pumpFor(tester, _settle);
    if (find.text('Choose a colour').evaluate().isNotEmpty ||
        find.byType(BottomSheet).evaluate().isNotEmpty) {
      await tester.tap(find.byType(ListTile).first);
      await pumpFor(tester, _settle);
    }

    expect((await cart.getCart()).itemCount, 1);
    expect(await wishlist.getProductIds(), isEmpty);
    expect(find.text('Your wishlist is empty'), findsOneWidget);
  });

  testWidgets('sort a category by price', (tester) async {
    registerTestDependencies();
    await pumpKoshalicApp(
      tester,
      initialLocation: AppRoutes.productListingPath(
        title: 'Sarees',
        categoryId: CatalogSampleData.sarees,
      ),
    );
    await pumpFor(tester, _settle);
    expect(find.byType(ProductListingScreen), findsOneWidget);
    expect(find.text('Sarees'), findsOneWidget);

    await tester.tap(find.text('Featured'));
    await pumpFor(tester, _settle);
    expect(find.text('Sort by'), findsOneWidget);
    await tester.tap(find.text('Price: low to high'));
    await pumpFor(tester, _settle);
    expect(find.text('Price: low to high'), findsOneWidget);
  });

  testWidgets('the listing reads its sort from the link', (tester) async {
    registerTestDependencies();
    await pumpKoshalicApp(
      tester,
      initialLocation: AppRoutes.productListingPath(
        title: 'All',
        sort: 'priceHighToLow',
      ),
    );
    await pumpFor(tester, _settle);
    expect(find.text('Price: high to low'), findsOneWidget);
  });

  testWidgets('search for a weave', (tester) async {
    registerTestDependencies();
    await pumpKoshalicApp(tester, initialLocation: AppRoutes.search);
    await pumpFor(tester, _settle);
    expect(find.byType(SearchScreen), findsOneWidget);
    expect(find.text('Popular searches'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'denim');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await pumpFor(tester, _settle);
    expect(find.text('No results for "denim"'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'bomkai');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await pumpFor(tester, _settle);
    expect(find.textContaining('Bomkai'), findsWidgets);
  });

  testWidgets('mark all notifications read', (tester) async {
    registerTestDependencies();
    await pumpKoshalicApp(tester, initialLocation: AppRoutes.notifications);
    await pumpFor(tester, _settle);
    expect(find.byType(NotificationsScreen), findsOneWidget);

    await tester.tap(find.text('Mark all read'));
    await pumpFor(tester, _settle);
    expect(find.text('Mark all read'), findsNothing);
  });

  testWidgets('open a weaver storefront', (tester) async {
    registerTestDependencies();
    await pumpKoshalicApp(
      tester,
      initialLocation: AppRoutes.vendorStorefrontPath(
        CatalogSampleData.sonepurLooms,
      ),
    );
    await pumpFor(tester, _settle);
    expect(find.byType(VendorStorefrontScreen), findsOneWidget);
    expect(find.text('Sonepur Silk Looms'), findsWidgets);
  });
}
