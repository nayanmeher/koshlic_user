part of 'wishlist_cubit.dart';

enum WishlistStatus { loading, ready, failure }

final class WishlistState extends Equatable {
  const WishlistState({
    this.status = WishlistStatus.loading,
    this.products = const [],
    this.movingProductIds = const {},
    this.errorMessage,
    this.notice,
  });

  final WishlistStatus status;

  /// Saved products, most recently saved first.
  final List<Product> products;

  /// Products being moved to the bag right now.
  final Set<String> movingProductIds;
  final String? errorMessage;
  final String? notice;

  WishlistState copyWith({
    WishlistStatus? status,
    List<Product>? products,
    Set<String>? movingProductIds,
    String? errorMessage,
    String? notice,
  }) => WishlistState(
    status: status ?? this.status,
    products: products ?? this.products,
    movingProductIds: movingProductIds ?? this.movingProductIds,
    errorMessage: errorMessage ?? this.errorMessage,
    notice: notice,
  );

  @override
  List<Object?> get props => [
    status,
    products,
    movingProductIds,
    errorMessage,
    notice,
  ];
}
