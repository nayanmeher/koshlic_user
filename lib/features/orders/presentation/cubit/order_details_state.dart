part of 'order_details_cubit.dart';

sealed class OrderDetailsState extends Equatable {
  const OrderDetailsState();

  @override
  List<Object?> get props => [];
}

final class OrderDetailsLoading extends OrderDetailsState {
  const OrderDetailsLoading();
}

final class OrderDetailsReady extends OrderDetailsState {
  const OrderDetailsReady(this.order);

  final Order order;

  @override
  List<Object?> get props => [order];
}

final class OrderDetailsFailed extends OrderDetailsState {
  const OrderDetailsFailed(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
