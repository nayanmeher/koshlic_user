import 'dart:math' as math;

import '../../../../core/error/failures.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/filter_options.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/product_page.dart';
import '../../domain/entities/product_query.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/catalog_sample_data.dart';

/// Serves the local sample catalogue, with filtering, sorting and paging
/// done in memory. Replaced by a Supabase repository in T-039.
class InMemoryProductRepository implements ProductRepository {
  InMemoryProductRepository({
    List<Product>? products,
    List<Category>? categories,
  }) : _products = products ?? CatalogSampleData.products,
       _categories = categories ?? CatalogSampleData.categories;

  final List<Product> _products;
  final List<Category> _categories;

  @override
  Future<ProductPage> getProducts(ProductQuery query) async {
    final matches =
        _inScope(query).where((p) => _passes(p, query.filter)).toList()
          ..sort(_comparator(query.sort));
    final start = query.page * query.pageSize;
    final end = math.min(start + query.pageSize, matches.length);
    return ProductPage(
      items: start >= matches.length ? const [] : matches.sublist(start, end),
      page: query.page,
      totalCount: matches.length,
      hasMore: end < matches.length,
    );
  }

  @override
  Future<Product> getProduct(String id) async {
    for (final product in _products) {
      if (product.id == id) return product;
    }
    throw const NotFoundFailure('This product is no longer available.');
  }

  @override
  Future<List<Product>> getProductsByIds(List<String> ids) async {
    final byId = {for (final p in _products) p.id: p};
    return [for (final id in ids) ?byId[id]];
  }

  @override
  Future<List<Product>> getNewArrivals({int limit = 8}) async {
    final sorted = [..._products]..sort(_comparator(ProductSort.newest));
    return sorted.take(limit).toList();
  }

  @override
  Future<FilterOptions> getFilterOptions(ProductQuery query) async {
    final scope = _inScope(query);
    if (scope.isEmpty) return FilterOptions.empty;
    final vendors = <String, String>{
      for (final p in scope) p.vendorId: p.vendorName,
    };
    final prices = scope.map((p) => p.pricePaise);
    return FilterOptions(
      fabrics: ({for (final p in scope) p.fabric}.toList()..sort()),
      colours: ({for (final p in scope) ...p.colours}.toList()..sort()),
      vendors: [
        for (final MapEntry(:key, :value) in vendors.entries)
          VendorOption(id: key, name: value),
      ]..sort((a, b) => a.name.compareTo(b.name)),
      minPricePaise: prices.reduce(math.min),
      maxPricePaise: prices.reduce(math.max),
    );
  }

  @override
  Future<List<String>> getSearchSuggestions(
    String text, {
    int limit = 6,
  }) async {
    final needle = text.trim().toLowerCase();
    if (needle.isEmpty) return const [];
    final terms = <String>{
      for (final c in _categories) c.name,
      for (final p in _products) ...[p.weave, p.fabric, p.name, p.vendorName],
    };
    final matches =
        terms.where((t) => t.toLowerCase().contains(needle)).toList()
          ..sort((a, b) {
            final aStarts = a.toLowerCase().startsWith(needle) ? 0 : 1;
            final bStarts = b.toLowerCase().startsWith(needle) ? 0 : 1;
            return aStarts != bStarts
                ? aStarts - bStarts
                : a.length.compareTo(b.length);
          });
    return matches.take(limit).toList();
  }

  /// Products in the query's category (with its sub-categories), vendor,
  /// edit and search text, before the customer's filter.
  List<Product> _inScope(ProductQuery query) {
    final categoryIds = query.categoryId == null
        ? null
        : _withDescendants(query.categoryId!);
    final words = _words(query.searchText);
    return _products.where((p) {
      if (categoryIds != null && !categoryIds.contains(p.categoryId)) {
        return false;
      }
      if (query.vendorId != null && p.vendorId != query.vendorId) return false;
      if (query.editId != null && !p.editIds.contains(query.editId)) {
        return false;
      }
      if (words.isNotEmpty) {
        final haystack = _searchText(p);
        if (!words.every(haystack.contains)) return false;
      }
      return true;
    }).toList();
  }

  bool _passes(Product p, ProductFilter filter) {
    final min = filter.minPricePaise;
    final max = filter.maxPricePaise;
    if (min != null && p.pricePaise < min) return false;
    if (max != null && p.pricePaise > max) return false;
    if (filter.fabrics.isNotEmpty && !filter.fabrics.contains(p.fabric)) {
      return false;
    }
    if (filter.colours.isNotEmpty && !p.colours.any(filter.colours.contains)) {
      return false;
    }
    if (filter.vendorIds.isNotEmpty && !filter.vendorIds.contains(p.vendorId)) {
      return false;
    }
    return true;
  }

  Set<String> _withDescendants(String categoryId) {
    final ids = {categoryId};
    var added = true;
    while (added) {
      added = false;
      for (final c in _categories) {
        if (c.parentId != null && ids.contains(c.parentId) && ids.add(c.id)) {
          added = true;
        }
      }
    }
    return ids;
  }

  String _searchText(Product p) {
    final category = _categories
        .where((c) => c.id == p.categoryId)
        .map((c) => c.name)
        .join(' ');
    return [
      p.name,
      p.fabric,
      p.weave,
      p.vendorName,
      category,
      ...p.colours,
    ].join(' ').toLowerCase();
  }

  static List<String> _words(String? text) => (text ?? '')
      .toLowerCase()
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .toList();

  static int Function(Product, Product) _comparator(ProductSort sort) =>
      switch (sort) {
        ProductSort.featured => (a, b) => b.popularity.compareTo(a.popularity),
        ProductSort.newest => (a, b) => b.listedAt.compareTo(a.listedAt),
        ProductSort.priceLowToHigh => (a, b) => a.pricePaise.compareTo(
          b.pricePaise,
        ),
        ProductSort.priceHighToLow => (a, b) => b.pricePaise.compareTo(
          a.pricePaise,
        ),
      };
}
