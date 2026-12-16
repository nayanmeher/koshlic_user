import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/supabase_guard.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../domain/entities/order.dart';
import '../../domain/repositories/order_repository.dart';
import '../datasources/order_remote_data_source.dart';

class OrderRepositoryImpl implements OrderRepository {
  OrderRepositoryImpl(this._remote, this._auth);

  final OrderRemoteDataSource _remote;
  final AuthRepository _auth;

  @override
  Future<List<Order>> getOrders() => _run((userId) async {
    final rows = await _remote.getRows(userId);
    return [for (final row in rows) row.toEntity()];
  });

  @override
  Future<Order> getOrder(String orderId) => _run((userId) async {
    final row = await _remote.getRow(userId, orderId);
    if (row == null) {
      throw const NotFoundFailure('We could not find this order.');
    }
    return row.toEntity();
  });

  @override
  Future<String> placeOrder({
    required String addressId,
    required int expectedTotalPaise,
    required String requestId,
  }) => _run((_) async {
    try {
      return await _remote.place(
        addressId: addressId,
        expectedTotalPaise: expectedTotalPaise,
        requestId: requestId,
      );
    } on PostgrestException catch (error) {
      throw _refusals[error.message] ?? error;
    }
  });

  /// Why `place_order` turned an order down, by the message it raises.
  static const Map<String, Failure> _refusals = {
    'address_not_found': NotFoundFailure(
      'This address is no longer saved. Please choose another.',
    ),
    'bag_empty': NotFoundFailure(
      'The pieces in your bag are no longer available.',
    ),
    'total_changed': ServerFailure(
      'A price or the stock has changed. Please check the new total and '
      'try again.',
    ),
  };

  Future<T> _run<T>(Future<T> Function(String userId) action) async {
    final userId = _auth.currentUser?.id;
    if (userId == null) {
      throw const AuthFailure('Sign in to see your orders.');
    }
    return SupabaseGuard.run(() => action(userId));
  }
}
