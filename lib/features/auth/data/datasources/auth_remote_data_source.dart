import 'package:supabase_flutter/supabase_flutter.dart';

/// Talks to the auth backend. Throws the backend's own exceptions; the
/// repository maps them to failures.
abstract interface class AuthRemoteDataSource {
  User? get currentUser;
  Stream<User?> watchUser();
  Future<void> sendEmailCode(String email);
  Future<User> verifyEmailCode({required String email, required String code});
  Future<void> signOut();
}

class SupabaseAuthRemoteDataSource implements AuthRemoteDataSource {
  SupabaseAuthRemoteDataSource(this._client);

  /// Where the sign-in link in the email sends the customer. The app claims
  /// this address (AndroidManifest.xml), and it must also be listed under
  /// Supabase → Authentication → URL Configuration → Redirect URLs.
  static const String signInRedirectUrl =
      'com.koshalic.customer://login-callback';

  final SupabaseClient _client;

  GoTrueClient get _auth => _client.auth;

  @override
  User? get currentUser => _auth.currentUser;

  @override
  Stream<User?> watchUser() =>
      _auth.onAuthStateChange.map((event) => event.session?.user);

  @override
  Future<void> sendEmailCode(String email) => _auth.signInWithOtp(
    email: email,
    shouldCreateUser: true,
    emailRedirectTo: signInRedirectUrl,
  );

  @override
  Future<User> verifyEmailCode({
    required String email,
    required String code,
  }) async {
    final response = await _auth.verifyOTP(
      email: email,
      token: code,
      type: OtpType.email,
    );
    final user = response.user;
    if (user == null) {
      throw const AuthException('No user returned', code: 'no_user');
    }
    return user;
  }

  @override
  Future<void> signOut() => _auth.signOut();
}
