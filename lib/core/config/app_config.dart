import 'package:equatable/equatable.dart';

/// Build-time configuration.
///
/// Values come from `--dart-define` so no endpoint or credential is ever
/// committed to source, e.g.:
///
/// ```sh
/// flutter run --dart-define=API_BASE_URL=https://api.example.com
/// ```
class AppConfig extends Equatable {
  const AppConfig({
    required this.apiBaseUrl,
    this.connectTimeout = const Duration(seconds: 15),
    this.receiveTimeout = const Duration(seconds: 20),
    this.enableNetworkLogs = false,
  });

  factory AppConfig.fromEnvironment({bool enableNetworkLogs = false}) =>
      AppConfig(
        apiBaseUrl: const String.fromEnvironment('API_BASE_URL'),
        enableNetworkLogs: enableNetworkLogs,
      );

  /// Empty until a backend is configured.
  final String apiBaseUrl;
  final Duration connectTimeout;
  final Duration receiveTimeout;
  final bool enableNetworkLogs;

  bool get hasApiBaseUrl => apiBaseUrl.isNotEmpty;

  @override
  List<Object?> get props => [
    apiBaseUrl,
    connectTimeout,
    receiveTimeout,
    enableNetworkLogs,
  ];
}
