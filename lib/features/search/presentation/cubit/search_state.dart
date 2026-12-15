part of 'search_cubit.dart';

enum SearchStatus {
  /// No text yet: recent and popular searches are shown.
  idle,

  /// Text typed but not submitted: suggestions are shown.
  suggesting,
  searching,
  results,
  failure,
}

final class SearchState extends Equatable {
  const SearchState({
    this.status = SearchStatus.idle,
    this.text = '',
    this.submittedText = '',
    this.suggestions = const [],
    this.recentSearches = const [],
    this.results = const [],
    this.totalCount = 0,
    this.wishlistIds = const {},
    this.errorMessage,
  });

  final SearchStatus status;

  /// What is in the search field.
  final String text;

  /// The search the results are for.
  final String submittedText;
  final List<String> suggestions;
  final List<String> recentSearches;
  final List<Product> results;
  final int totalCount;
  final Set<String> wishlistIds;
  final String? errorMessage;

  SearchState copyWith({
    SearchStatus? status,
    String? text,
    String? submittedText,
    List<String>? suggestions,
    List<String>? recentSearches,
    List<Product>? results,
    int? totalCount,
    Set<String>? wishlistIds,
    String? errorMessage,
  }) => SearchState(
    status: status ?? this.status,
    text: text ?? this.text,
    submittedText: submittedText ?? this.submittedText,
    suggestions: suggestions ?? this.suggestions,
    recentSearches: recentSearches ?? this.recentSearches,
    results: results ?? this.results,
    totalCount: totalCount ?? this.totalCount,
    wishlistIds: wishlistIds ?? this.wishlistIds,
    errorMessage: errorMessage ?? this.errorMessage,
  );

  @override
  List<Object?> get props => [
    status,
    text,
    submittedText,
    suggestions,
    recentSearches,
    results,
    totalCount,
    wishlistIds,
    errorMessage,
  ];
}
