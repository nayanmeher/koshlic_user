import 'package:dio/dio.dart';

import '../error/failures.dart';

/// Translates transport-level [DioException]s into domain [Failure]s.
abstract final class NetworkErrorMapper {
  static Failure fromDioException(DioException exception) {
    switch (exception.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
      case DioExceptionType.connectionError:
        return const NetworkFailure();
      case DioExceptionType.badResponse:
        final status = exception.response?.statusCode;
        return ServerFailure(_messageForStatus(status), statusCode: status);
      case DioExceptionType.cancel:
        return const UnexpectedFailure('The request was cancelled.');
      case DioExceptionType.badCertificate:
        return const NetworkFailure('A secure connection could not be made.');
      case DioExceptionType.unknown:
        return const UnexpectedFailure();
    }
  }

  static String _messageForStatus(int? status) => switch (status) {
    401 || 403 => 'Your session has expired. Please sign in again.',
    404 => 'We could not find what you were looking for.',
    final int code when code >= 500 =>
      'Our servers are having trouble. Please try again shortly.',
    _ => 'The request could not be completed.',
  };
}
