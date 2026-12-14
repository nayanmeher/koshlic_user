import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'ikat_pattern.dart';
import 'section_heading.dart';

/// Temporary body for screens scheduled in later phases. Keeps navigation
/// testable end-to-end without pretending features exist.
class FeaturePlaceholderView extends StatelessWidget {
  const FeaturePlaceholderView({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.description,
    required this.icon,
  });

  final String eyebrow;
  final String title;
  final String description;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final gutter = AppSpacing.pageGutter(MediaQuery.sizeOf(context).width);
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          gutter,
          AppSpacing.lg,
          gutter,
          AppSpacing.xl,
        ),
        children: [
          SectionHeading(eyebrow: eyebrow, title: title),
          const SizedBox(height: AppSpacing.lg),
          ClipRRect(
            borderRadius: AppRadius.lgAll,
            child: ColoredBox(
              color: AppColors.beigeLight,
              child: IkatPattern(
                opacity: 0.12,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Column(
                    children: [
                      Icon(icon, color: AppColors.maroon, size: 32),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        description,
                        textAlign: TextAlign.center,
                        style: AppTypography.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
