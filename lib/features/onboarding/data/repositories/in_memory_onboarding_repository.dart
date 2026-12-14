import '../../domain/entities/onboarding_slide.dart';
import '../../domain/repositories/onboarding_repository.dart';
import '../datasources/onboarding_content.dart';

/// Keeps the completion flag in memory only. Used in tests and previews;
/// the app uses `OnboardingRepositoryImpl`, which persists the flag.
class InMemoryOnboardingRepository implements OnboardingRepository {
  InMemoryOnboardingRepository({this._hasCompletedOnboarding = false});

  bool _hasCompletedOnboarding;

  static const List<OnboardingSlide> slides = onboardingSlides;

  @override
  Future<List<OnboardingSlide>> getSlides() async => slides;

  @override
  Future<bool> hasCompletedOnboarding() async => _hasCompletedOnboarding;

  @override
  Future<void> completeOnboarding() async => _hasCompletedOnboarding = true;
}
