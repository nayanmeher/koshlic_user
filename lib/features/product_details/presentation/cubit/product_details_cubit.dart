import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../cart/domain/repositories/cart_repository.dart';
import '../../../catalog/domain/entities/product.dart';
import '../../../catalog/domain/entities/product_variant.dart';
import '../../../catalog/domain/entities/vendor.dart';
import '../../../catalog/domain/repositories/product_repository.dart';
import '../../../catalog/domain/repositories/vendor_repository.dart';
import '../../../wishlist/domain/repositories/wishlist_repository.dart';

part 'product_details_state.dart';

/// One product: variant choice, wishlist and add to bag.
class ProductDetailsCubit extends Cubit<ProductDetailsState> {
  ProductDetailsCubit({
    required this._products,
    required this._vendors,
    required this._cart,
    required this._wishlist,
    required this.productId,
  }) : super(const ProductDetailsState()) {
    _wishlistSubscription = _wishlist.watchProductIds().listen(
      (ids) => emit(state.copyWith(isWishlisted: ids.contains(productId))),
      onError: (_) {},
    );
  }

  final ProductRepository _products;
  final VendorRepository _vendors;
  final CartRepository _cart;
  final WishlistRepository _wishlist;
  final String productId;
  late final StreamSubscription<List<String>> _wishlistSubscription;

  Future<void> load() async {
    emit(state.copyWith(status: ProductDetailsStatus.loading));
    try {
      final product = await _products.getProduct(productId);
      Vendor? vendor;
      try {
        vendor = await _vendors.getVendor(product.vendorId);
      } catch (_) {
        // The weaver card is optional; the product can still be bought.
      }
      final single = !product.hasSizes ? null : _onlySize(product);
      emit(
        state.copyWith(
          status: ProductDetailsStatus.ready,
          product: product,
          vendor: vendor,
          selectedColour: product.defaultVariant.colour,
          selectedSize: () => single,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: ProductDetailsStatus.failure,
          errorMessage: _message(error),
        ),
      );
    }
  }

  void selectColour(String colour) {
    if (colour == state.selectedColour) return;
    final size = state.selectedSize;
    final keepSize =
        size != null &&
        (state.product?.variantFor(colour: colour, size: size)?.isInStock ??
            false);
    emit(
      state.copyWith(
        selectedColour: colour,
        selectedSize: () => keepSize ? size : null,
      ),
    );
  }

  void selectSize(String size) {
    if (!state.isSizeAvailable(size)) return;
    emit(state.copyWith(selectedSize: () => size));
  }

  Future<void> toggleWishlist() async {
    try {
      final saved = await _wishlist.toggle(productId);
      _notify(saved ? 'Saved to your wishlist' : 'Removed from wishlist');
    } catch (error) {
      _notify(_message(error));
    }
  }

  Future<void> addToBag() async {
    final product = state.product;
    if (product == null || state.isAddingToBag) return;
    final variant = state.selectedVariant;
    if (variant == null) {
      _notify('Please select a size');
      return;
    }
    if (!variant.isInStock) {
      _notify('This colour is sold out');
      return;
    }
    emit(state.copyWith(isAddingToBag: true));
    try {
      await _cart.add(product, variant);
      if (isClosed) return;
      emit(
        state.copyWith(
          isAddingToBag: false,
          addedToBagCount: state.addedToBagCount + 1,
        ),
      );
    } catch (error) {
      if (isClosed) return;
      emit(state.copyWith(isAddingToBag: false, notice: _message(error)));
    }
  }

  /// Shows [message] once, even if the same message was the last one.
  void _notify(String message) {
    if (isClosed) return;
    emit(state.copyWith());
    emit(state.copyWith(notice: message));
  }

  /// Picks the size automatically when only one is in stock.
  static String? _onlySize(Product product) {
    final colour = product.defaultVariant.colour;
    final available = [
      for (final v in product.variants)
        if (v.colour == colour && v.isInStock) ?v.size,
    ];
    return available.length == 1 ? available.single : null;
  }

  static String _message(Object error) =>
      error is Failure ? error.message : const UnexpectedFailure().message;

  @override
  Future<void> close() async {
    await _wishlistSubscription.cancel();
    return super.close();
  }
}
