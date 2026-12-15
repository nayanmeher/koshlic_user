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
                  )
                else
                  AppButton.secondary(
                    label: 'Sign out',
                    isLoading: state.status == AccountStatus.signingOut,
                    onPressed: context.read<AccountCubit>().signOut,
                  ),
              ],
            ),
          );
        },
      ),
    );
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
