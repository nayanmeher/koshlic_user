import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/price_formatter.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/order.dart';
import '../cubit/orders_cubit.dart';

/// Order history, newest first.
class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gutter = AppSpacing.pageGutter(MediaQuery.sizeOf(context).width);
    final cubit = context.read<OrdersCubit>();
    return Scaffold(
      appBar: AppBar(title: const Text('My orders')),
      body: BlocBuilder<OrdersCubit, OrdersState>(
        builder: (context, state) => switch (state.status) {
          OrdersStatus.loading => const AppLoadingView(),
          OrdersStatus.signedOut => AppEmptyView(
            icon: Icons.receipt_long_outlined,
            title: 'Sign in to see your orders',
            message: 'Your orders are kept in your Koshalic account.',
            actionLabel: 'Sign in',
            onAction: () async {
              await context.push(AppRoutes.signIn);
              if (!cubit.isClosed) await cubit.load();
            },
          ),
          OrdersStatus.failure => AppErrorView(
            message: state.errorMessage ?? 'Something unexpected happened.',
            onRetry: cubit.load,
          ),
          OrdersStatus.ready when state.orders.isEmpty => AppEmptyView(
            icon: Icons.receipt_long_outlined,
            title: 'No orders yet',
            message: 'Orders you place will appear here.',
            actionLabel: 'Start shopping',
            onAction: () => context.go(AppRoutes.home),
          ),
          OrdersStatus.ready => ListView.separated(
            padding: EdgeInsets.all(gutter),
            itemCount: state.orders.length,
            separatorBuilder: (_, _) => AppSpacing.gapMd,
            itemBuilder: (context, index) =>
                _OrderCard(order: state.orders[index]),
          ),
        },
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final others = order.lines.length - 1;
    return Material(
      color: AppColors.white,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.lgAll,
        side: BorderSide(color: AppColors.divider),
      ),
      child: InkWell(
        onTap: () => context.push(AppRoutes.orderDetailsPath(order.id)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                order.status.label.toUpperCase(),
                style: AppTypography.overline,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '${order.lines.first.productName}'
                '${others > 0 ? ' and $others more' : ''}',
                style: AppTypography.titleSmall,
              ),
              const SizedBox(height: AppSpacing.xxs),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${order.number} · '
                      '${DateFormatter.format(order.placedAt)}',
                      style: AppTypography.bodySmall,
                    ),
                  ),
                  Text(
                    PriceFormatter.format(order.totalPaise),
                    style: AppTypography.titleSmall,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
