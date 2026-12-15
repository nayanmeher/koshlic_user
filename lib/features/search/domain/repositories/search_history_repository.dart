/// Searches the customer ran recently. Methods throw a `Failure` on error.
abstract interface class SearchHistoryRepository {
  /// Newest first.
  Future<List<String>> getRecentSearches();

  /// Moves [term] to the front, dropping the oldest beyond the limit.
  Future<List<String>> addRecentSearch(String term);

  Future<void> clearRecentSearches();
}
