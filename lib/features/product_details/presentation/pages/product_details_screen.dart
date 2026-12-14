import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';

/// Placeholder product page. Receives the product id from the route; the
/// full product experience is built in a later phase.
class ProductDetailsScreen extends StatelessWidget {
  const ProductDetailsScreen({super.key, required this.productId});

  final String productId;

  @override
  Widget build(BuildContext context) {
    final gutter = AppSpacing.pageGutter(MediaQuery.sizeOf(context).width);
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          gutter,
          AppSpacing.xs,
          gutter,
          AppSpacing.xl + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          ProductImage(
            placeholderLabel: 'product_$productId.jpg',
            showShadow: true,
          ),
          const SizedBox(height: AppSpacing.lg),
          SectionHeading(
            eyebrow: 'Product',
            title: 'Product details',
            subtitle: 'Reference: $productId',
          ),
        ],
      ),
    );
  }
}
