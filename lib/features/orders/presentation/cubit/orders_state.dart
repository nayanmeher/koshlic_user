part of 'orders_cubit.dart';

enum OrdersStatus { loading, signedOut, ready, failure }

final class OrdersState extends Equatable {
  const OrdersState({
    this.status = OrdersStatus.loading,
    this.orders = const [],
    this.errorMessage,
  });

  final OrdersStatus status;
  final List<Order> orders;
  final String? errorMessage;

  @override
  List<Object?> get props => [status, orders, errorMessage];
}
