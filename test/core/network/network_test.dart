import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koshilc_user/core/config/app_config.dart';
import 'package:koshilc_user/core/error/failures.dart';
import 'package:koshilc_user/core/network/dio_factory.dart';
import 'package:koshilc_user/core/network/network_error_mapper.dart';

void main() {
  group('AppConfig', () {
    test('has no API base URL unless one is supplied at build time', () {
      final config = AppConfig.fromEnvironment();
      expect(config.apiBaseUrl, isEmpty);
      expect(config.hasApiBaseUrl, isFalse);
    });
  });

  group('DioFactory', () {
    const config = AppConfig(
      apiBaseUrl: 'https://api.example.test',
      connectTimeout: Duration(seconds: 5),
      receiveTimeout: Duration(seconds: 7),
    );

    test('applies base URL, timeouts and JSON headers from config', () {
      final dio = DioFactory.create(config);

      expect(dio.options.baseUrl, 'https://api.example.test');
      expect(dio.options.connectTimeout, const Duration(seconds: 5));
      expect(dio.options.receiveTimeout, const Duration(seconds: 7));
      expect(
        dio.options.headers[Headers.acceptHeader],
        Headers.jsonContentType,
      );
    });

    test('adds a log interceptor only when network logs are enabled', () {
      bool hasLogger(Dio dio) =>
          dio.interceptors.any((i) => i is LogInterceptor);

      expect(hasLogger(DioFactory.create(config)), isFalse);
      expect(
        hasLogger(
          DioFactory.create(
            const AppConfig(apiBaseUrl: '', enableNetworkLogs: true),
          ),
        ),
        isTrue,
      );
    });
  });

  group('NetworkErrorMapper', () {
    final request = RequestOptions(path: '/products');

    DioException error(DioExceptionType type, {int? status}) => DioException(
      requestOptions: request,
      type: type,
      response: status == null
          ? null
          : Response<void>(requestOptions: request, statusCode: status),
    );

    test('maps timeouts and connection errors to NetworkFailure', () {
      for (final type in [
        DioExceptionType.connectionTimeout,
        DioExceptionType.sendTimeout,
        DioExceptionType.receiveTimeout,
        DioExceptionType.connectionError,
      ]) {
        expect(
          NetworkErrorMapper.fromDioException(error(type)),
          isA<NetworkFailure>(),
          reason: '$type',
        );
      }
    });

    test('maps bad responses to ServerFailure with the status code', () {
      final failure = NetworkErrorMapper.fromDioException(
        error(DioExceptionType.badResponse, status: 503),
      );
      expect(failure, isA<ServerFailure>());
      expect((failure as ServerFailure).statusCode, 503);
    });

    test('maps unknown errors to UnexpectedFailure', () {
      expect(
        NetworkErrorMapper.fromDioException(error(DioExceptionType.unknown)),
        isA<UnexpectedFailure>(),
      );
    });
  });
}
