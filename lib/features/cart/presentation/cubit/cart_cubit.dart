import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/cart.dart';
import '../../domain/entities/cart_item.dart';
import '../../domain/repositories/cart_repository.dart';

part 'cart_state.dart';

/// The Bag tab. Follows the bag, so items added elsewhere appear at once.
class CartCubit extends Cubit<CartState> {
  CartCubit(this._cart) : super(const CartState());

  final CartRepository _cart;
  StreamSubscription<Cart>? _subscription;

  /// Starts following the bag; calling it again recovers from an error.
  Future<void> watch() async {
    await _subscription?.cancel();
    emit(state.copyWith(status: CartStatus.loading));
    _subscription = _cart.watchCart().listen(
      (cart) => emit(state.copyWith(status: CartStatus.ready, cart: cart)),
      onError: (Object error) => emit(
        state.copyWith(
          status: CartStatus.failure,
          errorMessage: _message(error),
        ),
      ),
    );
  }

  Future<void> increment(CartItem item) async {
    if (item.quantity >= item.maxAllowedQuantity) {
      _notify(
        item.quantity >= CartItem.maxQuantity
            ? 'You can add up to ${CartItem.maxQuantity} of one piece'
            : 'Only ${item.maxAllowedQuantity} in stock',
      );
      return;
    }
    await _run(() => _cart.updateQuantity(item.variant.id, item.quantity + 1));
  }

  Future<void> decrement(CartItem item) async {
    if (item.quantity <= 1) return;
    await _run(() => _cart.updateQuantity(item.variant.id, item.quantity - 1));
  }

  Future<void> remove(CartItem item) async {
    await _run(() => _cart.remove(item.variant.id));
  }

  /// Checkout is built in Phase 6; until then the button explains that.
  void checkout() => _notify('Checkout is coming soon.');

  Future<void> _run(Future<Cart> Function() change) async {
    try {
      await change();
    } catch (error) {
      _notify(_message(error));
    }
  }

  void _notify(String message) {
    if (isClosed) return;
    emit(state.copyWith());
    emit(state.copyWith(notice: message));
  }

  static String _message(Object error) =>
      error is Failure ? error.message : const UnexpectedFailure().message;

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
