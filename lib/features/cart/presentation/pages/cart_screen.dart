import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/widgets.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: FeaturePlaceholderView(
        eyebrow: 'Your bag',
        title: 'Shopping bag',
        description: 'Items you add to your bag will appear here.',
        icon: Icons.shopping_bag_outlined,
      ),
    );
  }
}
