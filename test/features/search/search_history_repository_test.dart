import 'package:flutter_test/flutter_test.dart';
import 'package:koshilc_user/core/error/failures.dart';
import 'package:koshilc_user/features/search/data/datasources/search_history_local_data_source.dart';
import 'package:koshilc_user/features/search/data/repositories/search_history_repository_impl.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

class _MockDataSource extends Mock implements SearchHistoryLocalDataSource {}

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  test('keeps recent searches newest first, without repeats', () async {
    final repository = SearchHistoryRepositoryImpl(
      SharedPreferencesSearchHistoryLocalDataSource(SharedPreferencesAsync()),
      limit: 3,
    );
    await repository.addRecentSearch('Bomkai');
    await repository.addRecentSearch('kurtis');
    await repository.addRecentSearch('bomkai');
    await repository.addRecentSearch('   ');
    expect(await repository.getRecentSearches(), ['bomkai', 'kurtis']);

    await repository.addRecentSearch('silk');
    await repository.addRecentSearch('stole');
    expect(await repository.getRecentSearches(), ['stole', 'silk', 'bomkai']);

    await repository.clearRecentSearches();
    expect(await repository.getRecentSearches(), isEmpty);
  });

  test('persists across repository instances', () async {
    final preferences = SharedPreferencesAsync();
    await SearchHistoryRepositoryImpl(
      SharedPreferencesSearchHistoryLocalDataSource(preferences),
    ).addRecentSearch('Pasapalli');
    final reopened = SearchHistoryRepositoryImpl(
      SharedPreferencesSearchHistoryLocalDataSource(preferences),
    );
    expect(await reopened.getRecentSearches(), ['Pasapalli']);
  });

  test('maps storage errors to StorageFailure', () async {
    final source = _MockDataSource();
    when(source.read).thenThrow(Exception('disk'));
    final repository = SearchHistoryRepositoryImpl(source);
    expect(repository.getRecentSearches, throwsA(isA<StorageFailure>()));
  });
}
