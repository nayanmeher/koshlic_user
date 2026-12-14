import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/onboarding_slide.dart';

/// A single onboarding page: editorial image card plus copy.
///
/// Uses a side-by-side layout on wide screens, a stacked layout on phones,
/// and becomes scrollable when vertical space is very tight.
class OnboardingSlideView extends StatelessWidget {
  const OnboardingSlideView({
    super.key,
    required this.slide,
    required this.pageNumber,
    required this.pageCount,
  });

  final OnboardingSlide slide;
  final int pageNumber;
  final int pageCount;

  static const double _compactHeight = 460;
  static const double _wideWidth = 640;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final gutter = AppSpacing.pageGutter(constraints.maxWidth);
        final image = _SlideImage(
          slide: slide,
          pageNumber: pageNumber,
          pageCount: pageCount,
        );
        final copy = _SlideCopy(slide: slide);

        if (constraints.maxWidth >= _wideWidth &&
            constraints.maxWidth > constraints.maxHeight) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: gutter),
            child: Row(
              children: [
                Expanded(child: image),
                SizedBox(width: gutter),
                Expanded(child: SingleChildScrollView(child: copy)),
              ],
            ),
          );
        }

        if (constraints.maxHeight < _compactHeight) {
          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: gutter),
            child: Column(
              children: [
                SizedBox(height: 220, child: image),
                const SizedBox(height: AppSpacing.lg),
                copy,
              ],
            ),
          );
        }

        return Padding(
          padding: EdgeInsets.symmetric(horizontal: gutter),
          child: Column(
            children: [
              Expanded(child: image),
              const SizedBox(height: AppSpacing.xl),
              Align(
                alignment: Alignment.centerLeft,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSpacing.maxContentWidth,
                  ),
                  child: copy,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SlideImage extends StatelessWidget {
  const _SlideImage({
    required this.slide,
    required this.pageNumber,
    required this.pageCount,
  });

  final OnboardingSlide slide;
  final int pageNumber;
  final int pageCount;

  @override
  Widget build(BuildContext context) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');

    return ProductImage(
      placeholderLabel: slide.imagePlaceholderLabel,
      assetPath: slide.imageAssetPath,
      aspectRatio: null,
      borderRadius: AppRadius.xlAll,
      showShadow: true,
      semanticLabel: slide.title,
      overlay: Align(
        alignment: Alignment.bottomLeft,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.ivory.withValues(alpha: 0.92),
              borderRadius: AppRadius.pillAll,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xxs + 2,
              ),
              child: Text(
                '${twoDigits(pageNumber)} / ${twoDigits(pageCount)}',
                style: AppTypography.labelMedium.copyWith(
                  color: AppColors.maroon,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SlideCopy extends StatelessWidget {
  const _SlideCopy({required this.slide});

  final OnboardingSlide slide;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(slide.eyebrow.toUpperCase(), style: AppTypography.overline),
        const SizedBox(height: AppSpacing.sm),
        Text(slide.title, style: AppTypography.displaySmall),
        const SizedBox(height: AppSpacing.sm),
        Text(slide.description, style: AppTypography.bodyMedium),
      ],
    );
  }
}
