import 'package:flutter_test/flutter_test.dart';
import 'package:koshilc_user/app/di/injection.dart';
import 'package:koshilc_user/core/router/app_routes.dart';
import 'package:koshilc_user/features/addresses/data/repositories/in_memory_address_repository.dart';
import 'package:koshilc_user/features/addresses/presentation/pages/address_form_screen.dart';
import 'package:koshilc_user/features/auth/domain/entities/auth_user.dart';
import 'package:koshilc_user/features/auth/presentation/pages/sign_in_screen.dart';
import 'package:koshilc_user/features/cart/data/repositories/in_memory_cart_repository.dart';
import 'package:koshilc_user/features/cart/domain/entities/cart_item.dart';
import 'package:koshilc_user/features/cart/presentation/pages/cart_screen.dart';
import 'package:koshilc_user/features/catalog/data/datasources/catalog_sample_data.dart';
import 'package:koshilc_user/features/orders/presentation/pages/order_details_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_auth_repository.dart';
import '../helpers/test_app.dart';
import 'addresses/address_fixtures.dart';

const _settle = Duration(milliseconds: 600);

void main() {
  tearDown(resetDependencies);

  final saree = CatalogSampleData.products.firstWhere((p) => p.id == 'sbp-001');
  InMemoryCartRepository bag() => InMemoryCartRepository(
    initialItems: [
      CartItem(product: saree, variant: saree.variants.first, quantity: 2),
    ],
  );
  FakeAuthRepository signedIn() =>
      FakeAuthRepository(signedInAs: const AuthUser(id: 'user-1'));

  Future<void> enter(WidgetTester tester, String field, String text) async {
    final finder = find.byKey(Key('address.$field'));
    await tester.ensureVisible(finder);
    await tester.enterText(finder, text);
  }

  testWidgets('add an address at checkout, order, and find the order', (
    tester,
  ) async {
    final cart = bag();
    registerTestDependencies(cartRepository: cart, authRepository: signedIn());
    await pumpKoshalicApp(tester, initialLocation: AppRoutes.cart);
    await pumpFor(tester, _settle);
    await tester.tap(find.text('Checkout'));
    await pumpFor(tester, _settle);

    await tester.tap(find.text('Add an address'));
    await pumpFor(tester, _settle);
    expect(find.byType(AddressFormScreen), findsOneWidget);

    // Nothing is saved until the form is complete.
    await tester.ensureVisible(find.text('Save address'));
    await tester.tap(find.text('Save address'));
    await pumpFor(tester, _settle);
    expect(find.text('Enter a 10-digit mobile number'), findsOneWidget);
    expect(find.text('Choose the state'), findsOneWidget);

    await enter(tester, 'name', 'Asha Meher');
    await enter(tester, 'phone', '+91 98765 43210');
    await enter(tester, 'line1', '12 Weavers Lane');
    await enter(tester, 'city', 'Sambalpur');
    await enter(tester, 'postalCode', '768001');
    await tester.ensureVisible(find.byKey(const Key('address.state')));
    await pumpFor(tester, _settle);
    await tester.tap(find.byKey(const Key('address.state')));
    await pumpFor(tester, _settle);
    await tester.tap(find.text('Assam').last);
    await pumpFor(tester, _settle);
    await tester.ensureVisible(find.text('Save address'));
    await tester.tap(find.text('Save address'));
    await pumpFor(tester, _settle);

    expect(find.textContaining('Sambalpur, Assam 768001'), findsOneWidget);
    await tester.tap(find.textContaining('Place order'));
    await pumpFor(tester, _settle);
    expect(find.byType(OrderDetailsScreen), findsOneWidget);
    expect(find.text('KSH-100001'), findsOneWidget);
    expect(find.textContaining('9876543210'), findsOneWidget);
    expect(find.textContaining('Nothing has been charged'), findsOneWidget);
    expect((await cart.getCart()).isEmpty, isTrue);

    await tester.pageBack();
    await pumpFor(tester, _settle);
    expect(find.byType(CartScreen), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Profile'));
    await pumpFor(tester, _settle);
    await tester.tap(find.text('My orders'));
    await pumpFor(tester, _settle);
    expect(find.textContaining('KSH-100001'), findsOneWidget);
    expect(find.text(saree.name), findsOneWidget);
  });

  testWidgets('a guest signs in from checkout', (tester) async {
    registerTestDependencies(cartRepository: bag());
    await pumpKoshalicApp(tester, initialLocation: AppRoutes.checkout);
    await pumpFor(tester, _settle);
    expect(find.text('Sign in to check out'), findsOneWidget);
    await tester.tap(find.text('Sign in'));
    await pumpFor(tester, _settle);
    expect(find.byType(SignInScreen), findsOneWidget);
  });

  testWidgets('guests are asked to sign in for orders and addresses', (
    tester,
  ) async {
    registerTestDependencies();
    await pumpKoshalicApp(tester, initialLocation: AppRoutes.orders);
    await pumpFor(tester, _settle);
    expect(find.text('Sign in to see your orders'), findsOneWidget);
  });

  testWidgets('change the default address, edit one and delete one', (
    tester,
  ) async {
    final auth = signedIn();
    registerTestDependencies(
      authRepository: auth,
      addressRepository: InMemoryAddressRepository(
        auth,
        initialAddresses: [
          testAddress(id: 'a-1', name: 'Asha', isDefault: true),
          testAddress(id: 'a-2', name: 'Bina'),
        ],
      ),
    );
    await pumpKoshalicApp(tester, initialLocation: AppRoutes.addresses);
    await pumpFor(tester, _settle);
    double top(String name) => tester.getTopLeft(find.text(name)).dy;
    expect(top('Asha'), lessThan(top('Bina')));

    await tester.tap(find.text('Make default'));
    await pumpFor(tester, _settle);
    expect(top('Bina'), lessThan(top('Asha')));

    await tester.tap(find.text('Edit').first);
    await pumpFor(tester, _settle);
    expect(find.text('Make this my default address'), findsNothing);
    await enter(tester, 'name', 'Bina Das');
    await tester.ensureVisible(find.text('Save address'));
    await tester.tap(find.text('Save address'));
    await pumpFor(tester, _settle);
    expect(find.text('Bina Das'), findsOneWidget);

    await tester.tap(find.text('Delete').last);
    await pumpFor(tester, _settle);
    expect(find.text('Delete this address?'), findsOneWidget);
    await tester.tap(find.text('Delete').last);
    await pumpFor(tester, _settle);
    expect(find.text('Asha'), findsNothing);
    expect(find.text('Bina Das'), findsOneWidget);
  });
}
