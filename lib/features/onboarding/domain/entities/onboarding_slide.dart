import 'package:equatable/equatable.dart';

/// One page of the onboarding story.
class OnboardingSlide extends Equatable {
  const OnboardingSlide({
    required this.id,
    required this.eyebrow,
    required this.title,
    required this.description,
    required this.imagePlaceholderLabel,
    this.imageAssetPath,
  });

  final String id;
  final String eyebrow;
  final String title;
  final String description;

  /// Shown on the placeholder until approved photography is supplied.
  final String imagePlaceholderLabel;

  /// Bundled image for this slide, once approved assets exist.
  final String? imageAssetPath;

  @override
  List<Object?> get props => [
    id,
    eyebrow,
    title,
    description,
    imagePlaceholderLabel,
    imageAssetPath,
  ];
}
