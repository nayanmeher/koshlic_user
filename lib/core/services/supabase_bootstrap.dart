import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/app_config.dart';
import '../utils/app_logger.dart';

/// Starts the Supabase SDK when the build was given a project URL and publishable
/// key, and returns its client. Returns `null` otherwise, so the app still
/// runs on local data before a backend is configured.
abstract final class SupabaseBootstrap {
  static Future<SupabaseClient?> initialize(AppConfig config) async {
    if (!config.hasSupabase) {
      AppLogger.debug(
        'Supabase not configured for ${config.environment.name}; '
        'running on local data.',
      );
      return null;
    }
    final supabase = await Supabase.initialize(
      url: config.supabaseUrl,
      publishableKey: config.supabasePublishableKey,
      debug: config.enableNetworkLogs,
    );
    return supabase.client;
  }
}
