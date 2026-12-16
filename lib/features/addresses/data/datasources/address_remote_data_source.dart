import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/address_row_model.dart';

/// Reads and writes a customer's addresses on the backend. Throws the
/// backend's own exceptions; the repository maps them to failures.
abstract interface class AddressRemoteDataSource {
  Future<List<AddressRowModel>> getRows(String userId);

  Future<AddressRowModel> insert(String userId, Map<String, Object?> row);

  /// Returns null when the address no longer exists.
  Future<AddressRowModel?> update(
    String userId,
    String addressId,
    Map<String, Object?> changes,
  );

  Future<void> delete(String userId, String addressId);
}

/// Uses `addresses`. Row Level Security limits every call to the signed-in
/// customer's own rows, and triggers keep one default address.
class SupabaseAddressRemoteDataSource implements AddressRemoteDataSource {
  SupabaseAddressRemoteDataSource(this._client);

  final SupabaseClient _client;

  SupabaseQueryBuilder get _addresses => _client.from('addresses');

  @override
  Future<List<AddressRowModel>> getRows(String userId) async {
    final rows = await _addresses
        .select()
        .eq('user_id', userId)
        .order('is_default', ascending: false)
        .order('created_at', ascending: false);
    return [for (final row in rows) AddressRowModel(row)];
  }

  @override
  Future<AddressRowModel> insert(
    String userId,
    Map<String, Object?> row,
  ) async {
    final rows = await _addresses.insert({...row, 'user_id': userId}).select();
    return AddressRowModel(rows.single);
  }

  @override
  Future<AddressRowModel?> update(
    String userId,
    String addressId,
    Map<String, Object?> changes,
  ) async {
    final rows = await _addresses
        .update(changes)
        .eq('user_id', userId)
        .eq('id', addressId)
        .select();
    return rows.isEmpty ? null : AddressRowModel(rows.single);
  }

  @override
  Future<void> delete(String userId, String addressId) =>
      _addresses.delete().eq('user_id', userId).eq('id', addressId);
}
