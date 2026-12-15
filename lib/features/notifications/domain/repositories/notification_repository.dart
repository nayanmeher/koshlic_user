import '../entities/app_notification.dart';

/// In-app notifications. Methods throw a `Failure` on error.
abstract interface class NotificationRepository {
  /// Newest first.
  Future<List<AppNotification>> getNotifications();

  Future<void> markRead(String id);

  Future<void> markAllRead();
}
