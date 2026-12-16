import '../../domain/entities/category.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/product_media.dart';
import '../../domain/entities/product_variant.dart';
import '../../domain/entities/promo_banner.dart';
import '../../domain/entities/seasonal_edit.dart';
import '../../domain/entities/vendor.dart';

/// Local sample catalogue for tests and for builds without Supabase keys.
/// `supabase/seed.sql` puts the same catalogue in the dev project. Vendors
/// and products are illustrative, not real listings.
abstract final class CatalogSampleData {
  // Vendors.
  static const bargarhCollective = 'v-bargarh-collective';
  static const sonepurLooms = 'v-sonepur-looms';
  static const barpaliIkat = 'v-barpali-ikat';
  static const nuapatnaStudio = 'v-nuapatna-studio';
  static const koshalKala = 'v-koshal-kala';

  // Top-level categories.
  static const sarees = 'c-sarees';
  static const dressMaterials = 'c-dress-materials';
  static const kurtis = 'c-kurtis';
  static const dupattas = 'c-dupattas';
  static const menswear = 'c-menswear';
  static const homeLiving = 'c-home-living';

  // Sub-categories.
  static const cottonSarees = 'c-cotton-sarees';
  static const silkSarees = 'c-silk-sarees';
  static const bomkaiSarees = 'c-bomkai-sarees';
  static const pasapalliSarees = 'c-pasapalli-sarees';
  static const menKurtas = 'c-men-kurtas';
  static const menShirts = 'c-men-shirts';
  static const stoles = 'c-stoles';
  static const cushionCovers = 'c-cushion-covers';
  static const bedLinen = 'c-bed-linen';

  // Seasonal edits.
  static const festiveEdit = 'e-festive';
  static const weddingEdit = 'e-wedding';
  static const everydayEdit = 'e-everyday';

  static const List<Vendor> vendors = [
    Vendor(
      id: bargarhCollective,
      name: 'Bargarh Handloom Collective',
      slug: 'bargarh-handloom-collective',
      tagline: 'Cotton bandha from forty family looms',
      story:
          'A cooperative of forty weaving families from villages around '
          'Bargarh. Each saree is tie-dyed thread by thread before it reaches '
          'the loom, so the motif appears on both sides of the fabric.',
      city: 'Bargarh',
      state: 'Odisha',
      rating: 4.8,
      reviewCount: 412,
      weavingSince: 1962,
      logoPlaceholderLabel: 'vendor_bargarh_logo.png',
      bannerPlaceholderLabel: 'vendor_bargarh_banner.jpg',
      isFeatured: true,
    ),
    Vendor(
      id: sonepurLooms,
      name: 'Sonepur Silk Looms',
      slug: 'sonepur-silk-looms',
      tagline: 'Temple-border silks from Subarnapur',
      story:
          'Third-generation silk weavers known for kumbha temple borders and '
          'Bomkai pallus. A single silk saree takes two weavers up to three '
          'weeks on a pit loom.',
      city: 'Sonepur',
      state: 'Odisha',
      rating: 4.9,
      reviewCount: 268,
      weavingSince: 1948,
      logoPlaceholderLabel: 'vendor_sonepur_logo.png',
      bannerPlaceholderLabel: 'vendor_sonepur_banner.jpg',
      isFeatured: true,
    ),
    Vendor(
      id: barpaliIkat,
      name: 'Barpali Ikat House',
      slug: 'barpali-ikat-house',
      tagline: 'Pasapalli checks and fine cotton ikat',
      story:
          'A small studio of master weavers keeping the Pasapalli chessboard '
          'pattern alive, alongside lighter cottons for everyday wear.',
      city: 'Barpali',
      state: 'Odisha',
      rating: 4.7,
      reviewCount: 189,
      weavingSince: 1975,
      logoPlaceholderLabel: 'vendor_barpali_logo.png',
      bannerPlaceholderLabel: 'vendor_barpali_banner.jpg',
      isFeatured: true,
    ),
    Vendor(
      id: nuapatnaStudio,
      name: 'Nuapatna Weaves Studio',
      slug: 'nuapatna-weaves-studio',
      tagline: 'Khandua silk and soft ikat dupattas',
      story:
          'Weavers from Nuapatna in Cuttack district, working in Khandua silk '
          'with verses and motifs drawn from Odisha\'s temple traditions.',
      city: 'Nuapatna',
      state: 'Odisha',
      rating: 4.6,
      reviewCount: 97,
      weavingSince: 1984,
      logoPlaceholderLabel: 'vendor_nuapatna_logo.png',
      bannerPlaceholderLabel: 'vendor_nuapatna_banner.jpg',
    ),
    Vendor(
      id: koshalKala,
      name: 'Koshal Kala Studio',
      slug: 'koshal-kala-studio',
      tagline: 'Modern cuts in handwoven Sambalpuri cotton',
      story:
          'A Sambalpur design studio that tailors handloom yardage from local '
          'weavers into kurtis, shirts and home linen for everyday use.',
      city: 'Sambalpur',
      state: 'Odisha',
      rating: 4.5,
      reviewCount: 156,
      weavingSince: 2016,
      logoPlaceholderLabel: 'vendor_koshal_kala_logo.png',
      bannerPlaceholderLabel: 'vendor_koshal_kala_banner.jpg',
      isFeatured: true,
    ),
  ];

