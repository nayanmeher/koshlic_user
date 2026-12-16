import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:koshilc_user/core/error/failures.dart';
import 'package:koshilc_user/features/auth/domain/entities/auth_user.dart';
import 'package:koshilc_user/features/catalog/data/repositories/in_memory_product_repository.dart';
import 'package:koshilc_user/features/wishlist/data/datasources/wishlist_remote_data_source.dart';
import 'package:koshilc_user/features/wishlist/data/repositories/wishlist_repository_impl.dart';

import '../../helpers/fake_auth_repository.dart';

/// Stands in for the `wishlist_items` table; ids are newest first.
class _FakeRemote implements WishlistRemoteDataSource {
  final Map<String, List<String>> saved = {};
  Object? error;

  List<String> _of(String userId) => saved.putIfAbsent(userId, () => []);

  void _check() {
    if (error case final error?) throw error;
  }

  @override
  Future<List<String>> getProductIds(String userId) async {
    _check();
    return [..._of(userId)];
  }

  @override
  Future<void> add(String userId, String productId) async {
    _check();
    if (!_of(userId).contains(productId)) _of(userId).insert(0, productId);
  }

  @override
  Future<void> remove(String userId, String productId) async {
    _check();
    _of(userId).remove(productId);
  }
}

void main() {
  const email = 'asha@example.com';
  late _FakeRemote remote;
  late FakeAuthRepository auth;

  WishlistRepositoryImpl create({bool signedIn = true}) {
    auth = FakeAuthRepository(
      signedInAs: signedIn ? const AuthUser(id: 'user-1') : null,
    );
    return WishlistRepositoryImpl(remote, InMemoryProductRepository(), auth);
  }

  Future<void> signIn() async {
    await auth.sendEmailCode(email);
    await auth.verifyEmailCode(
      email: email,
      code: FakeAuthRepository.validCode,
    );
    await pumpEventQueue();
  }

  setUp(() => remote = _FakeRemote());

  test('loads the wishlist saved in the account', () async {
    remote.saved['user-1'] = ['sbp-002', 'sbp-001'];
    expect(await create().getProductIds(), ['sbp-002', 'sbp-001']);
  });

  test('toggle and remove are saved to the account', () async {
    final repository = create();
    expect(await repository.toggle('sbp-001'), isTrue);
    expect(await repository.toggle('sbp-002'), isTrue);
    expect(remote.saved['user-1'], ['sbp-002', 'sbp-001']);
    expect(await repository.toggle('sbp-001'), isFalse);
    await repository.remove('sbp-002');
    expect(remote.saved['user-1'], isEmpty);
  });

  test('an offline change is undone and reported', () async {
    final repository = create();
    await repository.toggle('sbp-001');
    remote.error = const SocketException('offline');
    await expectLater(
      repository.toggle('sbp-002'),
      throwsA(isA<NetworkFailure>()),
    );
    expect(await repository.getProductIds(), ['sbp-001']);
  });

  test('signing in adds the guest wishlist to the account', () async {
    remote.saved['user-1'] = ['sbp-003', 'sbp-001'];
    final repository = create(signedIn: false);
    await pumpEventQueue();
    for (final id in ['sbp-001', 'gone', 'sbp-004', 'sbp-005']) {
      await repository.toggle(id);
    }
    expect(remote.saved['user-1'], ['sbp-003', 'sbp-001']);

    await signIn();
    const merged = ['sbp-005', 'sbp-004', 'sbp-003', 'sbp-001'];
    expect(await repository.getProductIds(), merged);
    expect(remote.saved['user-1'], merged);
  });

  test('signing out clears the device but not the account', () async {
    remote.saved['user-1'] = ['sbp-001'];
    final repository = create();
    await pumpEventQueue();
    expect(await repository.getProductIds(), ['sbp-001']);
    await auth.signOut();
    await pumpEventQueue();
    expect(await repository.getProductIds(), isEmpty);
    expect(remote.saved['user-1'], ['sbp-001']);
  });
}
