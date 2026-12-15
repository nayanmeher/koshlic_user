import 'package:flutter_test/flutter_test.dart';
import 'package:koshilc_user/core/error/failures.dart';
import 'package:koshilc_user/features/catalog/data/datasources/catalog_sample_data.dart';
import 'package:koshilc_user/features/catalog/data/repositories/in_memory_product_repository.dart';
import 'package:koshilc_user/features/catalog/domain/entities/product_query.dart';
import 'package:koshilc_user/features/catalog/domain/repositories/product_repository.dart';
import 'package:koshilc_user/features/product_listing/presentation/cubit/product_listing_cubit.dart';
import 'package:koshilc_user/features/wishlist/data/repositories/in_memory_wishlist_repository.dart';
import 'package:mocktail/mocktail.dart';

class _MockProductRepository extends Mock implements ProductRepository {}

void main() {
  setUpAll(() => registerFallbackValue(const ProductQuery()));

  ProductListingCubit build({
    ProductRepository? products,
    ProductQuery query = const ProductQuery(pageSize: 5),
  }) => ProductListingCubit(
    products: products ?? InMemoryProductRepository(),
    wishlist: InMemoryWishlistRepository(),
    title: 'All',
    query: query,
  );

  test('loads the first page and filter options', () async {
    final cubit = build();
    await cubit.load();
    final state = cubit.state;
    expect(state.status, ProductListingStatus.ready);
    expect(state.products, hasLength(5));
    expect(state.totalCount, CatalogSampleData.products.length);
    expect(state.hasMore, isTrue);
    expect(state.filterOptions.fabrics, isNotEmpty);
    await cubit.close();
  });

  test('loadMore appends pages until all are shown', () async {
    final cubit = build();
    await cubit.load();
    while (cubit.state.hasMore) {
      await cubit.loadMore();
    }
    expect(cubit.state.products, hasLength(CatalogSampleData.products.length));
    expect(
      cubit.state.products.map((p) => p.id).toSet(),
      hasLength(CatalogSampleData.products.length),
    );
    await cubit.loadMore(); // nothing more to load
    expect(cubit.state.products, hasLength(CatalogSampleData.products.length));
    await cubit.close();
  });

  test('changing the sort reloads from the first page', () async {
    final cubit = build();
    await cubit.load();
    await cubit.loadMore();
    await cubit.changeSort(ProductSort.priceLowToHigh);
    expect(cubit.state.query.page, 0);
    expect(cubit.state.products, hasLength(5));
    final prices = cubit.state.products.map((p) => p.pricePaise).toList();
    expect(prices, [...prices]..sort());
    await cubit.close();
  });

  test('applying and clearing a filter', () async {
    final cubit = build(query: const ProductQuery(pageSize: 50));
    await cubit.load();
    await cubit.applyFilter(const ProductFilter(fabrics: {'Tussar Silk'}));
    expect(cubit.state.products.map((p) => p.id), ['sbp-008']);
    expect(cubit.state.query.filter.activeCount, 1);

    await cubit.clearFilters();
    expect(cubit.state.query.filter.isEmpty, isTrue);
    expect(cubit.state.totalCount, CatalogSampleData.products.length);
    await cubit.close();
  });

  test('a failed first page shows the error', () async {
    final products = _MockProductRepository();
    when(() => products.getFilterOptions(any()))
        .thenThrow(const NetworkFailure());
    final cubit = build(products: products);
    await cubit.load();
    expect(cubit.state.status, ProductListingStatus.failure);
    expect(cubit.state.errorMessage, const NetworkFailure().message);
    await cubit.close();
  });

  test('a failed next page keeps the list and shows a notice', () async {
    final real = InMemoryProductRepository();
    final products = _MockProductRepository();
    when(() => products.getFilterOptions(any()))
        .thenAnswer((i) => real.getFilterOptions(i.positionalArguments.first));
    when(() => products.getProducts(any())).thenAnswer((i) {
      final query = i.positionalArguments.first as ProductQuery;
      if (query.page > 0) throw const NetworkFailure();
      return real.getProducts(query);
    });
    final cubit = build(products: products);
    await cubit.load();
    await cubit.loadMore();
    expect(cubit.state.status, ProductListingStatus.ready);
    expect(cubit.state.products, hasLength(5));
    expect(cubit.state.isLoadingMore, isFalse);
    expect(cubit.state.notice, const NetworkFailure().message);
    await cubit.close();
  });
}
