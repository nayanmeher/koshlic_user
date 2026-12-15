import '../entities/category.dart';

/// Reads the category tree. Methods throw a `Failure` on error.
abstract interface class CategoryRepository {
  /// Every category, top-level and sub-categories, in display order.
  Future<List<Category>> getCategories();

  /// Throws `NotFoundFailure` when there is no such category.
  Future<Category> getCategory(String id);
}
