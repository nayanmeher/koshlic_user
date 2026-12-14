import 'package:flutter_test/flutter_test.dart';
import 'package:koshilc_user/features/onboarding/data/repositories/in_memory_onboarding_repository.dart';

void main() {
  group('InMemoryOnboardingRepository', () {
    test('provides the three onboarding slides in order', () async {
      final slides = await InMemoryOnboardingRepository().getSlides();

      expect(slides.map((s) => s.title), [
        'Discover Sambalpuri Heritage',
        'Explore Collections from Independent Vendors',
        'Experience Traditional Fashion, Delivered to Your Door',
      ]);
      expect(slides.map((s) => s.id).toSet(), hasLength(3));
    });

    test('is not completed on first launch', () async {
      expect(
        await InMemoryOnboardingRepository().hasCompletedOnboarding(),
        isFalse,
      );
    });

    test('remembers completion for the lifetime of the instance', () async {
      final repository = InMemoryOnboardingRepository();
      await repository.completeOnboarding();
      expect(await repository.hasCompletedOnboarding(), isTrue);
    });
  });
}
