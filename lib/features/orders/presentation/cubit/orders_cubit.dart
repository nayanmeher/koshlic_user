import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/order.dart';
import '../../domain/repositories/order_repository.dart';

part 'orders_state.dart';

/// The customer's order history.
class OrdersCubit extends Cubit<OrdersState> {
  OrdersCubit(this._repository) : super(const OrdersState());

  final OrderRepository _repository;

  Future<void> load() async {
    emit(const OrdersState());
    OrdersState next;
    try {
      next = OrdersState(
        status: OrdersStatus.ready,
        orders: await _repository.getOrders(),
      );
    } on AuthFailure {
      next = const OrdersState(status: OrdersStatus.signedOut);
    } catch (error) {
      next = OrdersState(
        status: OrdersStatus.failure,
        errorMessage: error is Failure
            ? error.message
            : const UnexpectedFailure().message,
      );
    }
    if (!isClosed) emit(next);
  }
}
