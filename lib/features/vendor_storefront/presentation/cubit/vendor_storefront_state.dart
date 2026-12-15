part of 'vendor_storefront_cubit.dart';

enum VendorStorefrontStatus { loading, ready, failure }

final class VendorStorefrontState extends Equatable {
  const VendorStorefrontState({
    this.status = VendorStorefrontStatus.loading,
    this.vendor,
    this.products = const [],
    this.wishlistIds = const {},
    this.errorMessage,
    this.notice,
  });

  final VendorStorefrontStatus status;
  final Vendor? vendor;
  final List<Product> products;
  final Set<String> wishlistIds;
  final String? errorMessage;
  final String? notice;

  VendorStorefrontState copyWith({
    VendorStorefrontStatus? status,
    Vendor? vendor,
    List<Product>? products,
    Set<String>? wishlistIds,
    String? errorMessage,
    String? notice,
  }) => VendorStorefrontState(
    status: status ?? this.status,
    vendor: vendor ?? this.vendor,
    products: products ?? this.products,
    wishlistIds: wishlistIds ?? this.wishlistIds,
    errorMessage: errorMessage ?? this.errorMessage,
    notice: notice,
  );

  @override
  List<Object?> get props => [
    status,
    vendor,
    products,
    wishlistIds,
    errorMessage,
    notice,
  ];
}
