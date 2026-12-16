part of 'checkout_cubit.dart';

enum CheckoutStatus { loading, signedOut, failure, ready, placing, placed }

final class CheckoutState extends Equatable {
  const CheckoutState({
    this.status = CheckoutStatus.loading,
    this.cart = Cart.empty,
    this.addresses = const [],
    this.addressId,
    this.orderId,
    this.errorMessage,
    this.notice,
  });

  final CheckoutStatus status;
  final Cart cart;
  final List<Address> addresses;

  /// The address chosen for delivery.
  final String? addressId;

  /// The order, once placed.
  final String? orderId;
  final String? errorMessage;

  /// One-off message for a snackbar.
  final String? notice;

  bool get canPlaceOrder =>
      status == CheckoutStatus.ready && addressId != null && cart.itemCount > 0;

  CheckoutState copyWith({
    CheckoutStatus? status,
    Cart? cart,
    List<Address>? addresses,
    String? addressId,
    String? orderId,
    String? errorMessage,
    String? notice,
  }) => CheckoutState(
    status: status ?? this.status,
    cart: cart ?? this.cart,
    addresses: addresses ?? this.addresses,
    addressId: addressId ?? this.addressId,
    orderId: orderId ?? this.orderId,
    errorMessage: errorMessage ?? this.errorMessage,
    notice: notice,
  );

  @override
  List<Object?> get props => [
    status,
    cart,
    addresses,
    addressId,
    orderId,
    errorMessage,
    notice,
  ];
}
