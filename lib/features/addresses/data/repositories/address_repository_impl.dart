import '../../../../core/error/failures.dart';
import '../../../../core/network/supabase_guard.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../domain/entities/address.dart';
import '../../domain/repositories/address_repository.dart';
import '../datasources/address_remote_data_source.dart';
import '../models/address_row_model.dart';

/// Keeps addresses in the customer's account. They are read each time they
/// are shown, so a change made on another phone appears.
class AddressRepositoryImpl implements AddressRepository {
  AddressRepositoryImpl(this._remote, this._auth);

  final AddressRemoteDataSource _remote;
  final AuthRepository _auth;

  static const _gone = NotFoundFailure('This address is no longer saved.');

  @override
  Future<List<Address>> getAddresses() => _run((userId) async {
    final rows = await _remote.getRows(userId);
    return [for (final row in rows) row.toEntity()];
  });

  @override
  Future<Address> save(Address address) => _run((userId) async {
    final row = AddressRowModel.toRow(address);
    final id = address.id;
    final saved = id == null
        ? await _remote.insert(userId, row)
        : await _remote.update(userId, id, row);
    if (saved == null) throw _gone;
    return saved.toEntity();
  });

  @override
  Future<void> setDefault(String addressId) => _run((userId) async {
    final row = await _remote.update(userId, addressId, {'is_default': true});
    if (row == null) throw _gone;
  });

  @override
  Future<void> delete(String addressId) =>
      _run((userId) => _remote.delete(userId, addressId));

  Future<T> _run<T>(Future<T> Function(String userId) action) async {
    final userId = _auth.currentUser?.id;
    if (userId == null) {
      throw const AuthFailure('Sign in to see your saved addresses.');
    }
    return SupabaseGuard.run(() => action(userId));
  }
}
