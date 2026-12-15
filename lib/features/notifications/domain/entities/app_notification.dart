import 'package:equatable/equatable.dart';

enum NotificationKind { order, offer, newArrival, account }

/// An in-app message for the customer.
class AppNotification extends Equatable {
  const AppNotification({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.createdAt,
    this.isRead = false,
  });

  final String id;
  final NotificationKind kind;
  final String title;
  final String body;
  final DateTime createdAt;
  final bool isRead;

  AppNotification markedRead() => AppNotification(
    id: id,
    kind: kind,
    title: title,
    body: body,
    createdAt: createdAt,
    isRead: true,
  );

  @override
  List<Object?> get props => [id, kind, title, body, createdAt, isRead];
}
