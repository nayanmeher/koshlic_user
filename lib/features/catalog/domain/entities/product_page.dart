import 'package:equatable/equatable.dart';

import 'product.dart';

/// One page of a product list.
class ProductPage extends Equatable {
  const ProductPage({
    required this.items,
    required this.page,
    required this.totalCount,
    required this.hasMore,
  });

  final List<Product> items;
  final int page;

  /// Products matching the query across all pages.
  final int totalCount;
  final bool hasMore;

  @override
  List<Object?> get props => [items, page, totalCount, hasMore];
}
