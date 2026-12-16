import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/utils/price_formatter.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/cart.dart';
import '../cubit/cart_cubit.dart';
import '../widgets/cart_item_tile.dart';
import '../widgets/price_summary_card.dart';

/// Bag tab: items grouped by vendor, quantities and the price summary.
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gutter = AppSpacing.pageGutter(MediaQuery.sizeOf(context).width);
    return BlocConsumer<CartCubit, CartState>(
      listenWhen: (previous, current) =>
          current.notice != null && current.notice != previous.notice,
      listener: (context, state) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(state.notice!)));
      },
      builder: (context, state) {
        final cubit = context.read<CartCubit>();
        final cart = state.cart;
        final header = Padding(
          padding: EdgeInsets.fromLTRB(gutter, AppSpacing.lg, gutter, 0),
          child: SectionHeading(
            eyebrow: 'Bag',
            title: 'Your bag',
            subtitle: cart.isEmpty
                ? null
                : '${cart.itemCount} ${cart.itemCount == 1 ? 'item' : 'items'}',
          ),
        );
        return Scaffold(
          body: SafeArea(
            bottom: false,
            child: switch (state.status) {
              CartStatus.loading => const Center(child: AppLoadingIndicator()),
              CartStatus.failure => AppErrorView(
                message: state.errorMessage ?? 'Something unexpected happened.',
                onRetry: cubit.watch,
              ),
              CartStatus.ready when cart.isEmpty => Column(
                children: [
                  header,
                  Expanded(
                    child: AppEmptyView(
                      icon: Icons.shopping_bag_outlined,
                      title: 'Your bag is empty',
                      message:
                          'Handwoven sarees, kurtis and more are waiting '
                          'for you.',
                      actionLabel: 'Start shopping',
                      onAction: () => context.go(AppRoutes.home),
                    ),
                  ),
                ],
              ),
              CartStatus.ready => ListView(
                padding: const EdgeInsets.only(bottom: AppSpacing.xl),
                children: [
                  header,
                  const SizedBox(height: AppSpacing.md),
                  if (cart.amountToFreeShippingPaise > 0)
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        gutter,
                        0,
                        gutter,
                        AppSpacing.md,
                      ),
                      child: _FreeShippingNote(cart: cart),
                    ),
                  for (final group in cart.vendorGroups)
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        gutter,
                        0,
                        gutter,
                        AppSpacing.md,
                      ),
                      child: _VendorGroupCard(group: group, cubit: cubit),
                    ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: gutter),
                    child: PriceSummaryCard(cart: cart),
                  ),
                ],
              ),
            },
          ),
          bottomNavigationBar: state.status == CartStatus.ready && !cart.isEmpty
              ? _CheckoutBar(
                  cart: cart,
                  // Nothing to buy when every piece has sold out.
                  onCheckout: cart.itemCount == 0
                      ? null
                      : () => context.push(AppRoutes.checkout),
                )
              : null,
        );
      },
    );
  }
}

class _FreeShippingNote extends StatelessWidget {
  const _FreeShippingNote({required this.cart});

  final Cart cart;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.goldSoft,
        borderRadius: AppRadius.mdAll,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Row(
          children: [
            const Icon(
              Icons.local_shipping_outlined,
              color: AppColors.maroon,
              size: 20,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                'Add ${PriceFormatter.format(cart.amountToFreeShippingPaise)} '
                'more for free delivery',
                style: AppTypography.labelMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VendorGroupCard extends StatelessWidget {
  const _VendorGroupCard({required this.group, required this.cubit});

  final VendorCartGroup group;
  final CartCubit cubit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GestureDetector(
            onTap: () =>
                context.push(AppRoutes.vendorStorefrontPath(group.vendorId)),
            child: Row(
              children: [
                const Icon(
                  Icons.storefront_outlined,
                  color: AppColors.gold,
                  size: 20,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    group.vendorName,
                    style: AppTypography.titleSmall,
                  ),
                ),
                Text('Ships separately', style: AppTypography.bodySmall),
              ],
            ),
          ),
          const Divider(height: AppSpacing.lg),
          for (final (index, item) in group.items.indexed) ...[
            if (index > 0) const SizedBox(height: AppSpacing.md),
            CartItemTile(
              item: item,
              onTap: () =>
                  context.push(AppRoutes.productDetailsPath(item.product.id)),
              onIncrement: () => cubit.increment(item),
              onDecrement: () => cubit.decrement(item),
              onRemove: () => cubit.remove(item),
            ),
          ],
        ],
      ),
    );
  }
}

class _CheckoutBar extends StatelessWidget {
  const _CheckoutBar({required this.cart, required this.onCheckout});

  final Cart cart;
  final VoidCallback? onCheckout;

  @override
  Widget build(BuildContext context) {
    final gutter = AppSpacing.pageGutter(MediaQuery.sizeOf(context).width);
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.ivory,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          gutter,
          AppSpacing.sm,
          gutter,
          AppSpacing.sm,
        ),
        child: Row(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  PriceFormatter.format(cart.totalPaise),
                  style: AppTypography.titleMedium,
                ),
                Text('Total to pay', style: AppTypography.bodySmall),
              ],
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: AppButton.primary(
                label: 'Checkout',
                onPressed: onCheckout,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
