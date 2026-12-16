import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/product_query.dart';
import '../models/catalog_models.dart';

/// Reads the catalogue from the backend. Throws the backend's own
/// exceptions; the repositories map them to failures.
abstract interface class CatalogRemoteDataSource {
  Future<List<JsonMap>> getCategories();
  Future<JsonMap?> getCategory(String id);

  Future<List<JsonMap>> getVendors({required bool featuredOnly});
  Future<JsonMap?> getVendor(String id);

  Future<List<JsonMap>> getBanners();
  Future<List<JsonMap>> getSeasonalEdits();
  Future<JsonMap?> getSeasonalEdit(String id);

  /// One page of products, and how many match across all pages.
  Future<({List<JsonMap> rows, int totalCount})> getProducts(
    ProductQuery query,
  );
  Future<JsonMap?> getProduct(String id);
  Future<List<JsonMap>> getProductsByIds(List<String> ids);

  /// Fabric, colours, vendor and price of every product in [query]'s scope,
  /// ignoring its filter.
  Future<List<JsonMap>> getFilterRows(ProductQuery query);

  /// Name, fabric, weave and vendor of products that mention [text].
  Future<List<JsonMap>> getSuggestionRows(String text);

  /// Public URL of a photo in the product image bucket.
  String productImageUrl(String path);
}

class SupabaseCatalogRemoteDataSource implements CatalogRemoteDataSource {
  SupabaseCatalogRemoteDataSource(this._client);

  static const String productImageBucket = 'product-images';

  /// PostgREST's code for a page that starts after the last row.
  static const String _pageOutOfRange = 'PGRST103';

  /// Postgres' code for an id that is not a UUID, e.g. from a mistyped link.
  static const String _malformedId = '22P02';

  final SupabaseClient _client;

  // RLS also lets vendors and admins read rows customers can't see, so the
  // shop asks for approved and active rows explicitly. The catalog_products
  // view does the same for products.

  @override
  Future<List<JsonMap>> getCategories() => _client
      .from('categories')
      .select()
      .eq('is_active', true)
      .order('sort_order', ascending: true)
      .order('name', ascending: true);

  @override
  Future<JsonMap?> getCategory(String id) =>
      _byId(_client.from('categories').select().eq('is_active', true), id);

  @override
  Future<List<JsonMap>> getVendors({required bool featuredOnly}) {
    var request = _client.from('vendors').select().eq('status', 'approved');
    if (featuredOnly) request = request.eq('is_featured', true);
    return request.order('name', ascending: true);
  }

  @override
  Future<JsonMap?> getVendor(String id) =>
      _byId(_client.from('vendors').select().eq('status', 'approved'), id);

  @override
  Future<List<JsonMap>> getBanners() => _client
      .from('promo_banners')
      .select()
      .eq('is_active', true)
      .order('sort_order', ascending: true);

  @override
  Future<List<JsonMap>> getSeasonalEdits() => _client
      .from('seasonal_edits')
      .select()
      .eq('is_active', true)
      .order('sort_order', ascending: true);

  @override
  Future<JsonMap?> getSeasonalEdit(String id) =>
      _byId(_client.from('seasonal_edits').select().eq('is_active', true), id);

  @override
  Future<({List<JsonMap> rows, int totalCount})> getProducts(
    ProductQuery query,
  ) async {
    final (column, ascending) = switch (query.sort) {
      ProductSort.featured => ('popularity', false),
      ProductSort.newest => ('listed_at', false),
      ProductSort.priceLowToHigh => ('base_price', true),
      ProductSort.priceHighToLow => ('base_price', false),
    };
    final start = query.page * query.pageSize;
    try {
      final response =
          await _filtered(_inScope(_products.select(), query), query.filter)
              .order(column, ascending: ascending)
              // Keeps pages stable when products tie.
              .order('id', ascending: true)
              .range(start, start + query.pageSize - 1)
              .count(CountOption.exact);
      return (rows: response.data, totalCount: response.count);
    } on PostgrestException catch (error) {
      if (error.code != _pageOutOfRange) rethrow;
      // Products were taken down since the previous page was loaded.
      final total = await _filtered(
        _inScope(_products.select('id'), query),
        query.filter,
      ).limit(1).count(CountOption.exact);
      return (rows: const <JsonMap>[], totalCount: total.count);
    }
  }

  @override
  Future<JsonMap?> getProduct(String id) => _byId(_products.select(), id);

  @override
  Future<List<JsonMap>> getProductsByIds(List<String> ids) =>
      _products.select().inFilter('id', ids);

  @override
  Future<List<JsonMap>> getFilterRows(ProductQuery query) => _inScope(
    _products.select('fabric, colours, vendor_id, vendor_name, base_price'),
    query,
  );

  @override
  Future<List<JsonMap>> getSuggestionRows(String text) => _products
      .select('name, fabric, weave, vendor_name')
      .ilike('search_text', _containing(text))
      .order('popularity', ascending: false)
      .limit(50);

  @override
  String productImageUrl(String path) =>
      _client.storage.from(productImageBucket).getPublicUrl(path);

  SupabaseQueryBuilder get _products => _client.from('catalog_products');

  static PostgrestFilterBuilder<PostgrestList> _inScope(
    PostgrestFilterBuilder<PostgrestList> request,
    ProductQuery query,
  ) {
    var scoped = request;
    if (query.categoryId case final id?) {
      scoped = scoped.contains('category_path', [id]);
    }
    if (query.vendorId case final id?) scoped = scoped.eq('vendor_id', id);
    if (query.editId case final id?) scoped = scoped.contains('edit_ids', [id]);
    final words = (query.searchText ?? '').split(RegExp(r'\s+'));
    for (final word in words.where((w) => w.isNotEmpty)) {
      scoped = scoped.ilike('search_text', _containing(word));
    }
    return scoped;
  }

  static PostgrestFilterBuilder<PostgrestList> _filtered(
    PostgrestFilterBuilder<PostgrestList> request,
    ProductFilter filter,
  ) {
    var filtered = request;
    if (filter.minPricePaise case final min?) {
      filtered = filtered.gte('base_price', min / 100);
    }
    if (filter.maxPricePaise case final max?) {
      filtered = filtered.lte('base_price', max / 100);
    }
    if (filter.fabrics.isNotEmpty) {
      filtered = filtered.inFilter('fabric', filter.fabrics.toList());
    }
    if (filter.colours.isNotEmpty) {
      filtered = filtered.overlaps('colours', filter.colours.toList());
    }
    if (filter.vendorIds.isNotEmpty) {
      filtered = filtered.inFilter('vendor_id', filter.vendorIds.toList());
    }
    return filtered;
  }

  /// An ILIKE pattern that matches [text] literally. PostgREST reads `*` as
  /// a wildcard and has no escape for it, so it becomes "any character".
  static String _containing(String text) {
    final literal = text
        .replaceAllMapped(RegExp(r'[\\%_]'), (m) => '\\${m[0]}')
        .replaceAll('*', '_');
    return '%$literal%';
  }

  static Future<JsonMap?> _byId(
    PostgrestFilterBuilder<PostgrestList> request,
    String id,
  ) async {
    try {
      // Not maybeSingle(): it replaces the error code with the HTTP status.
      return (await request.eq('id', id).limit(1)).firstOrNull;
    } on PostgrestException catch (error) {
      if (error.code == _malformedId) return null;
      rethrow;
    }
  }
}
