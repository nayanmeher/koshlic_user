import '../../domain/repositories/search_history_repository.dart';

/// Keeps recent searches in memory only. Used in tests and previews.
class InMemorySearchHistoryRepository implements SearchHistoryRepository {
  InMemorySearchHistoryRepository({List<String> initial = const []})
    : _terms = [...initial];

  static const limit = 8;
  List<String> _terms;

  @override
  Future<List<String>> getRecentSearches() async => List.unmodifiable(_terms);

  @override
  Future<List<String>> addRecentSearch(String term) async {
    final trimmed = term.trim();
    if (trimmed.isEmpty) return getRecentSearches();
    _terms = [
      trimmed,
      ..._terms.where((t) => t.toLowerCase() != trimmed.toLowerCase()),
    ].take(limit).toList();
    return getRecentSearches();
  }

  @override
  Future<void> clearRecentSearches() async => _terms = [];
}
