part of 'home_cubit.dart';

enum HomeStatus { loading, ready, failure }

final class HomeState extends Equatable {
  const HomeState({
    this.status = HomeStatus.loading,
    this.banners = const [],
    this.categories = const [],
    this.newArrivals = const [],
    this.featuredVendors = const [],
    this.edits = const [],
    this.wishlistIds = const {},
    this.errorMessage,
    this.notice,
  });

  final HomeStatus status;
  final List<PromoBanner> banners;

  /// Top-level categories for the strip.
  final List<Category> categories;
  final List<Product> newArrivals;
  final List<Vendor> featuredVendors;
  final List<SeasonalEdit> edits;
  final Set<String> wishlistIds;

  /// Why the home sections could not load.
  final String? errorMessage;

  /// One-off message for a snackbar, such as a failed wishlist change.
  final String? notice;

  HomeState copyWith({
    HomeStatus? status,
    List<PromoBanner>? banners,
    List<Category>? categories,
    List<Product>? newArrivals,
    List<Vendor>? featuredVendors,
    List<SeasonalEdit>? edits,
    Set<String>? wishlistIds,
    String? errorMessage,
    String? notice,
  }) => HomeState(
    status: status ?? this.status,
    banners: banners ?? this.banners,
    categories: categories ?? this.categories,
    newArrivals: newArrivals ?? this.newArrivals,
    featuredVendors: featuredVendors ?? this.featuredVendors,
    edits: edits ?? this.edits,
    wishlistIds: wishlistIds ?? this.wishlistIds,
    errorMessage: errorMessage ?? this.errorMessage,
    notice: notice,
  );

  @override
  List<Object?> get props => [
    status,
    banners,
    categories,
    newArrivals,
    featuredVendors,
    edits,
    wishlistIds,
    errorMessage,
    notice,
  ];
}
