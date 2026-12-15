part of 'notifications_cubit.dart';

enum NotificationsStatus { loading, ready, failure }

final class NotificationsState extends Equatable {
  const NotificationsState({
    this.status = NotificationsStatus.loading,
    this.notifications = const [],
    this.errorMessage,
  });

  final NotificationsStatus status;
  final List<AppNotification> notifications;
  final String? errorMessage;

  int get unreadCount => notifications.where((n) => !n.isRead).length;

  @override
  List<Object?> get props => [status, notifications, errorMessage];
}