  static const List<Category> categories = [
    Category(
      id: sarees,
      name: 'Sarees',
      slug: 'sarees',
      description: 'Bandha, Bomkai and Pasapalli, in cotton and silk',
      imagePlaceholderLabel: 'category_sarees.jpg',
      sortOrder: 1,
    ),
    Category(
      id: dressMaterials,
      name: 'Dress Materials',
      slug: 'dress-materials',
      description: 'Unstitched three-piece sets',
      imagePlaceholderLabel: 'category_dress_materials.jpg',
      sortOrder: 2,
    ),
    Category(
      id: kurtis,
      name: 'Kurtis',
      slug: 'kurtis',
      description: 'Ready-to-wear handloom kurtis',
      imagePlaceholderLabel: 'category_kurtis.jpg',
      sortOrder: 3,
    ),
    Category(
      id: dupattas,
      name: 'Dupattas',
      slug: 'dupattas',
      description: 'Ikat dupattas and stoles',
      imagePlaceholderLabel: 'category_dupattas.jpg',
      sortOrder: 4,
    ),
    Category(
      id: menswear,
      name: 'Menswear',
      slug: 'menswear',
      description: 'Kurtas, shirts and stoles',
      imagePlaceholderLabel: 'category_menswear.jpg',
      sortOrder: 5,
    ),
    Category(
      id: homeLiving,
      name: 'Home & Living',
      slug: 'home-living',
      description: 'Cushion covers and bed linen',
      imagePlaceholderLabel: 'category_home_living.jpg',
      sortOrder: 6,
    ),
    Category(
      id: cottonSarees,
      parentId: sarees,
      name: 'Cotton Sarees',
      slug: 'cotton-sarees',
      imagePlaceholderLabel: 'category_cotton_sarees.jpg',
      sortOrder: 1,
    ),
    Category(
      id: silkSarees,
      parentId: sarees,
      name: 'Silk (Pata) Sarees',
      slug: 'silk-sarees',
      imagePlaceholderLabel: 'category_silk_sarees.jpg',
      sortOrder: 2,
    ),
    Category(
      id: bomkaiSarees,
      parentId: sarees,
      name: 'Bomkai Sarees',
      slug: 'bomkai-sarees',
      imagePlaceholderLabel: 'category_bomkai_sarees.jpg',
      sortOrder: 3,
    ),
    Category(
      id: pasapalliSarees,
      parentId: sarees,
      name: 'Pasapalli Sarees',
      slug: 'pasapalli-sarees',
      imagePlaceholderLabel: 'category_pasapalli_sarees.jpg',
      sortOrder: 4,
    ),
    Category(
      id: menKurtas,
      parentId: menswear,
      name: 'Kurtas',
      slug: 'men-kurtas',
      imagePlaceholderLabel: 'category_men_kurtas.jpg',
      sortOrder: 1,
    ),
    Category(
      id: menShirts,
      parentId: menswear,
      name: 'Shirts',
      slug: 'men-shirts',
      imagePlaceholderLabel: 'category_men_shirts.jpg',
      sortOrder: 2,
    ),
    Category(
      id: stoles,
      parentId: menswear,
      name: 'Stoles',
      slug: 'men-stoles',
      imagePlaceholderLabel: 'category_men_stoles.jpg',
      sortOrder: 3,
    ),
    Category(
      id: cushionCovers,
      parentId: homeLiving,
      name: 'Cushion Covers',
      slug: 'cushion-covers',
      imagePlaceholderLabel: 'category_cushion_covers.jpg',
      sortOrder: 1,
    ),
    Category(
      id: bedLinen,
      parentId: homeLiving,
      name: 'Bed Linen',
      slug: 'bed-linen',
      imagePlaceholderLabel: 'category_bed_linen.jpg',
      sortOrder: 2,
    ),
  ];

