import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/address.dart';
import '../cubit/addresses_cubit.dart';

/// Saved addresses: add, edit, delete and choose the default.
class AddressesScreen extends StatelessWidget {
  const AddressesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gutter = AppSpacing.pageGutter(MediaQuery.sizeOf(context).width);
    return BlocConsumer<AddressesCubit, AddressesState>(
      listenWhen: (_, current) => current.notice != null,
      listener: (context, state) => ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(state.notice!))),
      builder: (context, state) {
        final cubit = context.read<AddressesCubit>();
        final isReady = state.status == AddressesStatus.ready;
        return Scaffold(
          appBar: AppBar(title: const Text('Saved addresses')),
          body: switch (state.status) {
            AddressesStatus.loading => const AppLoadingView(),
            AddressesStatus.signedOut => AppEmptyView(
              icon: Icons.location_on_outlined,
              title: 'Sign in to save addresses',
              message: 'Your addresses are kept in your Koshalic account.',
              actionLabel: 'Sign in',
              onAction: () => _openThenReload(context, AppRoutes.signIn),
            ),
            AddressesStatus.failure => AppErrorView(
              message: state.errorMessage ?? 'Something unexpected happened.',
              onRetry: cubit.load,
            ),
            AddressesStatus.ready when state.addresses.isEmpty => AppEmptyView(
              icon: Icons.location_on_outlined,
              title: 'No saved addresses',
              message: 'Add one to make checkout quicker.',
              actionLabel: 'Add an address',
              onAction: () =>
                  _openThenReload(context, AppRoutes.addressFormPath()),
            ),
            AddressesStatus.ready => ListView.separated(
              padding: EdgeInsets.all(gutter),
              itemCount: state.addresses.length,
              separatorBuilder: (_, _) => AppSpacing.gapMd,
              itemBuilder: (context, index) {
                final address = state.addresses[index];
                return _AddressCard(
                  address: address,
                  onEdit: () => _openThenReload(
                    context,
                    AppRoutes.addressFormPath(addressId: address.id),
                  ),
                  onDelete: () => _confirmDelete(context, address),
                  onSetDefault: () => cubit.setDefault(address),
                );
              },
            ),
          },
          bottomNavigationBar: isReady && state.addresses.isNotEmpty
              ? SafeArea(
                  minimum: EdgeInsets.fromLTRB(
                    gutter,
                    AppSpacing.sm,
                    gutter,
                    AppSpacing.sm,
                  ),
                  child: AppButton.primary(
                    label: 'Add an address',
                    onPressed: () =>
                        _openThenReload(context, AppRoutes.addressFormPath()),
                  ),
                )
              : null,
        );
      },
    );
  }

  static Future<void> _openThenReload(
    BuildContext context,
    String location,
  ) async {
    final cubit = context.read<AddressesCubit>();
    await context.push(location);
    if (!cubit.isClosed) await cubit.load();
  }

  static Future<void> _confirmDelete(
    BuildContext context,
    Address address,
  ) async {
    final cubit = context.read<AddressesCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this address?'),
        content: Text('${address.fullName}, ${address.lines.join(', ')}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) await cubit.delete(address);
  }
}

class _AddressCard extends StatelessWidget {
  const _AddressCard({
    required this.address,
    required this.onEdit,
    required this.onDelete,
    required this.onSetDefault,
  });

  final Address address;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onSetDefault;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: AppRadius.lgAll,
        border: Border.all(
          color: address.isDefault ? AppColors.gold : AppColors.divider,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (address.isDefault || address.label != null) ...[
            Text(
              [
                ?address.label,
                if (address.isDefault) 'Default',
              ].join(' · ').toUpperCase(),
              style: AppTypography.overline,
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
          Text(address.fullName, style: AppTypography.titleSmall),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            [...address.lines, address.phone].join('\n'),
            style: AppTypography.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            children: [
              TextButton(onPressed: onEdit, child: const Text('Edit')),
              TextButton(onPressed: onDelete, child: const Text('Delete')),
              if (!address.isDefault)
                TextButton(
                  onPressed: onSetDefault,
                  child: const Text('Make default'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
