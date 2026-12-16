/// A row of `cart_items`, with the product its variant belongs to.
extension type CartRowModel(Map<String, dynamic> json) {
  String get variantId => json['variant_id'] as String;

  int get quantity => json['quantity'] as int;

  /// Null when the product is no longer on sale: customers can't read its
  /// variants then.
  String? get productId =>
      (json['product_variants'] as Map<String, dynamic>?)?['product_id']
          as String?;
}
