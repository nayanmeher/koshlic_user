import '../entities/onboarding_slide.dart';

/// Onboarding content and first-launch state.
///
/// Implementations throw a `Failure` (see `core/error/failures.dart`) when an
/// operation cannot be completed.
abstract interface class OnboardingRepository {
  Future<List<OnboardingSlide>> getSlides();

  Future<bool> hasCompletedOnboarding();

  Future<void> completeOnboarding();
}
