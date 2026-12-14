import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';

/// Root widget.
class KoshalicApp extends StatelessWidget {
  const KoshalicApp({super.key, required this.router});

  final GoRouter router;

  /// Keeps editorial layouts intact while still honouring larger text.
  static const double _maxTextScale = 1.3;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Koshalic',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      themeMode: ThemeMode.light,
      routerConfig: router,
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: AppTheme.lightSystemOverlay,
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: _maxTextScale,
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    );
  }
}
