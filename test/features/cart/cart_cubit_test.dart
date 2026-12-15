import 'package:flutter_test/flutter_test.dart';
import 'package:koshilc_user/features/cart/data/repositories/in_memory_cart_repository.dart';
import 'package:koshilc_user/features/cart/domain/entities/cart_item.dart';
import 'package:koshilc_user/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:koshilc_user/features/catalog/data/datasources/catalog_sample_data.dart';

void main() {
  final saree = CatalogSampleData.products.firstWhere((p) => p.id == 'sbp-001');
  final silk = CatalogSampleData.products.firstWhere((p) => p.id == 'sbp-003');

  late InMemoryCartRepository repository;
  late CartCubit cubit;

  setUp(() async {
    repository = InMemoryCartRepository();
    cubit = CartCubit(repository);
    await cubit.watch();
    await pumpEventQueue();
  });
  tearDown(() => cubit.close());

  CartItem line(int index) => cubit.state.cart.items[index];

  test('starts ready with an empty bag', () {
    expect(cubit.state.status, CartStatus.ready);
    expect(cubit.state.cart.isEmpty, isTrue);
  });

  test('shows items added from other screens', () async {
    await repository.add(saree, saree.variants.first);
    await pumpEventQueue();
    expect(cubit.state.cart.itemCount, 1);
  });

  test('increment, decrement and remove', () async {
    await repository.add(saree, saree.variants.first);
    await pumpEventQueue();
    await cubit.increment(line(0));
    await pumpEventQueue();
    expect(line(0).quantity, 2);

    await cubit.decrement(line(0));
    await pumpEventQueue();
    expect(line(0).quantity, 1);

    await cubit.decrement(line(0)); // never below one
    await pumpEventQueue();
    expect(line(0).quantity, 1);

    await cubit.remove(line(0));
    await pumpEventQueue();
    expect(cubit.state.cart.isEmpty, isTrue);
  });

  test('explains the stock limit instead of going over it', () async {
    await repository.add(silk, silk.variants.first); // 1 in stock
    await pumpEventQueue();
    await cubit.increment(line(0));
    expect(cubit.state.notice, 'Only 1 in stock');
    expect(line(0).quantity, 1);
  });

  test('checkout explains it is not available yet', () {
    cubit.checkout();
    expect(cubit.state.notice, 'Checkout is coming soon.');
  });
}
