import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/widgets.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: FeaturePlaceholderView(
        eyebrow: 'Welcome to Koshalic',
        title: 'Handwoven, curated for you',
        description: 'New arrivals, featured weavers and seasonal edits will appear here.',
        icon: Icons.auto_awesome_outlined,
      ),
    );
  }
}
