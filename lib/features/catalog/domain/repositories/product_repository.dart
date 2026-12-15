import '../entities/filter_options.dart';
import '../entities/product.dart';
import '../entities/product_page.dart';
import '../entities/product_query.dart';

/// Reads the product catalogue. Methods throw a `Failure` on error.
abstract interface class ProductRepository {
  /// Products matching [query], one page at a time.
  Future<ProductPage> getProducts(ProductQuery query);

  /// Throws `NotFoundFailure` when there is no such product.
  Future<Product> getProduct(String id);

  /// Products for [ids], in the same order, skipping any that no longer
  /// exist.
  Future<List<Product>> getProductsByIds(List<String> ids);

  /// Most recently listed products.
  Future<List<Product>> getNewArrivals({int limit = 8});

  /// Filter choices for the products in [query]'s scope (its category,
  /// vendor, edit or search), ignoring its current filter.
  Future<FilterOptions> getFilterOptions(ProductQuery query);

  /// Search terms that start with or contain [text], best matches first.
  Future<List<String>> getSearchSuggestions(String text, {int limit = 6});
}
