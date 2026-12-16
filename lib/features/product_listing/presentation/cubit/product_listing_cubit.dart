import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../catalog/domain/entities/filter_options.dart';
import '../../../catalog/domain/entities/product.dart';
import '../../../catalog/domain/entities/product_query.dart';
import '../../../catalog/domain/repositories/product_repository.dart';
import '../../../wishlist/domain/repositories/wishlist_repository.dart';

part 'product_listing_state.dart';

/// A paged product grid with sort and filters, scoped to a category,
/// vendor, edit or search.
class ProductListingCubit extends Cubit<ProductListingState> {
  ProductListingCubit({
    required this._products,
    required this._wishlist,
    required String title,
    required ProductQuery query,
  }) : super(ProductListingState(title: title, query: query)) {
    _wishlistSubscription = _wishlist.watchProductIds().listen(
      (ids) => emit(state.copyWith(wishlistIds: ids.toSet())),
      onError: (_) {},
    );
  }

  final ProductRepository _products;
  final WishlistRepository _wishlist;
  late final StreamSubscription<List<String>> _wishlistSubscription;

  /// Bumped on every new first-page load, so a slow older response cannot
  /// overwrite a newer one.
  int _generation = 0;

  /// Loads the first page and the filter choices.
  Future<void> load() async {
    final query = state.query.copyWith(page: 0);
    final generation = ++_generation;
    emit(
      state.copyWith(
        status: ProductListingStatus.loading,
        query: query,
        isLoadingMore: false,
      ),
    );
    try {
      final options = state.filterOptions == FilterOptions.empty
          ? await _products.getFilterOptions(query)
          : state.filterOptions;
      final page = await _products.getProducts(query);
      if (generation != _generation) return;
      emit(
        state.copyWith(
          status: ProductListingStatus.ready,
          products: page.items,
          totalCount: page.totalCount,
          hasMore: page.hasMore,
          filterOptions: options,
        ),
      );
    } catch (error) {
      if (generation != _generation) return;
      emit(
        state.copyWith(
          status: ProductListingStatus.failure,
          errorMessage: _message(error),
        ),
      );
    }
  }

  /// Appends the next page. Does nothing while a page is loading or when
  /// every product is shown.
  Future<void> loadMore() async {
    if (state.status != ProductListingStatus.ready) return;
    if (!state.hasMore || state.isLoadingMore) return;
    final generation = _generation;
    final query = state.query.copyWith(page: state.query.page + 1);
    emit(state.copyWith(isLoadingMore: true));
    try {
      final page = await _products.getProducts(query);
      if (generation != _generation) return;
      emit(
        state.copyWith(
          query: query,
          products: [...state.products, ...page.items],
          totalCount: page.totalCount,
          hasMore: page.hasMore,
          isLoadingMore: false,
        ),
      );
    } catch (error) {
      if (generation != _generation) return;
      emit(state.copyWith(isLoadingMore: false, notice: _message(error)));
    }
  }

  Future<void> changeSort(ProductSort sort) async {
    if (sort == state.query.sort) return;
    emit(state.copyWith(query: state.query.copyWith(sort: sort)));
    await load();
  }

  Future<void> applyFilter(ProductFilter filter) async {
    if (filter == state.query.filter) return;
    emit(state.copyWith(query: state.query.copyWith(filter: filter)));
    await load();
  }

  Future<void> clearFilters() => applyFilter(const ProductFilter());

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
