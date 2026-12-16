import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../catalog/domain/entities/category.dart';
import '../../../catalog/domain/entities/product.dart';
import '../../../catalog/domain/entities/promo_banner.dart';
import '../../../catalog/domain/entities/seasonal_edit.dart';
import '../../../catalog/domain/entities/vendor.dart';
import '../../../catalog/domain/repositories/category_repository.dart';
import '../../../catalog/domain/repositories/product_repository.dart';
import '../../../catalog/domain/repositories/promotion_repository.dart';
import '../../../catalog/domain/repositories/vendor_repository.dart';
import '../../../wishlist/domain/repositories/wishlist_repository.dart';

part 'home_state.dart';

/// Loads every home section at once, and follows the wishlist so hearts
/// stay in step with other screens.
class HomeCubit extends Cubit<HomeState> {
  HomeCubit({
    required this._products,
    required this._categories,
    required this._vendors,
    required this._promotions,
    required this._wishlist,
  }) : super(const HomeState()) {
    _wishlistSubscription = _wishlist.watchProductIds().listen(
      (ids) => emit(state.copyWith(wishlistIds: ids.toSet())),
      onError: (_) {},
    );
  }

  final ProductRepository _products;
  final CategoryRepository _categories;
  final VendorRepository _vendors;
  final PromotionRepository _promotions;
  final WishlistRepository _wishlist;
  late final StreamSubscription<List<String>> _wishlistSubscription;

  Future<void> load() async {
    emit(state.copyWith(status: HomeStatus.loading));
    try {
      // Fetched in parallel; the first error fails the whole screen.
      final results = await Future.wait<Object>([
        _promotions.getBanners(),
        _categories.getCategories(),
        _products.getNewArrivals(),
        _vendors.getVendors(featuredOnly: true),
        _promotions.getSeasonalEdits(),
      ]);
      emit(
        state.copyWith(
          status: HomeStatus.ready,
          banners: results[0] as List<PromoBanner>,
          categories: (results[1] as List<Category>)
              .where((c) => c.isTopLevel)
              .toList(),
          newArrivals: results[2] as List<Product>,
          featuredVendors: results[3] as List<Vendor>,
          edits: results[4] as List<SeasonalEdit>,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: HomeStatus.failure,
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

  static String _message(Object? error) =>
      error is Failure ? error.message : const UnexpectedFailure().message;

  @override
  Future<void> close() async {
    await _wishlistSubscription.cancel();
    return super.close();
  }
}
