import 'package:flutter_test/flutter_test.dart';
import 'package:koshilc_user/core/error/failures.dart';
import 'package:koshilc_user/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:koshilc_user/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:koshilc_user/features/auth/domain/entities/auth_user.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;

class _MockRemote extends Mock implements AuthRemoteDataSource {}

User _user({String id = 'u1', String email = 'a@b.in', String? name}) => User(
  id: id,
  appMetadata: const {},
  userMetadata: {'full_name': ?name},
  aud: 'authenticated',
  email: email,
  createdAt: '2026-12-15T00:00:00Z',
);

void main() {
  late _MockRemote remote;
  late AuthRepositoryImpl repository;

  setUp(() {
    remote = _MockRemote();
    repository = AuthRepositoryImpl(remote);
  });

  test('maps the current backend user to an AuthUser', () {
    when(() => remote.currentUser).thenReturn(_user(name: 'Asha Mishra'));
    expect(
      repository.currentUser,
      const AuthUser(id: 'u1', email: 'a@b.in', fullName: 'Asha Mishra'),
    );
  });

  test('is a guest when there is no backend user', () {
    when(() => remote.currentUser).thenReturn(null);
    expect(repository.currentUser, isNull);
  });

  test('sends the code to a trimmed, lower-case email', () async {
    when(() => remote.sendEmailCode(any())).thenAnswer((_) async {});
    await repository.sendEmailCode('  Asha@Example.IN ');
    verify(() => remote.sendEmailCode('asha@example.in')).called(1);
  });

  test('verifies the code and returns the signed-in user', () async {
    when(
      () => remote.verifyEmailCode(
        email: any(named: 'email'),
        code: any(named: 'code'),
      ),
    ).thenAnswer((_) async => _user());
    final user = await repository.verifyEmailCode(
      email: 'A@B.in',
      code: ' 123456 ',
    );
    expect(user.id, 'u1');
    verify(() => remote.verifyEmailCode(email: 'a@b.in', code: '123456'))
        .called(1);
  });

  test('watchUser starts with the current user and skips repeats', () async {
    when(() => remote.currentUser).thenReturn(null);
    when(() => remote.watchUser())
        .thenAnswer((_) => Stream.fromIterable([null, _user(), _user(), null]));
    expect(await repository.watchUser().toList(), [
      null,
      const AuthUser(id: 'u1', email: 'a@b.in'),
      null,
    ]);
  });

  group('error mapping', () {
    Future<void> expectFailure(Object error, Matcher matcher) async {
      when(() => remote.sendEmailCode(any())).thenThrow(error);
      await expectLater(repository.sendEmailCode('a@b.in'), throwsA(matcher));
    }

    test(
      'wrong or expired code',
      () => expectFailure(
        const AuthApiException('Token has expired', code: 'otp_expired'),
        isA<AuthFailure>().having(
          (f) => f.message,
          'message',
          contains('wrong or has expired'),
        ),
      ),
    );

    test(
      'rate limit',
      () => expectFailure(
        const AuthApiException('rate', code: 'over_email_send_rate_limit'),
        isA<AuthFailure>().having(
          (f) => f.message,
          'message',
          contains('wait'),
        ),
      ),
    );

    test(
      'no connection',
      () => expectFailure(
        AuthRetryableFetchException(message: 'offline'),
        isA<NetworkFailure>(),
      ),
    );

    test(
      'server error',
      () => expectFailure(
        const AuthApiException('boom', statusCode: '500'),
        isA<ServerFailure>(),
      ),
    );

    test(
      'anything else',
      () => expectFailure(StateError('x'), isA<UnexpectedFailure>()),
    );
  });

  group('UnavailableAuthRepository', () {
    const repo = UnavailableAuthRepository();

    test('is always a guest and refuses sign-in', () async {
      expect(repo.currentUser, isNull);
      expect(await repo.watchUser().toList(), [null]);
      await expectLater(
        repo.sendEmailCode('a@b.in'),
        throwsA(isA<AuthFailure>()),
      );
    });
  });
}
