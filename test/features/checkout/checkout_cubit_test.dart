import 'package:flutter_test/flutter_test.dart';
import 'package:koshilc_user/core/error/failures.dart';
import 'package:koshilc_user/features/addresses/data/repositories/in_memory_address_repository.dart';
import 'package:koshilc_user/features/auth/domain/entities/auth_user.dart';
import 'package:koshilc_user/features/cart/data/repositories/in_memory_cart_repository.dart';
import 'package:koshilc_user/features/cart/domain/entities/cart_item.dart';
import 'package:koshilc_user/features/catalog/data/datasources/catalog_sample_data.dart';
import 'package:koshilc_user/features/checkout/presentation/cubit/checkout_cubit.dart';
import 'package:koshilc_user/features/orders/domain/repositories/order_repository.dart';
import 'package:koshilc_user/features/orders/domain/usecases/place_order.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fake_auth_repository.dart';
import '../addresses/address_fixtures.dart';

class _MockOrders extends Mock implements OrderRepository {}

class _Cart extends InMemoryCartRepository {
  _Cart({super.initialItems});

  int refreshes = 0;

  @override
  Future<void> refresh() async => refreshes++;
}

void main() {
  final saree = CatalogSampleData.products.firstWhere((p) => p.id == 'sbp-001');
  final line = CartItem(
    product: saree,
    variant: saree.variants.first,
    quantity: 1,
  );
  const user = AuthUser(id: 'user-1');
  late _MockOrders orders;
  late _Cart cart;

  CheckoutCubit create({AuthUser? signedInAs = user, bool hasAddress = true}) {
    final cubit = CheckoutCubit(
      addresses: InMemoryAddressRepository(
        FakeAuthRepository(signedInAs: signedInAs),
        initialAddresses: [
          if (hasAddress) ...[
            testAddress(id: 'a-1'),
            testAddress(id: 'a-2', isDefault: true),
          ],
        ],
      ),
      cart: cart,
      placeOrder: PlaceOrder(orders, cart),
    );
    addTearDown(cubit.close);
    return cubit;
  }

  When<Future<String>> whenPlaced() => when(
    () => orders.placeOrder(
      addressId: any(named: 'addressId'),
      expectedTotalPaise: any(named: 'expectedTotalPaise'),
      requestId: any(named: 'requestId'),
    ),
  );

  List<dynamic> requestIds(int calls) {
    final check = verify(
      () => orders.placeOrder(
        addressId: 'a-2',
        expectedTotalPaise: cart.refreshes == 0 ? 0 : line.lineTotalPaise,
        requestId: captureAny(named: 'requestId'),
      ),
    )..called(calls);
    return check.captured;
  }

  setUp(() {
    orders = _MockOrders();
    cart = _Cart(initialItems: [line]);
  });

  test('starts with today\'s bag and the default address', () async {
    final cubit = create();
    await cubit.load();
    expect(cubit.state.status, CheckoutStatus.ready);
    expect(cubit.state.addressId, 'a-2');
    expect(cubit.state.cart.items, [line]);
    expect(cart.refreshes, 1);
  });

  test('a guest is asked to sign in', () async {
    final cubit = create(signedInAs: null);
    await cubit.load();
    expect(cubit.state.status, CheckoutStatus.signedOut);
  });

  test('needs an address and something to buy', () async {
    final cubit = create(hasAddress: false);
    await cubit.load();
    await cubit.placeOrder();
    expect(cubit.state.canPlaceOrder, isFalse);

    cart = _Cart();
    final empty = create();
    await empty.load();
    await empty.placeOrder();
    expect(empty.state.canPlaceOrder, isFalse);
    verifyZeroInteractions(orders);
  });

  test('places the order for the total shown, then updates the bag', () async {
    whenPlaced().thenAnswer((_) async => 'o-1');
    final cubit = create();
    await cubit.load();
    await cubit.placeOrder();
    expect(cubit.state.status, CheckoutStatus.placed);
    expect(cubit.state.orderId, 'o-1');
    expect(cart.refreshes, 2);
    requestIds(1);

    // The emptied bag does not blank the screen on its way out.
    await cart.remove(line.variant.id);
    await pumpEventQueue();
    expect(cubit.state.cart.items, [line]);
  });

  test('a retry reuses the request id, so it cannot order twice', () async {
    whenPlaced().thenThrow(const NetworkFailure());
    final cubit = create();
    await cubit.load();
    await cubit.placeOrder();
    expect(cubit.state.status, CheckoutStatus.ready);
    expect(cubit.state.notice, const NetworkFailure().message);
    expect(cart.refreshes, 2, reason: 'new prices may be why it failed');

    whenPlaced().thenAnswer((_) async => 'o-1');
    await cubit.placeOrder();
    expect(cubit.state.status, CheckoutStatus.placed);
    expect(requestIds(2).toSet(), hasLength(1));
  });
}
