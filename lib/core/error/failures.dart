import 'package:equatable/equatable.dart';

/// A user-presentable failure returned from the data layer to the
/// presentation layer. Repositories translate exceptions into failures so
/// that UI code never handles raw exceptions.
sealed class Failure extends Equatable implements Exception {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];

  @override
  String toString() => '$runtimeType: $message';
}

/// No connectivity, DNS failure, or a timeout.
final class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message = 'Please check your internet connection and try again.',
  ]);
}

/// The server responded with an error status.
final class ServerFailure extends Failure {
  const ServerFailure(super.message, {this.statusCode});

  final int? statusCode;

  @override
  List<Object?> get props => [message, statusCode];
}

/// Local storage could not be read or written.
final class StorageFailure extends Failure {
  const StorageFailure([super.message = 'Could not access saved data.']);
}

/// Sign-in was refused, e.g. a wrong or expired code, or too many attempts.
final class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

/// The requested item does not exist, or is no longer available.
final class NotFoundFailure extends Failure {
  const NotFoundFailure([
    super.message = 'We could not find what you were looking for.',
  ]);
}

/// Anything not anticipated above.
final class UnexpectedFailure extends Failure {
  const UnexpectedFailure([
    super.message = 'Something unexpected happened. Please try again.',
  ]);
}
