import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../cubit/splash_cubit.dart';

/// Brand splash. Expects a [SplashCubit] above it and starts it on build.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<SplashCubit, SplashState>(
      listener: (context, state) {
        if (state is! SplashResolved) return;
        context.go(switch (state.destination) {
          SplashDestination.onboarding => AppRoutes.onboarding,
          SplashDestination.home => AppRoutes.home,
        });
      },
      child: const AnnotatedRegion<SystemUiOverlayStyle>(
        value: AppTheme.lightSystemOverlay,
        child: Scaffold(body: _SplashContent()),
      ),
    );
  }
}

class _SplashContent extends StatefulWidget {
  const _SplashContent();

  @override
  State<_SplashContent> createState() => _SplashContentState();
}

class _SplashContentState extends State<_SplashContent>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..forward();

  late final Animation<double> _wordmarkFade = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0, 0.6, curve: Curves.easeOut),
  );

  late final Animation<Offset> _wordmarkSlide =
      Tween(begin: const Offset(0, 0.15), end: Offset.zero).animate(
        CurvedAnimation(
          parent: _controller,
          curve: const Interval(0, 0.7, curve: Curves.easeOutCubic),
        ),
      );

  late final Animation<double> _footerFade = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.5, 1, curve: Curves.easeOut),
  );

  @override
  void initState() {
    super.initState();
    context.read<SplashCubit>().start();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Faint Ikat texture, fading out towards the centre.
        ShaderMask(
          shaderCallback: (bounds) => const RadialGradient(
            radius: 0.9,
            colors: [Color(0x00000000), Color(0xFF000000)],
          ).createShader(bounds),
          blendMode: BlendMode.dstIn,
          child: const IkatPattern(opacity: 0.1, cellSize: 44),
        ),
        SafeArea(
          child: Column(
            children: [
              const Spacer(flex: 5),
              FadeTransition(
                opacity: _wordmarkFade,
                child: SlideTransition(
                  position: _wordmarkSlide,
                  child: const Padding(
                    padding: AppSpacing.pagePadding,
                    child: BrandWordmark(),
                  ),
                ),
              ),
              const Spacer(flex: 4),
              FadeTransition(
                opacity: _footerFade,
                child: const Column(
                  children: [
                    AppLoadingIndicator(size: 7),
                    SizedBox(height: AppSpacing.lg),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ],
    );
  }
}
