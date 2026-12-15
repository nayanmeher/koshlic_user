import 'package:equatable/equatable.dart';

import 'product_media.dart';
import 'product_variant.dart';

/// A handwoven item listed by a vendor. Prices are in paise.
class Product extends Equatable {
  const Product({
    required this.id,
    required this.vendorId,
    required this.vendorName,
    required this.categoryId,
    required this.name,
    required this.description,
    required this.fabric,
    required this.weave,
    required this.origin,
    required this.pricePaise,
    required this.variants,
    required this.media,
    required this.listedAt,
    this.mrpPaise,
    this.careInstructions = const [],
    this.editIds = const [],
    this.popularity = 0,
  });

  final String id;
  final String vendorId;

  /// Copied onto the product so lists need not look up every vendor.
  final String vendorName;
  final String categoryId;
  final String name;
  final String description;
  final String fabric;
  final String weave;
  final String origin;

  /// Lowest selling price across variants, shown on cards.
  final int pricePaise;

  /// Maximum retail price before discount, if the product is on offer.
  final int? mrpPaise;
  final List<ProductVariant> variants;
  final List<ProductMedia> media;
  final List<String> careInstructions;

  /// Seasonal edits this product belongs to.
  final List<String> editIds;
  final DateTime listedAt;

  /// Relative order for the "Featured" sort; higher shows first.
  final int popularity;

  bool get isInStock => variants.any((v) => v.isInStock);

  bool get isOnOffer => mrpPaise != null && mrpPaise! > pricePaise;

  /// Colours in the order they are listed, without repeats.
  List<String> get colours => {for (final v in variants) ?v.colour}.toList();

  /// Sizes in the order they are listed, without repeats.
  List<String> get sizes => {for (final v in variants) ?v.size}.toList();

  bool get hasSizes => sizes.isNotEmpty;

  /// The first variant in stock, or the first variant if all are sold out.
  ProductVariant get defaultVariant =>
      variants.firstWhere((v) => v.isInStock, orElse: () => variants.first);

  /// The variant matching [colour] and [size]; null when none does.
  ProductVariant? variantFor({String? colour, String? size}) {
    for (final variant in variants) {
      if (variant.colour == colour && variant.size == size) return variant;
    }
    return null;
  }

  ProductMedia get coverImage => media.first;

  @override
  List<Object?> get props => [
    id,
    vendorId,
    vendorName,
    categoryId,
    name,
    description,
    fabric,
    weave,
    origin,
    pricePaise,
    mrpPaise,
    variants,
    media,
    careInstructions,
    editIds,
    listedAt,
    popularity,
  ];
}
