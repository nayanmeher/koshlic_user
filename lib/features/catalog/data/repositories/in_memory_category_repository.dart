import '../../../../core/error/failures.dart';
import '../../domain/entities/category.dart';
import '../../domain/repositories/category_repository.dart';
import '../datasources/catalog_sample_data.dart';

/// Serves the local sample category tree in tests and in builds without Supabase keys.
class InMemoryCategoryRepository implements CategoryRepository {
  InMemoryCategoryRepository({List<Category>? categories})
    : _categories = categories ?? CatalogSampleData.categories;

  final List<Category> _categories;

  @override
  Future<List<Category>> getCategories() async =>
      [..._categories]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

  @override
  Future<Category> getCategory(String id) async {
    for (final category in _categories) {
      if (category.id == id) return category;
    }
    throw const NotFoundFailure('This category is no longer available.');
  }
}
