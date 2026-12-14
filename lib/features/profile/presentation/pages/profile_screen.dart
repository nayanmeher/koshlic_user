import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/widgets.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: FeaturePlaceholderView(
        eyebrow: 'Profile',
        title: 'Your account',
        description: 'Orders, addresses and preferences will live here.',
        icon: Icons.person_outline_rounded,
      ),
    );
  }
}
