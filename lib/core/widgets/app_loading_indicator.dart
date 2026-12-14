import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Brand loader: three small diamonds that pulse in sequence, echoing the
/// Ikat motif. Preferred over the stock circular spinner.
class AppLoadingIndicator extends StatefulWidget {
  const AppLoadingIndicator({
    super.key,
    this.color = AppColors.gold,
    this.size = 10,
  });

  final Color color;
  final double size;

  @override
  State<AppLoadingIndicator> createState() => _AppLoadingIndicatorState();
}

class _AppLoadingIndicatorState extends State<AppLoadingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading',
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (index) {
            // Each diamond peaks one third of a cycle after the previous one.
            final phase = (_controller.value - index / 3) % 1.0;
            final t = 0.5 + 0.5 * math.sin(phase * 2 * math.pi);
            return Padding(
              padding: EdgeInsets.symmetric(horizontal: widget.size * 0.45),
              child: Opacity(
                opacity: 0.3 + 0.7 * t,
                child: Transform.rotate(
                  angle: math.pi / 4,
                  child: Transform.scale(
                    scale: 0.75 + 0.25 * t,
                    child: SizedBox.square(
                      dimension: widget.size,
                      child: ColoredBox(color: widget.color),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

/// Centered full-area loading state.
class AppLoadingView extends StatelessWidget {
  const AppLoadingView({super.key});

  @override
  Widget build(BuildContext context) =>
      const Center(child: AppLoadingIndicator());
}
