part of 'addresses_cubit.dart';

enum AddressesStatus { loading, signedOut, ready, failure }

final class AddressesState extends Equatable {
  const AddressesState({
    this.status = AddressesStatus.loading,
    this.addresses = const [],
    this.errorMessage,
    this.notice,
  });

  final AddressesStatus status;
  final List<Address> addresses;
  final String? errorMessage;

  /// One-off message for a snackbar.
  final String? notice;

  @override
  List<Object?> get props => [status, addresses, errorMessage, notice];
}
