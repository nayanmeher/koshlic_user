import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/order.dart';
import '../../domain/repositories/order_repository.dart';

part 'order_details_state.dart';

/// One order.
class OrderDetailsCubit extends Cubit<OrderDetailsState> {
  OrderDetailsCubit(this._repository, {required this.orderId})
    : super(const OrderDetailsLoading());

  final OrderRepository _repository;
  final String orderId;

  Future<void> load() async {
    emit(const OrderDetailsLoading());
    OrderDetailsState next;
    try {
      next = OrderDetailsReady(await _repository.getOrder(orderId));
    } catch (error) {
      next = OrderDetailsFailed(
        error is Failure ? error.message : const UnexpectedFailure().message,
      );
    }
    if (!isClosed) emit(next);
  }
}
