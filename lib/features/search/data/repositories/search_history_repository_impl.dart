import '../../../../core/error/failures.dart';
import '../../domain/repositories/search_history_repository.dart';
import '../datasources/search_history_local_data_source.dart';

/// Keeps the last [limit] searches in device storage.
class SearchHistoryRepositoryImpl implements SearchHistoryRepository {
  SearchHistoryRepositoryImpl(this._localDataSource, {this.limit = 8});

  final SearchHistoryLocalDataSource _localDataSource;
  final int limit;

  @override
  Future<List<String>> getRecentSearches() async {
    try {
      return await _localDataSource.read();
    } catch (_) {
      throw const StorageFailure();
    }
  }

  @override
  Future<List<String>> addRecentSearch(String term) async {
    final trimmed = term.trim();
    final current = await getRecentSearches();
    if (trimmed.isEmpty) return current;
    final updated = [
      trimmed,
      ...current.where((t) => t.toLowerCase() != trimmed.toLowerCase()),
    ].take(limit).toList();
    try {
      await _localDataSource.write(updated);
    } catch (_) {
      throw const StorageFailure();
    }
    return updated;
  }

  @override
  Future<void> clearRecentSearches() async {
    try {
      await _localDataSource.write(const []);
    } catch (_) {
      throw const StorageFailure();
    }
  }
}
