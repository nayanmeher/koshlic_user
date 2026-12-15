import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../catalog/domain/entities/category.dart';

/// Horizontal row of round category shortcuts.
class CategoryStrip extends StatelessWidget {
  const CategoryStrip({
    super.key,
    required this.categories,
    required this.onCategoryTap,
    required this.padding,
  });

  final List<Category> categories;
  final ValueChanged<Category> onCategoryTap;
  final EdgeInsets padding;

  static const double _diameter = 68;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _diameter + 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: padding,
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
        itemBuilder: (context, index) {
          final category = categories[index];
          return Semantics(
            button: true,
            label: category.name,
            excludeSemantics: true,
            child: GestureDetector(
              onTap: () => onCategoryTap(category),
              child: SizedBox(
                width: _diameter + 8,
                child: Column(
                  children: [
                    Container(
                      width: _diameter,
                      height: _diameter,
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.gold, width: 1.2),
                      ),
                      child: ClipOval(
                        child: ColoredBox(
                          color: AppColors.beigeLight,
                          child: IkatPattern(
                            opacity: 0.2,
                            cellSize: 22,
                            child: Center(
                              child: Text(
                                category.name.characters.first,
                                style: AppTypography.headlineMedium.copyWith(
                                  color: AppColors.maroon,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      category.name,
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.labelMedium.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
