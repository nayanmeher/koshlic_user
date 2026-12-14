import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/utils/app_logger.dart';

/// Logs bloc errors everywhere and state changes in debug builds.
class AppBlocObserver extends BlocObserver {
  const AppBlocObserver({this.logTransitions = false});

  final bool logTransitions;

  @override
  void onChange(BlocBase<dynamic> bloc, Change<dynamic> change) {
    super.onChange(bloc, change);
    if (logTransitions) {
      AppLogger.debug(
        '${bloc.runtimeType}: ${change.currentState} -> ${change.nextState}',
        name: 'bloc',
      );
    }
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    AppLogger.error(
      'Unhandled error in ${bloc.runtimeType}',
      name: 'bloc',
      error: error,
      stackTrace: stackTrace,
    );
    super.onError(bloc, error, stackTrace);
  }
}
