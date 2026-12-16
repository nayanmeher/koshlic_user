import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/address.dart';
import '../../domain/entities/address_rules.dart';
import '../cubit/address_form_cubit.dart';

/// Adds or edits an address. Closes with the id of the saved address.
class AddressFormScreen extends StatelessWidget {
  const AddressFormScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AddressFormCubit, AddressFormState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == AddressFormStatus.saved) {
          context.pop(state.address!.id);
        } else if (state.status == AddressFormStatus.editing &&
            state.errorMessage != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.errorMessage!)));
        }
      },
      builder: (context, state) {
        final cubit = context.read<AddressFormCubit>();
        return Scaffold(
          appBar: AppBar(
            title: Text(
              cubit.addressId == null ? 'Add an address' : 'Edit address',
            ),
          ),
          body: switch (state.status) {
            AddressFormStatus.loading => const AppLoadingView(),
            AddressFormStatus.loadFailed => AppErrorView(
              message: state.errorMessage ?? 'Something unexpected happened.',
              onRetry: cubit.load,
            ),
            _ => _AddressForm(
              initial: state.address,
              isSaving: state.status != AddressFormStatus.editing,
              onSave: cubit.save,
            ),
          },
        );
      },
    );
  }
}

class _AddressForm extends StatefulWidget {
  const _AddressForm({
    required this.initial,
    required this.isSaving,
    required this.onSave,
  });

  final Address? initial;
  final bool isSaving;
  final ValueChanged<Address> onSave;

  @override
  State<_AddressForm> createState() => _AddressFormState();
}

class _AddressFormState extends State<_AddressForm> {
  final _formKey = GlobalKey<FormState>();
  late final Address? _initial = widget.initial;
  late final _name = TextEditingController(text: _initial?.fullName);
  late final _phone = TextEditingController(text: _initial?.phone);
  late final _line1 = TextEditingController(text: _initial?.line1);
  late final _line2 = TextEditingController(text: _initial?.line2);
  late final _landmark = TextEditingController(text: _initial?.landmark);
  late final _city = TextEditingController(text: _initial?.city);
  late final _postalCode = TextEditingController(text: _initial?.postalCode);
  late final _label = TextEditingController(text: _initial?.label);
  late String? _state = _initial?.state;
  late bool _isDefault = _initial?.isDefault ?? false;

  @override
  void dispose() {
    for (final controller in [
      _name,
      _phone,
      _line1,
      _line2,
      _landmark,
      _city,
      _postalCode,
      _label,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    widget.onSave(
      Address(
        id: _initial?.id,
        label: _optional(_label),
        fullName: _name.text.trim(),
        phone: AddressRules.normalisePhone(_phone.text),
        line1: _line1.text.trim(),
        line2: _optional(_line2),
        landmark: _optional(_landmark),
        city: _city.text.trim(),
        state: _state!,
        postalCode: _postalCode.text.trim(),
        isDefault: _isDefault,
      ),
    );
  }

  static String? _optional(TextEditingController controller) {
    final text = controller.text.trim();
    return text.isEmpty ? null : text;
  }

  @override
  Widget build(BuildContext context) {
    final gutter = AppSpacing.pageGutter(MediaQuery.sizeOf(context).width);
    final savedState = _initial?.state;
    final states = [
      if (savedState != null && !AddressRules.states.contains(savedState))
        savedState,
      ...AddressRules.states,
    ];
    return Form(
      key: _formKey,
      // A column, not a lazy list, so fields off screen are validated too.
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          gutter,
          AppSpacing.md,
          gutter,
          AppSpacing.xl,
        ),
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _field(
                'name',
                _name,
                'Full name',
                autofill: AutofillHints.name,
                validator: (v) => AddressRules.required(v, 'Enter a name'),
              ),
              _field(
                'phone',
                _phone,
                'Mobile number',
                autofill: AutofillHints.telephoneNumber,
                keyboard: TextInputType.phone,
                validator: AddressRules.phone,
              ),
              _field(
                'line1',
                _line1,
                'House number and street',
                autofill: AutofillHints.streetAddressLine1,
                validator: (v) =>
                    AddressRules.required(v, 'Enter the house and street'),
              ),
              _field(
                'line2',
                _line2,
                'Area or village (optional)',
                autofill: AutofillHints.streetAddressLine2,
              ),
              _field('landmark', _landmark, 'Landmark (optional)'),
              _field(
                'city',
                _city,
                'City or district',
                autofill: AutofillHints.addressCity,
                validator: (v) => AddressRules.required(v, 'Enter the city'),
              ),
              DropdownButtonFormField<String>(
                key: const Key('address.state'),
                initialValue: _state,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'State'),
                items: [
                  for (final state in states)
                    DropdownMenuItem(
                      value: state,
                      child: Text(state, overflow: TextOverflow.ellipsis),
                    ),
                ],
                validator: (v) => AddressRules.required(v, 'Choose the state'),
                onChanged: widget.isSaving ? null : (value) => _state = value,
              ),
              AppSpacing.gapMd,
              _field(
                'postalCode',
                _postalCode,
                'PIN code',
                autofill: AutofillHints.postalCode,
                keyboard: TextInputType.number,
                formatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(6),
                ],
                validator: AddressRules.postalCode,
              ),
              _field(
                'label',
                _label,
                'Save as, e.g. Home or Work (optional)',
                action: TextInputAction.done,
              ),
              // The default is replaced by choosing another, never unset.
              if (!(_initial?.isDefault ?? false))
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'Make this my default address',
                    style: AppTypography.bodyLarge,
                  ),
                  value: _isDefault,
                  onChanged: widget.isSaving
                      ? null
                      : (value) => setState(() => _isDefault = value),
                ),
              AppSpacing.gapMd,
              AppButton.primary(
                label: 'Save address',
                isLoading: widget.isSaving,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(
    String name,
    TextEditingController controller,
    String label, {
    String? autofill,
    TextInputType keyboard = TextInputType.streetAddress,
    TextInputAction action = TextInputAction.next,
    List<TextInputFormatter>? formatters,
    FormFieldValidator<String>? validator,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.md),
    child: TextFormField(
      key: Key('address.$name'),
      controller: controller,
      enabled: !widget.isSaving,
      keyboardType: keyboard,
      textInputAction: action,
      textCapitalization: TextCapitalization.words,
      autofillHints: autofill == null ? null : [autofill],
      inputFormatters: formatters,
      decoration: InputDecoration(labelText: label),
      validator: validator,
    ),
  );
}
