import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/theme.dart';

/// Round colour swatches; the selected one has a maroon ring.
class ColourPicker extends StatelessWidget {
  const ColourPicker({
    super.key,
    required this.colours,
    required this.selected,
    required this.onSelected,
  });

  final List<String> colours;
  final String? selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            text: 'Colour: ',
            style: AppTypography.titleSmall,
            children: [
              TextSpan(text: selected ?? '', style: AppTypography.bodyMedium),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final colour in colours)
              Semantics(
                button: true,
                selected: colour == selected,
                label: colour,
                excludeSemantics: true,
                child: GestureDetector(
                  onTap: () => onSelected(colour),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 40,
                    height: 40,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: colour == selected
                            ? AppColors.maroon
                            : AppColors.divider,
                        width: colour == selected ? 2 : 1,
                      ),
                    ),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: ColourSwatches.forName(colour),
                        border: Border.all(color: AppColors.divider),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Size chips. Sizes sold out in the selected colour are struck through
/// and cannot be picked.
class SizePicker extends StatelessWidget {
  const SizePicker({
    super.key,
    required this.sizes,
    required this.selected,
    required this.isAvailable,
    required this.onSelected,
  });

  final List<String> sizes;
  final String? selected;
  final bool Function(String size) isAvailable;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          selected == null ? 'Select a size' : 'Size: $selected',
          style: AppTypography.titleSmall,
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final size in sizes)
              _SizeChip(
                size: size,
                selected: size == selected,
                available: isAvailable(size),
                onTap: () => onSelected(size),
              ),
          ],
        ),
      ],
    );
  }
}

class _SizeChip extends StatelessWidget {
  const _SizeChip({
    required this.size,
    required this.selected,
    required this.available,
    required this.onTap,
  });

  final String size;
  final bool selected;
  final bool available;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = !available
        ? AppColors.textMuted
        : selected
        ? AppColors.ivory
        : AppColors.charcoal;
    return Semantics(
      button: true,
      enabled: available,
      selected: selected,
      label: available ? 'Size $size' : 'Size $size, sold out',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: available ? onTap : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          constraints: const BoxConstraints(minWidth: 52),
          height: 44,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          decoration: BoxDecoration(
            color: selected ? AppColors.maroon : AppColors.white,
            borderRadius: AppRadius.smAll,
            border: Border.all(
              color: selected ? AppColors.maroon : AppColors.divider,
            ),
          ),
          child: Text(
            size,
            style: AppTypography.labelLarge.copyWith(
              color: foreground,
              decoration: available ? null : TextDecoration.lineThrough,
              decorationColor: AppColors.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}
