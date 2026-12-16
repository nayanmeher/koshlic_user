import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/utils/price_formatter.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../addresses/domain/entities/address.dart';
import '../../../cart/domain/entities/cart_item.dart';
import '../cubit/checkout_cubit.dart';

/// Delivery address, order summary and the button that places the order.
class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gutter = AppSpacing.pageGutter(MediaQuery.sizeOf(context).width);
    return BlocConsumer<CheckoutCubit, CheckoutState>(
      listenWhen: (previous, current) =>
          previous.status != current.status || current.notice != null,
      listener: (context, state) {
        if (state.status == CheckoutStatus.placed) {
          context.pushReplacement(AppRoutes.orderDetailsPath(state.orderId!));
        } else if (state.notice != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.notice!)));
        }
      },
      builder: (context, state) {
        final cubit = context.read<CheckoutCubit>();
        final isPlacing =
            state.status == CheckoutStatus.placing ||
            state.status == CheckoutStatus.placed;
        final hasItems = state.cart.itemCount > 0;
        return Scaffold(
          appBar: AppBar(title: const Text('Checkout')),
          body: switch (state.status) {
            CheckoutStatus.loading => const AppLoadingView(),
            CheckoutStatus.signedOut => AppEmptyView(
              icon: Icons.person_outline_rounded,
              title: 'Sign in to check out',
              message: 'Your bag comes with you when you sign in.',
              actionLabel: 'Sign in',
              onAction: () async {
                await context.push(AppRoutes.signIn);
                if (!cubit.isClosed) await cubit.load();
              },
            ),
            CheckoutStatus.failure => AppErrorView(
              message: state.errorMessage ?? 'Something unexpected happened.',
              onRetry: cubit.load,
            ),
            _ when !hasItems && !isPlacing => AppEmptyView(
              icon: Icons.shopping_bag_outlined,
              title: 'Nothing to check out',
              message:
                  'If you just placed an order, you can find it in '
                  'My orders.',
              actionLabel: 'My orders',
              onAction: () => context.pushReplacement(AppRoutes.orders),
            ),
            _ => ListView(
              padding: EdgeInsets.fromLTRB(
                gutter,
                AppSpacing.md,
                gutter,
                AppSpacing.xl,
              ),
              children: [
                Text('Deliver to', style: AppTypography.titleMedium),
                AppSpacing.gapSm,
                _AddressPicker(state: state, cubit: cubit),
                AppSpacing.gapLg,
                Text('Your pieces', style: AppTypography.titleMedium),
                AppSpacing.gapSm,
                for (final item in state.cart.items)
                  if (item.quantity > 0) _ItemRow(item: item),
                AppSpacing.gapSm,
                PriceBreakdownCard(
                  title: 'Price details',
                  lines: [
                    PriceLine(
                      'Items',
                      PriceFormatter.format(state.cart.subtotalPaise),
                    ),
                    PriceLine.delivery(state.cart.deliveryFeePaise),
                  ],
                  totalPaise: state.cart.totalPaise,
                ),
                AppSpacing.gapMd,
                Text(
                  'Online payment is not available yet. Your order will be '
                  'saved as payment pending, and nothing is charged.',
                  style: AppTypography.bodySmall,
                ),
              ],
            ),
          },
          bottomNavigationBar:
              isPlacing || (state.status == CheckoutStatus.ready && hasItems)
              ? SafeArea(
                  minimum: EdgeInsets.fromLTRB(
                    gutter,
                    AppSpacing.sm,
                    gutter,
                    AppSpacing.sm,
                  ),
                  child: AppButton.primary(
                    label:
                        'Place order · '
                        '${PriceFormatter.format(state.cart.totalPaise)}',
                    isLoading: isPlacing,
                    onPressed: isPlacing || state.canPlaceOrder
                        ? cubit.placeOrder
                        : null,
                  ),
                )
              : null,
        );
      },
    );
  }
}

class _AddressPicker extends StatelessWidget {
  const _AddressPicker({required this.state, required this.cubit});

  final CheckoutState state;
  final CheckoutCubit cubit;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.lgAll,
        side: BorderSide(color: AppColors.divider),
      ),
      child: RadioGroup<String>(
        groupValue: state.addressId,
        onChanged: (id) {
          if (id != null) cubit.chooseAddress(id);
        },
        child: Column(
          children: [
            for (final address in state.addresses) ...[
              RadioListTile<String>(
                value: address.id!,
                title: Text(_title(address), style: AppTypography.titleSmall),
                subtitle: Text(
                  [...address.lines, address.phone].join('\n'),
                  style: AppTypography.bodySmall,
                ),
              ),
              const Divider(),
            ],
            ListTile(
              leading: const Icon(Icons.add_rounded, color: AppColors.maroon),
              title: Text('Add an address', style: AppTypography.bodyLarge),
              onTap: state.status == CheckoutStatus.ready
                  ? () async {
                      final id = await context.push<String>(
                        AppRoutes.addressFormPath(),
                      );
                      if (id != null && !cubit.isClosed) {
                        await cubit.addressAdded(id);
                      }
                    }
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  static String _title(Address address) =>
      [address.fullName, ?address.label].join(' · ');
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({required this.item});

  final CartItem item;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.product.name, style: AppTypography.titleSmall),
                Text(
                  '${item.variant.label} · Qty ${item.quantity} · '
                  '${item.product.vendorName}',
                  style: AppTypography.bodySmall,
                ),
              ],
            ),
          ),
          AppSpacing.gapMd,
          Text(
            PriceFormatter.format(item.lineTotalPaise),
            style: AppTypography.titleSmall,
          ),
        ],
      ),
    );
  }
}
