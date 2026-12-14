import '../../domain/entities/onboarding_slide.dart';

/// Onboarding copy bundled with the app.
const List<OnboardingSlide> onboardingSlides = [
  OnboardingSlide(
    id: 'heritage',
    eyebrow: 'Handloom heritage',
    title: 'Discover Sambalpuri Heritage',
    description:
        'Ikat sarees and textiles from the looms of Western Odisha, each '
        'pattern tied and dyed by hand before a single thread is woven.',
    imagePlaceholderLabel: 'onboarding_heritage.jpg\nWeaver at a handloom',
  ),
  OnboardingSlide(
    id: 'vendors',
    eyebrow: 'Curated marketplace',
    title: 'Explore Collections from Independent Vendors',
    description:
        'Sarees, kurtis, dresses and dupattas from weavers, family studios '
        'and boutique labels, gathered in one place.',
    imagePlaceholderLabel: 'onboarding_collections.jpg\nCurated saree drape',
  ),
  OnboardingSlide(
    id: 'delivery',
    eyebrow: 'Delivered with care',
    title: 'Experience Traditional Fashion, Delivered to Your Door',
    description:
        'Every piece is packed with care and shipped across India, from '
        'the loom to your wardrobe.',
    imagePlaceholderLabel: 'onboarding_delivery.jpg\nGift-wrapped handloom',
  ),
];