  static const List<PromoBanner> banners = [
    PromoBanner(
      id: 'b-festive',
      eyebrow: 'Festive edit',
      title: 'Woven for the festive season',
      subtitle: 'Silk Bomkai and bandha sarees from Sonepur and Bargarh',
      ctaLabel: 'Shop the edit',
      imagePlaceholderLabel: 'banner_festive_edit.jpg',
      targetType: BannerTargetType.edit,
      targetId: festiveEdit,
    ),
    PromoBanner(
      id: 'b-pasapalli',
      eyebrow: 'Heritage weave',
      title: 'The Pasapalli chessboard',
      subtitle: 'A dice-game motif, tie-dyed by hand',
      ctaLabel: 'Explore Pasapalli',
      imagePlaceholderLabel: 'banner_pasapalli.jpg',
      targetType: BannerTargetType.category,
      targetId: pasapalliSarees,
    ),
    PromoBanner(
      id: 'b-sonepur',
      eyebrow: 'Meet the weavers',
      title: 'Sonepur Silk Looms',
      subtitle: 'Temple borders, three generations on the pit loom',
      ctaLabel: 'Visit storefront',
      imagePlaceholderLabel: 'banner_sonepur_looms.jpg',
      targetType: BannerTargetType.vendor,
      targetId: sonepurLooms,
    ),
  ];

  static const List<SeasonalEdit> edits = [
    SeasonalEdit(
      id: festiveEdit,
      title: 'The Festive Edit',
      description: 'Rich silks and deep reds for Nuakhai and Diwali',
      imagePlaceholderLabel: 'edit_festive.jpg',
    ),
    SeasonalEdit(
      id: weddingEdit,
      title: 'Wedding Trousseau',
      description: 'Heirloom Bomkai and Pasapalli silks',
      imagePlaceholderLabel: 'edit_wedding.jpg',
    ),
    SeasonalEdit(
      id: everydayEdit,
      title: 'Everyday Handloom',
      description: 'Breathable cottons for work and weekends',
      imagePlaceholderLabel: 'edit_everyday.jpg',
    ),
  ];

  static const _cottonCare = [
    'Dry clean for the first wash.',
    'Then hand wash separately in cold water with mild detergent.',
    'Dry in shade and iron on medium heat.',
  ];
  static const _silkCare = [
    'Dry clean only.',
    'Store wrapped in soft cotton cloth, away from damp.',
    'Refold every few months to protect the creases.',
  ];
  static const _sizes = ['S', 'M', 'L', 'XL'];

  /// Sample "today", so new-arrival order is the same on every run.
  static final DateTime _catalogueDate = DateTime(2026, 12, 15);

