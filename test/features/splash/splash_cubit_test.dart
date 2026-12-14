import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koshilc_user/core/error/failures.dart';
import 'package:koshilc_user/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:koshilc_user/features/splash/presentation/cubit/splash_cubit.dart';
import 'package:mocktail/mocktail.dart';

class _MockOnboardingRepository extends Mock implements OnboardingRepository {}

void main() {
  late _MockOnboardingRepository repository;
  const minimum = Duration(milliseconds: 20);

  setUp(() => repository = _MockOnboardingRepository());

  SplashCubit build() =>
      SplashCubit(repository, minimumDisplayDuration: minimum);

  group('SplashCubit', () {
    test('starts in SplashInitial', () {
      final cubit = build();
      expect(cubit.state, const SplashInitial());
      cubit.close();
    });

    blocTest<SplashCubit, SplashState>(
      'routes to onboarding on first launch',
      setUp: () =>
          when(() => repository.hasCompletedOnboarding())
              .thenAnswer((_) async => false),
      build: build,
      act: (cubit) => cubit.start(),
      expect: () => const [
        SplashLoading(),
        SplashResolved(SplashDestination.onboarding),
      ],
    );

    blocTest<SplashCubit, SplashState>(
      'routes to home once onboarding is completed',
      setUp: () =>
          when(() => repository.hasCompletedOnboarding())
              .thenAnswer((_) async => true),
      build: build,
      act: (cubit) => cubit.start(),
      expect: () => const [
        SplashLoading(),
        SplashResolved(SplashDestination.home),
      ],
    );

    blocTest<SplashCubit, SplashState>(
      'falls back to onboarding when the flag cannot be read',
      setUp: () =>
          when(() => repository.hasCompletedOnboarding())
              .thenThrow(const StorageFailure()),
      build: build,
      act: (cubit) => cubit.start(),
      expect: () => const [
        SplashLoading(),
        SplashResolved(SplashDestination.onboarding),
      ],
    );

    blocTest<SplashCubit, SplashState>(
      'ignores repeated start calls',
      setUp: () =>
          when(() => repository.hasCompletedOnboarding())
              .thenAnswer((_) async => true),
      build: build,
      act: (cubit) async {
        await cubit.start();
        await cubit.start();
      },
      expect: () => const [
        SplashLoading(),
        SplashResolved(SplashDestination.home),
      ],
      verify: (_) =>
          verify(() => repository.hasCompletedOnboarding()).called(1),
    );

    test('waits for the minimum display duration', () async {
      when(() => repository.hasCompletedOnboarding())
          .thenAnswer((_) async => true);
      final cubit = SplashCubit(
        repository,
        minimumDisplayDuration: const Duration(milliseconds: 150),
      );
      final stopwatch = Stopwatch()..start();

      await cubit.start();

      expect(
        stopwatch.elapsed,
        greaterThanOrEqualTo(const Duration(milliseconds: 150)),
      );
      await cubit.close();
    });
  });
}
