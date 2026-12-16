import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:koshilc_user/core/error/failures.dart';
import 'package:koshilc_user/features/addresses/data/datasources/address_remote_data_source.dart';
import 'package:koshilc_user/features/addresses/data/models/address_row_model.dart';
import 'package:koshilc_user/features/addresses/data/repositories/address_repository_impl.dart';
import 'package:koshilc_user/features/addresses/data/repositories/in_memory_address_repository.dart';
import 'package:koshilc_user/features/auth/domain/entities/auth_user.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fake_auth_repository.dart';
import 'address_fixtures.dart';

class _MockRemote extends Mock implements AddressRemoteDataSource {}

void main() {
  FakeAuthRepository signedIn() =>
      FakeAuthRepository(signedInAs: const AuthUser(id: 'user-1'));

  group('AddressRepositoryImpl', () {
    late _MockRemote remote;
    late AddressRepositoryImpl repository;
    final row = AddressRowModel({
      ...AddressRowModel.toRow(testAddress(isDefault: true)),
      'id': 'a-1',
      'user_id': 'user-1',
    });

    setUp(() {
      remote = _MockRemote();
      repository = AddressRepositoryImpl(remote, signedIn());
    });

    test('reads the customer\'s rows', () async {
      when(() => remote.getRows('user-1')).thenAnswer((_) async => [row]);
      expect(await repository.getAddresses(), [
        testAddress(id: 'a-1', isDefault: true),
      ]);
    });

    test('a new address is added, a saved one is updated', () async {
      when(() => remote.insert(any(), any())).thenAnswer((_) async => row);
      when(() => remote.update(any(), any(), any()))
          .thenAnswer((_) async => row);
      expect((await repository.save(testAddress())).id, 'a-1');
      final sent =
          verify(() => remote.insert('user-1', captureAny())).captured.single
              as Map<String, Object?>;
      expect(sent, AddressRowModel.toRow(testAddress()));
      expect(sent.keys, isNot(contains('user_id')));

      await repository.save(testAddress(id: 'a-1'));
      verify(() => remote.update('user-1', 'a-1', sent)).called(1);

      await repository.setDefault('a-1');
      verify(() => remote.update('user-1', 'a-1', {'is_default': true}))
          .called(1);
    });

    test('an address deleted elsewhere can no longer be changed', () {
      when(() => remote.update(any(), any(), any()))
          .thenAnswer((_) async => null);
      expect(
        repository.save(testAddress(id: 'a-1')),
        throwsA(isA<NotFoundFailure>()),
      );
      expect(repository.setDefault('a-1'), throwsA(isA<NotFoundFailure>()));
    });

    test('maps errors, and asks a guest to sign in', () {
      when(() => remote.getRows(any()))
          .thenThrow(const SocketException('offline'));
      expect(repository.getAddresses(), throwsA(isA<NetworkFailure>()));
      expect(
        AddressRepositoryImpl(remote, FakeAuthRepository()).getAddresses(),
        throwsA(isA<AuthFailure>()),
      );
    });
  });

  group('InMemoryAddressRepository', () {
    test('always keeps one default, like the database', () async {
      final repository = InMemoryAddressRepository(signedIn());
      final home = await repository.save(testAddress(name: 'Home'));
      expect(home.isDefault, isTrue, reason: 'the first address');
      final work = await repository.save(
        testAddress(name: 'Work', isDefault: true),
      );
      var all = await repository.getAddresses();
      expect(all.map((a) => (a.id, a.isDefault)), [
        (work.id, true),
        (home.id, false),
      ]);
      await repository.delete(work.id!);
      all = await repository.getAddresses();
      expect(all.single, home);
    });

    test('a guest has no address book', () {
      expect(
        InMemoryAddressRepository(FakeAuthRepository()).getAddresses(),
        throwsA(isA<AuthFailure>()),
      );
    });
  });
}
