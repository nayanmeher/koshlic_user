import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koshilc_user/core/error/failures.dart';
import 'package:koshilc_user/features/addresses/domain/repositories/address_repository.dart';
import 'package:koshilc_user/features/addresses/presentation/cubit/address_form_cubit.dart';
import 'package:koshilc_user/features/addresses/presentation/cubit/addresses_cubit.dart';
import 'package:mocktail/mocktail.dart';

import 'address_fixtures.dart';

class _MockRepository extends Mock implements AddressRepository {}

void main() {
  final home = testAddress(id: 'a-1', isDefault: true);
  final work = testAddress(id: 'a-2', name: 'Work');
  late _MockRepository repository;

  setUpAll(() => registerFallbackValue(testAddress()));
  setUp(() {
    repository = _MockRepository();
    when(repository.getAddresses).thenAnswer((_) async => [home, work]);
  });

  final ready = AddressesState(
    status: AddressesStatus.ready,
    addresses: [home, work],
  );

  blocTest<AddressesCubit, AddressesState>(
    'a guest is asked to sign in',
    setUp: () =>
        when(repository.getAddresses).thenThrow(const AuthFailure('Sign in')),
    build: () => AddressesCubit(repository),
    act: (cubit) => cubit.load(),
    skip: 1,
    expect: () => [const AddressesState(status: AddressesStatus.signedOut)],
  );

  blocTest<AddressesCubit, AddressesState>(
    'a failed load can be retried',
    setUp: () =>
        when(repository.getAddresses).thenThrow(const NetworkFailure()),
    build: () => AddressesCubit(repository),
    act: (cubit) async {
      await cubit.load();
      when(repository.getAddresses).thenAnswer((_) async => [home, work]);
      await cubit.load();
    },
    skip: 1,
    expect: () => [
      isA<AddressesState>().having(
        (s) => s.status,
        'status',
        AddressesStatus.failure,
      ),
      const AddressesState(),
      ready,
    ],
  );

  blocTest<AddressesCubit, AddressesState>(
    'deleting reads the list again',
    setUp: () => when(() => repository.delete('a-2')).thenAnswer((_) async {
      when(repository.getAddresses).thenAnswer((_) async => [home]);
    }),
    build: () => AddressesCubit(repository),
    seed: () => ready,
    act: (cubit) => cubit.delete(work),
    expect: () => [
      AddressesState(status: AddressesStatus.ready, addresses: [home]),
    ],
  );

  blocTest<AddressesCubit, AddressesState>(
    'a change that fails keeps the list and says why',
    setUp: () =>
        when(() => repository.setDefault('a-2'))
            .thenThrow(const NetworkFailure()),
    build: () => AddressesCubit(repository),
    seed: () => ready,
    act: (cubit) => cubit.setDefault(work),
    expect: () => [
      AddressesState(
        status: AddressesStatus.ready,
        addresses: [home, work],
        notice: const NetworkFailure().message,
      ),
    ],
  );

  blocTest<AddressFormCubit, AddressFormState>(
    'editing starts from the saved address',
    build: () => AddressFormCubit(repository, addressId: 'a-2'),
    act: (cubit) => cubit.load(),
    skip: 1,
    expect: () => [
      AddressFormState(status: AddressFormStatus.editing, address: work),
    ],
  );

  blocTest<AddressFormCubit, AddressFormState>(
    'a failed save stays on the form, and can be tried again',
    setUp: () =>
        when(() => repository.save(any())).thenThrow(const NetworkFailure()),
    build: () => AddressFormCubit(repository),
    act: (cubit) async {
      await cubit.save(testAddress());
      when(() => repository.save(any())).thenAnswer((_) async => home);
      await cubit.save(testAddress());
    },
    expect: () => [
      const AddressFormState(status: AddressFormStatus.saving),
      AddressFormState(
        status: AddressFormStatus.editing,
        errorMessage: const NetworkFailure().message,
      ),
      const AddressFormState(status: AddressFormStatus.saving),
      AddressFormState(status: AddressFormStatus.saved, address: home),
    ],
  );
}
