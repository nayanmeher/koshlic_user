import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../catalog/domain/entities/product.dart';
import '../cubit/product_details_cubit.dart';
import '../widgets/product_gallery.dart';
import '../widgets/variant_picker.dart';
import '../widgets/weaver_story_card.dart';

/// Product page: gallery, price, variant picker, story and add to bag.
class ProductDetailsScreen extends StatelessWidget {
  const ProductDetailsScreen({super.key, required this.productId});

  final String productId;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProductDetailsCubit, ProductDetailsState>(
      listenWhen: (previous, current) =>
          (current.notice != null && current.notice != previous.notice) ||
          current.addedToBagCount != previous.addedToBagCount,
      listener: (context, state) {
        final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
        if (state.notice != null) {
          messenger.showSnackBar(SnackBar(content: Text(state.notice!)));
        } else {
          messenger.showSnackBar(
            SnackBar(
              content: const Text('Added to your bag'),
              action: SnackBarAction(
                label: 'View bag',
                onPressed: () => context.go(AppRoutes.cart),
              ),
            ),
          );
        }
      },
      builder: (context, state) {
        final product = state.product;
        return Scaffold(
          appBar: AppBar(
            actions: [
              IconButton(
                tooltip: 'Bag',
                onPressed: () => context.go(AppRoutes.cart),
                icon: const Icon(Icons.shopping_bag_outlined),
              ),
            ],
          ),
          body: switch (state.status) {
            ProductDetailsStatus.loading => const Center(
              child: AppLoadingIndicator(),
            ),
            ProductDetailsStatus.failure => AppErrorView(
              title: 'Could not open this piece',
              message: state.errorMessage ?? 'Something unexpected happened.',
              onRetry: context.read<ProductDetailsCubit>().load,
            ),
            ProductDetailsStatus.ready => _Details(
              state: state,
              product: product!,
            ),
          },
          bottomNavigationBar: product == null
              ? null
              : _BuyBar(state: state, product: product),
        );
      },
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.state, required this.product});

  final ProductDetailsState state;
  final Product product;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProductDetailsCubit>();
    final gutter = AppSpacing.pageGutter(MediaQuery.sizeOf(context).width);
    final variant = state.selectedVariant;
    final vendor = state.vendor;
    const gap = SizedBox(height: AppSpacing.lg);

    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      children: [
        ProductGallery(
          media: product.media,
          overlay: Align(
            alignment: Alignment.topRight,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: WishlistHeartButton(
                isWishlisted: state.isWishlisted,
                onPressed: cubit.toggleWishlist,
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(gutter, AppSpacing.lg, gutter, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () => context.push(
                  AppRoutes.vendorStorefrontPath(product.vendorId),
                ),
                child: Text(
                  product.vendorName.toUpperCase(),
                  style: AppTypography.overline,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(product.name, style: AppTypography.headlineMedium),
              const SizedBox(height: AppSpacing.sm),
              PriceTag(
                pricePaise: variant?.pricePaise ?? product.pricePaise,
                mrpPaise: product.mrpPaise,
                large: true,
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text('Inclusive of all taxes', style: AppTypography.bodySmall),
              gap,
              if (product.colours.isNotEmpty) ...[
                ColourPicker(
                  colours: product.colours,
                  selected: state.selectedColour,
                  onSelected: cubit.selectColour,
                ),
                gap,
              ],
              if (product.hasSizes) ...[
                SizePicker(
                  sizes: product.sizes,
                  selected: state.selectedSize,
                  isAvailable: state.isSizeAvailable,
                  onSelected: cubit.selectSize,
                ),
                gap,
              ],
              _StockNote(product: product, state: state),
              const Divider(height: AppSpacing.xl),
              Text('About this piece', style: AppTypography.titleLarge),
              const SizedBox(height: AppSpacing.sm),
              Text(product.description, style: AppTypography.bodyLarge),
              gap,
              for (final (label, value) in [
                ('Fabric', product.fabric),
                ('Weave', product.weave),
                ('Woven in', product.origin),
              ])
                if (value.isNotEmpty) _FactRow(label: label, value: value),
              if (product.careInstructions.isNotEmpty) ...[
                const Divider(height: AppSpacing.xl),
                Text('Care', style: AppTypography.titleLarge),
                const SizedBox(height: AppSpacing.sm),
                for (final line in product.careInstructions)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 7, right: 10),
                          child: SizedBox.square(
                            dimension: 5,
                            child: ColoredBox(color: AppColors.gold),
                          ),
                        ),
                        Expanded(
                          child: Text(line, style: AppTypography.bodyMedium),
                        ),
                      ],
                    ),
                  ),
              ],
              if (vendor != null) ...[
                gap,
                WeaverStoryCard(
                  vendor: vendor,
                  onVisitStorefront: () =>
                      context.push(AppRoutes.vendorStorefrontPath(vendor.id)),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _StockNote extends StatelessWidget {
  const _StockNote({required this.product, required this.state});

  final Product product;
  final ProductDetailsState state;

  @override
  Widget build(BuildContext context) {
    final variant = state.selectedVariant;
    final String text;
    final Color colour;
    if (!product.isInStock) {
      (text, colour) = ('Sold out', AppColors.error);
    } else if (variant == null) {
      return const SizedBox.shrink();
    } else if (!variant.isInStock) {
      (text, colour) = ('Sold out in this colour', AppColors.error);
    } else if (variant.stock <= 3) {
      (text, colour) = ('Only ${variant.stock} left', AppColors.maroon);
    } else {
      (text, colour) = ('In stock, ships in 3–5 days', AppColors.success);
    }
    return Text(text, style: AppTypography.labelMedium.copyWith(color: colour));
  }
}

class _FactRow extends StatelessWidget {
  const _FactRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 96,
            child: Text(label, style: AppTypography.bodyMedium),
          ),
          Expanded(child: Text(value, style: AppTypography.titleSmall)),
        ],
      ),
    );
  }
}

class _BuyBar extends StatelessWidget {
  const _BuyBar({required this.state, required this.product});

  final ProductDetailsState state;
  final Product product;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProductDetailsCubit>();
    final gutter = AppSpacing.pageGutter(MediaQuery.sizeOf(context).width);
    final variant = state.selectedVariant;
    final soldOut =
        !product.isInStock || (variant != null && !variant.isInStock);
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.ivory,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            gutter,
            AppSpacing.sm,
            gutter,
            AppSpacing.sm,
          ),
          child: Row(
            children: [
              OutlinedButton(
                onPressed: cubit.toggleWishlist,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(56, 52),
                  padding: EdgeInsets.zero,
                ),
                child: Icon(
                  state.isWishlisted
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  semanticLabel: state.isWishlisted
                      ? 'Remove from wishlist'
                      : 'Add to wishlist',
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppButton.primary(
                  label: soldOut ? 'Sold out' : 'Add to bag',
                  icon: soldOut ? null : Icons.shopping_bag_outlined,
                  isLoading: state.isAddingToBag,
                  onPressed: soldOut ? null : cubit.addToBag,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
