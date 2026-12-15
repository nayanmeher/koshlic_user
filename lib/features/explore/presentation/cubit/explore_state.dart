part of 'explore_cubit.dart';

/// A top-level category and its sub-categories.
final class CategoryGroup extends Equatable {
  const CategoryGroup({required this.category, required this.children});

  final Category category;
  final List<Category> children;

  @override
  List<Object?> get props => [category, children];
}

enum ExploreStatus { loading, ready, failure }

final class ExploreState extends Equatable {
  const ExploreState({
    this.status = ExploreStatus.loading,
    this.groups = const [],
    this.errorMessage,
  });

  final ExploreStatus status;
  final List<CategoryGroup> groups;
  final String? errorMessage;

  @override
  List<Object?> get props => [status, groups, errorMessage];
}
