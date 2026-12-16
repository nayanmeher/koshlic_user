import '../../../../core/error/failures.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../domain/entities/address.dart';
import '../../domain/repositories/address_repository.dart';

/// Keeps addresses in memory, for tests and builds without Supabase keys.
/// Like the real one, it needs a signed-in customer.
class InMemoryAddressRepository implements AddressRepository {
  InMemoryAddressRepository(
    this._auth, {
    List<Address> initialAddresses = const [],
  }) : _addresses = [...initialAddresses];

  final AuthRepository _auth;

  /// Newest first.
  List<Address> _addresses;
  int _nextId = 1;

  @override
  Future<List<Address>> getAddresses() async {
    _checkSignedIn();
    return [
      ..._addresses.where((a) => a.isDefault),
      ..._addresses.where((a) => !a.isDefault),
    ];
  }

  @override
  Future<Address> save(Address address) async {
    _checkSignedIn();
    final isNew = address.id == null;
    final saved = address.copyWith(
      id: address.id ?? 'address-${_nextId++}',
      isDefault: address.isDefault || (isNew && _addresses.isEmpty),
    );
    if (isNew) {
      _addresses.insert(0, saved);
    } else {
      final index = _addresses.indexWhere((a) => a.id == saved.id);
      if (index == -1) {
        throw const NotFoundFailure('This address is no longer saved.');
      }
      _addresses[index] = saved;
    }
    if (saved.isDefault) _makeDefault(saved.id!);
    return saved;
  }

  @override
  Future<void> setDefault(String addressId) async {
    _checkSignedIn();
    _makeDefault(addressId);
  }

  @override
  Future<void> delete(String addressId) async {
    _checkSignedIn();
    _addresses.removeWhere((a) => a.id == addressId);
    if (_addresses.isNotEmpty && !_addresses.any((a) => a.isDefault)) {
      _makeDefault(_addresses.first.id!);
    }
  }

  void _makeDefault(String addressId) => _addresses = [
    for (final address in _addresses)
      address.copyWith(isDefault: address.id == addressId),
  ];

  void _checkSignedIn() {
    if (_auth.currentUser == null) {
      throw const AuthFailure('Sign in to see your saved addresses.');
    }
  }
}
