import '../entities/vendor.dart';

/// Reads vendor profiles. Methods throw a `Failure` on error.
abstract interface class VendorRepository {
  Future<List<Vendor>> getVendors({bool featuredOnly = false});

  /// Throws `NotFoundFailure` when there is no such vendor.
  Future<Vendor> getVendor(String id);
}
