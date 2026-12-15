import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';

/// Sweeps a soft highlight across its [child] to show content is loading.
///
/// Wrap a skeleton made of [ShimmerBox]es in one [Shimmer] so the whole
/// layout shimmers in step.
class Shimmer extends StatefulWidget {
  const Shimmer({super.key, required this.child});

  final Widget child;

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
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
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _controller,
          child: widget.child,
          builder: (context, child) {
            final t = _controller.value * 3 - 1;
            return ShaderMask(
              blendMode: BlendMode.srcATop,
              shaderCallback: (bounds) => LinearGradient(
                begin: Alignment(t - 1, -0.3),
                end: Alignment(t + 1, 0.3),
                colors: const [
                  AppColors.beigeLight,
                  AppColors.ivory,
                  AppColors.beigeLight,
                ],
                stops: const [0.35, 0.5, 0.65],
              ).createShader(bounds),
              child: child,
            );
          },
        ),
      ),
    );
  }
}

/// A placeholder block inside a [Shimmer] skeleton.
class ShimmerBox extends StatelessWidget {
  const ShimmerBox({
    super.key,
    this.width,
    this.height,
    this.aspectRatio,
    this.borderRadius = AppRadius.mdAll,
  });

  final double? width;
  final double? height;
  final double? aspectRatio;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final box = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.beigeLight,
        borderRadius: borderRadius,
      ),
    );
    final ratio = aspectRatio;
    return ratio == null ? box : AspectRatio(aspectRatio: ratio, child: box);
  }
}
