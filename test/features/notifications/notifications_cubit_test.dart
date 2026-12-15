import 'package:flutter_test/flutter_test.dart';
import 'package:koshilc_user/features/notifications/data/repositories/in_memory_notification_repository.dart';
import 'package:koshilc_user/features/notifications/domain/repositories/notification_repository.dart';
import 'package:koshilc_user/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:koshilc_user/features/notifications/presentation/pages/notifications_screen.dart';
import 'package:mocktail/mocktail.dart';

class _MockNotificationRepository extends Mock
    implements NotificationRepository {}

void main() {
  final now = DateTime(2026, 12, 15, 12);

  test('loads newest first with unread counted', () async {
    final cubit = NotificationsCubit(
      InMemoryNotificationRepository(clock: () => now),
    );
    await cubit.load();
    expect(cubit.state.status, NotificationsStatus.ready);
    expect(cubit.state.notifications.first.id, 'n-festive');
    expect(cubit.state.unreadCount, 2);
    await cubit.close();
  });

  test('markRead and markAllRead update the list and repository', () async {
    final repository = InMemoryNotificationRepository(clock: () => now);
    final cubit = NotificationsCubit(repository);
    await cubit.load();
    await cubit.markRead('n-festive');
    expect(cubit.state.unreadCount, 1);
    await cubit.markAllRead();
    expect(cubit.state.unreadCount, 0);
    final stored = await repository.getNotifications();
    expect(stored.every((n) => n.isRead), isTrue);
    await cubit.close();
  });

  test('restores the list when marking read fails', () async {
    final real = InMemoryNotificationRepository(clock: () => now);
    final repository = _MockNotificationRepository();
    when(repository.getNotifications)
        .thenAnswer((_) => real.getNotifications());
    when(repository.markAllRead).thenThrow(Exception('offline'));
    final cubit = NotificationsCubit(repository);
    await cubit.load();
    await cubit.markAllRead();
    expect(cubit.state.unreadCount, 2);
    await cubit.close();
  });

  test('relativeTime labels', () {
    expect(relativeTime(now, now), 'Just now');
    expect(relativeTime(now.subtract(const Duration(minutes: 5)), now), '5m');
    expect(relativeTime(now.subtract(const Duration(hours: 3)), now), '3h');
    expect(relativeTime(now.subtract(const Duration(days: 2)), now), '2d');
    expect(relativeTime(DateTime(2026, 11, 2), now), '2 Nov');
  });
}
