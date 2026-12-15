import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../cubit/product_listing_cubit.dart';
import '../widgets/filter_sheet.dart';
import '../widgets/sort_sheet.dart';

/// Product grid with sort, filters and infinite scroll.
class ProductListingScreen extends StatelessWidget {
  const ProductListingScreen({super.key});

  /// Load the next page when this close to the end of the list.
  static const double _loadMoreThreshold = 600;

  @override
  Widget build(BuildContext context) {
    final gutter = AppSpacing.pageGutter(MediaQuery.sizeOf(context).width);
    return BlocConsumer<ProductListingCubit, ProductListingState>(
      listenWhen: (previous, current) =>
          current.notice != null && current.notice != previous.notice,
      listener: (context, state) =>
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.notice!))),
      builder: (context, state) {
        final cubit = context.read<ProductListingCubit>();
        return Scaffold(
          appBar: AppBar(title: Text(state.title)),
          body: switch (state.status) {
            ProductListingStatus.failure => AppErrorView(
              message: state.errorMessage!,
              onRetry: cubit.load,
            ),
            _ => NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                if (notification.metrics.extentAfter < _loadMoreThreshold) {
                  cubit.loadMore();
                }
                return false;
              },
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: _Toolbar(state: state, gutter: gutter),
                  ),
                  ..._body(context, state, gutter),
                ],
              ),
            ),
          },
        );
      },
    );
  }

  List<Widget> _body(
    BuildContext context,
    ProductListingState state,
    double gutter,
  ) {
    final cubit = context.read<ProductListingCubit>();
    if (state.status == ProductListingStatus.loading) {
      return [
        SliverToBoxAdapter(
          child: Shimmer(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: gutter),
              child: const Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: ShimmerBox(aspectRatio: 3 / 4)),
                      SizedBox(width: AppSpacing.md),
                      Expanded(child: ShimmerBox(aspectRatio: 3 / 4)),
                    ],
                  ),
                  SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      Expanded(child: ShimmerBox(aspectRatio: 3 / 4)),
                      SizedBox(width: AppSpacing.md),
                      Expanded(child: ShimmerBox(aspectRatio: 3 / 4)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ];
    }
    if (state.products.isEmpty) {
      final filtered = !state.query.filter.isEmpty;
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: AppEmptyView(
            icon: Icons.search_off_rounded,
            title: filtered ? 'No matches' : 'Nothing here yet',
            message: filtered
                ? 'No pieces match these filters. Try removing one.'
                : 'New pieces are added every week. Please check back soon.',
            actionLabel: filtered ? 'Clear filters' : null,
            onAction: filtered ? cubit.clearFilters : null,
          ),
        ),
      ];
    }
    return [
      SliverProductGrid(
        gutter: gutter,
        itemCount: state.products.length,
        itemBuilder: (context, index) {
          final product = state.products[index];
          return ProductCard(
            name: product.name,
            vendorName: product.vendorName,
            pricePaise: product.pricePaise,
            mrpPaise: product.mrpPaise,
            imagePlaceholderLabel: product.coverImage.placeholderLabel,
            imageUrl: product.coverImage.url,
            badge: product.isInStock ? null : 'Sold out',
            isWishlisted: state.wishlistIds.contains(product.id),
            onWishlistToggle: () => cubit.toggleWishlist(product.id),
            onTap: () => context.push(AppRoutes.productDetailsPath(product.id)),
          );
        },
      ),
      SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            gutter,
            AppSpacing.lg,
            gutter,
            AppSpacing.xl + MediaQuery.paddingOf(context).bottom,
          ),
          child: state.isLoadingMore
              ? const Center(child: AppLoadingIndicator())
              : state.hasMore
              ? const SizedBox.shrink()
              : Text(
                  'You have seen all ${state.totalCount} pieces',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodySmall,
                ),
        ),
      ),
    ];
  }
}

class _Toolbar extends StatelessWidget {
  const _Toolbar({required this.state, required this.gutter});

  final ProductListingState state;
  final double gutter;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProductListingCubit>();
    final filterCount = state.query.filter.activeCount;
    final ready = state.status == ProductListingStatus.ready;
    return Padding(
      padding: EdgeInsets.fromLTRB(gutter, 0, gutter, AppSpacing.md),
      child: Row(
        children: [
          Expanded(
            child: Text(
              ready
                  ? '${state.totalCount} '
                        '${state.totalCount == 1 ? 'piece' : 'pieces'}'
                  : '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.bodyMedium,
            ),
          ),
          // Capped so a long sort name or large text never pushes the
          // filter button off the screen.
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 180),
            child: TextButton.icon(
              onPressed: () async {
                final sort = await SortSheet.show(context, state.query.sort);
                if (sort != null) await cubit.changeSort(sort);
              },
              icon: const Icon(Icons.swap_vert_rounded, size: 20),
              label: Text(
                state.query.sort.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          TextButton.icon(
            onPressed: !ready && filterCount == 0
                ? null
                : () async {
                    final filter = await FilterSheet.show(
                      context,
                      options: state.filterOptions,
                      current: state.query.filter,
                    );
                    if (filter != null) await cubit.applyFilter(filter);
                  },
            icon: Badge(
              isLabelVisible: filterCount > 0,
              label: Text('$filterCount'),
              backgroundColor: AppColors.maroon,
              child: const Icon(Icons.tune_rounded, size: 20),
            ),
            label: const Text('Filter'),
          ),
        ],
      ),
    );
  }
}
