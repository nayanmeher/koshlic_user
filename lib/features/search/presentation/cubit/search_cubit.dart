import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../catalog/domain/entities/product.dart';
import '../../../catalog/domain/entities/product_query.dart';
import '../../../catalog/domain/repositories/product_repository.dart';
import '../../../wishlist/domain/repositories/wishlist_repository.dart';
import '../../domain/repositories/search_history_repository.dart';

part 'search_state.dart';

/// Search field, suggestions, recent searches and results.
class SearchCubit extends Cubit<SearchState> {
  SearchCubit({
    required this._products,
    required this._history,
    required this._wishlist,
  }) : super(const SearchState()) {
    _wishlistSubscription = _wishlist.watchProductIds().listen(
      (ids) => emit(state.copyWith(wishlistIds: ids.toSet())),
      onError: (_) {},
    );
  }

  /// Shown before the customer types anything.
  static const List<String> popularSearches = [
    'Pasapalli',
    'Bomkai',
    'Silk sarees',
    'Kurtis',
    'Dupattas',
  ];

  /// Results shown for one search. Server-side search with paging
  /// arrives in T-041.
  static const int maxResults = 40;

  final ProductRepository _products;
  final SearchHistoryRepository _history;
  final WishlistRepository _wishlist;
  late final StreamSubscription<List<String>> _wishlistSubscription;

  /// Bumped on every keystroke and search, so stale responses are dropped.
  int _generation = 0;

  Future<void> loadRecentSearches() async {
    try {
      final recent = await _history.getRecentSearches();
      emit(state.copyWith(recentSearches: recent));
    } catch (_) {
      // Recent searches are a convenience; search still works without them.
    }
  }

  Future<void> textChanged(String text) async {
    final generation = ++_generation;
    if (text.trim().isEmpty) {
      emit(
        state.copyWith(status: SearchStatus.idle, text: text, suggestions: []),
      );
      return;
    }
    emit(state.copyWith(status: SearchStatus.suggesting, text: text));
    try {
      final suggestions = await _products.getSearchSuggestions(text);
      if (generation != _generation) return;
      emit(state.copyWith(suggestions: suggestions));
    } catch (_) {
      if (generation != _generation) return;
      emit(state.copyWith(suggestions: []));
    }
  }

  /// Runs a search for [term], or for the field's text.
  Future<void> submit([String? term]) async {
    final query = (term ?? state.text).trim();
    if (query.isEmpty) return;
    final generation = ++_generation;
    emit(
      state.copyWith(
        status: SearchStatus.searching,
        text: query,
        submittedText: query,
      ),
    );
    try {
      final page = await _products.getProducts(
        ProductQuery(searchText: query, pageSize: maxResults),
      );
      if (generation != _generation) return;
      emit(
        state.copyWith(
          status: SearchStatus.results,
          results: page.items,
          totalCount: page.totalCount,
        ),
      );
    } catch (error) {
      if (generation != _generation) return;
      emit(
        state.copyWith(
          status: SearchStatus.failure,
          errorMessage: error is Failure
              ? error.message
              : const UnexpectedFailure().message,
        ),
      );
      return;
    }
    try {
      final recent = await _history.addRecentSearch(query);
      emit(state.copyWith(recentSearches: recent));
    } catch (_) {
      // Not saving the term must not hide the results.
    }
  }

  Future<void> clearRecentSearches() async {
    try {
      await _history.clearRecentSearches();
      emit(state.copyWith(recentSearches: []));
    } catch (_) {}
  }

  Future<void> toggleWishlist(String productId) async {
    try {
      await _wishlist.toggle(productId);
    } catch (_) {}
  }

  @override
  Future<void> close() async {
    await _wishlistSubscription.cancel();
    return super.close();
  }
}
