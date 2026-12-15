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
    required this.weavingSince,
    required this.logoPlaceholderLabel,
    required this.bannerPlaceholderLabel,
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

  /// Year the family or cooperative began weaving.
  final int weavingSince;
  final String logoPlaceholderLabel;
  final String bannerPlaceholderLabel;
  final bool isFeatured;

  String get location => '$city, $state';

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
    isFeatured,
  ];
}
