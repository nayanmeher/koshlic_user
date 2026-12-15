import '../entities/auth_user.dart';

/// Customer sign-in with a one-time code sent by email.
///
/// The session is kept on the device, so a signed-in customer stays signed
/// in across launches until they sign out.
abstract interface class AuthRepository {
  /// The signed-in user, or `null` for a guest.
  AuthUser? get currentUser;

  /// Emits whenever the user signs in or out (and the current value first).
  Stream<AuthUser?> watchUser();

  /// Emails [email] a one-time code and a sign-in link; either signs the
  /// customer in. Creates the account on first use.
  Future<void> sendEmailCode(String email);

  /// Checks the [code] sent to [email] and signs the user in.
  Future<AuthUser> verifyEmailCode({
    required String email,
    required String code,
  });

  Future<void> signOut();
}
