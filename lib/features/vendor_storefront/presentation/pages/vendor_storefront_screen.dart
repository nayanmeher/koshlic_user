import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../catalog/domain/entities/vendor.dart';
import '../cubit/vendor_storefront_cubit.dart';
import '../widgets/rating_stars.dart';

/// A vendor's storefront: banner, story, rating and catalogue.
class VendorStorefrontScreen extends StatelessWidget {
  const VendorStorefrontScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gutter = AppSpacing.pageGutter(MediaQuery.sizeOf(context).width);
    return BlocConsumer<VendorStorefrontCubit, VendorStorefrontState>(
      listenWhen: (previous, current) =>
          current.notice != null && current.notice != previous.notice,
      listener: (context, state) =>
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.notice!))),
      builder: (context, state) {
        final cubit = context.read<VendorStorefrontCubit>();
        final vendor = state.vendor;
        return Scaffold(
          appBar: AppBar(title: Text(vendor?.name ?? '')),
          body: switch (state.status) {
            VendorStorefrontStatus.loading => const Center(
              child: AppLoadingIndicator(),
            ),
            VendorStorefrontStatus.failure => AppErrorView(
              message: state.errorMessage ?? 'Something unexpected happened.',
              onRetry: cubit.load,
            ),
            VendorStorefrontStatus.ready => CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: _VendorHeader(
                    vendor: vendor!,
                    productCount: state.products.length,
                    gutter: gutter,
                  ),
                ),
                if (state.products.isEmpty)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: AppEmptyView(
                      icon: Icons.inventory_2_outlined,
                      title: 'No pieces listed yet',
                      message: 'This weaver is preparing their first pieces.',
                    ),
                  )
                else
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
                        imagePlaceholderLabel:
                            product.coverImage.placeholderLabel,
                        imageUrl: product.coverImage.url,
                        badge: product.isInStock ? null : 'Sold out',
                        isWishlisted: state.wishlistIds.contains(product.id),
                        onWishlistToggle: () =>
                            cubit.toggleWishlist(product.id),
                        onTap: () => context.push(
                          AppRoutes.productDetailsPath(product.id),
                        ),
                      );
                    },
                  ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height:
                        AppSpacing.xl + MediaQuery.paddingOf(context).bottom,
                  ),
                ),
              ],
            ),
          },
        );
      },
    );
  }
}

class _VendorHeader extends StatelessWidget {
  const _VendorHeader({
    required this.vendor,
    required this.productCount,
    required this.gutter,
  });

  final Vendor vendor;
  final int productCount;
  final double gutter;

  static const double _logoSize = 80;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            ProductImage(
              placeholderLabel: vendor.bannerPlaceholderLabel,
              imageUrl: vendor.bannerUrl,
              aspectRatio: 2.4,
              borderRadius: BorderRadius.zero,
            ),
            Positioned(
              left: gutter,
              bottom: -_logoSize / 2,
              child: Container(
                width: _logoSize,
                height: _logoSize,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: AppColors.ivory,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.gold),
                ),
                child: ProductImage(
                  placeholderLabel: '',
                  imageUrl: vendor.logoUrl,
                  aspectRatio: 1,
                  borderRadius: AppRadius.pillAll,
                ),
              ),
            ),
          ],
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            gutter,
            _logoSize / 2 + AppSpacing.md,
            gutter,
            AppSpacing.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(vendor.name, style: AppTypography.headlineMedium),
              const SizedBox(height: AppSpacing.xxs),
              Text(vendor.tagline, style: AppTypography.bodyMedium),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xxs,
                children: [
                  RatingStars(rating: vendor.rating),
                  Text(
                    '${vendor.rating.toStringAsFixed(1)} '
                    '(${vendor.reviewCount} reviews)',
                    style: AppTypography.labelMedium,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: [
                  const Icon(
                    Icons.place_outlined,
                    size: 16,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(width: AppSpacing.xxs),
                  Expanded(
                    child: Text(
                      vendor.locationAndHeritage,
                      style: AppTypography.bodySmall,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(vendor.story, style: AppTypography.bodyLarge),
              const SizedBox(height: AppSpacing.lg),
              SectionHeading(
                eyebrow: 'The collection',
                title:
                    '$productCount '
                    '${productCount == 1 ? 'piece' : 'pieces'}',
              ),
            ],
          ),
        ),
      ],
    );
  }
}
