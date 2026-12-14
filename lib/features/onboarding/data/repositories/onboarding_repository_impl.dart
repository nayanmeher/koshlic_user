import '../../../../core/error/failures.dart';
import '../../domain/entities/onboarding_slide.dart';
import '../../domain/repositories/onboarding_repository.dart';
import '../datasources/onboarding_content.dart';
import '../datasources/onboarding_local_data_source.dart';

/// Serves the bundled slides and keeps the completion flag in device
/// storage, so onboarding shows only on the first launch.
class OnboardingRepositoryImpl implements OnboardingRepository {
  OnboardingRepositoryImpl(this._localDataSource);

  final OnboardingLocalDataSource _localDataSource;

  @override
  Future<List<OnboardingSlide>> getSlides() async => onboardingSlides;

  @override
  Future<bool> hasCompletedOnboarding() async {
    try {
      return await _localDataSource.readCompleted();
    } catch (_) {
      throw const StorageFailure();
    }
  }

  @override
  Future<void> completeOnboarding() async {
    try {
      await _localDataSource.writeCompleted();
    } catch (_) {
      throw const StorageFailure();
    }
  }
}
