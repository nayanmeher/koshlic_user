import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/widgets.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: FeaturePlaceholderView(
        eyebrow: 'Wishlist',
        title: 'Pieces you love',
        description: 'Save sarees and outfits here to revisit them later.',
        icon: Icons.favorite_border_rounded,
      ),
    );
  }
}
