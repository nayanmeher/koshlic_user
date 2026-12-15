import '../../domain/entities/app_notification.dart';
import '../../domain/repositories/notification_repository.dart';

/// Holds sample notifications on the device until push and order updates
/// exist. Times are relative to when the repository is created.
class InMemoryNotificationRepository implements NotificationRepository {
  InMemoryNotificationRepository({
    List<AppNotification>? notifications,
    DateTime Function() clock = DateTime.now,
  }) : _notifications = notifications ?? _sample(clock());

  List<AppNotification> _notifications;

  @override
  Future<List<AppNotification>> getNotifications() async =>
      [..._notifications]..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  @override
  Future<void> markRead(String id) async {
    _notifications = [
      for (final n in _notifications) n.id == id ? n.markedRead() : n,
    ];
  }

  @override
  Future<void> markAllRead() async {
    _notifications = [for (final n in _notifications) n.markedRead()];
  }

  static List<AppNotification> _sample(DateTime now) => [
    AppNotification(
      id: 'n-festive',
      kind: NotificationKind.offer,
      title: 'The Festive Edit is here',
      body: 'Silk Bomkai and bandha sarees, hand-picked for the season.',
      createdAt: now.subtract(const Duration(hours: 2)),
    ),
    AppNotification(
      id: 'n-arrivals',
      kind: NotificationKind.newArrival,
      title: 'New from Sonepur Silk Looms',
      body: 'A Bomkai silk saree with a woven fish motif pallu just arrived.',
      createdAt: now.subtract(const Duration(days: 1)),
    ),
    AppNotification(
      id: 'n-welcome',
      kind: NotificationKind.account,
      title: 'Welcome to Koshalic',
      body: 'Save pieces you love to your wishlist and find them any time.',
      createdAt: now.subtract(const Duration(days: 3)),
      isRead: true,
    ),
  ];
}
