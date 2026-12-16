import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../catalog/domain/entities/seasonal_edit.dart';

/// Wide editorial card for a seasonal edit.
class SeasonalEditCard extends StatelessWidget {
  const SeasonalEditCard({super.key, required this.edit, required this.onTap});

  final SeasonalEdit edit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: edit.title,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: ProductImage(
          placeholderLabel: edit.imagePlaceholderLabel,
          imageUrl: edit.imageUrl,
          aspectRatio: 16 / 9,
          placeholderAlignment: Alignment.centerRight,
          overlay: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [Color(0xE65A222A), Color(0x005A222A)],
                stops: [0, 0.8],
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 200,
                    child: Text(
                      edit.title,
                      style: AppTypography.headlineSmall.copyWith(
                        color: AppColors.ivory,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  SizedBox(
                    width: 200,
                    child: Text(
                      edit.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.beigeLight,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
