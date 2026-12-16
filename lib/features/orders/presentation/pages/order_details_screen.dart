import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/theme.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/price_formatter.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/order.dart';
import '../cubit/order_details_cubit.dart';

/// One order: its status, pieces, delivery address and price.
class OrderDetailsScreen extends StatelessWidget {
  const OrderDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Order details')),
      body: BlocBuilder<OrderDetailsCubit, OrderDetailsState>(
        builder: (context, state) => switch (state) {
          OrderDetailsLoading() => const AppLoadingView(),
          OrderDetailsFailed(:final message) => AppErrorView(
            message: message,
            onRetry: context.read<OrderDetailsCubit>().load,
          ),
          OrderDetailsReady(:final order) => _Details(order: order),
        },
      ),
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final gutter = AppSpacing.pageGutter(MediaQuery.sizeOf(context).width);
    final address = order.address;
    return ListView(
      padding: EdgeInsets.fromLTRB(
        gutter,
        AppSpacing.md,
        gutter,
        AppSpacing.xl,
      ),
      children: [
        SectionHeading(
          eyebrow: order.status.label,
          title: order.number,
          subtitle: 'Placed on ${DateFormatter.format(order.placedAt)}',
        ),
        if (order.status == OrderStatus.pending) ...[
          AppSpacing.gapSm,
          Text(
            'Your order is saved. Nothing has been charged: online payment '
            'is not available yet.',
            style: AppTypography.bodyMedium,
          ),
        ],
        AppSpacing.gapLg,
        for (final line in order.lines) _OrderLineRow(line: line),
        const Divider(),
        AppSpacing.gapMd,
        Text('Delivering to', style: AppTypography.titleMedium),
        AppSpacing.gapXs,
        Text(
          [address.fullName, ...address.lines, address.phone].join('\n'),
          style: AppTypography.bodyMedium,
        ),
        AppSpacing.gapLg,
        PriceBreakdownCard(
          title: 'Price details',
          lines: [
            PriceLine('Items', PriceFormatter.format(order.subtotalPaise)),
            PriceLine.delivery(order.deliveryFeePaise),
          ],
          totalPaise: order.totalPaise,
        ),
      ],
    );
  }
}

class _OrderLineRow extends StatelessWidget {
  const _OrderLineRow({required this.line});

  final OrderLine line;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(line.productName, style: AppTypography.titleSmall),
                Text(
                  [
                    ?line.variantLabel,
                    'Qty ${line.quantity}',
                    line.vendorName,
                  ].join(' · '),
                  style: AppTypography.bodySmall,
                ),
              ],
            ),
          ),
          AppSpacing.gapMd,
          Text(
            PriceFormatter.format(line.totalPaise),
            style: AppTypography.titleSmall,
          ),
        ],
      ),
    );
  }
}
