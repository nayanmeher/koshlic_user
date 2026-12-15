import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';
import 'product_card.dart';

/// Responsive grid of [ProductCard]s for use in a [CustomScrollView]:
/// two columns on phones, three on small tablets, four on large ones.
class SliverProductGrid extends StatelessWidget {
  const SliverProductGrid({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    required this.gutter,
    this.extraHeight = 0,
  });

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final double gutter;

  /// Room for anything a feature adds under each card, such as a button.
  final double extraHeight;

  static int columnsFor(double width) {
    if (width >= 840) return 4;
    if (width >= 600) return 3;
    return 2;
  }

  @override
  Widget build(BuildContext context) {
    final details = ProductCard.detailsHeight(context);
    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: gutter),
      sliver: SliverLayoutBuilder(
        builder: (context, constraints) {
          final columns = columnsFor(constraints.crossAxisExtent + gutter * 2);
          const spacing = AppSpacing.md;
          final cardWidth =
              (constraints.crossAxisExtent - spacing * (columns - 1)) / columns;
          return SliverGrid(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: spacing,
              mainAxisSpacing: AppSpacing.lg,
              mainAxisExtent: cardWidth * 4 / 3 + details + extraHeight,
            ),
            delegate: SliverChildBuilderDelegate(
              itemBuilder,
              childCount: itemCount,
            ),
          );
        },
      ),
    );
  }
}
