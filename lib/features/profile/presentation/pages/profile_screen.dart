import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../cubit/account_cubit.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gutter = AppSpacing.pageGutter(MediaQuery.sizeOf(context).width);
    return Scaffold(
      body: BlocConsumer<AccountCubit, AccountState>(
        listenWhen: (_, current) => current.errorMessage != null,
        listener: (context, state) =>
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.errorMessage!))),
        builder: (context, state) {
          final user = state.user;
          return SafeArea(
            bottom: false,
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                gutter,
                AppSpacing.lg,
                gutter,
                AppSpacing.xl,
              ),
              children: [
                SectionHeading(
                  eyebrow: 'Profile',
                  title: user == null
                      ? 'Your account'
                      : _greeting(user.fullName),
                ),
                const SizedBox(height: AppSpacing.lg),
                _AccountCard(
                  icon: Icons.person_outline_rounded,
                  text: user == null
                      ? 'Sign in to save your wishlist and bag, and to see '
                            'your orders on any device.'
                      : 'Signed in as ${user.email ?? 'a Koshalic customer'}.',
                ),
                const SizedBox(height: AppSpacing.lg),
                if (user == null)
                  AppButton.primary(
                    label: 'Sign in',
                    onPressed: () => context.push(AppRoutes.signIn),
                  ),
                const SizedBox(height: AppSpacing.lg),
                _MenuSection(
                  title: 'Shopping',
                  items: [
                    _MenuItem(
                      icon: Icons.receipt_long_outlined,
                      label: 'My orders',
                      onTap: () => _comingSoon(context, 'Order history'),
                    ),
                    _MenuItem(
                      icon: Icons.favorite_border_rounded,
                      label: 'Wishlist',
                      onTap: () => context.go(AppRoutes.wishlist),
                    ),
                    _MenuItem(
                      icon: Icons.shopping_bag_outlined,
                      label: 'Bag',
                      onTap: () => context.go(AppRoutes.cart),
                    ),
                  ],
                ),
                _MenuSection(
                  title: 'Account',
                  items: [
                    _MenuItem(
                      icon: Icons.location_on_outlined,
                      label: 'Saved addresses',
                      onTap: () => _comingSoon(context, 'Saved addresses'),
                    ),
                    _MenuItem(
                      icon: Icons.notifications_none_rounded,
                      label: 'Notifications',
                      onTap: () => context.push(AppRoutes.notifications),
                    ),
                    _MenuItem(
                      icon: Icons.settings_outlined,
                      label: 'Settings',
                      onTap: () => _comingSoon(context, 'Settings'),
                    ),
                  ],
                ),
                _MenuSection(
                  title: 'Help',
                  items: [
                    _MenuItem(
                      icon: Icons.support_agent_outlined,
                      label: 'Help and support',
                      onTap: () => _comingSoon(context, 'Help and support'),
                    ),
                    _MenuItem(
                      icon: Icons.info_outline_rounded,
                      label: 'About Koshalic',
                      onTap: () => showAboutDialog(
                        context: context,
                        applicationName: 'Koshalic',
                        applicationLegalese:
                            'Sambalpuri and Indian handloom, direct from '
                            'the weavers.',
                      ),
                    ),
                  ],
                ),
                if (user != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  AppButton.secondary(
                    label: 'Sign out',
                    isLoading: state.status == AccountStatus.signingOut,
                    onPressed: context.read<AccountCubit>().signOut,
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  static void _comingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$feature is coming soon.')));
  }

  static String _greeting(String? fullName) {
    final first = fullName?.trim().split(' ').first ?? '';
    return first.isEmpty ? 'Welcome back' : 'Hello, $first';
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: AppRadius.lgAll,
      child: ColoredBox(
        color: AppColors.beigeLight,
        child: IkatPattern(
          opacity: 0.12,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              children: [
                Icon(icon, color: AppColors.maroon, size: 32),
                const SizedBox(height: AppSpacing.md),
                Text(
                  text,
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyMedium,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuItem {
  const _MenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
}

/// A titled group of profile shortcuts in a rounded card.
class _MenuSection extends StatelessWidget {
  const _MenuSection({required this.title, required this.items});

  final String title;
  final List<_MenuItem> items;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(
              left: AppSpacing.xxs,
              bottom: AppSpacing.xs,
            ),
            child: Text(title.toUpperCase(), style: AppTypography.overline),
          ),
          Material(
            color: AppColors.white,
            clipBehavior: Clip.antiAlias,
            shape: const RoundedRectangleBorder(
              borderRadius: AppRadius.lgAll,
              side: BorderSide(color: AppColors.divider),
            ),
            child: Column(
              children: [
                for (final (index, item) in items.indexed) ...[
                  if (index > 0) const Divider(indent: 56),
                  ListTile(
                    leading: Icon(item.icon, color: AppColors.maroon),
                    title: Text(item.label, style: AppTypography.bodyLarge),
                    trailing: const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.textMuted,
                    ),
                    onTap: item.onTap,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
