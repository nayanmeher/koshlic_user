import 'package:equatable/equatable.dart';

/// Order of a product list.
enum ProductSort {
  featured('Featured'),
  newest('Newest first'),
  priceLowToHigh('Price: low to high'),
  priceHighToLow('Price: high to low');

  const ProductSort(this.label);

  final String label;
}

/// Narrows a product list. Empty sets and null bounds mean "any".
class ProductFilter extends Equatable {
  const ProductFilter({
    this.minPricePaise,
    this.maxPricePaise,
    this.fabrics = const {},
    this.colours = const {},
    this.vendorIds = const {},
  });

  final int? minPricePaise;
  final int? maxPricePaise;
  final Set<String> fabrics;
  final Set<String> colours;
  final Set<String> vendorIds;

  bool get hasPriceRange => minPricePaise != null || maxPricePaise != null;

  /// Number of filter groups in use, shown on the Filter button.
  int get activeCount =>
      (hasPriceRange ? 1 : 0) +
      (fabrics.isEmpty ? 0 : 1) +
      (colours.isEmpty ? 0 : 1) +
      (vendorIds.isEmpty ? 0 : 1);

  bool get isEmpty => activeCount == 0;

  @override
  List<Object?> get props => [
    minPricePaise,
    maxPricePaise,
    fabrics,
    colours,
    vendorIds,
  ];
}

/// Which products to list. Scope fields (category, vendor, edit, search)
/// come from where the customer started; [filter] and [sort] they change.
class ProductQuery extends Equatable {
  const ProductQuery({
    this.categoryId,
    this.vendorId,
    this.editId,
    this.searchText,
    this.filter = const ProductFilter(),
    this.sort = ProductSort.featured,
    this.page = 0,
    this.pageSize = 12,
  });

  final String? categoryId;
  final String? vendorId;
  final String? editId;
  final String? searchText;
  final ProductFilter filter;
  final ProductSort sort;

  /// Zero-based page number.
  final int page;
  final int pageSize;

  ProductQuery copyWith({
    ProductFilter? filter,
    ProductSort? sort,
    int? page,
  }) => ProductQuery(
    categoryId: categoryId,
    vendorId: vendorId,
    editId: editId,
    searchText: searchText,
    filter: filter ?? this.filter,
    sort: sort ?? this.sort,
    page: page ?? this.page,
    pageSize: pageSize,
  );

  @override
  List<Object?> get props => [
    categoryId,
    vendorId,
    editId,
    searchText,
    filter,
    sort,
    page,
    pageSize,
  ];
}
