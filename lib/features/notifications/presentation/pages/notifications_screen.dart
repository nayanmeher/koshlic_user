import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/app_notification.dart';
import '../cubit/notifications_cubit.dart';

/// In-app notifications, newest first, with unread markers.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key, this.clock = DateTime.now});

  /// Source of "now" for relative times; replaced in tests.
  final DateTime Function() clock;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NotificationsCubit, NotificationsState>(
      builder: (context, state) {
        final cubit = context.read<NotificationsCubit>();
        return Scaffold(
          appBar: AppBar(
            title: const Text('Notifications'),
            actions: [
              if (state.unreadCount > 0)
                AppButton.text(
                  label: 'Mark all read',
                  onPressed: cubit.markAllRead,
                ),
              const SizedBox(width: AppSpacing.xs),
            ],
          ),
          body: switch (state.status) {
            NotificationsStatus.loading => const Center(
              child: AppLoadingIndicator(),
            ),
            NotificationsStatus.failure => AppErrorView(
              message: state.errorMessage ?? 'Something unexpected happened.',
              onRetry: cubit.load,
            ),
            NotificationsStatus.ready when state.notifications.isEmpty =>
              const AppEmptyView(
                icon: Icons.notifications_none_rounded,
                title: 'No notifications yet',
                message: 'Order updates and new arrivals will appear here.',
              ),
            NotificationsStatus.ready => ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              itemCount: state.notifications.length,
              separatorBuilder: (_, _) => const Divider(indent: 72),
              itemBuilder: (context, index) {
                final notification = state.notifications[index];
                return _NotificationTile(
                  notification: notification,
                  now: clock(),
                  onTap: () => cubit.markRead(notification.id),
                );
              },
            ),
          },
        );
      },
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.notification,
    required this.now,
    required this.onTap,
  });

  final AppNotification notification;
  final DateTime now;
  final VoidCallback onTap;

  static IconData _icon(NotificationKind kind) => switch (kind) {
    NotificationKind.order => Icons.local_shipping_outlined,
    NotificationKind.offer => Icons.local_offer_outlined,
    NotificationKind.newArrival => Icons.auto_awesome_outlined,
    NotificationKind.account => Icons.person_outline_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final unread = !notification.isRead;
    return Semantics(
      label: unread ? 'Unread' : null,
      child: InkWell(
        onTap: onTap,
        child: Container(
          color: unread ? AppColors.goldSoft.withValues(alpha: 0.5) : null,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: AppColors.maroonSoft,
                child: Icon(
                  _icon(notification.kind),
                  color: AppColors.maroon,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            style: unread
                                ? AppTypography.titleSmall
                                : AppTypography.labelMedium,
                          ),
                        ),
                        Text(
                          relativeTime(notification.createdAt, now),
                          style: AppTypography.bodySmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(notification.body, style: AppTypography.bodyMedium),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: AnimatedOpacity(
                  opacity: unread ? 1 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: const SizedBox.square(
                    dimension: 8,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.maroon,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Just now", "5m", "3h", "2d", or the date for anything older than a
/// week.
String relativeTime(DateTime time, DateTime now) {
  final age = now.difference(time);
  if (age.inMinutes < 1) return 'Just now';
  if (age.inHours < 1) return '${age.inMinutes}m';
  if (age.inDays < 1) return '${age.inHours}h';
  if (age.inDays < 7) return '${age.inDays}d';
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${time.day} ${months[time.month - 1]}';
}
