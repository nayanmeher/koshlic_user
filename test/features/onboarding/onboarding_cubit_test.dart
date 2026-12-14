import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koshilc_user/core/error/failures.dart';
import 'package:koshilc_user/features/onboarding/data/repositories/in_memory_onboarding_repository.dart';
import 'package:koshilc_user/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:koshilc_user/features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:mocktail/mocktail.dart';

class _MockOnboardingRepository extends Mock implements OnboardingRepository {}

void main() {
  late _MockOnboardingRepository repository;
  const slides = InMemoryOnboardingRepository.slides;

  const ready = OnboardingState(status: OnboardingStatus.ready, slides: slides);

  setUp(() {
    repository = _MockOnboardingRepository();
    when(() => repository.getSlides()).thenAnswer((_) async => slides);
    when(() => repository.completeOnboarding()).thenAnswer((_) async {});
  });

  group('OnboardingCubit', () {
    test('starts in loading state on the first page', () {
      final cubit = OnboardingCubit(repository);
      expect(cubit.state, const OnboardingState());
      expect(cubit.state.isLastPage, isFalse);
      cubit.close();
    });

    blocTest<OnboardingCubit, OnboardingState>(
      'loadSlides emits ready with slides',
      build: () => OnboardingCubit(repository),
      act: (cubit) => cubit.loadSlides(),
      expect: () => [const OnboardingState(), ready],
    );

    blocTest<OnboardingCubit, OnboardingState>(
      'loadSlides emits failure with the failure message',
      setUp: () =>
          when(() => repository.getSlides())
              .thenThrow(const StorageFailure('disk unavailable')),
      build: () => OnboardingCubit(repository),
      act: (cubit) => cubit.loadSlides(),
      expect: () => [
        const OnboardingState(),
        const OnboardingState(
          status: OnboardingStatus.failure,
          errorMessage: 'disk unavailable',
        ),
      ],
    );

    blocTest<OnboardingCubit, OnboardingState>(
      'loadSlides maps unexpected errors to a generic message',
      setUp: () =>
          when(() => repository.getSlides()).thenThrow(StateError('boom')),
      build: () => OnboardingCubit(repository),
      act: (cubit) => cubit.loadSlides(),
      expect: () => [
        const OnboardingState(),
        OnboardingState(
          status: OnboardingStatus.failure,
          errorMessage: const UnexpectedFailure().message,
        ),
      ],
    );

    blocTest<OnboardingCubit, OnboardingState>(
      'loadSlides with no slides completes onboarding',
      setUp: () =>
          when(() => repository.getSlides()).thenAnswer((_) async => []),
      build: () => OnboardingCubit(repository),
      act: (cubit) => cubit.loadSlides(),
      expect: () => [
        const OnboardingState(),
        const OnboardingState(status: OnboardingStatus.completing),
        const OnboardingState(status: OnboardingStatus.completed),
      ],
      verify: (_) => verify(() => repository.completeOnboarding()).called(1),
    );

    blocTest<OnboardingCubit, OnboardingState>(
      'next advances one page at a time',
      build: () => OnboardingCubit(repository),
      seed: () => ready,
      act: (cubit) async {
        await cubit.next();
        await cubit.next();
      },
      expect: () => [
        ready.copyWith(currentIndex: 1),
        ready.copyWith(currentIndex: 2),
      ],
      verify: (cubit) {
        expect(cubit.state.isLastPage, isTrue);
        verifyNever(() => repository.completeOnboarding());
      },
    );

    blocTest<OnboardingCubit, OnboardingState>(
      'next on the last page completes onboarding',
      build: () => OnboardingCubit(repository),
      seed: () => ready.copyWith(currentIndex: 2),
      act: (cubit) => cubit.next(),
      expect: () => [
        ready.copyWith(currentIndex: 2, status: OnboardingStatus.completing),
        ready.copyWith(currentIndex: 2, status: OnboardingStatus.completed),
      ],
      verify: (_) => verify(() => repository.completeOnboarding()).called(1),
    );

    blocTest<OnboardingCubit, OnboardingState>(
      'skip completes onboarding from any page',
      build: () => OnboardingCubit(repository),
      seed: () => ready,
      act: (cubit) => cubit.skip(),
      expect: () => [
        ready.copyWith(status: OnboardingStatus.completing),
        ready.copyWith(status: OnboardingStatus.completed),
      ],
    );

    blocTest<OnboardingCubit, OnboardingState>(
      'still completes when saving the flag fails',
      setUp: () =>
          when(() => repository.completeOnboarding())
              .thenThrow(const StorageFailure()),
      build: () => OnboardingCubit(repository),
      seed: () => ready,
      act: (cubit) => cubit.skip(),
      expect: () => [
        ready.copyWith(status: OnboardingStatus.completing),
        ready.copyWith(status: OnboardingStatus.completed),
      ],
    );

    blocTest<OnboardingCubit, OnboardingState>(
      'pageChanged ignores out-of-range and duplicate indexes',
      build: () => OnboardingCubit(repository),
      seed: () => ready,
      act: (cubit) => cubit
        ..pageChanged(-1)
        ..pageChanged(3)
        ..pageChanged(0)
        ..pageChanged(1),
      expect: () => [ready.copyWith(currentIndex: 1)],
    );

    blocTest<OnboardingCubit, OnboardingState>(
      'ignores navigation while not ready',
      build: () => OnboardingCubit(repository),
      act: (cubit) async {
        cubit.pageChanged(1);
        await cubit.next();
        await cubit.skip();
      },
      expect: () => <OnboardingState>[],
    );
  });
}
