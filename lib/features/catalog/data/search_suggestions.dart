/// The [terms] containing [text], those that start with it first, then the
/// shortest.
List<String> rankSuggestions(Set<String> terms, String text, int limit) {
  final needle = text.trim().toLowerCase();
  final matches = terms.where((t) => t.toLowerCase().contains(needle)).toList()
    ..sort((a, b) {
      final aStarts = a.toLowerCase().startsWith(needle) ? 0 : 1;
      final bStarts = b.toLowerCase().startsWith(needle) ? 0 : 1;
      return aStarts != bStarts
          ? aStarts - bStarts
          : a.length.compareTo(b.length);
    });
  return matches.take(limit).toList();
}
