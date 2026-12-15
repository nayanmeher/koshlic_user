import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../catalog/domain/entities/product.dart';
import '../cubit/wishlist_cubit.dart';
import '../widgets/variant_choice_sheet.dart';

/// Wishlist tab: saved pieces, with move-to-bag and remove.
class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  static const double _buttonHeight = 52;

  @override
  Widget build(BuildContext context) {
    final gutter = AppSpacing.pageGutter(MediaQuery.sizeOf(context).width);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: BlocConsumer<WishlistCubit, WishlistState>(
          listenWhen: (previous, current) =>
              current.notice != null && current.notice != previous.notice,
          listener: (context, state) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(state.notice!)));
          },
          builder: (context, state) {
            final cubit = context.read<WishlistCubit>();
            final count = state.products.length;
            final header = SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  gutter,
                  AppSpacing.lg,
                  gutter,
                  AppSpacing.lg,
                ),
                child: SectionHeading(
                  eyebrow: 'Wishlist',
                  title: 'Saved for later',
                  subtitle: state.status == WishlistStatus.ready && count > 0
                      ? '$count ${count == 1 ? 'piece' : 'pieces'}'
                      : null,
                ),
              ),
            );
            return CustomScrollView(
              slivers: [
                header,
                ...switch (state.status) {
                  WishlistStatus.loading => [
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(child: AppLoadingIndicator()),
                    ),
                  ],
                  WishlistStatus.failure => [
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: AppErrorView(
                        message:
                            state.errorMessage ??
                            'Something unexpected happened.',
                        onRetry: cubit.watch,
                      ),
                    ),
                  ],
                  WishlistStatus.ready when count == 0 => [
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: AppEmptyView(
                        icon: Icons.favorite_border_rounded,
                        title: 'Your wishlist is empty',
                        message: 'Tap the heart on any piece to save it here.',
                        actionLabel: 'Discover pieces',
                        onAction: () => context.go(AppRoutes.home),
                      ),
                    ),
                  ],
                  WishlistStatus.ready => [
                    SliverProductGrid(
                      gutter: gutter,
                      extraHeight: _buttonHeight + AppSpacing.sm,
                      itemCount: count,
                      itemBuilder: (context, index) => _WishlistTile(
                        product: state.products[index],
                        isMoving: state.movingProductIds.contains(
                          state.products[index].id,
                        ),
                      ),
                    ),
                    const SliverToBoxAdapter(
                      child: SizedBox(height: AppSpacing.xl),
                    ),
                  ],
                },
              ],
            );
          },
        ),
      ),
    );
  }
}

class _WishlistTile extends StatelessWidget {
  const _WishlistTile({required this.product, required this.isMoving});

  final Product product;
  final bool isMoving;

  Future<void> _moveToBag(BuildContext context) async {
    final cubit = context.read<WishlistCubit>();
    final inStock = product.variants.where((v) => v.isInStock).toList();
    final variant = inStock.length == 1
        ? inStock.single
        : await VariantChoiceSheet.show(context, product);
    if (variant != null) await cubit.moveToBag(product, variant);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<WishlistCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProductCard(
          name: product.name,
          vendorName: product.vendorName,
          pricePaise: product.pricePaise,
          mrpPaise: product.mrpPaise,
          imagePlaceholderLabel: product.coverImage.placeholderLabel,
          imageUrl: product.coverImage.url,
          badge: product.isInStock ? null : 'Sold out',
          isWishlisted: true,
          onWishlistToggle: () => cubit.remove(product.id),
          onTap: () => context.push(AppRoutes.productDetailsPath(product.id)),
        ),
        const Spacer(),
        SizedBox(
          height: WishlistScreen._buttonHeight,
          child: AppButton.secondary(
            label: product.isInStock ? 'Move to bag' : 'Sold out',
            isLoading: isMoving,
            onPressed: product.isInStock ? () => _moveToBag(context) : null,
          ),
        ),
      ],
    );
  }
}
