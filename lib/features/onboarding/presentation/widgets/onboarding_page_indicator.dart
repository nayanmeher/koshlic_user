import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/theme.dart';

/// Elongated pill for the active page, small gold dots for the rest.
class OnboardingPageIndicator extends StatelessWidget {
  const OnboardingPageIndicator({
    super.key,
    required this.count,
    required this.currentIndex,
  });

  final int count;
  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Page ${currentIndex + 1} of $count',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(count, (index) {
          final isActive = index == currentIndex;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            margin: const EdgeInsets.only(right: AppSpacing.xs),
            width: isActive ? 28 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: isActive
                  ? AppColors.maroon
                  : AppColors.gold.withValues(alpha: 0.35),
              borderRadius: AppRadius.pillAll,
            ),
          );
        }),
      ),
    );
  }
}
