import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;

import '../../../../core/error/failures.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remote);

  final AuthRemoteDataSource _remote;

  @override
  AuthUser? get currentUser => _toEntity(_remote.currentUser);

  @override
  Stream<AuthUser?> watchUser() => _currentThenChanges().distinct();

  Stream<AuthUser?> _currentThenChanges() async* {
    yield currentUser;
    yield* _remote.watchUser().map(_toEntity);
  }

  @override
  Future<void> sendEmailCode(String email) =>
      _guard(() => _remote.sendEmailCode(email.trim().toLowerCase()));

  @override
  Future<AuthUser> verifyEmailCode({
    required String email,
    required String code,
  }) => _guard(() async {
    final user = await _remote.verifyEmailCode(
      email: email.trim().toLowerCase(),
      code: code.trim(),
    );
    return _toEntity(user)!;
  });

  @override
  Future<void> signOut() => _guard(_remote.signOut);

  static AuthUser? _toEntity(User? user) => user == null
      ? null
      : AuthUser(
          id: user.id,
          email: user.email,
          fullName: user.userMetadata?['full_name'] as String?,
        );

  static Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on AuthRetryableFetchException {
      throw const NetworkFailure();
    } on AuthException catch (e) {
      throw mapAuthException(e);
    } on Failure {
      rethrow;
    } catch (_) {
      throw const UnexpectedFailure();
    }
  }

  /// Turns a backend auth error into a message a customer can act on.
  static Failure mapAuthException(AuthException e) {
    switch (e.code) {
      case 'otp_expired':
        return const AuthFailure(
          'That code is wrong or has expired. Check it, or ask for a new one.',
        );
      case 'over_email_send_rate_limit':
      case 'over_request_rate_limit':
        return const AuthFailure(
          'Too many attempts. Please wait a minute and try again.',
        );
      case 'email_address_invalid':
      case 'validation_failed':
        return const AuthFailure('Please enter a valid email address.');
      case 'otp_disabled':
      case 'signup_disabled':
      case 'email_provider_disabled':
        return const AuthFailure('Email sign-in is not available right now.');
    }
    final status = int.tryParse(e.statusCode ?? '');
    if (status != null && status >= 500) {
      return ServerFailure(
        'Our sign-in service is having trouble. Please try again.',
        statusCode: status,
      );
    }
    return const AuthFailure('We could not sign you in. Please try again.');
  }
}

/// Used when the build has no Supabase keys: everyone is a guest and
/// sign-in explains why it can't proceed.
class UnavailableAuthRepository implements AuthRepository {
  const UnavailableAuthRepository();

  static const _failure = AuthFailure(
    'Sign-in is not set up in this build of the app.',
  );

  @override
  AuthUser? get currentUser => null;

  @override
  Stream<AuthUser?> watchUser() => Stream.value(null);

  @override
  Future<void> sendEmailCode(String email) async => throw _failure;

  @override
  Future<AuthUser> verifyEmailCode({
    required String email,
    required String code,
  }) async => throw _failure;

  @override
  Future<void> signOut() async {}
}
