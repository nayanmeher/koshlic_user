import 'package:equatable/equatable.dart';

/// The backend environment the build talks to.
enum AppEnvironment {
  dev,
  staging,
  prod;

  /// Parses an `APP_ENV` value. Unknown or empty values fall back to [dev],
  /// so a plain `flutter run` never points at production by accident.
  static AppEnvironment parse(String value) => switch (value.toLowerCase()) {
    'prod' || 'production' => AppEnvironment.prod,
    'staging' || 'stage' => AppEnvironment.staging,
    _ => AppEnvironment.dev,
  };
}

/// Build-time configuration.
///
/// Values come from `--dart-define` so no endpoint or credential is ever
/// committed to source. Each environment has its own JSON file under
/// `config/` (git-ignored; see `config/example.json`):
///
/// ```sh
/// flutter run --dart-define-from-file=config/dev.json
/// ```
class AppConfig extends Equatable {
  const AppConfig({
    required this.apiBaseUrl,
    this.environment = AppEnvironment.dev,
    this.supabaseUrl = '',
    this.supabasePublishableKey = '',
    this.connectTimeout = const Duration(seconds: 15),
    this.receiveTimeout = const Duration(seconds: 20),
    this.enableNetworkLogs = false,
  });

  factory AppConfig.fromEnvironment({bool enableNetworkLogs = false}) =>
      AppConfig(
        environment: AppEnvironment.parse(
          const String.fromEnvironment('APP_ENV'),
        ),
        apiBaseUrl: const String.fromEnvironment('API_BASE_URL'),
        supabaseUrl: const String.fromEnvironment('SUPABASE_URL'),
        supabasePublishableKey: const String.fromEnvironment(
          'SUPABASE_PUBLISHABLE_KEY',
        ),
        enableNetworkLogs: enableNetworkLogs,
      );

  final AppEnvironment environment;

  /// Empty until a REST backend is configured.
  final String apiBaseUrl;

  /// Supabase project URL, e.g. `https://<ref>.supabase.co`.
  final String supabaseUrl;

  /// Supabase publishable (public) key, `sb_publishable_...`, or the legacy
  /// anon key. Row Level Security protects the data; the secret
  /// (`service_role`) key must never be shipped in the app.
  final String supabasePublishableKey;

  final Duration connectTimeout;
  final Duration receiveTimeout;
  final bool enableNetworkLogs;

  bool get hasApiBaseUrl => apiBaseUrl.isNotEmpty;

  /// True when both the Supabase URL and publishable key were supplied.
  bool get hasSupabase =>
      supabaseUrl.isNotEmpty && supabasePublishableKey.isNotEmpty;

  @override
  List<Object?> get props => [
    environment,
    apiBaseUrl,
    supabaseUrl,
    supabasePublishableKey,
    connectTimeout,
    receiveTimeout,
    enableNetworkLogs,
  ];

  /// Never print the key.
  @override
  String toString() =>
      'AppConfig(environment: ${environment.name}, '
      'supabase: ${hasSupabase ? supabaseUrl : 'not configured'})';
}
