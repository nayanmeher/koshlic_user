import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/app_bloc_observer.dart';
import 'app/di/injection.dart';
import 'core/config/app_config.dart';
import 'core/services/supabase_bootstrap.dart';
import 'core/utils/app_logger.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _installErrorHandlers();

  // Draw behind the system bars; screens handle insets with SafeArea.
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  Bloc.observer = const AppBlocObserver(logTransitions: kDebugMode);
  final config = AppConfig.fromEnvironment(enableNetworkLogs: kDebugMode);
  final supabaseClient = await SupabaseBootstrap.initialize(config);
  configureDependencies(config: config, supabaseClient: supabaseClient);

  runApp(KoshalicApp(router: getIt<GoRouter>()));
}

/// Routes uncaught framework and async errors to the log. A crash-reporting
/// service can be plugged in here later.
void _installErrorHandlers() {
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    AppLogger.error(
      'Flutter framework error',
      error: details.exception,
      stackTrace: details.stack,
    );
  };

  PlatformDispatcher.instance.onError = (error, stackTrace) {
    AppLogger.error(
      'Uncaught async error',
      error: error,
      stackTrace: stackTrace,
    );
    return true;
  };
}
