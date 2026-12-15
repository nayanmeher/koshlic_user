import 'package:equatable/equatable.dart';

/// A buyable version of a product: one colour and, for stitched garments,
/// one size. Prices are in paise.
class ProductVariant extends Equatable {
  const ProductVariant({
    required this.id,
    required this.sku,
    required this.pricePaise,
    required this.stock,
    this.colour,
    this.size,
  });

  final String id;
  final String sku;
  final String? colour;
  final String? size;
  final int pricePaise;
  final int stock;

  bool get isInStock => stock > 0;

  /// "Maroon · M", "Maroon" or "Standard" when the product has one version.
  String get label {
    final parts = [?colour, ?size];
    return parts.isEmpty ? 'Standard' : parts.join(' · ');
  }

  @override
  List<Object?> get props => [id, sku, colour, size, pricePaise, stock];
}
