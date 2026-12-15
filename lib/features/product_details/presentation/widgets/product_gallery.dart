import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../catalog/domain/entities/product_media.dart';

/// Swipeable product photos with a "1 / 3" counter.
class ProductGallery extends StatefulWidget {
  const ProductGallery({super.key, required this.media, this.overlay});

  final List<ProductMedia> media;

  /// Drawn over every photo, e.g. the wishlist button.
  final Widget? overlay;

  @override
  State<ProductGallery> createState() => _ProductGalleryState();
}

class _ProductGalleryState extends State<ProductGallery> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 3 / 4,
      child: Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            itemCount: widget.media.length,
            onPageChanged: (page) => setState(() => _page = page),
            itemBuilder: (context, index) {
              final media = widget.media[index];
              return ProductImage(
                placeholderLabel: media.placeholderLabel,
                imageUrl: media.url,
                semanticLabel: media.altText,
                aspectRatio: null,
                borderRadius: BorderRadius.zero,
              );
            },
          ),
          ?widget.overlay,
          if (widget.media.length > 1)
            Positioned(
              right: AppSpacing.md,
              bottom: AppSpacing.md,
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  color: AppColors.scrim,
                  borderRadius: AppRadius.pillAll,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xxs,
                  ),
                  child: Text(
                    '${_page + 1} / ${widget.media.length}',
                    style: AppTypography.labelMedium.copyWith(
                      color: AppColors.ivory,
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