  static final List<Product> products = [
    _product(
      id: 'sbp-001',
      vendor: bargarhCollective,
      category: cottonSarees,
      name: 'Maroon Bandha Cotton Saree',
      description:
          'A classic Sambalpuri bandha saree in deep maroon, with a '
          'tie-dyed shankha (conch) border and a phula (flower) pallu.',
      fabric: 'Cotton',
      weave: 'Bandha (ikat)',
      colours: {'Maroon': 6, 'Black': 3},
      price: 4250,
      mrp: 4900,
      daysAgo: 2,
      edits: [festiveEdit, everydayEdit],
      popularity: 98,
    ),
    _product(
      id: 'sbp-002',
      vendor: sonepurLooms,
      category: silkSarees,
      name: 'Kumbha Border Pata Saree',
      description:
          'Mulberry silk saree with the temple-spire kumbha border and a '
          'densely woven ikat body. Comes with an unstitched blouse piece.',
      fabric: 'Mulberry Silk',
      weave: 'Bandha (ikat)',
      colours: {'Red': 2, 'Mustard': 1},
      price: 18500,
      mrp: 21000,
      daysAgo: 5,
      edits: [festiveEdit, weddingEdit],
      popularity: 92,
    ),
    _product(
      id: 'sbp-003',
      vendor: sonepurLooms,
      category: bomkaiSarees,
      name: 'Sonepuri Bomkai Silk Saree',
      description:
          'Bomkai silk saree with a woven fish and rudraksha motif pallu, '
          'finished with a contrast temple border.',
      fabric: 'Mulberry Silk',
      weave: 'Bomkai',
      colours: {'Maroon': 1, 'Green': 2},
      price: 24800,
      daysAgo: 1,
      edits: [weddingEdit],
      popularity: 88,
    ),
    _product(
      id: 'sbp-004',
      vendor: barpaliIkat,
      category: pasapalliSarees,
      name: 'Black and White Pasapalli Saree',
      description:
          'The iconic Pasapalli chessboard in black and white cotton, named '
          'after the pasa dice game.',
      fabric: 'Cotton',
      weave: 'Pasapalli',
      colours: {'Black': 5},
      price: 5600,
      mrp: 6200,
      daysAgo: 9,
      edits: [everydayEdit],
      popularity: 95,
    ),
    _product(
      id: 'sbp-005',
      vendor: barpaliIkat,
      category: pasapalliSarees,
      name: 'Pasapalli Silk Saree in Indigo',
      description:
          'Indigo silk with a gold-toned Pasapalli body and a broad '
          'woven border, an heirloom for weddings.',
      fabric: 'Mulberry Silk',
      weave: 'Pasapalli',
      colours: {'Indigo': 2},
      price: 21500,
      daysAgo: 14,
      edits: [weddingEdit, festiveEdit],
      popularity: 80,
    ),
    _product(
      id: 'sbp-006',
      vendor: bargarhCollective,
      category: cottonSarees,
      name: 'Mustard Sachipar Cotton Saree',
      description:
          'Light cotton saree with a sachipar (diamond lattice) border in '
          'mustard and maroon, made for all-day comfort.',
      fabric: 'Cotton',
      weave: 'Sachipar',
      colours: {'Mustard': 4, 'Pink': 3},
      price: 3650,
      daysAgo: 4,
      edits: [everydayEdit],
      popularity: 70,
    ),
    _product(
      id: 'sbp-007',
      vendor: nuapatnaStudio,
      category: silkSarees,
      name: 'Khandua Silk Saree',
      description:
          'Soft Khandua silk with a nabakothi (nine-square) border, woven in '
          'Nuapatna.',
      fabric: 'Mulberry Silk',
      weave: 'Khandua',
      colours: {'Red': 2, 'Ivory': 1},
      price: 16200,
      mrp: 17500,
      daysAgo: 20,
      edits: [festiveEdit],
      popularity: 76,
    ),
    _product(
      id: 'sbp-008',
      vendor: sonepurLooms,
      category: silkSarees,
      name: 'Tussar Ikat Saree',
      description:
          'Textured tussar silk with an ikat body in natural gold, light '
          'enough for day functions.',
      fabric: 'Tussar Silk',
      weave: 'Bandha (ikat)',
      colours: {'Ivory': 0},
      price: 12900,
      daysAgo: 30,
      popularity: 60,
    ),
    _product(
      id: 'sbp-009',
      vendor: bargarhCollective,
      category: dressMaterials,
      name: 'Bandha Cotton Dress Material',
      description:
          'Unstitched three-piece set: 2.5 m ikat top fabric, 2.5 m plain '
          'bottom and a matching 2.25 m dupatta.',
      fabric: 'Cotton',
      weave: 'Bandha (ikat)',
      colours: {'Maroon': 5, 'Indigo': 4, 'Green': 2},
      price: 2450,
      mrp: 2800,
      daysAgo: 6,
      edits: [everydayEdit],
      popularity: 84,
    ),
    _product(
      id: 'sbp-010',
      vendor: nuapatnaStudio,
      category: dressMaterials,
      name: 'Silk Cotton Dress Material',
      description:
          'Unstitched silk-cotton set with a woven border on the top fabric '
          'and an ikat dupatta.',
      fabric: 'Silk Cotton',
      weave: 'Bandha (ikat)',
      colours: {'Pink': 3, 'Mustard': 2},
      price: 3900,
      daysAgo: 11,
      edits: [festiveEdit],
      popularity: 58,
    ),
    _product(
      id: 'sbp-011',
      vendor: koshalKala,
      category: kurtis,
      name: 'Straight Ikat Kurti',
      description:
          'Straight-cut kurti in handwoven Sambalpuri cotton, with a '
          'mandarin collar and three-quarter sleeves.',
      fabric: 'Cotton',
      weave: 'Bandha (ikat)',
      colours: {'Maroon': 4, 'Indigo': 4},
      sized: true,
      price: 1650,
      mrp: 1950,
      daysAgo: 3,
      edits: [everydayEdit],
      popularity: 90,
    ),
    _product(
      id: 'sbp-012',
      vendor: koshalKala,
      category: kurtis,
      name: 'A-line Pasapalli Kurti',
      description:
          'A-line kurti with a Pasapalli yoke and side pockets, cut from '
          'Barpali cotton.',
      fabric: 'Cotton',
      weave: 'Pasapalli',
      colours: {'Black': 3},
      sized: true,
      price: 1890,
      daysAgo: 8,
      popularity: 74,
    ),
    _product(
      id: 'sbp-013',
      vendor: koshalKala,
      category: kurtis,
      name: 'Festive Silk Cotton Kurti',
      description:
          'Silk-cotton kurti with an ikat panel and gold-toned border at the '
          'hem, for festive evenings.',
      fabric: 'Silk Cotton',
      weave: 'Bandha (ikat)',
      colours: {'Red': 2, 'Green': 2},
      sized: true,
      price: 2350,
      mrp: 2600,
      daysAgo: 1,
      edits: [festiveEdit],
      popularity: 66,
    ),
    _product(
      id: 'sbp-014',
      vendor: nuapatnaStudio,
      category: dupattas,
      name: 'Ikat Silk Dupatta',
      description:
          'Lightweight silk dupatta with an all-over ikat pattern and '
          'tasselled ends.',
      fabric: 'Mulberry Silk',
      weave: 'Bandha (ikat)',
      colours: {'Pink': 4, 'Maroon': 2},
      price: 2950,
      daysAgo: 7,
      edits: [festiveEdit],
      popularity: 72,
    ),
    _product(
      id: 'sbp-015',
      vendor: bargarhCollective,
      category: dupattas,
      name: 'Cotton Bandha Dupatta',
      description: 'Soft cotton dupatta with a bandha body and woven border.',
      fabric: 'Cotton',
      weave: 'Bandha (ikat)',
      colours: {'Indigo': 6, 'Mustard': 5},
      price: 1150,
      mrp: 1300,
      daysAgo: 12,
      edits: [everydayEdit],
      popularity: 68,
    ),
    _product(
      id: 'sbp-016',
      vendor: koshalKala,
      category: menKurtas,
      name: 'Men\'s Ikat Cotton Kurta',
      description:
          'Regular-fit kurta in handwoven cotton with an ikat placket, for '
          'festivals and family functions.',
      fabric: 'Cotton',
      weave: 'Bandha (ikat)',
      colours: {'Ivory': 3, 'Indigo': 3},
      sized: true,
      price: 2250,
      daysAgo: 5,
      edits: [festiveEdit],
      popularity: 78,
    ),
    _product(
      id: 'sbp-017',
      vendor: koshalKala,
      category: menShirts,
      name: 'Sambalpuri Half-sleeve Shirt',
      description:
          'Half-sleeve shirt in breathable Sambalpuri cotton with a subtle '
          'ikat weave.',
      fabric: 'Cotton',
      weave: 'Bandha (ikat)',
      colours: {'Maroon': 4, 'Black': 4},
      sized: true,
      price: 1450,
      mrp: 1700,
      daysAgo: 10,
      edits: [everydayEdit],
      popularity: 82,
    ),
    _product(
      id: 'sbp-018',
      vendor: barpaliIkat,
      category: stoles,
      name: 'Pasapalli Cotton Stole',
      description: 'A Pasapalli stole that pairs with kurtas and jackets.',
      fabric: 'Cotton',
      weave: 'Pasapalli',
      colours: {'Black': 6, 'Maroon': 2},
      price: 850,
      daysAgo: 16,
      popularity: 55,
    ),
    _product(
      id: 'sbp-019',
      vendor: koshalKala,
      category: cushionCovers,
      name: 'Ikat Cushion Covers, Set of Two',
      description:
          '16 x 16 inch cushion covers in handwoven ikat cotton with a '
          'concealed zip.',
      fabric: 'Cotton',
      weave: 'Bandha (ikat)',
      colours: {'Maroon': 8, 'Indigo': 6},
      price: 1200,
      daysAgo: 18,
      popularity: 50,
    ),
    _product(
      id: 'sbp-020',
      vendor: barpaliIkat,
      category: bedLinen,
      name: 'Sambalpuri Double Bedsheet',
      description:
          'Double bedsheet in heavy handloom cotton with two matching '
          'pillow covers.',
      fabric: 'Cotton',
      weave: 'Bandha (ikat)',
      colours: {'Green': 3, 'Mustard': 2},
      price: 3400,
      mrp: 3800,
      daysAgo: 22,
      popularity: 52,
    ),
    _product(
      id: 'sbp-021',
      vendor: bargarhCollective,
      category: cottonSarees,
      name: 'Indigo Tribal Motif Saree',
      description:
          'Indigo cotton saree with tribal figures in the pallu, tied and '
          'dyed by hand before weaving.',
      fabric: 'Cotton',
      weave: 'Bandha (ikat)',
      colours: {'Indigo': 3},
      price: 4600,
      daysAgo: 25,
      popularity: 62,
    ),
    _product(
      id: 'sbp-022',
      vendor: sonepurLooms,
      category: bomkaiSarees,
      name: 'Cotton Bomkai Saree',
      description:
          'Everyday Bomkai in fine cotton, with a woven border and a '
          'contrasting pallu.',
      fabric: 'Cotton',
      weave: 'Bomkai',
      colours: {'Pink': 2, 'Black': 2},
      price: 5900,
      mrp: 6500,
      daysAgo: 13,
      edits: [everydayEdit],
      popularity: 64,
    ),
    _product(
      id: 'sbp-023',
      vendor: nuapatnaStudio,
      category: stoles,
      name: 'Khandua Silk Stole',
      description: 'Khandua silk stole with a fine temple border.',
      fabric: 'Mulberry Silk',
      weave: 'Khandua',
      colours: {'Mustard': 3},
      price: 1850,
      daysAgo: 27,
      popularity: 45,
    ),
    _product(
      id: 'sbp-024',
      vendor: barpaliIkat,
      category: dressMaterials,
      name: 'Pasapalli Dress Material',
      description:
          'Unstitched set with a Pasapalli top fabric, a plain bottom and an '
          'ikat dupatta.',
      fabric: 'Cotton',
      weave: 'Pasapalli',
      colours: {'Maroon': 3, 'Black': 2},
      price: 2650,
      daysAgo: 15,
      popularity: 57,
    ),
  ];

