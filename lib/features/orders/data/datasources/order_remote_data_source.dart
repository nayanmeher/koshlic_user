import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/order_row_model.dart';

/// Reads and places a customer's orders on the backend. Throws the backend's
/// own exceptions; the repository maps them to failures.
abstract interface class OrderRemoteDataSource {
  /// Newest first.
  Future<List<OrderRowModel>> getRows(String userId);

  /// Returns null when the customer has no such order.
  Future<OrderRowModel?> getRow(String userId, String orderId);

  /// Returns the order's id.
  Future<String> place({
    required String addressId,
    required int expectedTotalPaise,
    required String requestId,
  });
}

/// Reads `orders` and places orders with the `place_order` function; the
/// database lets the app write orders no other way.
///
/// Reads name the customer because Row Level Security also shows a vendor
/// the orders placed with them, and an admin every order.
class SupabaseOrderRemoteDataSource implements OrderRemoteDataSource {
  SupabaseOrderRemoteDataSource(this._client);

  final SupabaseClient _client;

  PostgrestFilterBuilder<PostgrestList> _select(String userId) => _client
      .from('orders')
      .select(OrderRowModel.columns)
      .eq('user_id', userId);

  @override
  Future<List<OrderRowModel>> getRows(String userId) async {
    final rows = await _select(userId)
        .order('created_at', ascending: false)
        .order('product_name', ascending: true, referencedTable: 'order_items');
    return [for (final row in rows) OrderRowModel(row)];
  }

  @override
  Future<OrderRowModel?> getRow(String userId, String orderId) async {
    final rows = await _select(userId)
        .eq('id', orderId)
        .order('product_name', ascending: true, referencedTable: 'order_items');
    return rows.isEmpty ? null : OrderRowModel(rows.single);
  }

  @override
  Future<String> place({
    required String addressId,
    required int expectedTotalPaise,
    required String requestId,
  }) => _client.rpc<String>(
    'place_order',
    params: {
      'p_address_id': addressId,
      'p_expected_total_paise': expectedTotalPaise,
      'p_request_id': requestId,
    },
  );
}
