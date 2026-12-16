import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/address.dart';
import '../../domain/repositories/address_repository.dart';

part 'addresses_state.dart';

/// The customer's address book.
class AddressesCubit extends Cubit<AddressesState> {
  AddressesCubit(this._repository) : super(const AddressesState());

  final AddressRepository _repository;

  /// Reads the addresses; the list on screen stays until they arrive.
  Future<void> load() async {
    if (state.status != AddressesStatus.ready) emit(const AddressesState());
    try {
      final addresses = await _repository.getAddresses();
      _emit(
        AddressesState(status: AddressesStatus.ready, addresses: addresses),
      );
    } on AuthFailure {
      _emit(const AddressesState(status: AddressesStatus.signedOut));
    } catch (error) {
      _emit(
        AddressesState(
          status: AddressesStatus.failure,
          errorMessage: _message(error),
        ),
      );
    }
  }

  Future<void> setDefault(Address address) =>
      _change(() => _repository.setDefault(address.id!));

  Future<void> delete(Address address) =>
      _change(() => _repository.delete(address.id!));

  Future<void> _change(Future<void> Function() action) async {
    try {
      await action();
    } catch (error) {
      final addresses = state.addresses;
      _emit(
        AddressesState(status: AddressesStatus.ready, addresses: addresses),
      );
      _emit(
        AddressesState(
          status: AddressesStatus.ready,
          addresses: addresses,
          notice: _message(error),
        ),
      );
      return;
    }
    await load();
  }

  void _emit(AddressesState state) {
    if (!isClosed) emit(state);
  }

  static String _message(Object error) =>
      error is Failure ? error.message : const UnexpectedFailure().message;
}
