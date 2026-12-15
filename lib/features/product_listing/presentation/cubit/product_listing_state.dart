part of 'product_listing_cubit.dart';

enum ProductListingStatus { loading, ready, failure }

final class ProductListingState extends Equatable {
  const ProductListingState({
    required this.title,
    required this.query,
    this.status = ProductListingStatus.loading,
    this.products = const [],
    this.totalCount = 0,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.filterOptions = FilterOptions.empty,
    this.wishlistIds = const {},
    this.errorMessage,
    this.notice,
  });

  final String title;

  /// The query behind [products]; its page is the last page loaded.
  final ProductQuery query;
  final ProductListingStatus status;
  final List<Product> products;
  final int totalCount;
  final bool hasMore;
  final bool isLoadingMore;
  final FilterOptions filterOptions;
  final Set<String> wishlistIds;
  final String? errorMessage;

  /// One-off message for a snackbar.
  final String? notice;

  ProductListingState copyWith({
    ProductQuery? query,
    ProductListingStatus? status,
    List<Product>? products,
    int? totalCount,
    bool? hasMore,
    bool? isLoadingMore,
    FilterOptions? filterOptions,
    Set<String>? wishlistIds,
    String? errorMessage,
    String? notice,
  }) => ProductListingState(
    title: title,
    query: query ?? this.query,
    status: status ?? this.status,
    products: products ?? this.products,
    totalCount: totalCount ?? this.totalCount,
    hasMore: hasMore ?? this.hasMore,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    filterOptions: filterOptions ?? this.filterOptions,
    wishlistIds: wishlistIds ?? this.wishlistIds,
    errorMessage: errorMessage ?? this.errorMessage,
    notice: notice,
  );

  @override
  List<Object?> get props => [
    title,
    query,
    status,
    products,
    totalCount,
    hasMore,
    isLoadingMore,
    filterOptions,
    wishlistIds,
    errorMessage,
    notice,
  ];
}
