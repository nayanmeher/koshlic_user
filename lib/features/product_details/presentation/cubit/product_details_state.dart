part of 'product_details_cubit.dart';

enum ProductDetailsStatus { loading, ready, failure }

final class ProductDetailsState extends Equatable {
  const ProductDetailsState({
    this.status = ProductDetailsStatus.loading,
    this.product,
    this.vendor,
    this.selectedColour,
    this.selectedSize,
    this.isWishlisted = false,
    this.isAddingToBag = false,
    this.addedToBagCount = 0,
    this.errorMessage,
    this.notice,
  });

  final ProductDetailsStatus status;
  final Product? product;

  /// Null if the vendor profile could not be loaded; the page still works.
  final Vendor? vendor;
  final String? selectedColour;

  /// Null until the customer picks a size, for products sold in sizes.
  final String? selectedSize;
  final bool isWishlisted;
  final bool isAddingToBag;

  /// Goes up each time an item is added, so the screen can confirm it.
  final int addedToBagCount;
  final String? errorMessage;

  /// One-off message for a snackbar.
  final String? notice;

  /// The variant for the current choices; null while a size is needed.
  ProductVariant? get selectedVariant {
    final product = this.product;
    if (product == null) return null;
    if (product.hasSizes && selectedSize == null) return null;
    return product.variantFor(colour: selectedColour, size: selectedSize);
  }

  /// Whether [size] is in stock in the selected colour.
  bool isSizeAvailable(String size) =>
      product?.variantFor(colour: selectedColour, size: size)?.isInStock ??
      false;

  ProductDetailsState copyWith({
    ProductDetailsStatus? status,
    Product? product,
    Vendor? vendor,
    String? selectedColour,
    String? Function()? selectedSize,
    bool? isWishlisted,
    bool? isAddingToBag,
    int? addedToBagCount,
    String? errorMessage,
    String? notice,
  }) => ProductDetailsState(
    status: status ?? this.status,
    product: product ?? this.product,
    vendor: vendor ?? this.vendor,
    selectedColour: selectedColour ?? this.selectedColour,
    selectedSize: selectedSize == null ? this.selectedSize : selectedSize(),
    isWishlisted: isWishlisted ?? this.isWishlisted,
    isAddingToBag: isAddingToBag ?? this.isAddingToBag,
    addedToBagCount: addedToBagCount ?? this.addedToBagCount,
    errorMessage: errorMessage ?? this.errorMessage,
    notice: notice,
  );

  @override
  List<Object?> get props => [
    status,
    product,
    vendor,
    selectedColour,
    selectedSize,
    isWishlisted,
    isAddingToBag,
    addedToBagCount,
    errorMessage,
    notice,
  ];
}
