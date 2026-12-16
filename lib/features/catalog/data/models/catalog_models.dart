import '../../domain/entities/category.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/product_media.dart';
import '../../domain/entities/product_variant.dart';
import '../../domain/entities/promo_banner.dart';
import '../../domain/entities/seasonal_edit.dart';
import '../../domain/entities/vendor.dart';

typedef JsonMap = Map<String, dynamic>;

/// A row of `categories`.
extension type CategoryModel(JsonMap json) {
  Category toEntity() => Category(
    id: json['id'] as String,
    parentId: json['parent_id'] as String?,
    name: json['name'] as String,
    slug: json['slug'] as String,
    description: json['description'] as String?,
    imagePlaceholderLabel: 'category_${_fileName(json['slug'])}.jpg',
    imageUrl: json['image_url'] as String?,
    sortOrder: json['sort_order'] as int,
  );
}

/// A row of `vendors`.
extension type VendorModel(JsonMap json) {
  Vendor toEntity() => Vendor(
    id: json['id'] as String,
    name: json['name'] as String,
    slug: json['slug'] as String,
    tagline: _text(json['tagline']),
    story: _text(json['description']),
    city: _text(json['city']),
    state: _text(json['state']),
    rating: (json['rating'] as num).toDouble(),
    reviewCount: json['review_count'] as int,
    weavingSince: json['weaving_since'] as int?,
    logoPlaceholderLabel: 'vendor_${_fileName(json['slug'])}_logo.png',
    bannerPlaceholderLabel: 'vendor_${_fileName(json['slug'])}_banner.jpg',
    logoUrl: json['logo_url'] as String?,
    bannerUrl: json['banner_url'] as String?,
    isFeatured: json['is_featured'] as bool,
  );
}

/// A row of the `catalog_products` view.
extension type ProductModel(JsonMap json) {
  /// [imageUrl] turns a path in the product image bucket into a URL.
  Product toEntity({required String Function(String path) imageUrl}) {
    final name = json['name'] as String;
    final placeholder = 'product_${_fileName(json['slug'])}.jpg';
    final media = [
      for (final image in _maps(json['images']))
        ProductMedia(
          placeholderLabel: placeholder,
          url: imageUrl(image['path'] as String),
          altText: image['alt'] as String? ?? name,
        ),
    ];
    return Product(
      id: json['id'] as String,
      vendorId: json['vendor_id'] as String,
      vendorName: json['vendor_name'] as String,
      categoryId: _text(json['category_id']),
      name: name,
      description: _text(json['description']),
      fabric: _text(json['fabric']),
      weave: _text(json['weave']),
      origin: _text(json['origin']),
      pricePaise: paise(json['base_price'])!,
      mrpPaise: paise(json['mrp']),
      variants: [
        for (final variant in _maps(json['variants']))
          ProductVariant(
            id: variant['id'] as String,
            sku: variant['sku'] as String,
            colour: variant['colour'] as String?,
            size: variant['size'] as String?,
            pricePaise: paise(variant['price'])!,
            stock: variant['stock'] as int,
          ),
      ],
      // Screens always show at least one picture; until photos are uploaded
      // it is the branded placeholder.
      media: media.isEmpty
          ? [ProductMedia(placeholderLabel: placeholder, altText: name)]
          : media,
      careInstructions: (json['care_instructions'] as List).cast<String>(),
      editIds: (json['edit_ids'] as List).cast<String>(),
      listedAt: DateTime.parse(json['listed_at'] as String),
      popularity: json['popularity'] as int,
    );
  }
}

/// A row of `promo_banners`.
extension type PromoBannerModel(JsonMap json) {
  PromoBanner toEntity() => PromoBanner(
    id: json['id'] as String,
    eyebrow: _text(json['eyebrow']),
    title: json['title'] as String,
    subtitle: _text(json['subtitle']),
    ctaLabel: json['cta_label'] as String,
    imagePlaceholderLabel: 'banner_${_fileName(json['slug'])}.jpg',
    imageUrl: json['image_url'] as String?,
    targetType: BannerTargetType.values.byName(json['target_type'] as String),
    targetId: json['target_id'] as String,
  );
}

/// A row of `seasonal_edits`.
extension type SeasonalEditModel(JsonMap json) {
  SeasonalEdit toEntity() => SeasonalEdit(
    id: json['id'] as String,
    title: json['title'] as String,
    description: _text(json['description']),
    imagePlaceholderLabel: 'edit_${_fileName(json['slug'])}.jpg',
    imageUrl: json['image_url'] as String?,
  );
}

/// The database stores rupees; the app works in paise.
int? paise(Object? rupees) =>
    rupees == null ? null : ((rupees as num) * 100).round();

String _text(Object? value) => value as String? ?? '';

String _fileName(Object? slug) => (slug as String).replaceAll('-', '_');

Iterable<JsonMap> _maps(Object? value) => (value as List).cast<JsonMap>();
