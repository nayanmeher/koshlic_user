import 'package:flutter_test/flutter_test.dart';
import 'package:koshilc_user/core/error/failures.dart';
import 'package:koshilc_user/features/catalog/data/repositories/in_memory_product_repository.dart';
import 'package:koshilc_user/features/catalog/domain/entities/product_query.dart';
import 'package:koshilc_user/features/catalog/domain/repositories/product_repository.dart';
import 'package:koshilc_user/features/search/data/repositories/in_memory_search_history_repository.dart';
import 'package:koshilc_user/features/search/presentation/cubit/search_cubit.dart';
import 'package:koshilc_user/features/wishlist/data/repositories/in_memory_wishlist_repository.dart';
import 'package:mocktail/mocktail.dart';

class _MockProductRepository extends Mock implements ProductRepository {}

void main() {
  setUpAll(() => registerFallbackValue(const ProductQuery()));

  late InMemorySearchHistoryRepository history;

  SearchCubit build({ProductRepository? products}) => SearchCubit(
    products: products ?? InMemoryProductRepository(),
    history: history,
    wishlist: InMemoryWishlistRepository(),
  );

  setUp(() => history = InMemorySearchHistoryRepository(initial: ['Kurtis']));

  test('loads recent searches', () async {
    final cubit = build();
    await cubit.loadRecentSearches();
    expect(cubit.state.recentSearches, ['Kurtis']);
    expect(cubit.state.status, SearchStatus.idle);
    await cubit.close();
  });

  test('typing shows suggestions; clearing returns to idle', () async {
    final cubit = build();
    await cubit.textChanged('pasa');
    expect(cubit.state.status, SearchStatus.suggesting);
    expect(cubit.state.suggestions.first, 'Pasapalli');

    await cubit.textChanged('');
    expect(cubit.state.status, SearchStatus.idle);
    expect(cubit.state.suggestions, isEmpty);
    await cubit.close();
  });

  test('submit shows results and saves the search', () async {
    final cubit = build();
    await cubit.submit('bomkai');
    expect(cubit.state.status, SearchStatus.results);
    expect(cubit.state.submittedText, 'bomkai');
    expect(cubit.state.results, isNotEmpty);
    expect(cubit.state.recentSearches, ['bomkai', 'Kurtis']);
    await cubit.close();
  });

  test('a search with no matches gives empty results', () async {
    final cubit = build();
    await cubit.submit('denim');
    expect(cubit.state.status, SearchStatus.results);
    expect(cubit.state.results, isEmpty);
    await cubit.close();
  });

  test('blank submissions are ignored', () async {
    final cubit = build();
    await cubit.submit('   ');
    expect(cubit.state.status, SearchStatus.idle);
    await cubit.close();
  });

  test('a failed search shows the error', () async {
    final products = _MockProductRepository();
    when(() => products.getProducts(any())).thenThrow(const NetworkFailure());
    final cubit = build(products: products);
    await cubit.submit('silk');
    expect(cubit.state.status, SearchStatus.failure);
    expect(cubit.state.errorMessage, const NetworkFailure().message);
    await cubit.close();
  });

  test('clearRecentSearches empties the list', () async {
    final cubit = build();
    await cubit.loadRecentSearches();
    await cubit.clearRecentSearches();
    expect(cubit.state.recentSearches, isEmpty);
    expect(await history.getRecentSearches(), isEmpty);
    await cubit.close();
  });
}
