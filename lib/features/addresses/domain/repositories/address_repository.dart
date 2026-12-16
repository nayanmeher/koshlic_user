import '../entities/address.dart';

/// The signed-in customer's saved addresses. Methods throw a `Failure` on
/// error, and an `AuthFailure` when nobody is signed in.
abstract interface class AddressRepository {
  /// The default address first, then the newest.
  Future<List<Address>> getAddresses();

  /// Adds the address, or updates it when it has an id. The first address
  /// becomes the default, and a new default replaces the old one.
  Future<Address> save(Address address);

  Future<void> setDefault(String addressId);

  /// Deleting the default makes the newest remaining address the default.
  Future<void> delete(String addressId);
}
