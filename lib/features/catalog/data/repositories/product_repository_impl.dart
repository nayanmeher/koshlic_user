import 'dart:math' as math;

import '../../../../core/error/failures.dart';
import '../../../../core/network/supabase_guard.dart';
import '../../domain/entities/filter_options.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/product_page.dart';
import '../../domain/entities/product_query.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/catalog_remote_data_source.dart';
import '../models/catalog_models.dart';
import '../search_suggestions.dart';

class ProductRepositoryImpl implements ProductRepository {
  ProductRepositoryImpl(this._remote);

  final CatalogRemoteDataSource _remote;

  @override
  Future<ProductPage> getProducts(ProductQuery query) =>
      SupabaseGuard.run(() async {
        final (:rows, :totalCount) = await _remote.getProducts(query);
        return ProductPage(
          items: rows.map(_toEntity).toList(),
          page: query.page,
          totalCount: totalCount,
          hasMore:
              rows.isNotEmpty &&
              query.page * query.pageSize + rows.length < totalCount,
        );
      });

  @override
  Future<Product> getProduct(String id) => SupabaseGuard.run(() async {
    final row = await _remote.getProduct(id);
    if (row == null) {
      throw const NotFoundFailure('This product is no longer available.');
    }
    return _toEntity(row);
  });

  @override
  Future<List<Product>> getProductsByIds(List<String> ids) async {
    if (ids.isEmpty) return const [];
    return SupabaseGuard.run(() async {
      final rows = await _remote.getProductsByIds(ids);
      final byId = {for (final row in rows) row['id']: _toEntity(row)};
      return [for (final id in ids) ?byId[id]];
    });
  }

  @override
  Future<List<Product>> getNewArrivals({int limit = 8}) async =>
      (await getProducts(
        ProductQuery(sort: ProductSort.newest, pageSize: limit),
      )).items;

  @override
  Future<FilterOptions> getFilterOptions(ProductQuery query) =>
      SupabaseGuard.run(() async {
        final rows = await _remote.getFilterRows(query);
        if (rows.isEmpty) return FilterOptions.empty;
        final vendors = <String, String>{
          for (final row in rows)
            row['vendor_id'] as String: row['vendor_name'] as String,
        };
        final prices = rows.map((row) => paise(row['base_price'])!);
        return FilterOptions(
          fabrics: {for (final row in rows) ?row['fabric'] as String?}.toList()
            ..sort(),
          colours: {
            for (final row in rows) ...(row['colours'] as List).cast<String>(),
          }.toList()..sort(),
          vendors: [
            for (final MapEntry(:key, :value) in vendors.entries)
              VendorOption(id: key, name: value),
          ]..sort((a, b) => a.name.compareTo(b.name)),
          minPricePaise: prices.reduce(math.min),
          maxPricePaise: prices.reduce(math.max),
        );
      });

  @override
  Future<List<String>> getSearchSuggestions(
    String text, {
    int limit = 6,
  }) async {
    final needle = text.trim();
    if (needle.isEmpty) return const [];
    return SupabaseGuard.run(() async {
      final [categories, products] = await Future.wait([
        _remote.getCategories(),
        _remote.getSuggestionRows(needle),
      ]);
      return rankSuggestions(
        {
          for (final row in categories) row['name'] as String,
          for (final row in products)
            for (final column in ['weave', 'fabric', 'name', 'vendor_name'])
              ?row[column] as String?,
        },
        needle,
        limit,
      );
    });
  }

  Product _toEntity(JsonMap row) =>
      ProductModel(row).toEntity(imageUrl: _remote.productImageUrl);
}
