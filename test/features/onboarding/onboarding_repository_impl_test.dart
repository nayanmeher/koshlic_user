import 'package:flutter_test/flutter_test.dart';
import 'package:koshilc_user/core/error/failures.dart';
import 'package:koshilc_user/features/onboarding/data/datasources/onboarding_local_data_source.dart';
import 'package:koshilc_user/features/onboarding/data/repositories/onboarding_repository_impl.dart';
import 'package:mocktail/mocktail.dart';

class _MockLocalDataSource extends Mock implements OnboardingLocalDataSource {}

void main() {
  late _MockLocalDataSource dataSource;
  late OnboardingRepositoryImpl repository;

  setUp(() {
    dataSource = _MockLocalDataSource();
    repository = OnboardingRepositoryImpl(dataSource);
  });

  group('OnboardingRepositoryImpl', () {
    test('provides the three bundled slides in order', () async {
      final slides = await repository.getSlides();

      expect(slides.map((s) => s.id), ['heritage', 'vendors', 'delivery']);
    });

    test('reads the completion flag from local storage', () async {
      when(() => dataSource.readCompleted()).thenAnswer((_) async => true);

      expect(await repository.hasCompletedOnboarding(), isTrue);
    });

    test('writes the completion flag to local storage', () async {
      when(() => dataSource.writeCompleted()).thenAnswer((_) async {});

      await repository.completeOnboarding();

      verify(() => dataSource.writeCompleted()).called(1);
    });

    test('reports a StorageFailure when the flag cannot be read', () {
      when(() => dataSource.readCompleted()).thenThrow(Exception('disk'));

      expect(
        repository.hasCompletedOnboarding(),
        throwsA(isA<StorageFailure>()),
      );
    });

    test('reports a StorageFailure when the flag cannot be saved', () {
      when(() => dataSource.writeCompleted()).thenThrow(Exception('disk'));

      expect(repository.completeOnboarding(), throwsA(isA<StorageFailure>()));
    });
  });
}
