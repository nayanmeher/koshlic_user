import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../cubit/explore_cubit.dart';
import '../widgets/category_group_card.dart';

/// Explore tab: every category with its sub-categories.
class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gutter = AppSpacing.pageGutter(MediaQuery.sizeOf(context).width);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: BlocBuilder<ExploreCubit, ExploreState>(
          builder: (context, state) {
            final header = Padding(
              padding: EdgeInsets.fromLTRB(
                gutter,
                AppSpacing.lg,
                gutter,
                AppSpacing.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SectionHeading(
                    eyebrow: 'Explore',
                    title: 'Browse the collection',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SearchEntryField(onTap: () => context.push(AppRoutes.search)),
                ],
              ),
            );
            return switch (state.status) {
              ExploreStatus.loading => Column(
                children: [
                  header,
                  Expanded(
                    child: Shimmer(
                      child: ListView(
                        physics: const NeverScrollableScrollPhysics(),
                        padding: EdgeInsets.symmetric(horizontal: gutter),
                        children: [
                          for (var i = 0; i < 4; i++) ...[
                            const ShimmerBox(
                              height: 108,
                              borderRadius: AppRadius.lgAll,
                            ),
                            const SizedBox(height: AppSpacing.md),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              ExploreStatus.failure => Column(
                children: [
                  header,
                  Expanded(
                    child: AppErrorView(
                      message: state.errorMessage!,
                      onRetry: context.read<ExploreCubit>().load,
                    ),
                  ),
                ],
              ),
              ExploreStatus.ready => ListView(
                padding: const EdgeInsets.only(bottom: AppSpacing.xl),
                children: [
                  header,
                  for (final group in state.groups)
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        gutter,
                        0,
                        gutter,
                        AppSpacing.md,
                      ),
                      child: CategoryGroupCard(
                        group: group,
                        onCategoryTap: (category) => context.push(
                          AppRoutes.productListingPath(
                            title: category.name,
                            categoryId: category.id,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            };
          },
        ),
      ),
    );
  }
}
