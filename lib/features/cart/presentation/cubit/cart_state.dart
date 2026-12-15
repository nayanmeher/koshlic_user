part of 'cart_cubit.dart';

enum CartStatus { loading, ready, failure }

final class CartState extends Equatable {
  const CartState({
    this.status = CartStatus.loading,
    this.cart = Cart.empty,
    this.errorMessage,
    this.notice,
  });

  final CartStatus status;
  final Cart cart;
  final String? errorMessage;

  /// One-off message for a snackbar.
  final String? notice;

  CartState copyWith({
    CartStatus? status,
    Cart? cart,
    String? errorMessage,
    String? notice,
  }) => CartState(
    status: status ?? this.status,
    cart: cart ?? this.cart,
    errorMessage: errorMessage ?? this.errorMessage,
    notice: notice,
  );

  @override
  List<Object?> get props => [status, cart, errorMessage, notice];
}
