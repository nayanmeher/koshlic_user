import '../../../../core/error/failures.dart';
import '../../../../core/network/supabase_guard.dart';
import '../../domain/entities/category.dart';
import '../../domain/repositories/category_repository.dart';
import '../datasources/catalog_remote_data_source.dart';
import '../models/catalog_models.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  CategoryRepositoryImpl(this._remote);

  final CatalogRemoteDataSource _remote;

  @override
  Future<List<Category>> getCategories() => SupabaseGuard.run(() async {
    final rows = await _remote.getCategories();
    return [for (final row in rows) CategoryModel(row).toEntity()];
  });

  @override
  Future<Category> getCategory(String id) => SupabaseGuard.run(() async {
    final row = await _remote.getCategory(id);
    if (row == null) {
      throw const NotFoundFailure('This category is no longer available.');
    }
    return CategoryModel(row).toEntity();
  });
}
