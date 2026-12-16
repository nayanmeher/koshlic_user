import 'package:supabase_flutter/supabase_flutter.dart';

/// Reads and writes a customer's wishlist on the backend. Throws the
/// backend's own exceptions; the repository maps them to failures.
abstract interface class WishlistRemoteDataSource {
  /// Saved product ids, most recently saved first.
  Future<List<String>> getProductIds(String userId);

  /// Saves a product; does nothing if it is already saved.
  Future<void> add(String userId, String productId);

  Future<void> remove(String userId, String productId);
}

/// Uses `wishlist_items`. Row Level Security limits every call to the
/// signed-in customer's own rows.
class SupabaseWishlistRemoteDataSource implements WishlistRemoteDataSource {
  SupabaseWishlistRemoteDataSource(this._client);

  final SupabaseClient _client;

  SupabaseQueryBuilder get _items => _client.from('wishlist_items');

  @override
  Future<List<String>> getProductIds(String userId) async {
    final rows = await _items
        .select('product_id')
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .order('product_id', ascending: true);
    return [for (final row in rows) row['product_id'] as String];
  }

  @override
  Future<void> add(String userId, String productId) => _items.upsert(
    {'user_id': userId, 'product_id': productId},
    onConflict: 'user_id,product_id',
    ignoreDuplicates: true,
  );

  @override
  Future<void> remove(String userId, String productId) =>
      _items.delete().eq('user_id', userId).eq('product_id', productId);
}
