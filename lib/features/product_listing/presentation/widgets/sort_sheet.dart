import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/theme.dart';
import '../../../catalog/domain/entities/product_query.dart';

/// Bottom sheet listing sort orders. Pops with the chosen [ProductSort].
class SortSheet extends StatelessWidget {
  const SortSheet({super.key, required this.selected});

  final ProductSort selected;

  static Future<ProductSort?> show(BuildContext context, ProductSort current) =>
      showModalBottomSheet<ProductSort>(
        context: context,
        showDragHandle: true,
        builder: (_) => SortSheet(selected: current),
      );

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              AppSpacing.sm,
            ),
            child: Text('Sort by', style: AppTypography.headlineSmall),
          ),
          for (final sort in ProductSort.values)
            ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
              ),
              title: Text(sort.label, style: AppTypography.bodyLarge),
              selected: sort == selected,
              trailing: sort == selected
                  ? const Icon(Icons.check_rounded, color: AppColors.maroon)
                  : null,
              onTap: () => Navigator.of(context).pop(sort),
            ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ),
    );
  }
}
