import 'package:equatable/equatable.dart';

/// What a banner opens when tapped.
enum BannerTargetType { category, edit, vendor, product }

/// A hero banner on the home screen.
class PromoBanner extends Equatable {
  const PromoBanner({
    required this.id,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
    required this.imagePlaceholderLabel,
    required this.targetType,
    required this.targetId,
    this.imageUrl,
  });

  final String id;
  final String eyebrow;
  final String title;
  final String subtitle;
  final String ctaLabel;
  final String imagePlaceholderLabel;
  final String? imageUrl;
  final BannerTargetType targetType;
  final String targetId;

  @override
  List<Object?> get props => [
    id,
    eyebrow,
    title,
    subtitle,
    ctaLabel,
    imagePlaceholderLabel,
    imageUrl,
    targetType,
    targetId,
  ];
}
