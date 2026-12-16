/// Rows as the Supabase REST API returns them.
library;

Map<String, dynamic> productRow({
  String id = 'p-1',
  String slug = 'maroon-bandha-cotton-saree',
  String name = 'Maroon Bandha Cotton Saree',
  String? fabric = 'Cotton',
  num basePrice = 4250.00,
  num? mrp = 4900,
  String vendorId = 'v-1',
  String vendorName = 'Bargarh Handloom Collective',
  List<String> colours = const ['Black', 'Maroon'],
  List<Map<String, dynamic>> images = const [],
}) => {
  'id': id,
  'slug': slug,
  'vendor_id': vendorId,
  'vendor_name': vendorName,
  'category_id': 'c-2',
  'category_path': ['c-2', 'c-1'],
  'name': name,
  'description': 'A classic saree.',
  'fabric': fabric,
  'weave': 'Bandha (ikat)',
  'origin': 'Bargarh, Odisha',
  'base_price': basePrice,
  'mrp': mrp,
  'care_instructions': ['Dry in shade.'],
  'popularity': 98,
  'listed_at': '2026-12-13T00:00:00+00:00',
  'variants': [
    {
      'id': '$id-maroon',
      'sku': 'SBP-$id-MAROON',
      'colour': 'Maroon',
      'size': null,
      'price': basePrice,
      'stock': 6,
    },
    {
      'id': '$id-black',
      'sku': 'SBP-$id-BLACK',
      'colour': 'Black',
      'size': null,
      'price': basePrice,
      'stock': 3,
    },
  ],
  'colours': colours,
  'images': images,
  'edit_ids': ['e-1'],
  'search_text': 'maroon bandha cotton saree',
};

Map<String, dynamic> vendorRow({int? weavingSince = 1962}) => {
  'id': 'v-1',
  'name': 'Bargarh Handloom Collective',
  'slug': 'bargarh-handloom-collective',
  'tagline': null,
  'description': 'Forty weaving families.',
  'logo_url': null,
  'banner_url': 'https://example.test/banner.webp',
  'city': 'Bargarh',
  'state': 'Odisha',
  'rating': 5,
  'review_count': 412,
  'weaving_since': weavingSince,
  'is_featured': true,
  'status': 'approved',
};

Map<String, dynamic> categoryRow({
  String id = 'c-1',
  String? parentId,
  String name = 'Home & Living',
}) => {
  'id': id,
  'parent_id': parentId,
  'name': name,
  'slug': 'home-living',
  'description': null,
  'image_url': null,
  'sort_order': 6,
  'is_active': true,
};

Map<String, dynamic> bannerRow() => {
  'id': 'b-1',
  'slug': 'festive',
  'eyebrow': 'Festive edit',
  'title': 'Woven for the festive season',
  'subtitle': null,
  'cta_label': 'Shop the edit',
  'image_url': null,
  'target_type': 'edit',
  'target_id': 'e-1',
  'sort_order': 1,
};

Map<String, dynamic> editRow() => {
  'id': 'e-1',
  'slug': 'festive',
  'title': 'The Festive Edit',
  'description': 'Rich silks',
  'image_url': null,
  'sort_order': 1,
};
