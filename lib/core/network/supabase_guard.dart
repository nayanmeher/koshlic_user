import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../error/failures.dart';
import '../utils/app_logger.dart';

/// Runs a Supabase database call for a repository, turning whatever goes
/// wrong into a [Failure].
abstract final class SupabaseGuard {
  static const Duration timeout = Duration(seconds: 15);

  static Future<T> run<T>(Future<T> Function() action) async {
    try {
      return await action().timeout(timeout);
    } on Failure {
      rethrow;
    } catch (error, stackTrace) {
      AppLogger.error(
        'Supabase request failed',
        error: error,
        stackTrace: stackTrace,
      );
      throw toFailure(error);
    }
  }

  static Failure toFailure(Object error) => switch (error) {
    IOException() || TimeoutException() => const NetworkFailure(),
    PostgrestException() => const ServerFailure(
      'Our servers are having trouble. Please try again shortly.',
    ),
    _ => const UnexpectedFailure(),
  };
}
