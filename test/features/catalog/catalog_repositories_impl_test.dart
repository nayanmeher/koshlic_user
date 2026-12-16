import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:koshilc_user/core/error/failures.dart';
import 'package:koshilc_user/features/catalog/data/datasources/catalog_remote_data_source.dart';
import 'package:koshilc_user/features/catalog/data/repositories/category_repository_impl.dart';
import 'package:koshilc_user/features/catalog/data/repositories/product_repository_impl.dart';
import 'package:koshilc_user/features/catalog/data/repositories/promotion_repository_impl.dart';
import 'package:koshilc_user/features/catalog/data/repositories/vendor_repository_impl.dart';
import 'package:koshilc_user/features/catalog/domain/entities/product_query.dart';
import 'package:koshilc_user/features/catalog/domain/entities/promo_banner.dart';
import 'package:mocktail/mocktail.dart';

import 'catalog_fixtures.dart';

class _MockRemote extends Mock implements CatalogRemoteDataSource {}

void main() {
  late _MockRemote remote;

  setUpAll(() => registerFallbackValue(const ProductQuery()));
  setUp(() {
    remote = _MockRemote();
    when(() => remote.productImageUrl(any()))
        .thenAnswer((i) => 'https://cdn.test/${i.positionalArguments.single}');
  });

  group('ProductRepositoryImpl', () {
    late ProductRepositoryImpl repository;
    setUp(() => repository = ProductRepositoryImpl(remote));

    test('maps a row: prices in paise, variants in order, images', () async {
      when(() => remote.getProduct('p-1')).thenAnswer(
        (_) async => productRow(
          basePrice: 1499.99,
          images: [
            {'path': 'v-1/p-1/1.webp', 'alt': null},
          ],
        ),
      );
      final product = await repository.getProduct('p-1');
      expect(product.pricePaise, 149999);
      expect(product.mrpPaise, 490000);
      expect(product.variants.map((v) => v.colour), ['Maroon', 'Black']);
      expect(product.variants.first.pricePaise, 149999);
      expect(product.coverImage.url, 'https://cdn.test/v-1/p-1/1.webp');
      expect(product.coverImage.altText, product.name);
      expect(product.editIds, ['e-1']);
      expect(product.listedAt, DateTime.utc(2026, 12, 13));
    });

    test('a product without photos or fabric still displays', () async {
      when(() => remote.getProduct('p-1'))
          .thenAnswer((_) async => productRow(fabric: null, mrp: null));
      final product = await repository.getProduct('p-1');
      expect(product.media, hasLength(1));
      expect(product.coverImage.url, isNull);
      expect(
        product.coverImage.placeholderLabel,
        'product_maroon_bandha_cotton_saree.jpg',
      );
      expect(product.fabric, isEmpty);
      expect(product.isOnOffer, isFalse);
    });

    test('a missing product is a NotFoundFailure', () {
      when(() => remote.getProduct(any())).thenAnswer((_) async => null);
      expect(repository.getProduct('x'), throwsA(isA<NotFoundFailure>()));
    });

    test('knows whether more pages follow', () async {
      when(() => remote.getProducts(any())).thenAnswer(
        (_) async => (
          rows: [
            productRow(),
            productRow(id: 'p-2'),
          ],
          totalCount: 5,
        ),
      );
      final middle = await repository.getProducts(
        const ProductQuery(page: 1, pageSize: 2),
      );
      expect(middle.items, hasLength(2));
      expect(middle.totalCount, 5);
      expect(middle.hasMore, isTrue);

      when(() => remote.getProducts(any()))
          .thenAnswer((_) async => (rows: [productRow()], totalCount: 5));
      final last = await repository.getProducts(
        const ProductQuery(page: 2, pageSize: 2),
      );
      expect(last.hasMore, isFalse);
    });

    test('new arrivals are the first page, newest first', () async {
      when(() => remote.getProducts(any()))
          .thenAnswer((_) async => (rows: [productRow()], totalCount: 1));
      await repository.getNewArrivals(limit: 3);
      verify(
        () => remote.getProducts(
          const ProductQuery(sort: ProductSort.newest, pageSize: 3),
        ),
      );
    });

    test(
      'products by id keep the order asked for, skipping gone ones',
      () async {
        when(() => remote.getProductsByIds(any())).thenAnswer(
          (_) async => [productRow(id: 'p-1'), productRow(id: 'p-3')],
        );
        final products = await repository.getProductsByIds([
          'p-3',
          'p-2',
          'p-1',
        ]);
        expect(products.map((p) => p.id), ['p-3', 'p-1']);
      },
    );

    test('an empty wishlist asks the server for nothing', () async {
      expect(await repository.getProductsByIds([]), isEmpty);
      verifyNever(() => remote.getProductsByIds(any()));
    });

    test('filter options come from the rows in scope', () async {
      when(() => remote.getFilterRows(any())).thenAnswer(
        (_) async => [
          productRow(),
          productRow(
            fabric: 'Mulberry Silk',
            basePrice: 18500,
            vendorId: 'v-2',
            vendorName: 'A Looms',
            colours: ['Red'],
          ),
          productRow(fabric: null),
        ],
      );
      final options = await repository.getFilterOptions(const ProductQuery());
      expect(options.fabrics, ['Cotton', 'Mulberry Silk']);
      expect(options.colours, ['Black', 'Maroon', 'Red']);
      expect(options.vendors.map((v) => v.id), ['v-2', 'v-1']);
      expect(options.minPricePaise, 425000);
      expect(options.maxPricePaise, 1850000);
    });

    test('suggestions mix categories and products, best first', () async {
      when(() => remote.getCategories())
          .thenAnswer((_) async => [categoryRow(name: 'Cotton Sarees')]);
      when(() => remote.getSuggestionRows('cot'))
          .thenAnswer((_) async => [productRow()]);
      expect(await repository.getSearchSuggestions(' cot '), [
        'Cotton',
        'Cotton Sarees',
        'Maroon Bandha Cotton Saree',
      ]);
      expect(await repository.getSearchSuggestions('  '), isEmpty);
    });

    test('no connection is a NetworkFailure, also for suggestions', () {
      const offline = SocketException('offline');
      when(() => remote.getProducts(any())).thenThrow(offline);
      when(() => remote.getCategories()).thenAnswer((_) async => throw offline);
      when(() => remote.getSuggestionRows(any()))
          .thenAnswer((_) async => throw offline);
      expect(
        repository.getProducts(const ProductQuery()),
        throwsA(isA<NetworkFailure>()),
      );
      expect(
        repository.getSearchSuggestions('a'),
        throwsA(isA<NetworkFailure>()),
      );
    });
  });

  test('categories map, and a missing one is a NotFoundFailure', () async {
    final repository = CategoryRepositoryImpl(remote);
    when(() => remote.getCategories()).thenAnswer(
      (_) async => [categoryRow(), categoryRow(id: 'c-2', parentId: 'c-1')],
    );
    final categories = await repository.getCategories();
    expect(categories.map((c) => c.isTopLevel), [true, false]);
    expect(categories.first.imagePlaceholderLabel, 'category_home_living.jpg');
    when(() => remote.getCategory(any())).thenAnswer((_) async => null);
    expect(repository.getCategory('x'), throwsA(isA<NotFoundFailure>()));
  });

  test('vendors map, with or without a founding year', () async {
    final repository = VendorRepositoryImpl(remote);
    when(() => remote.getVendors(featuredOnly: true))
        .thenAnswer((_) async => [vendorRow(), vendorRow(weavingSince: null)]);
    final vendors = await repository.getVendors(featuredOnly: true);
    expect(vendors.first.rating, 5.0);
    expect(vendors.first.tagline, isEmpty);
    expect(vendors.first.bannerUrl, 'https://example.test/banner.webp');
    expect(
      vendors.first.locationAndHeritage,
      'Bargarh, Odisha · weaving since 1962',
    );
    expect(vendors.last.locationAndHeritage, 'Bargarh, Odisha');
    when(() => remote.getVendor(any())).thenAnswer((_) async => null);
    expect(repository.getVendor('x'), throwsA(isA<NotFoundFailure>()));
  });

  test('banners and edits map', () async {
    final repository = PromotionRepositoryImpl(remote);
    when(() => remote.getBanners()).thenAnswer((_) async => [bannerRow()]);
    when(() => remote.getSeasonalEdits()).thenAnswer((_) async => [editRow()]);
    when(() => remote.getSeasonalEdit('e-1'))
        .thenAnswer((_) async => editRow());
    when(() => remote.getSeasonalEdit('x')).thenAnswer((_) async => null);

    final banner = (await repository.getBanners()).single;
    expect(banner.targetType, BannerTargetType.edit);
    expect(banner.targetId, 'e-1');
    expect(
      (await repository.getSeasonalEdits()).single,
      await repository.getSeasonalEdit('e-1'),
    );
    expect(repository.getSeasonalEdit('x'), throwsA(isA<NotFoundFailure>()));
  });
}
