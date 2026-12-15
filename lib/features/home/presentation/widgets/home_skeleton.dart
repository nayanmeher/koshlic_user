import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';

/// Shimmering outline of the home sections while they load.
class HomeSkeleton extends StatelessWidget {
  const HomeSkeleton({super.key, required this.gutter});

  final double gutter;

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: gutter),
        children: [
          const ShimmerBox(aspectRatio: 1.15, borderRadius: AppRadius.lgAll),
          const SizedBox(height: AppSpacing.xl),
          Row(
            children: [
              for (var i = 0; i < 4; i++) ...[
                const ShimmerBox(
                  width: 64,
                  height: 64,
                  borderRadius: AppRadius.pillAll,
                ),
                const SizedBox(width: AppSpacing.md),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          const ShimmerBox(width: 180, height: 24),
          const SizedBox(height: AppSpacing.md),
          const Row(
            children: [
              Expanded(child: ShimmerBox(aspectRatio: 3 / 4)),
              SizedBox(width: AppSpacing.md),
              Expanded(child: ShimmerBox(aspectRatio: 3 / 4)),
            ],
          ),
        ],
      ),
    );
  }
}
