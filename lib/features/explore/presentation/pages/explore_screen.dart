import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/widgets.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: FeaturePlaceholderView(
        eyebrow: 'Explore',
        title: 'Sarees, kurtis and more',
        description:
            'Browse collections by category, region, weave and vendor.',
        icon: Icons.search_rounded,
      ),
    );
  }
}
