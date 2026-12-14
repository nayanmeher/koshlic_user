import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_shadows.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'ikat_pattern.dart';

/// Rounded image container for product and editorial photography.
///
/// Loads from [imageUrl] (network) or [assetPath] (bundled). While loading,
/// on failure, or when no source is given, it shows a branded placeholder
/// labelled with [placeholderLabel] so missing assets are easy to spot.
class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.placeholderLabel,
    this.imageUrl,
    this.assetPath,
    this.aspectRatio = 3 / 4,
    this.borderRadius = AppRadius.lgAll,
    this.showShadow = false,
    this.overlay,
    this.semanticLabel,
  }) : assert(
         imageUrl == null || assetPath == null,
         'Provide either imageUrl or assetPath, not both.',
       );

  final String placeholderLabel;
  final String? imageUrl;
  final String? assetPath;

  /// Width / height. Pass null to fill the parent's constraints instead.
  final double? aspectRatio;
  final BorderRadius borderRadius;
  final bool showShadow;

  /// Optional layer drawn above the image, e.g. a wishlist button or badge.
  final Widget? overlay;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    Widget content = ClipRRect(
      borderRadius: borderRadius,
      child: Stack(fit: StackFit.expand, children: [_buildImage(), ?overlay]),
    );

    if (showShadow) {
      content = DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          boxShadow: AppShadows.card,
        ),
        child: content,
      );
    }

    content = Semantics(
      image: true,
      label: semanticLabel ?? placeholderLabel,
      child: content,
    );

    final ratio = aspectRatio;
    return ratio == null
        ? content
        : AspectRatio(aspectRatio: ratio, child: content);
  }

  Widget _buildImage() {
    final placeholder = ImagePlaceholder(label: placeholderLabel);

    Widget errorBuilder(BuildContext _, Object _, StackTrace? _) => placeholder;

    if (imageUrl != null) {
      return Image.network(
        imageUrl!,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
        errorBuilder: errorBuilder,
        loadingBuilder: (context, child, progress) =>
            progress == null ? child : placeholder,
      );
    }
    if (assetPath != null) {
      return Image.asset(
        assetPath!,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
        errorBuilder: errorBuilder,
      );
    }
    return placeholder;
  }
}

/// Warm beige placeholder with an Ikat texture and a visible asset label.
class ImagePlaceholder extends StatelessWidget {
  const ImagePlaceholder({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.beigeLight, AppColors.beige],
        ),
      ),
      child: IkatPattern(
        opacity: 0.18,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.photo_camera_back_outlined,
                  color: AppColors.gold,
                  size: 28,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                    letterSpacing: 0.4,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
