part of 'address_form_cubit.dart';

enum AddressFormStatus { loading, loadFailed, editing, saving, saved }

final class AddressFormState extends Equatable {
  const AddressFormState({
    this.status = AddressFormStatus.loading,
    this.address,
    this.errorMessage,
  });

  final AddressFormStatus status;

  /// The address being edited, then the one saved. Null for a new one.
  final Address? address;
  final String? errorMessage;

  @override
  List<Object?> get props => [status, address, errorMessage];
}
