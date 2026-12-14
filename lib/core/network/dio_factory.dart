import 'package:dio/dio.dart';

import '../config/app_config.dart';

/// Creates the app's shared [Dio] instance.
///
/// No API is connected in this phase; this only fixes timeouts, headers and
/// logging so feature data sources can depend on a ready-made client later.
abstract final class DioFactory {
  static Dio create(AppConfig config) {
    final dio = Dio(
      BaseOptions(
        baseUrl: config.apiBaseUrl,
        connectTimeout: config.connectTimeout,
        receiveTimeout: config.receiveTimeout,
        sendTimeout: config.connectTimeout,
        responseType: ResponseType.json,
        headers: const {Headers.acceptHeader: Headers.jsonContentType},
      ),
    );

    if (config.enableNetworkLogs) {
      dio.interceptors.add(
        LogInterceptor(requestBody: true, responseBody: true),
      );
    }
    return dio;
  }
}
