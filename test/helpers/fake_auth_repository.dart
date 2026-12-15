import 'dart:async';

import 'package:koshilc_user/core/error/failures.dart';
import 'package:koshilc_user/features/auth/domain/entities/auth_user.dart';
import 'package:koshilc_user/features/auth/domain/repositories/auth_repository.dart';

/// Local stand-in for [AuthRepository] in tests. Accepts [validCode] for any
/// email it has "sent" a code to.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({AuthUser? signedInAs}) : _user = signedInAs;

  static const validCode = '123456';

  final _controller = StreamController<AuthUser?>.broadcast();
  final List<String> sentTo = [];
  AuthUser? _user;

  @override
  AuthUser? get currentUser => _user;

  @override
  Stream<AuthUser?> watchUser() {
    // Subscribes as soon as someone listens, so no change is missed.
    StreamSubscription<AuthUser?>? changes;
    late final StreamController<AuthUser?> out;
    out = StreamController<AuthUser?>(
      onListen: () {
        out.add(_user);
        changes = _controller.stream.listen(out.add);
      },
      onCancel: () => changes?.cancel(),
    );
    return out.stream;
  }

  @override
  Future<void> sendEmailCode(String email) async => sentTo.add(email);

  @override
  Future<AuthUser> verifyEmailCode({
    required String email,
    required String code,
  }) async {
    if (!sentTo.contains(email) || code != validCode) {
      throw const AuthFailure('That code is wrong or has expired.');
    }
    final user = AuthUser(id: 'user-1', email: email);
    _setUser(user);
    return user;
  }

  @override
  Future<void> signOut() async => _setUser(null);

  void _setUser(AuthUser? user) {
    _user = user;
    _controller.add(user);
  }
}
