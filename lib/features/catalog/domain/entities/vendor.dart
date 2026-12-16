import 'package:equatable/equatable.dart';

/// A weaver, cooperative or studio selling on Koshalic.
class Vendor extends Equatable {
  const Vendor({
    required this.id,
    required this.name,
    required this.slug,
    required this.tagline,
    required this.story,
    required this.city,
    required this.state,
    required this.rating,
    required this.reviewCount,
    required this.logoPlaceholderLabel,
    required this.bannerPlaceholderLabel,
    this.weavingSince,
    this.logoUrl,
    this.bannerUrl,
    this.isFeatured = false,
  });

  final String id;
  final String name;
  final String slug;
  final String tagline;
  final String story;
  final String city;
  final String state;

  /// Average customer rating out of 5.
  final double rating;
  final int reviewCount;

  /// Year the family or cooperative began weaving, if they gave one.
  final int? weavingSince;
  final String logoPlaceholderLabel;
  final String bannerPlaceholderLabel;
  final String? logoUrl;
  final String? bannerUrl;
  final bool isFeatured;

  String get location =>
      [city, state].where((part) => part.isNotEmpty).join(', ');

  /// "Bargarh, Odisha · weaving since 1962", with whatever is known.
  String get locationAndHeritage => [
    if (location.isNotEmpty) location,
    if (weavingSince != null) 'weaving since $weavingSince',
  ].join(' · ');

  @override
  List<Object?> get props => [
    id,
    name,
    slug,
    tagline,
    story,
    city,
    state,
    rating,
    reviewCount,
    weavingSince,
    logoPlaceholderLabel,
    bannerPlaceholderLabel,
    logoUrl,
    bannerUrl,
    isFeatured,
  ];
}
