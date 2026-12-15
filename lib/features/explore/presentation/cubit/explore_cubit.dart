import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../catalog/domain/entities/category.dart';
import '../../../catalog/domain/repositories/category_repository.dart';

part 'explore_state.dart';

/// Loads the category tree for the Explore tab.
class ExploreCubit extends Cubit<ExploreState> {
  ExploreCubit(this._categories) : super(const ExploreState());

  final CategoryRepository _categories;

  Future<void> load() async {
    emit(const ExploreState());
    try {
      final all = await _categories.getCategories();
      final groups = [
        for (final top in all.where((c) => c.isTopLevel))
          CategoryGroup(
            category: top,
            children: all.where((c) => c.parentId == top.id).toList(),
          ),
      ];
      emit(ExploreState(status: ExploreStatus.ready, groups: groups));
    } catch (error) {
      emit(
        ExploreState(
          status: ExploreStatus.failure,
          errorMessage: error is Failure
              ? error.message
              : const UnexpectedFailure().message,
        ),
      );
    }
  }
}
