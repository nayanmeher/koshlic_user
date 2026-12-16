import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/address.dart';
import '../../domain/repositories/address_repository.dart';

part 'address_form_state.dart';

/// Adds an address, or edits the one with [addressId].
class AddressFormCubit extends Cubit<AddressFormState> {
  AddressFormCubit(this._repository, {this.addressId})
    : super(
        AddressFormState(
          status: addressId == null
              ? AddressFormStatus.editing
              : AddressFormStatus.loading,
        ),
      );

  final AddressRepository _repository;
  final String? addressId;

  /// Reads the address to edit. Nothing to do for a new one.
  Future<void> load() async {
    if (addressId == null) return;
    emit(const AddressFormState());
    try {
      final addresses = await _repository.getAddresses();
      final address = addresses.where((a) => a.id == addressId).firstOrNull;
      if (address == null) {
        throw const NotFoundFailure('This address is no longer saved.');
      }
      _emit(
        AddressFormState(status: AddressFormStatus.editing, address: address),
      );
    } catch (error) {
      _emit(
        AddressFormState(
          status: AddressFormStatus.loadFailed,
          errorMessage: _message(error),
        ),
      );
    }
  }

  Future<void> save(Address address) async {
    if (state.status != AddressFormStatus.editing) return;
    final original = state.address;
    emit(AddressFormState(status: AddressFormStatus.saving, address: original));
    try {
      final saved = await _repository.save(address);
      _emit(AddressFormState(status: AddressFormStatus.saved, address: saved));
    } catch (error) {
      _emit(
        AddressFormState(
          status: AddressFormStatus.editing,
          address: original,
          errorMessage: _message(error),
        ),
      );
    }
  }

  void _emit(AddressFormState state) {
    if (!isClosed) emit(state);
  }

  static String _message(Object error) =>
      error is Failure ? error.message : const UnexpectedFailure().message;
}
