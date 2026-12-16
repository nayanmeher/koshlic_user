import '../../../../core/error/failures.dart';
import '../../domain/entities/vendor.dart';
import '../../domain/repositories/vendor_repository.dart';
import '../datasources/catalog_sample_data.dart';

/// Serves the local sample vendors in tests and in builds without Supabase
/// keys.
class InMemoryVendorRepository implements VendorRepository {
  InMemoryVendorRepository({List<Vendor>? vendors})
    : _vendors = vendors ?? CatalogSampleData.vendors;

  final List<Vendor> _vendors;

  @override
  Future<List<Vendor>> getVendors({bool featuredOnly = false}) async => [
    for (final vendor in _vendors)
      if (!featuredOnly || vendor.isFeatured) vendor,
  ];

  @override
  Future<Vendor> getVendor(String id) async {
    for (final vendor in _vendors) {
      if (vendor.id == id) return vendor;
    }
    throw const NotFoundFailure('This storefront is no longer available.');
  }
}
