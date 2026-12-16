import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/utils/uuid.dart';
import '../../../addresses/domain/entities/address.dart';
import '../../../addresses/domain/repositories/address_repository.dart';
import '../../../cart/domain/entities/cart.dart';
import '../../../cart/domain/repositories/cart_repository.dart';
import '../../../orders/domain/usecases/place_order.dart';

part 'checkout_state.dart';

/// Reviews the bag, picks a delivery address and places the order.
class CheckoutCubit extends Cubit<CheckoutState> {
  CheckoutCubit({
    required this._addresses,
    required this._cart,
    required this._placeOrder,
  }) : super(const CheckoutState());

  final AddressRepository _addresses;
  final CartRepository _cart;
  final PlaceOrder _placeOrder;
  StreamSubscription<Cart>? _subscription;

  /// The same for every try on this screen, so trying again after a lost
  /// reply can't place a second order.
  final String _requestId = randomUuid();

  /// Reads the addresses, and the bag with today's prices and stock.
  Future<void> load() async {
    emit(const CheckoutState());
    try {
      final addresses = await _addresses.getAddresses();
      await _cart.refresh();
      final cart = await _cart.getCart();
      if (isClosed) return;
      emit(
        CheckoutState(
          status: CheckoutStatus.ready,
          cart: cart,
          addresses: addresses,
          addressId: addresses.firstOrNull?.id,
        ),
      );
      _subscription ??= _cart.watchCart().listen((cart) {
        // Once placed, the order empties the bag behind this screen.
        if (state.status != CheckoutStatus.placed) {
          emit(state.copyWith(cart: cart));
        }
      }, onError: (_) {});
    } on AuthFailure {
      if (!isClosed) {
        emit(const CheckoutState(status: CheckoutStatus.signedOut));
      }
    } catch (error) {
      if (!isClosed) {
        emit(
          CheckoutState(
            status: CheckoutStatus.failure,
            errorMessage: _message(error),
          ),
        );
      }
    }
  }

  void chooseAddress(String addressId) {
    if (state.status == CheckoutStatus.ready) {
      emit(state.copyWith(addressId: addressId));
    }
  }

  /// Shows an address just added from this screen, and chooses it.
  Future<void> addressAdded(String addressId) async {
    try {
      final addresses = await _addresses.getAddresses();
      if (isClosed) return;
      emit(state.copyWith(addresses: addresses, addressId: addressId));
    } catch (error) {
      if (!isClosed) emit(state.copyWith(notice: _message(error)));
    }
  }

  Future<void> placeOrder() async {
    if (!state.canPlaceOrder) return;
    emit(state.copyWith(status: CheckoutStatus.placing));
    try {
      final orderId = await _placeOrder(
        addressId: state.addressId!,
        expectedTotalPaise: state.cart.totalPaise,
        requestId: _requestId,
      );
      if (isClosed) return;
      emit(state.copyWith(status: CheckoutStatus.placed, orderId: orderId));
    } catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(status: CheckoutStatus.ready, notice: _message(error)),
      );
    }
  }

  static String _message(Object error) =>
      error is Failure ? error.message : const UnexpectedFailure().message;

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
