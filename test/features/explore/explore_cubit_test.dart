import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koshilc_user/core/error/failures.dart';
import 'package:koshilc_user/features/catalog/data/datasources/catalog_sample_data.dart';
import 'package:koshilc_user/features/catalog/data/repositories/in_memory_category_repository.dart';
import 'package:koshilc_user/features/catalog/domain/repositories/category_repository.dart';
import 'package:koshilc_user/features/explore/presentation/cubit/explore_cubit.dart';
import 'package:mocktail/mocktail.dart';

class _MockCategoryRepository extends Mock implements CategoryRepository {}

void main() {
  test('groups sub-categories under their parent', () async {
    final cubit = ExploreCubit(InMemoryCategoryRepository());
    await cubit.load();
    expect(cubit.state.status, ExploreStatus.ready);
    final sarees = cubit.state.groups.firstWhere(
      (g) => g.category.id == CatalogSampleData.sarees,
    );
    expect(sarees.children.map((c) => c.id), [
      CatalogSampleData.cottonSarees,
      CatalogSampleData.silkSarees,
      CatalogSampleData.bomkaiSarees,
      CatalogSampleData.pasapalliSarees,
    ]);
    final kurtis = cubit.state.groups.firstWhere(
      (g) => g.category.id == CatalogSampleData.kurtis,
    );
    expect(kurtis.children, isEmpty);
    await cubit.close();
  });

  blocTest<ExploreCubit, ExploreState>(
    'shows a failure',
    build: () {
      final repository = _MockCategoryRepository();
      when(repository.getCategories).thenThrow(StateError('boom'));
      return ExploreCubit(repository);
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      const ExploreState(),
      ExploreState(
        status: ExploreStatus.failure,
        errorMessage: const UnexpectedFailure().message,
      ),
    ],
  );
}
