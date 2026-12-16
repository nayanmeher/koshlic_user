import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../catalog/domain/entities/product.dart';
import '../../../catalog/domain/entities/product_variant.dart';
import '../../../catalog/domain/repositories/product_repository.dart';
import '../../domain/repositories/wishlist_repository.dart';
import '../../domain/usecases/move_wishlist_item_to_bag.dart';

part 'wishlist_state.dart';

/// The Wishlist tab. Follows the saved list, so changes made on other
/// screens show here at once.
class WishlistCubit extends Cubit<WishlistState> {
  WishlistCubit({
    required this._products,
    required this._wishlist,
    required this._moveToBag,
  }) : super(const WishlistState());

  final ProductRepository _products;
  final WishlistRepository _wishlist;
  final MoveWishlistItemToBag _moveToBag;
  StreamSubscription<List<String>>? _subscription;
  List<String> _latestIds = const [];

  /// Starts following the wishlist. Calling it again re-subscribes, which
  /// is how the retry button recovers from an error.
  Future<void> watch() async {
    await _subscription?.cancel();
    emit(state.copyWith(status: WishlistStatus.loading));
    _subscription = _wishlist.watchProductIds().listen(
      _resolve,
      onError: (Object error) => _fail(error),
    );
  }

  Future<void> _resolve(List<String> ids) async {
    _latestIds = ids;
    // Nothing to fetch when a piece was only removed, so it goes at once.
    final shown = {for (final product in state.products) product.id: product};
    if (ids.every(shown.containsKey)) {
      emit(
        state.copyWith(
          status: WishlistStatus.ready,
          products: [for (final id in ids) shown[id]!],
        ),
      );
      return;
    }
    try {
      final products = await _products.getProductsByIds(ids);
      // A newer list arrived while this one was loading.
      if (isClosed || !identical(ids, _latestIds)) return;
      emit(state.copyWith(status: WishlistStatus.ready, products: products));
    } catch (error) {
      if (identical(ids, _latestIds)) _fail(error);
    }
  }

  Future<void> remove(String productId) async {
    try {
      await _wishlist.remove(productId);
    } catch (error) {
      if (isClosed) return;
      emit(state.copyWith(notice: _message(error)));
    }
  }

  Future<void> moveToBag(Product product, ProductVariant variant) async {
    if (state.movingProductIds.contains(product.id)) return;
    emit(
      state.copyWith(movingProductIds: {...state.movingProductIds, product.id}),
    );
    String notice;
    try {
      await _moveToBag(product, variant);
      notice = 'Moved to your bag';
    } catch (error) {
      notice = _message(error);
    }
    if (isClosed) return;
    emit(
      state.copyWith(
        movingProductIds: {...state.movingProductIds}..remove(product.id),
        notice: notice,
      ),
    );
  }

  void _fail(Object error) {
    if (isClosed) return;
    emit(
      state.copyWith(
        status: WishlistStatus.failure,
        errorMessage: _message(error),
      ),
    );
  }

  static String _message(Object error) =>
      error is Failure ? error.message : const UnexpectedFailure().message;

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
