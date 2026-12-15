import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../catalog/domain/entities/promo_banner.dart';
import '../cubit/home_cubit.dart';
import '../widgets/category_strip.dart';
import '../widgets/featured_vendor_card.dart';
import '../widgets/hero_banner_carousel.dart';
import '../widgets/home_header.dart';
import '../widgets/home_skeleton.dart';
import '../widgets/product_carousel.dart';
import '../widgets/seasonal_edit_card.dart';

/// Home tab: hero banners, categories, new arrivals, featured weavers and
/// seasonal edits.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gutter = AppSpacing.pageGutter(MediaQuery.sizeOf(context).width);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: BlocConsumer<HomeCubit, HomeState>(
          listenWhen: (previous, current) =>
              current.notice != null && current.notice != previous.notice,
          listener: (context, state) =>
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(state.notice!))),
          builder: (context, state) {
            final header = Padding(
              padding: EdgeInsets.fromLTRB(
                gutter,
                AppSpacing.sm,
                gutter,
                AppSpacing.lg,
              ),
              child: HomeHeader(
                onSearchTap: () => context.push(AppRoutes.search),
                onNotificationsTap: () => context.push(AppRoutes.notifications),
              ),
            );
            return switch (state.status) {
              HomeStatus.loading => Column(
                children: [
                  header,
                  Expanded(child: HomeSkeleton(gutter: gutter)),
                ],
              ),
              HomeStatus.failure => Column(
                children: [
                  header,
                  Expanded(
                    child: AppErrorView(
                      title: 'Could not load the collection',
                      message: state.errorMessage!,
                      onRetry: context.read<HomeCubit>().load,
                    ),
                  ),
                ],
              ),
              HomeStatus.ready => RefreshIndicator(
                color: AppColors.maroon,
                onRefresh: context.read<HomeCubit>().load,
                child: _HomeContent(
                  state: state,
                  header: header,
                  gutter: gutter,
                ),
              ),
            };
          },
        ),
      ),
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent({
    required this.state,
    required this.header,
    required this.gutter,
  });

  final HomeState state;
  final Widget header;
  final double gutter;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HomeCubit>();
    final sidePadding = EdgeInsets.symmetric(horizontal: gutter);
    Widget section(Widget child) => Padding(padding: sidePadding, child: child);
    const sectionGap = SizedBox(height: AppSpacing.xl);

    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      children: [
        header,
        if (state.banners.isNotEmpty) ...[
          Padding(
            padding: EdgeInsets.symmetric(horizontal: gutter - AppSpacing.md),
            child: HeroBannerCarousel(
              banners: state.banners,
              onBannerTap: (banner) => _openBanner(context, banner),
            ),
          ),
          sectionGap,
        ],
        if (state.categories.isNotEmpty) ...[
          section(
            SectionHeading(
              eyebrow: 'Shop by category',
              title: 'Find your weave',
              actionLabel: 'View all',
              onAction: () => context.go(AppRoutes.explore),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          CategoryStrip(
            categories: state.categories,
            padding: sidePadding,
            onCategoryTap: (category) => context.push(
              AppRoutes.productListingPath(
                title: category.name,
                categoryId: category.id,
              ),
            ),
          ),
          sectionGap,
        ],
        if (state.newArrivals.isNotEmpty) ...[
          section(
            SectionHeading(
              eyebrow: 'Just off the loom',
              title: 'New arrivals',
              actionLabel: 'View all',
              onAction: () => context.push(
                AppRoutes.productListingPath(
                  title: 'New arrivals',
                  sort: 'newest',
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          ProductCarousel(
            products: state.newArrivals,
            wishlistIds: state.wishlistIds,
            padding: sidePadding,
            badge: 'New',
            onProductTap: (product) =>
                context.push(AppRoutes.productDetailsPath(product.id)),
            onWishlistToggle: (product) => cubit.toggleWishlist(product.id),
          ),
          sectionGap,
        ],
        if (state.featuredVendors.isNotEmpty) ...[
          section(
            const SectionHeading(
              eyebrow: 'Meet the makers',
              title: 'Featured weavers',
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: 248,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: sidePadding,
              itemCount: state.featuredVendors.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
              itemBuilder: (context, index) {
                final vendor = state.featuredVendors[index];
                return FeaturedVendorCard(
                  vendor: vendor,
                  onTap: () =>
                      context.push(AppRoutes.vendorStorefrontPath(vendor.id)),
                );
              },
            ),
          ),
          sectionGap,
        ],
        if (state.edits.isNotEmpty) ...[
          section(
            const SectionHeading(
              eyebrow: 'Curated for the season',
              title: 'Seasonal edits',
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          for (final edit in state.edits)
            Padding(
              padding: EdgeInsets.fromLTRB(gutter, 0, gutter, AppSpacing.md),
              child: SeasonalEditCard(
                edit: edit,
                onTap: () => context.push(
                  AppRoutes.productListingPath(
                    title: edit.title,
                    editId: edit.id,
                  ),
                ),
              ),
            ),
        ],
      ],
    );
  }

  static void _openBanner(BuildContext context, PromoBanner banner) {
    final location = switch (banner.targetType) {
      BannerTargetType.category => AppRoutes.productListingPath(
        title: banner.title,
        categoryId: banner.targetId,
      ),
      BannerTargetType.edit => AppRoutes.productListingPath(
        title: banner.title,
        editId: banner.targetId,
      ),
      BannerTargetType.vendor => AppRoutes.vendorStorefrontPath(
        banner.targetId,
      ),
      BannerTargetType.product => AppRoutes.productDetailsPath(banner.targetId),
    };
    context.push(location);
  }
}
