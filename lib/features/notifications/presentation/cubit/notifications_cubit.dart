import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/repositories/notification_repository.dart';

part 'notifications_state.dart';

/// The notifications list with read and unread states.
class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit(this._repository) : super(const NotificationsState());

  final NotificationRepository _repository;

  Future<void> load() async {
    emit(const NotificationsState());
    try {
      final notifications = await _repository.getNotifications();
      emit(
        NotificationsState(
          status: NotificationsStatus.ready,
          notifications: notifications,
        ),
      );
    } catch (error) {
      emit(
        NotificationsState(
          status: NotificationsStatus.failure,
          errorMessage: error is Failure
              ? error.message
              : const UnexpectedFailure().message,
        ),
      );
    }
  }

  /// Marks one notification read, updating the list straight away.
  Future<void> markRead(String id) async {
    final current = state.notifications;
    if (current.every((n) => n.id != id || n.isRead)) return;
    _show([for (final n in current) n.id == id ? n.markedRead() : n]);
    try {
      await _repository.markRead(id);
    } catch (_) {
      _show(current);
    }
  }

  Future<void> markAllRead() async {
    final current = state.notifications;
    if (state.unreadCount == 0) return;
    _show([for (final n in current) n.markedRead()]);
    try {
      await _repository.markAllRead();
    } catch (_) {
      _show(current);
    }
  }

  void _show(List<AppNotification> notifications) => emit(
    NotificationsState(
      status: NotificationsStatus.ready,
      notifications: notifications,
    ),
  );
}
