import '../../../../core/error/failures.dart';
import '../../../../core/network/supabase_guard.dart';
import '../../domain/entities/vendor.dart';
import '../../domain/repositories/vendor_repository.dart';
import '../datasources/catalog_remote_data_source.dart';
import '../models/catalog_models.dart';

class VendorRepositoryImpl implements VendorRepository {
  VendorRepositoryImpl(this._remote);

  final CatalogRemoteDataSource _remote;

  @override
  Future<List<Vendor>> getVendors({bool featuredOnly = false}) =>
      SupabaseGuard.run(() async {
        final rows = await _remote.getVendors(featuredOnly: featuredOnly);
        return [for (final row in rows) VendorModel(row).toEntity()];
      });

  @override
  Future<Vendor> getVendor(String id) => SupabaseGuard.run(() async {
    final row = await _remote.getVendor(id);
    if (row == null) {
      throw const NotFoundFailure('This storefront is no longer available.');
    }
    return VendorModel(row).toEntity();
  });
}
