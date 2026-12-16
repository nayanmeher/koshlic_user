import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../catalog/domain/entities/product.dart';
import '../../../catalog/domain/entities/product_query.dart';
import '../../../catalog/domain/entities/vendor.dart';
import '../../../catalog/domain/repositories/product_repository.dart';
import '../../../catalog/domain/repositories/vendor_repository.dart';
import '../../../wishlist/domain/repositories/wishlist_repository.dart';

part 'vendor_storefront_state.dart';

/// A vendor's profile and catalogue.
class VendorStorefrontCubit extends Cubit<VendorStorefrontState> {
  VendorStorefrontCubit({
    required this._vendors,
    required this._products,
    required this._wishlist,
    required this.vendorId,
  }) : super(const VendorStorefrontState()) {
    _wishlistSubscription = _wishlist.watchProductIds().listen(
      (ids) => emit(state.copyWith(wishlistIds: ids.toSet())),
      onError: (_) {},
    );
  }

  /// Storefronts show the whole catalogue on one page.
  static const int maxProducts = 60;

  final VendorRepository _vendors;
  final ProductRepository _products;
  final WishlistRepository _wishlist;
  final String vendorId;
  late final StreamSubscription<List<String>> _wishlistSubscription;

  Future<void> load() async {
    emit(state.copyWith(status: VendorStorefrontStatus.loading));
    try {
      final vendor = await _vendors.getVendor(vendorId);
      final page = await _products.getProducts(
        ProductQuery(vendorId: vendorId, pageSize: maxProducts),
      );
      emit(
        state.copyWith(
          status: VendorStorefrontStatus.ready,
          vendor: vendor,
          products: page.items,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: VendorStorefrontStatus.failure,
          errorMessage: _message(error),
        ),
      );
    }
  }

  Future<void> toggleWishlist(String productId) async {
    try {
      await _wishlist.toggle(productId);
    } catch (error) {
      if (isClosed) return;
      emit(state.copyWith(notice: _message(error)));
    }
  }

  static String _message(Object error) =>
      error is Failure ? error.message : const UnexpectedFailure().message;

  @override
  Future<void> close() async {
    await _wishlistSubscription.cancel();
    return super.close();
  }
}
