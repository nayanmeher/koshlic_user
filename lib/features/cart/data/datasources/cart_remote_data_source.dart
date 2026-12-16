import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/cart_row_model.dart';

/// Reads and writes a customer's bag on the backend. Throws the backend's
/// own exceptions; the repository maps them to failures.
abstract interface class CartRemoteDataSource {
  /// Bag lines in the order they were added.
  Future<List<CartRowModel>> getRows(String userId);

  /// Sets a line's quantity, adding the line if it is not in the bag.
  Future<void> setQuantity(String userId, String variantId, int quantity);

  Future<void> remove(String userId, String variantId);
}

/// Uses `cart_items`. Row Level Security limits every call to the signed-in
/// customer's own rows.
class SupabaseCartRemoteDataSource implements CartRemoteDataSource {
  SupabaseCartRemoteDataSource(this._client);

  final SupabaseClient _client;

  SupabaseQueryBuilder get _items => _client.from('cart_items');

  @override
  Future<List<CartRowModel>> getRows(String userId) async {
    final rows = await _items
        .select('variant_id, quantity, product_variants(product_id)')
        .eq('user_id', userId)
        .order('created_at', ascending: true)
        .order('id', ascending: true);
    return [for (final row in rows) CartRowModel(row)];
  }

  @override
  Future<void> setQuantity(String userId, String variantId, int quantity) =>
      _items.upsert({
        'user_id': userId,
        'variant_id': variantId,
        'quantity': quantity,
      }, onConflict: 'user_id,variant_id');

  @override
  Future<void> remove(String userId, String variantId) =>
      _items.delete().eq('user_id', userId).eq('variant_id', variantId);
}
