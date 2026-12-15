import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/theme.dart';

/// Five gold stars filled to [rating], to the nearest half.
class RatingStars extends StatelessWidget {
  const RatingStars({super.key, required this.rating, this.size = 16});

  final double rating;
  final double size;

  @override
  Widget build(BuildContext context) {
    final halves = (rating * 2).round();
    return Semantics(
      label: 'Rated ${rating.toStringAsFixed(1)} out of 5',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 1; i <= 5; i++)
            Icon(
              halves >= i * 2
                  ? Icons.star_rounded
                  : halves == i * 2 - 1
                  ? Icons.star_half_rounded
                  : Icons.star_outline_rounded,
              color: AppColors.gold,
              size: size,
            ),
        ],
      ),
    );
  }
}
