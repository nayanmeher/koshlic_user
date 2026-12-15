import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../catalog/domain/entities/category.dart';
import '../cubit/explore_cubit.dart';

/// A top-level category with chips for its sub-categories.
class CategoryGroupCard extends StatelessWidget {
  const CategoryGroupCard({
    super.key,
    required this.group,
    required this.onCategoryTap,
  });

  final CategoryGroup group;
  final ValueChanged<Category> onCategoryTap;

  @override
  Widget build(BuildContext context) {
    final category = group.category;
    return Material(
      color: AppColors.white,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.lgAll,
        side: BorderSide(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            label: category.name,
            excludeSemantics: true,
            child: InkWell(
              borderRadius: AppRadius.lgAll,
              onTap: () => onCategoryTap(category),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Row(
                  children: [
                    SizedBox(
                      width: 84,
                      child: ProductImage(
                        placeholderLabel: '',
                        imageUrl: category.imageUrl,
                        aspectRatio: 1,
                        borderRadius: AppRadius.mdAll,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(category.name, style: AppTypography.titleLarge),
                          if (category.description != null) ...[
                            const SizedBox(height: AppSpacing.xxs),
                            Text(
                              category.description!,
                              style: AppTypography.bodySmall,
                            ),
                          ],
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.textMuted,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (group.children.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                0,
                AppSpacing.md,
                AppSpacing.md,
              ),
              child: Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final child in group.children)
                    ActionChip(
                      label: Text(child.name),
                      onPressed: () => onCategoryTap(child),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
