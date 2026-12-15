import 'package:flutter_test/flutter_test.dart';
import 'package:koshilc_user/core/error/failures.dart';
import 'package:koshilc_user/features/catalog/data/datasources/catalog_sample_data.dart';
import 'package:koshilc_user/features/catalog/data/repositories/in_memory_category_repository.dart';
import 'package:koshilc_user/features/catalog/data/repositories/in_memory_product_repository.dart';
import 'package:koshilc_user/features/catalog/data/repositories/in_memory_promotion_repository.dart';
import 'package:koshilc_user/features/catalog/data/repositories/in_memory_vendor_repository.dart';
import 'package:koshilc_user/features/catalog/domain/entities/product_query.dart';

void main() {
  group('Sample catalogue', () {
    test('every product points at a known vendor and category', () {
      final vendorIds = CatalogSampleData.vendors.map((v) => v.id).toSet();
      final categoryIds = CatalogSampleData.categories.map((c) => c.id).toSet();
      final editIds = CatalogSampleData.edits.map((e) => e.id).toSet();
      for (final product in CatalogSampleData.products) {
        expect(vendorIds, contains(product.vendorId), reason: product.id);
        expect(categoryIds, contains(product.categoryId), reason: product.id);
        expect(editIds, containsAll(product.editIds), reason: product.id);
        expect(product.variants, isNotEmpty, reason: product.id);
        expect(product.media, isNotEmpty, reason: product.id);
      }
    });

    test('ids and SKUs are unique', () {
      final products = CatalogSampleData.products;
      expect(products.map((p) => p.id).toSet(), hasLength(products.length));
      final variants = [for (final p in products) ...p.variants];
      expect(variants.map((v) => v.id).toSet(), hasLength(variants.length));
      expect(variants.map((v) => v.sku).toSet(), hasLength(variants.length));
    });

    test('card price is the lowest variant price', () {
      for (final product in CatalogSampleData.products) {
        final lowest = product.variants
            .map((v) => v.pricePaise)
            .reduce((a, b) => a < b ? a : b);
        expect(product.pricePaise, lowest, reason: product.id);
      }
    });
  });

  group('InMemoryProductRepository', () {
    final repository = InMemoryProductRepository();

    test('pages through every product', () async {
      final first = await repository.getProducts(const ProductQuery());
      expect(first.items, hasLength(12));
      expect(first.totalCount, CatalogSampleData.products.length);
      expect(first.hasMore, isTrue);

      final last = await repository.getProducts(const ProductQuery(page: 1));
      expect(last.items, hasLength(CatalogSampleData.products.length - 12));
      expect(last.hasMore, isFalse);

      final beyond = await repository.getProducts(const ProductQuery(page: 9));
      expect(beyond.items, isEmpty);
    });

    test('a top-level category includes its sub-categories', () async {
      final page = await repository.getProducts(
        const ProductQuery(categoryId: CatalogSampleData.sarees, pageSize: 50),
      );
      const sareeCategories = {
        CatalogSampleData.cottonSarees,
        CatalogSampleData.silkSarees,
        CatalogSampleData.bomkaiSarees,
        CatalogSampleData.pasapalliSarees,
      };
      expect(page.items, isNotEmpty);
      expect(
        page.items.every((p) => sareeCategories.contains(p.categoryId)),
        isTrue,
      );
    });

    test('scopes by vendor and by seasonal edit', () async {
      final byVendor = await repository.getProducts(
        const ProductQuery(
          vendorId: CatalogSampleData.sonepurLooms,
          pageSize: 50,
        ),
      );
      expect(
        byVendor.items.every(
          (p) => p.vendorId == CatalogSampleData.sonepurLooms,
        ),
        isTrue,
      );

      final byEdit = await repository.getProducts(
        const ProductQuery(editId: CatalogSampleData.weddingEdit, pageSize: 50),
      );
      expect(byEdit.items, isNotEmpty);
      expect(
        byEdit.items.every(
          (p) => p.editIds.contains(CatalogSampleData.weddingEdit),
        ),
        isTrue,
      );
    });

    test('filters by price, fabric, colour and vendor', () async {
      final page = await repository.getProducts(
        const ProductQuery(
          pageSize: 50,
          filter: ProductFilter(
            maxPricePaise: 500000,
            fabrics: {'Cotton'},
            colours: {'Maroon'},
            vendorIds: {CatalogSampleData.bargarhCollective},
          ),
        ),
      );
      expect(page.items, isNotEmpty);
      for (final p in page.items) {
        expect(p.pricePaise, lessThanOrEqualTo(500000));
        expect(p.fabric, 'Cotton');
        expect(p.colours, contains('Maroon'));
        expect(p.vendorId, CatalogSampleData.bargarhCollective);
      }
    });

    test('sorts by price and by newest', () async {
      Future<List<int>> prices(ProductSort sort) async =>
          (await repository.getProducts(ProductQuery(sort: sort, pageSize: 50)))
              .items
              .map((p) => p.pricePaise)
              .toList();

      final ascending = await prices(ProductSort.priceLowToHigh);
      expect(ascending, [...ascending]..sort());
      final descending = await prices(ProductSort.priceHighToLow);
      expect(descending, [...ascending.reversed]);

      final newest = (await repository.getProducts(
        const ProductQuery(sort: ProductSort.newest, pageSize: 50),
      )).items;
      for (var i = 1; i < newest.length; i++) {
        expect(newest[i - 1].listedAt.isBefore(newest[i].listedAt), isFalse);
      }
    });

    test('search matches every word across name, weave and vendor', () async {
      final page = await repository.getProducts(
        const ProductQuery(searchText: 'pasapalli silk', pageSize: 50),
      );
      expect(page.items.map((p) => p.id), ['sbp-005']);

      final none = await repository.getProducts(
        const ProductQuery(searchText: 'denim'),
      );
      expect(none.items, isEmpty);
      expect(none.totalCount, 0);
    });

    test('getProduct finds a product or throws NotFoundFailure', () async {
      expect(
        (await repository.getProduct('sbp-001')).name,
        'Maroon Bandha Cotton Saree',
      );
      expect(
        () => repository.getProduct('missing'),
        throwsA(isA<NotFoundFailure>()),
      );
    });

    test('getProductsByIds keeps order and skips unknown ids', () async {
      final products = await repository.getProductsByIds([
        'sbp-003',
        'missing',
        'sbp-001',
      ]);
      expect(products.map((p) => p.id), ['sbp-003', 'sbp-001']);
    });

    test('new arrivals are the most recently listed', () async {
      final arrivals = await repository.getNewArrivals(limit: 3);
      expect(arrivals, hasLength(3));
      final newest = [...CatalogSampleData.products]
        ..sort((a, b) => b.listedAt.compareTo(a.listedAt));
      expect(arrivals.first.listedAt, newest.first.listedAt);
    });

    test('filter options come from the products in scope', () async {
      final options = await repository.getFilterOptions(
        const ProductQuery(vendorId: CatalogSampleData.sonepurLooms),
      );
      expect(options.vendors.single.id, CatalogSampleData.sonepurLooms);
      expect(options.fabrics, containsAll(['Mulberry Silk', 'Cotton']));
      expect(options.minPricePaise, lessThan(options.maxPricePaise));

      final empty = await repository.getFilterOptions(
        const ProductQuery(searchText: 'denim'),
      );
      expect(empty.fabrics, isEmpty);
    });

    test('suggestions put terms that start with the text first', () async {
      final suggestions = await repository.getSearchSuggestions('bom');
      expect(suggestions, isNotEmpty);
      expect(suggestions.first.toLowerCase(), startsWith('bom'));
      expect(await repository.getSearchSuggestions('  '), isEmpty);
    });
  });

  group('Category, vendor and promotion repositories', () {
    test('categories come in display order', () async {
      final categories = await InMemoryCategoryRepository().getCategories();
      final top = categories.where((c) => c.isTopLevel).toList();
      expect(top.first.id, CatalogSampleData.sarees);
      expect(
        () => InMemoryCategoryRepository().getCategory('missing'),
        throwsA(isA<NotFoundFailure>()),
      );
    });

    test('featuredOnly returns featured vendors only', () async {
      final repository = InMemoryVendorRepository();
      final featured = await repository.getVendors(featuredOnly: true);
      expect(featured, isNotEmpty);
      expect(featured.every((v) => v.isFeatured), isTrue);
      expect(
        (await repository.getVendors()).length,
        greaterThan(featured.length),
      );
      expect(
        () => repository.getVendor('missing'),
        throwsA(isA<NotFoundFailure>()),
      );
    });

    test('banners and edits are served', () async {
      final repository = InMemoryPromotionRepository();
      expect(await repository.getBanners(), isNotEmpty);
      final edits = await repository.getSeasonalEdits();
      expect(await repository.getSeasonalEdit(edits.first.id), edits.first);
      expect(
        () => repository.getSeasonalEdit('missing'),
        throwsA(isA<NotFoundFailure>()),
      );
    });
  });
}