  /// Builds a product with one variant per colour, or per colour and size
  /// when [sized]. [colours] maps each colour to stock per variant. Prices
  /// are in whole rupees here for readability.
  static Product _product({
    required String id,
    required String vendor,
    required String category,
    required String name,
    required String description,
    required String fabric,
    required String weave,
    required Map<String, int> colours,
    required int price,
    required int daysAgo,
    int? mrp,
    bool sized = false,
    List<String> edits = const [],
    int popularity = 0,
  }) {
    final variants = <ProductVariant>[
      for (final MapEntry(key: colour, value: stock) in colours.entries)
        if (sized)
          for (final (index, size) in _sizes.indexed)
            ProductVariant(
              id: '$id-${_slug(colour)}-${size.toLowerCase()}',
              sku: '${id.toUpperCase()}-${_slug(colour).toUpperCase()}-$size',
              colour: colour,
              size: size,
              pricePaise: price * 100,
              // Leave the largest size sold out, so the picker shows one.
              stock: index == _sizes.length - 1 ? 0 : stock,
            )
        else
          ProductVariant(
            id: '$id-${_slug(colour)}',
            sku: '${id.toUpperCase()}-${_slug(colour).toUpperCase()}',
            colour: colour,
            pricePaise: price * 100,
            stock: stock,
          ),
    ];
    final vendorName = vendors.firstWhere((v) => v.id == vendor).name;
    final silk = fabric.contains('Silk') && fabric != 'Silk Cotton';
    return Product(
      id: id,
      vendorId: vendor,
      vendorName: vendorName,
      categoryId: category,
      name: name,
      description: description,
      fabric: fabric,
      weave: weave,
      origin: vendors.firstWhere((v) => v.id == vendor).location,
      pricePaise: price * 100,
      mrpPaise: mrp == null ? null : mrp * 100,
      variants: variants,
      media: [
        for (var i = 1; i <= 3; i++)
          ProductMedia(
            placeholderLabel: 'product_${id}_$i.jpg',
            altText: '$name, photo $i',
          ),
      ],
      careInstructions: silk ? _silkCare : _cottonCare,
      editIds: edits,
      listedAt: _catalogueDate.subtract(Duration(days: daysAgo)),
      popularity: popularity,
    );
  }

  static String _slug(String value) =>
      value.toLowerCase().replaceAll(RegExp('[^a-z0-9]+'), '-');
}
