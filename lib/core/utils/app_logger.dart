import 'dart:developer' as developer;

/// Single logging entry point. A crash-reporting service can be wired in
/// here later without touching call sites.
abstract final class AppLogger {
  static const String _name = 'koshalic';

  static void debug(String message, {String name = _name}) =>
      developer.log(message, name: name);

  static void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    String name = _name,
  }) => developer.log(
    message,
    name: name,
    error: error,
    stackTrace: stackTrace,
    level: 1000,
  );
}
